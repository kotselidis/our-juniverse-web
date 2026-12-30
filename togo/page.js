window.togoAnswers = [{ method: "GET", path: "^/api/worlds$" }, { method: "GET", path: "^/api/world/([^/]+)$" }, { method: "GET", path: "^/api/missions$" }, { method: "GET", path: "^/api/find$" }, { method: "GET", path: "^/api/music/([^/]+)$" }, { method: "GET", path: "^/api/life$" }, { method: "GET", path: "^/api/towns$" }, { method: "GET", path: "^/api/star/([^/]+)$" }, { method: "POST", path: "^/api/sky$" }, { method: "GET", path: "^/api/tech$" }, { method: "GET", path: "^/api/credits$" }]
window.togoMissing = ["This is a web version of an original program, Our Juniverse, which runs on a JVM with TornadoVM: https://github.com/kotselidis/our-juniverse", "You cannot ask the narrator questions here. The original answers them with a language model on your own computer.", "You cannot steer with your hands in front of the camera here.", "The narrator was recorded with the voice of the original. What she says about the sky above a town is new each time, so there she speaks with a voice of your own computer. If it has no English voice, you can read it.", "The orbits of the asteroids are rounded a little, so that they load faster. Today that moves a typical one by about 500 km.", "The page needs about 60 MB to start with all asteroids, and about 3 GB of memory. That is too much for most phones. The clouds of the Earth come from NASA when you open the page.", "The page does not say how busy the GPU and the CPU are, because a browser does not tell."]
// Stands between the page and the demo's Java, which runs in a worker of this page: the page's own WebSocket and fetch reach Java instead of a server.
{
  const here = new URL('.', document.currentScript.src), site = new URL('..', here)
  const worker = new Worker(new URL('worker.js', here), { type: 'module' })
  const lines = new Map(), questions = new Map()
  let next = 1

  const parts = url => { const u = new URL(url, location.href); return { u, path: '/' + (u.pathname.startsWith(site.pathname) ? u.pathname.slice(site.pathname.length) : u.pathname.replace(/^\//, '')), query: u.search.slice(1) } }
  const ours = u => u.host === location.host

  const Far = window.WebSocket
  class Line extends EventTarget {
    static CONNECTING = 0; static OPEN = 1; static CLOSING = 2; static CLOSED = 3
    CONNECTING = 0; OPEN = 1; CLOSING = 2; CLOSED = 3
    readyState = 0; binaryType = 'blob'; bufferedAmount = 0; extensions = ''; protocol = ''
    onopen = null; onmessage = null; onclose = null; onerror = null
    #id = next++
    constructor(url) {
      super()
      const { u, path, query } = parts(url)
      this.url = u.href
      lines.set(this.#id, this)
      worker.postMessage({ kind: 'open', id: this.#id, path, query })
    }
    #say(event) { this['on' + event.type]?.(event); this.dispatchEvent(event) }
    send(data) {
      if (this.readyState === 0) throw new DOMException('Still connecting', 'InvalidStateError')
      if (this.readyState !== 1) return
      if (typeof data === 'string') worker.postMessage({ kind: 'text', id: this.#id, text: data })
      else if (data instanceof Blob) data.arrayBuffer().then(b => this.send(b))
      else { const bytes = new Int8Array(ArrayBuffer.isView(data) ? data.buffer.slice(data.byteOffset, data.byteOffset + data.byteLength) : data.slice(0)); worker.postMessage({ kind: 'bytes', id: this.#id, bytes }, [bytes.buffer]) }
    }
    close(code = 1000, reason = '') {
      if (this.readyState > 1) return
      this.readyState = 2
      worker.postMessage({ kind: 'close', id: this.#id, code, reason })
    }
    hear(m) {
      if (m.kind === 'opened') { if (this.readyState === 0) { this.readyState = 1; this.#say(new Event('open')) } }
      else if (m.kind === 'message') { if (this.readyState === 1) this.#say(new MessageEvent('message', { data: typeof m.data === 'string' ? m.data : this.binaryType === 'arraybuffer' ? m.data : new Blob([m.data]), origin: location.origin })) }
      else if (m.kind === 'closed') { lines.delete(this.#id); this.readyState = 3; if (m.failed) this.#say(new Event('error')); this.#say(new CloseEvent('close', { code: m.code, reason: m.reason, wasClean: !m.failed })) }
    }
  }
  window.WebSocket = new Proxy(Far, { construct: (_, given) => ours(new URL(given[0], location.href)) ? new Line(...given) : new Far(...given) })

  // What the demo's Java answers. Everything else is a file, or somewhere else.
  const answers = (window.togoAnswers ?? []).map(a => ({ method: a.method, path: new RegExp(a.path) }))
  const far = window.fetch.bind(window)
  window.fetch = async (what, how) => {
    const asked = new Request(what instanceof URL ? what.href : what, how), { u, path, query } = parts(asked.url)
    if (!ours(u) || !answers.some(a => a.method === asked.method && a.path.test(path))) {
      // the page may ask for /file, and the site may be in a folder
      return typeof what === 'string' && what.startsWith('/') && !what.startsWith('//') ? far(new URL(what.slice(1), site), how) : far(what, how)
    }
    const body = ['GET', 'HEAD'].includes(asked.method) ? null : new Int8Array(await asked.arrayBuffer()), id = next++
    return new Promise((done, failed) => {
      asked.signal?.addEventListener('abort', () => { questions.delete(id); failed(asked.signal.reason) })
      questions.set(id, m => done(new Response([204, 304].includes(m.status) ? null : m.body, { status: m.status, headers: m.headers })))
      worker.postMessage({ kind: 'ask', id, method: asked.method, path, query, headers: [...asked.headers].flat(), body }, body ? [body.buffer] : [])
    })
  }

  // What this page does not do. Nobody should have to find out by trying.
  const note = document.createElement('div')
  note.id = 'togo-note'
  note.setAttribute('role', 'status')
  const shadow = note.attachShadow({ mode: 'open' })
  shadow.innerHTML = `<style>
    :host { position: fixed; z-index: 2147483000; font: 13px/1.45 system-ui, sans-serif; color: #eee }
    details, p { background: #1c1c1fee; border: 1px solid #555; border-radius: 8px; margin: 6px 0 0; max-width: min(380px, calc(100vw - 24px)); box-sizing: border-box }
    summary { cursor: pointer; padding: 6px 12px } ul { margin: 0; padding: 2px 14px 10px 28px } li { margin: 3px 0 } a { color: #8ab4f8; overflow-wrap: anywhere } details[open] { max-height: 50vh; overflow: auto }
    p { padding: 8px 12px; border-color: #d66; cursor: pointer }
  </style>`
  const SPOTS = [['left', 'bottom'], ['right', 'bottom'], ['left', 'top'], ['right', 'top'], ['center', 'bottom'], ['center', 'top'], ['left', 'middle'], ['right', 'middle'],
    ...[75, 25, 62, 38].flatMap(y => [['right', y + '%'], ['left', y + '%']])]
  let spot = -1
  const put = ([x, y]) => Object.assign(note.style, {
    left: x === 'left' ? '12px' : x === 'center' ? '50%' : '', right: x === 'right' ? '12px' : '', top: y === 'top' ? '12px' : y === 'middle' ? '50%' : y.endsWith('%') ? y : '', bottom: y === 'bottom' ? '12px' : '',
    transform: `translate(${x === 'center' ? '-50%' : 0}, ${y === 'middle' || y.endsWith('%') ? '-50%' : 0})`
  })
  /** What people read or press: the note must not cover it. */
  const taken = () => {
    const all = [], add = r => { if (r.width > 1 && r.height > 1 && r.right > 0 && r.bottom > 0 && r.left < innerWidth && r.top < innerHeight) all.push(r) }
    for (const e of document.querySelectorAll('button, input, select, textarea, a, summary, video, [role=button]')) if (e.checkVisibility({ opacityProperty: true, visibilityProperty: true })) add(e.getBoundingClientRect())
    const words = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT), range = document.createRange()
    while (words.nextNode()) {
      const t = words.currentNode
      if (!t.data.trim() || /^(SCRIPT|STYLE|NOSCRIPT|OPTION)$/.test(t.parentElement.tagName) || !t.parentElement.checkVisibility({ opacityProperty: true, visibilityProperty: true })) continue
      range.selectNodeContents(t); add(range.getBoundingClientRect())
    }
    return all
  }
  /** Goes where the page has room, and stays as long as there is room. */
  const place = () => {
    if (!note.isConnected || shadow.querySelector('details[open]')) return
    const others = taken(), covers = n => {
      put(SPOTS[n])
      const r = note.getBoundingClientRect(), gap = 4
      return others.reduce((sum, o) => sum + Math.max(0, Math.min(r.right + gap, o.right) - Math.max(r.left - gap, o.left)) * Math.max(0, Math.min(r.bottom + gap, o.bottom) - Math.max(r.top - gap, o.top)), 0)
    }
    let best = Math.max(spot, 0), least = covers(best)
    for (let n = 0; n < SPOTS.length && least > 0; n++) { const c = covers(n); if (c < least) { best = n; least = c } }
    put(SPOTS[spot = best])
  }
  const show = () => {
    if (note.isConnected) return
    if (!document.body) return addEventListener('DOMContentLoaded', show, { once: true })
    document.body.append(note); place(); setInterval(place, 1000); addEventListener('resize', place)
  }
  const missing = window.togoMissing ?? []
  if (missing.length) {
    const box = document.createElement('details'), title = document.createElement('summary'), list = document.createElement('ul')
    title.textContent = 'What is different in this version'
    // an address in a note is a link
    const linked = text => text.split(/(https?:\/\/\S*[^\s.,;:!?)])/).map((t, n) => {
      if (n % 2 === 0) return t
      const a = document.createElement('a'); a.textContent = t.replace(/^https?:\/\//, ''); a.href = t; a.target = '_blank'; a.rel = 'noopener'
      return a
    })
    for (const m of missing) { const li = document.createElement('li'); li.append(...linked(m)); list.append(li) }
    box.append(title, list); shadow.append(box); show()
  }
  const said = new Set()
  const trouble = text => {
    if (said.has(text)) return
    said.add(text)
    const p = document.createElement('p'); p.textContent = text; p.title = 'Close'; p.onclick = () => p.remove(); shadow.append(p); show(); place()
  }

  worker.onmessage = e => {
    const m = e.data
    if (m.kind === 'answer') { questions.get(m.id)?.(m); questions.delete(m.id) }
    else if (m.kind === 'trouble') { console.error(m.text); trouble(m.text) }
    else lines.get(m.id)?.hear(m)
  }
  worker.onerror = e => trouble('The demo did not start: ' + (e.message || 'its worker could not be loaded'))
  /** For tests. */
  window.togoWorker = worker
}
