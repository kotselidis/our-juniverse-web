// Reads a PNG exactly as it was written. A canvas would cut 16 bits to 8, and change the colors where a picture is not solid.

const BANDS = { 0: 1, 2: 3, 3: 1, 4: 2, 6: 4 }

/** @returns { width, height, bands, bits, samples, palette } with bits 8 or 16, or null if the browser should read it: it is no PNG, or one that is written in an unusual way */
export async function png(bytes) {
  bytes = new Uint8Array(bytes.buffer, bytes.byteOffset, bytes.byteLength)
  if (![137, 80, 78, 71, 13, 10, 26, 10].every((b, i) => bytes[i] === b)) return null
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength), packed = []
  let width, height, deep, kind, woven, colors = null, clear = null
  for (let at = 8; at + 12 <= bytes.length;) {
    const size = view.getUint32(at), name = String.fromCharCode(...bytes.subarray(at + 4, at + 8)), from = at + 8
    if (name === 'IHDR') { width = view.getUint32(from); height = view.getUint32(from + 4); deep = bytes[from + 8]; kind = bytes[from + 9]; woven = bytes[from + 12] }
    else if (name === 'PLTE') colors = bytes.subarray(from, from + size)
    else if (name === 'tRNS') clear = bytes.subarray(from, from + size)
    else if (name === 'IDAT') packed.push(bytes.subarray(from, from + size))
    at = from + size + 4
  }
  const bands = BANDS[kind], bits = deep === 16 ? 16 : 8
  if (woven || clear && kind !== 3) {
    if (bits === 16) throw new Error('The browser cannot read this PNG with all its 16 bits, because it is interlaced or has a color that stands for nothing')
    return null
  }
  const step = Math.max(1, bands * deep >> 3), line = Math.ceil(width * bands * deep / 8), all = new Uint8Array(line * height)
  // unpacks, and undoes the filter of each line as soon as it is there
  const reader = new Blob(packed).stream().pipeThrough(new DecompressionStream('deflate')).getReader()
  let y = 0, x = -1, filter = 0
  while (y < height) {
    const { done, value } = await reader.read()
    if (done) throw new Error('The PNG ends in the middle')
    for (let i = 0; i < value.length && y < height;) {
      if (x < 0) { filter = value[i++]; x = 0; continue }
      const many = Math.min(line - x, value.length - i)
      all.set(value.subarray(i, i + many), y * line + x)
      i += many; x += many
      if (x === line) { undo(all, y * line, line, step, filter, y > 0); y++; x = -1 }
    }
  }
  reader.cancel().catch(() => {})
  let samples = all
  if (bits === 16) { samples = new Uint16Array(width * height * bands); for (let i = 0; i < samples.length; i++) samples[i] = all[2 * i] << 8 | all[2 * i + 1] }
  else if (deep < 8) {
    samples = new Uint8Array(width * height)
    const most = (1 << deep) - 1
    for (let v = 0, to = 0; v < height; v++) for (let u = 0; u < width; u++) samples[to++] = all[v * line + (u * deep >> 3)] >> 8 - deep - u * deep % 8 & most
  }
  let palette = null
  if (kind === 0 && deep < 8) { // as in Java, the numbers stay small, and stand for shades
    palette = new Uint8Array(1024)
    for (let i = 0; i < 1 << deep; i++) { const c = i * 255 / ((1 << deep) - 1); palette.set([c, c, c, 255], 4 * i) }
  } else if (kind === 3) {
    palette = new Uint8Array(1024)
    for (let i = 0; i < 256; i++) palette.set([colors[3 * i] ?? 0, colors[3 * i + 1] ?? 0, colors[3 * i + 2] ?? 0, clear?.[i] ?? 255], 4 * i)
  }
  return { width, height, bands, bits, deep, samples, palette }
}

function undo(all, from, line, step, filter, above) {
  const end = from + line
  if (filter === 1) for (let i = from + step; i < end; i++) all[i] += all[i - step]
  else if (filter === 2) { if (above) for (let i = from; i < end; i++) all[i] += all[i - line] }
  else if (filter === 3) for (let i = from; i < end; i++) all[i] += (i - from >= step ? all[i - step] : 0) + (above ? all[i - line] : 0) >> 1
  else if (filter === 4) for (let i = from; i < end; i++) {
    const a = i - from >= step ? all[i - step] : 0, b = above ? all[i - line] : 0, c = above && i - from >= step ? all[i - line - step] : 0
    const p = a + b - c, pa = Math.abs(p - a), pb = Math.abs(p - b), pc = Math.abs(p - c)
    all[i] += pa <= pb && pa <= pc ? a : pb <= pc ? b : c
  }
  else if (filter !== 0) throw new Error('The PNG is damaged')
}

/** Red, green, blue and how solid, 8 bits each. */
export function colors({ width, height, bands, bits, samples, palette }) {
  const to = new Uint8ClampedArray(4 * width * height), down = bits - 8
  for (let i = 0, a = 0, b = 0; i < width * height; i++, a += bands, b += 4) {
    if (palette) { const p = 4 * samples[a]; to[b] = palette[p]; to[b + 1] = palette[p + 1]; to[b + 2] = palette[p + 2]; to[b + 3] = palette[p + 3]; continue }
    const gray = bands < 3
    to[b] = samples[a] >> down; to[b + 1] = samples[gray ? a : a + 1] >> down; to[b + 2] = samples[gray ? a : a + 2] >> down
    to[b + 3] = bands === 4 ? samples[a + 3] >> down : bands === 2 ? samples[a + 1] >> down : 255
  }
  return to
}
