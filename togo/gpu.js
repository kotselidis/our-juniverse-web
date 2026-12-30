// Runs task graphs on WebGPU. Java says what is in a graph (see TaskGraph.java); the WGSL comes from TornadoVM.
//
// What TornadoVM's WGSL expects, all in group 0:
//   binding 0  a uniform of 32-bit words: global size (3), thread offset (3), group offset (3), number of groups (3), then the numbers that the kernel gets
//   binding 2… the arrays, in the order of the Java method

const WORDS = 12 // about the grid, before the kernel's own numbers
const USAGE = () => GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_SRC | GPUBufferUsage.COPY_DST
const round = (n, to) => Math.ceil(n / to) * to

/** The arrays that a kernel declares: [{ binding, name, type }] */
export function declared(code) {
  return [...code.matchAll(/@group\(0\) @binding\((\d+)\) var<storage, read_write> (\w+): array<(.+)>;/g)].map(m => ({ binding: Number(m[1]), name: m[2], type: m[3] }))
}

/** How many words the kernel reads from its uniform, or 0. */
export function words(code) {
  const m = code.match(/@binding\(0\) var<uniform> tc_args: array<vec4<u32>, (\d+)>/)
  return m ? Number(m[1]) * 4 : 0
}

/** Lets a kernel find one array inside of another one. @param at where it begins there, in elements */
export function inside(code, name, host, at) {
  if (name === host && at === 0) return code
  if (new RegExp(`&${name}\\b(?!\\[)`).test(code)) throw new Error(`The array ${name} cannot share memory, because the kernel uses it as a whole`)
  if (name !== host) code = code.replace(new RegExp(`^@group\\(0\\) @binding\\(\\d+\\) var<storage, read_write> ${name}: .*\\n`, 'm'), '')
  const start = new RegExp(`(?<![\\w.])${name}\\[`, 'g')
  let out = '', from = 0
  for (let m; (m = start.exec(code));) {
    let depth = 1, i = start.lastIndex
    for (; depth > 0; i++) { if (code[i] === '[') depth++; else if (code[i] === ']') depth--; if (i >= code.length) throw new Error('The kernel ends in the middle') }
    const index = code.slice(start.lastIndex, i - 1)
    out += code.slice(from, m.index) + `${host}[u32(${inside(index, name, host, at)}) + ${at}u]`
    from = start.lastIndex = i
  }
  return out + code.slice(from)
}

/**
 * Decides which arrays of a kernel share a binding, because a graphics card allows only some, or because Java gave the same array twice.
 * @param arrays [{ name, type, array, bytes, fixed }] @param most bindings @returns groups of them; the arrays of a group are in the same buffer
 */
export function share(arrays, most) {
  const groups = []
  for (const a of arrays) {
    const same = groups.find(g => g.some(b => b.array === a.array))
    if (same) {
      if (same[0].type !== a.type) throw new Error(`${a.name} is the same array as ${same[0].name}, but of another type`)
      same.push(a)
    } else groups.push([a])
  }
  const bytes = g => [...new Map(g.map(a => [a.array, a.bytes])).values()].reduce((x, y) => x + y, 0)
  while (groups.length > most) {
    let best = null
    for (const a of groups) for (const b of groups) {
      if (a === b || a[0].type !== b[0].type || a.some(x => x.fixed) || b.some(x => x.fixed)) continue
      const size = bytes(a) + bytes(b)
      if (!best || size < best.size) best = { a, b, size }
    }
    if (!best) throw new Error(`It needs ${groups.length} arrays, and this graphics card allows ${most}`)
    best.a.push(...best.b)
    groups.splice(groups.indexOf(best.b), 1)
  }
  return groups
}

/** Cuts a grid into pieces with at most so many groups in each direction. @returns [{ from: [x, y, z], groups: [x, y, z] }] in groups */
export function pieces(groups, most) {
  const cut = n => { const all = []; for (let at = 0; at < n; at += most) all.push([at, Math.min(most, n - at)]); return all }
  const all = []
  for (const z of cut(groups[2])) for (const y of cut(groups[1])) for (const x of cut(groups[0])) all.push({ from: [x[0], y[0], z[0]], groups: [x[1], y[1], z[1]] })
  return all
}

export class Gpu {
  #device; #code = new Map(); #pipelines = new Map()
  name = ''; problem = null; timed = false

  /** Asks for the graphics card. If there is none, problem says why, in words for the visitor. */
  static async open(kernels) {
    const gpu = new Gpu()
    gpu.kernels = kernels
    if (!globalThis.navigator?.gpu) { gpu.problem = globalThis.isSecureContext === false ? 'WebGPU needs a page that comes over https.' : 'This browser has no WebGPU. Try a new Chrome, Edge or Safari.'; return gpu }
    const card = await navigator.gpu.requestAdapter({ powerPreference: 'high-performance' })
    if (!card) { gpu.problem = 'This browser found no graphics card that it can use.'; return gpu }
    const wanted = ['maxBufferSize', 'maxStorageBufferBindingSize', 'maxStorageBuffersPerShaderStage', 'maxComputeWorkgroupStorageSize', 'maxComputeInvocationsPerWorkgroup', 'maxComputeWorkgroupSizeX', 'maxComputeWorkgroupSizeY', 'maxComputeWorkgroupSizeZ']
    gpu.timed = card.features.has('timestamp-query')
    gpu.#device = await card.requestDevice({ requiredFeatures: ['timestamp-query', 'shader-f16'].filter(f => card.features.has(f)), requiredLimits: Object.fromEntries(wanted.map(l => [l, card.limits[l]])) })
    gpu.name = [card.info?.vendor, card.info?.description || card.info?.architecture].filter(Boolean).join(' ') || 'WebGPU'
    gpu.#device.lost.then(why => { gpu.problem = `The graphics card stopped: ${why.message || why.reason}` })
    gpu.#device.onuncapturederror = e => { console.error(e.error.message); gpu.problem ??= e.error.message }
    return gpu
  }

  get limits() { return this.#device.limits }

  #works() { if (this.problem) throw new Error(this.problem) }

  async #text(kernel) {
    if (!this.#code.has(kernel)) {
      const file = this.kernels[kernel]
      if (!file) throw new Error(`There is no WGSL for the kernel ${kernel}`)
      const answer = await fetch(new URL(file, import.meta.url))
      if (!answer.ok) throw new Error(`The kernel ${kernel} is missing (${answer.status})`)
      this.#code.set(kernel, await answer.text())
    }
    return this.#code.get(kernel)
  }

  /** Runs something and turns an error of WebGPU into one of JavaScript. */
  async #checked(what, work) {
    const d = this.#device
    d.pushErrorScope('out-of-memory'); d.pushErrorScope('validation')
    let result, failed
    try { result = work() } catch (e) { failed = e }
    const [wrong, full] = await Promise.all([d.popErrorScope(), d.popErrorScope()])
    if (failed ?? wrong ?? full) throw new Error(`${what}: ${(failed ?? wrong ?? full).message}${full && !wrong && !failed ? ' (not enough memory on the graphics card)' : ''}`)
    return result
  }

  async #pipeline(kernel, code, local) {
    const key = local.join() + code
    if (!this.#pipelines.has(key)) this.#pipelines.set(key, (async () => {
      const d = this.#device, module = await this.#checked(kernel, () => d.createShaderModule({ code, label: kernel }))
      const entries = [...words(code) ? [{ binding: 0, visibility: GPUShaderStage.COMPUTE, buffer: { type: 'uniform' } }] : [], ...declared(code).map(a => ({ binding: a.binding, visibility: GPUShaderStage.COMPUTE, buffer: { type: 'storage' } }))]
      const layout = d.createBindGroupLayout({ entries })
      const constants = Object.fromEntries(['x', 'y', 'z'].map((axis, i) => [`tc_local_${axis}`, local[i]]).filter(([name]) => code.includes(`override ${name}`)))
      try {
        return { layout, pipeline: await d.createComputePipelineAsync({ label: kernel, layout: d.createPipelineLayout({ bindGroupLayouts: [layout] }), compute: { module, constants } }) }
      } catch (e) { throw new Error(`${kernel}: ${e.message}`) }
    })())
    return this.#pipelines.get(key)
  }

  /**
   * Prepares a graph. @param graph { name, in: [{ array, every }], tasks: [{ name, kernel, arrays, numbers }], out: [array], from: Map from an array to the graph that keeps it }
   * An array is a typed array of Java; the same one stands for the same memory.
   */
  async build(graph) {
    this.#works()
    const limits = this.#device.limits, places = graph.places = new Map(), arrays = new Set()
    for (const t of graph.tasks) for (const a of t.arrays) arrays.add(a)
    for (const i of graph.in) arrays.add(i.array)
    for (const o of graph.out) arrays.add(o)
    if ([...arrays].some(a => a.buffer.detached)) throw new Error(`${graph.name}: Java has given an array back, so it cannot go to the graphics card again`)
    for (const [array, other] of graph.from) {
      if (!other.places) { // it has not run yet, so the array is as Java left it
        await this.build(other)
        for (const i of other.in) if (i.array === array) this.#write(other.places.get(array), array)
      }
      const place = other.places.get(array)
      if (!place) throw new Error(`${graph.name}: the graph ${other.name} does not have an array that it wants from there`)
      places.set(array, place)
    }
    // arrays that have to be in the same buffer
    const home = new Map([...arrays].map(a => [a, a])), find = a => { while (home.get(a) !== a) a = home.get(a); return a }
    for (const t of graph.tasks) {
      const code = t.code = await this.#text(t.kernel), all = declared(code)
      if (/\btc_atomics\b/.test(code)) throw new Error(`${t.kernel}: atomic integers of the kernel are not supported`)
      t.shared = share(all.map(d => {
        const array = t.arrays[d.binding - 2]
        if (!array) throw new Error(`${t.kernel}: the array ${d.name} is missing`)
        return { ...d, array, bytes: array.byteLength, fixed: graph.from.has(array) }
      }), limits.maxStorageBuffersPerShaderStage)
      for (const g of t.shared) for (const a of g) home.set(find(a.array), find(g[0].array))
    }
    const rooms = new Map()
    for (const a of arrays) if (!graph.from.has(a)) { const r = find(a); rooms.has(r) ? rooms.get(r).push(a) : rooms.set(r, [a]) }
    graph.buffers = []
    for (const room of rooms.values()) {
      let size = 0
      const at = room.map(a => { const here = size; size = round(here + Math.max(4, a.byteLength), 256); return here })
      if (room.length === 1) size = round(Math.max(4, room[0].byteLength), 4)
      if (size > Math.min(limits.maxBufferSize, limits.maxStorageBufferBindingSize)) throw new Error(`${graph.name}: this graphics card allows ${Math.floor(Math.min(limits.maxBufferSize, limits.maxStorageBufferBindingSize) / 1048576)} MB in one buffer, and ${Math.ceil(size / 1048576)} MB are needed`)
      const buffer = await this.#checked(`${graph.name}: ${Math.ceil(size / 1048576)} MB`, () => this.#device.createBuffer({ size, usage: USAGE() }))
      graph.buffers.push(buffer)
      room.forEach((a, i) => places.set(a, { buffer, at: at[i], room: size }))
    }
    for (const t of graph.tasks) {
      t.bound = []
      for (const group of t.shared) {
        const host = group[0], together = group.length > 1 && group.some(a => a.array !== host.array)
        if (together) { // the binding shows the whole buffer, and each array has its place in it
          const bytes = host.type === 'f16' ? 2 : 4 // also arrays of bytes and shorts are words in WGSL
          for (const a of group) t.code = inside(t.code, a.name, host.name, places.get(a.array).at / bytes)
          t.bound.push({ binding: host.binding, resource: { buffer: places.get(host.array).buffer } })
        } else {
          for (const a of group.slice(1)) t.code = inside(t.code, a.name, host.name, 0)
          const p = places.get(host.array)
          t.bound.push({ binding: host.binding, resource: { buffer: p.buffer, offset: p.at, size: round(Math.max(4, host.array.byteLength), 4) } })
        }
      }
      t.words = words(t.code)
    }
    graph.staging = null; graph.fresh = true
  }

  /** Where a task runs. It may change from one execution to the next. */
  async #place(graph, t) {
    const key = [...t.global, ...t.local, ...t.offset].join()
    if (t.placed === key) return
    const d = this.#device, limits = d.limits, { pipeline, layout } = await this.#pipeline(t.kernel, t.code, t.local)
    const groups = t.global.map((g, i) => g / t.local[i])
    if (groups.some(g => !Number.isInteger(g) || g < 1)) throw new Error(`${graph.name}.${t.name}: the grid ${t.global} cannot be cut into groups of ${t.local}`)
    const parts = pieces(groups, limits.maxComputeWorkgroupsPerDimension)
    if (!t.words && (parts.length > 1 || t.offset.some(o => o))) throw new Error(`${graph.name}.${t.name}: the grid is too large`)
    const each = round(t.words * 4, limits.minUniformBufferOffsetAlignment)
    t.uniform?.destroy()
    t.uniform = t.words ? d.createBuffer({ size: each * parts.length, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST }) : null
    t.parts = await this.#checked(`${graph.name}.${t.name}`, () => parts.map((p, n) => {
      const entries = [...t.bound]
      if (t.words) {
        const data = new Uint32Array(t.words), start = p.from.map((f, i) => f * t.local[i] + t.offset[i])
        data.set([...t.global, ...start, ...p.from, ...groups])
        data.set(t.numbers, WORDS)
        d.queue.writeBuffer(t.uniform, n * each, data)
        entries.push({ binding: 0, resource: { buffer: t.uniform, offset: n * each, size: t.words * 4 } })
      }
      return { groups: p.groups, bind: d.createBindGroup({ layout, entries }) }
    }))
    t.pipeline = pipeline; t.placed = key
  }

  #write(place, array) {
    const bytes = new Uint8Array(array.buffer, array.byteOffset, array.byteLength), whole = bytes.length & ~3
    if (whole) this.#device.queue.writeBuffer(place.buffer, place.at, bytes, 0, whole)
    if (whole < bytes.length) { const rest = new Uint8Array(4); rest.set(bytes.subarray(whole)); this.#device.queue.writeBuffer(place.buffer, place.at + whole, rest) }
  }

  /** Compiles the kernels of a graph without running them. */
  async prepare(graph) { if (!graph.places) await this.build(graph); await Promise.all(graph.tasks.map(t => this.#place(graph, t))) }

  /** Runs a graph, and resolves when its results are in the arrays of Java. @returns with measure the nanoseconds of each task */
  async run(graph, measure) {
    this.#works()
    await this.prepare(graph)
    const d = this.#device, times = []
    for (const i of graph.in) if (i.every || graph.fresh) this.#write(graph.places.get(i.array), i.array)
    graph.fresh = false
    let clock = null
    const steps = graph.tasks.length
    if (measure && this.timed && steps) clock = { set: d.createQuerySet({ type: 'timestamp', count: 2 * steps }), all: d.createBuffer({ size: 16 * steps, usage: GPUBufferUsage.QUERY_RESOLVE | GPUBufferUsage.COPY_SRC }), read: d.createBuffer({ size: 16 * steps, usage: GPUBufferUsage.MAP_READ | GPUBufferUsage.COPY_DST }) }
    const out = await this.#checked(graph.name, () => {
      const commands = d.createCommandEncoder()
      let pass = clock ? null : commands.beginComputePass()
      graph.tasks.forEach((t, n) => {
        if (clock) pass = commands.beginComputePass({ timestampWrites: { querySet: clock.set, beginningOfPassWriteIndex: 2 * n, endOfPassWriteIndex: 2 * n + 1 } })
        pass.setPipeline(t.pipeline)
        for (const p of t.parts) { pass.setBindGroup(0, p.bind); pass.dispatchWorkgroups(...p.groups) }
        if (clock) pass.end()
      })
      if (!clock) pass.end()
      if (clock) { commands.resolveQuerySet(clock.set, 0, 2 * steps, clock.all, 0); commands.copyBufferToBuffer(clock.all, 0, clock.read, 0, 16 * steps) }
      const take = this.#copy(graph, graph.out, commands)
      d.queue.submit([commands.finish()])
      return take
    })
    if (out) await this.#take(out); else await d.queue.onSubmittedWorkDone()
    if (clock) {
      await clock.read.mapAsync(GPUMapMode.READ)
      const t = new BigInt64Array(clock.read.getMappedRange())
      for (let n = 0; n < steps; n++) times.push(Math.max(0, Number(t[2 * n + 1] - t[2 * n])))
      clock.set.destroy(); clock.all.destroy(); clock.read.destroy()
    }
    this.#works()
    return times
  }

  #copy(graph, arrays, commands) {
    if (!arrays.length) return null
    let size = 0
    const parts = [...new Set(arrays)].map(array => { const at = size, bytes = round(array.byteLength, 4); size += bytes; return { array, at, bytes } })
    if (!graph.staging || graph.staging.size < size) { graph.staging?.destroy(); graph.staging = this.#device.createBuffer({ size, usage: GPUBufferUsage.MAP_READ | GPUBufferUsage.COPY_DST }) }
    for (const p of parts) { const place = graph.places.get(p.array); if (p.bytes) commands.copyBufferToBuffer(place.buffer, place.at, graph.staging, p.at, p.bytes) }
    return { staging: graph.staging, parts, size }
  }

  async #take({ staging, parts, size }) {
    await staging.mapAsync(GPUMapMode.READ, 0, size)
    const all = new Uint8Array(staging.getMappedRange(0, size))
    for (const { array, at } of parts) new Uint8Array(array.buffer, array.byteOffset, array.byteLength).set(all.subarray(at, at + array.byteLength))
    staging.unmap()
  }

  /** Fetches arrays that a graph does not fetch by itself. */
  async fetch(graph, arrays) {
    this.#works()
    for (const a of arrays) if (!graph.places?.has(a)) throw new Error(`${graph.name}: this array is not on the graphics card`)
    const out = await this.#checked(graph.name, () => { const commands = this.#device.createCommandEncoder(), take = this.#copy(graph, arrays, commands); this.#device.queue.submit([commands.finish()]); return take })
    if (out) await this.#take(out)
  }

  /** Gives the memory of a graph back. The next execution starts as if it was the first one. */
  free(graph) {
    for (const b of graph.buffers ?? []) b.destroy()
    for (const t of graph.tasks) { t.uniform?.destroy(); t.uniform = null; t.placed = null }
    graph.staging?.destroy()
    graph.staging = graph.places = graph.buffers = null
  }
}
