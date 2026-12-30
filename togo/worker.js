// The demo's Java lives here, beside the page, so that the page never has to wait for it.
import { Gpu } from './gpu.js'
import { png, colors } from './png.js'

{ // Java's threads hand over to each other with setTimeout(…, 0), and browsers let that take 4 ms. A message is faster.
  const slow = globalThis.setTimeout.bind(globalThis), clear = globalThis.clearTimeout.bind(globalThis), line = new MessageChannel(), waiting = new Map()
  let next = -1
  line.port1.onmessage = e => { const work = waiting.get(e.data); if (work) { waiting.delete(e.data); work() } }
  globalThis.setTimeout = (work, ms = 0, ...given) => {
    if (ms > 0 || typeof work !== 'function') return slow(work, ms, ...given)
    waiting.set(next, () => work(...given)); line.port2.postMessage(next)
    return next--
  }
  globalThis.clearTimeout = id => id < 0 ? void waiting.delete(id) : clear(id)
}

const tell = (what, move = []) => postMessage(what, move)
const early = []
const togo = globalThis.togo = {
  site: new URL('../', import.meta.url).href,
  tell, png, colors,
  /** Java puts here what it does with a message of the page. */
  hear: null,
  listen(hear) { togo.hear = hear; for (const m of early.splice(0)) hear(m) }
}
onmessage = e => togo.hear ? togo.hear(e.data) : early.push(e.data)
const fail = e => { console.error(e); tell({ kind: 'trouble', text: String(e?.message ?? e) }) }
addEventListener('error', e => fail(e.error ?? e.message))
addEventListener('unhandledrejection', e => fail(e.reason))

try {
  const setup = await (await fetch(new URL('setup.json', import.meta.url))).json()
  togo.setup = setup
  togo.gpu = await Gpu.open(setup.kernels)
  if (togo.gpu.problem) tell({ kind: 'trouble', text: togo.gpu.problem })
  const { main } = await import('./demo.js')
  main([])
} catch (e) { fail(e) }
