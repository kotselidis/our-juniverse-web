{ // as long as a page holds this line, the server stays
  const hold = () => { new WebSocket(`ws://${location.host}/here`).onclose = () => setTimeout(hold, 1000) }
  hold()
}

const $ = id => document.getElementById(id)
const canvas = $('space')
const pen = canvas.getContext('2d', { alpha: false })
const DAY = 1, HOUR = 1 / 24, MINUTE = 1 / 1440
const PACES = [[0, 'Time stands still'], [1 / 86400, 'Real time'], [MINUTE, '1 minute a second'], [10 * MINUTE, '10 minutes a second'], [HOUR, '1 hour a second'], [6 * HOUR, '6 hours a second'], [DAY, '1 day a second'], [7 * DAY, '1 week a second'], [30.4375 * DAY, '1 month a second'], [365.25 * DAY, '1 year a second']]
const TOUR = ['sun', 'mercury', 'venus', 'earth', 'moon', 'mars', 'phobos', 'ceres', 'jupiter', 'io', 'europa', 'ganymede', 'callisto', 'saturn', 'enceladus', 'titan', 'iapetus', 'uranus', 'miranda', 'neptune', 'triton', 'pluto', 'charon', '67p']
const ROW = ['sun', 'mercury', 'venus', 'earth', 'moon', 'mars', 'ceres', 'jupiter', 'saturn', 'uranus', 'neptune', 'pluto', 'eris', 'halley']

let socket, state = null, started = false
const hand = { dx: 0, dy: 0, zoom: 0 }
let frames = 0, since = performance.now(), rate = 0
let shown = null // the world in the panel
let asteroids = 0, seenBytes = 0
let stop = -1, telling = 0 // where the tour is, and which story is being told
const buttons = new Map()
const stories = new Set() // worlds that the narrator knows
const number = (n, digits = 0) => n.toLocaleString('en', { maximumFractionDigits: digits })
const good = n => number(n, n >= 100 ? 0 : n >= 10 ? 1 : n >= 1 ? 2 : n >= 0.01 ? 3 : 6)
const el = (tag, text, attributes = {}) => { const e = document.createElement(tag); if (text != null) e.textContent = text; Object.assign(e, attributes); return e }
const send = wish => { if (socket?.readyState === WebSocket.OPEN) socket.send(JSON.stringify(wish)) }

// ---- pictures

function connect() {
  socket = new WebSocket(`ws://${location.host}/space`)
  socket.binaryType = 'arraybuffer'
  socket.onopen = () => { tale(story ? where() : -1, lasting, playing); if (hopping) take(); if (watching && night) send({ stand: night }); if (drifting) send({ among: { leave: true, to: place, years: Number($('years').value) } }); ask() } // the server may still be in the story of an older page
  socket.onmessage = e => { waits = 0; typeof e.data === 'string' ? soon(JSON.parse(e.data)) : arrive(e.data) }
  socket.onclose = e => {
    endTour()
    if (e.code === 4000) { $('said').textContent = 'The solar system moved to another tab. Reload this page to get it back.'; return }
    $('said').textContent = 'Connection lost. Trying again.'
    waiting.length = coming.length = 0; setTimeout(connect, 2000)
  }
}

let waits = 0 // since when, if there is no answer yet
setInterval(() => { if (waits && !document.hidden && performance.now() - waits > 10000) { waits = 0; socket.close() } }, 2000)
const waiting = [] // pictures that are ready before their moment
const coming = [] // the moments of those that the server draws, or sends: up to two
let news = null // what belongs to the picture that comes next
let due = 0 // for which moment we asked last
let blinked = performance.now(), tick = 1000 / 60 // when the screen was refreshed, and how often it is
let every = 1, calm = 0, patience = 45 // a new picture with each refresh, or with each second one, and so on
const ticks = [], costs = [], lates = []
const nth = (all, part) => [...all].sort((a, b) => a - b)[Math.floor(all.length * part)]

/** Asks for the picture of a certain moment, a bit ahead. So everything moves evenly, also if one of them takes longer. */
function ask() {
  const now = performance.now(), soonest = Math.max(due + every * tick, now + (costs.length ? nth(costs, .5) : 0) * (1 + coming.length))
  due = blinked + Math.max(1, Math.round((soonest - blinked) / tick)) * tick
  waits = now; coming.push(due)
  send({ look: { ...hand, rocks: pressed('rocks'), lines: pressed('lines'), at: due } })
  hand.dx = hand.dy = hand.zoom = 0
}

/** One picture waits, and two are on their way. */
function more() { if (coming.length < 2 && coming.length + waiting.length < 3) ask() }

/** Finds the fastest rhythm that this computer can keep: at most 60 pictures a second, because more only heat it. An even one looks better than a fast one that stumbles. @param took ms to draw a picture @param late whether it missed its moment */
function rhythm(took, late) {
  costs.push(took); if (costs.length > 24) costs.shift()
  lates.push(late); if (lates.length > 30) lates.shift()
  if (costs.length < 8) return
  const typical = nth(costs, .75), least = Math.max(1, Math.round(16.5 / tick)), most = Math.max(least, Math.round(100 / tick))
  const need = more => Math.min(most, Math.max(least, Math.ceil((typical + more) / tick)))
  if (every < least) every = least
  else if (need(.3) > every || every < most && lates.filter(Boolean).length > 3) {
    if (calm < 0) patience = Math.min(patience * 3, 1200) // the last try was too fast, so the next one can wait
    every = Math.max(need(.3), every + 1); calm = lates.length = 0
  } else if (need(1) < every) { if (++calm > patience) { every--; calm = -200; lates.length = 0 } }
  else if (calm < 0) { if (++calm === 0) patience = 45 } else calm = 0
}

function soon(told) { if (told.ready) news = told; else { coming.length = 0; hear(told) } }

function arrive(bytes) {
  seenBytes += bytes.byteLength
  if (!coming.length) return
  waiting.push({ due: coming.shift(), bytes, news })
  more()
}

/** With each refresh of the screen: shows the picture of this moment. */
function refresh(now) {
  requestAnimationFrame(refresh)
  if (now - blinked > 3 && now - blinked < 40) { ticks.push(now - blinked); if (ticks.length > 40) ticks.shift(); if (ticks.length > 9) tick = nth(ticks, .5) }
  blinked = now
  let p = null
  while (waiting.length && waiting[0].due < now + tick / 2) p = waiting.shift()
  if (!p) return
  pen.putImageData(new ImageData(new Uint8ClampedArray(p.bytes), canvas.width, canvas.height), 0, 0)
  frames++
  rhythm(p.news.took, now - p.due > tick * .6)
  hear(p.news)
  names()
  if (now - since > 1000) { rate = Math.round(frames * 1000 / (now - since)); frames = 0; since = now }
  more()
}
requestAnimationFrame(refresh)

function hear(news) {
  if (!news.ready) { $('said').textContent = news.doing; setTimeout(ask, 400); return }
  if (!started) { started = true; $('said').textContent = ''; begin(); watch() }
  state = news.state
  $('day').textContent = state.day
  asteroids = news.rocks
  if (story) follow()
  if (hopping) cockpit()
  if (watching) above()
  if (drifting) among()
  $('count').textContent = (news.rocks ? `${number(news.rocks)} asteroids and comets on their real orbits, ${rate} pictures a second` : news.asteroids || 'Loading the asteroids') + `. ${far(state.away)} from ${label(state.target)}`
  const at = story ? -1 : PACES.findIndex(p => Math.abs(p[0] - Math.abs(state.pace)) < 1e-9)
  if (document.activeElement !== $('pace') && at >= 0) { $('pace').value = state.pace < 0 ? -at : at; fast() }
  for (const b of $('planets').children) b.setAttribute('aria-current', b.dataset.id === state.target)
}

const label = id => state.trip?.mission === id ? story?.name ?? 'here' : shown?.id === id ? shown.name : state.labels.find(l => l.id === id)?.name ?? 'here'
const far = km => km < 1 ? `${number(km * 1000)} m` : km > 3e7 ? `${number(km / 149597870.7, 2)} AU` : km > 1e6 ? `${number(km / 1e6, 1)} million km` : `${number(km, km < 10 ? 1 : 0)} km`

/** The picture covers the window, so a part of it may be outside. */
function fit() {
  const s = Math.max(innerWidth / canvas.width, innerHeight / canvas.height)
  return { s, x: (innerWidth - canvas.width * s) / 2, y: (innerHeight - canvas.height * s) / 2 }
}

function names() {
  if (!state) return
  const { s, x, y } = fit()
  const here = new Set()
  for (const l of state.labels) {
    let b = buttons.get(l.id)
    if (!b) {
      b = el('button', l.name, { className: l.moon ? 'moon' : { c: 'wind', f: 'figure', s: 'star' }[l.id[1] === '-' ? l.id[0] : ''] ?? '', id: `n-${l.id}` })
      b.onclick = () => { if (l.id !== state.trip?.mission && !hopping) visit(l.id) }
      buttons.set(l.id, b); $('names').append(b)
    }
    here.add(l.id)
    b.classList.toggle('here', l.id === (state.above ? state.above.gaze : state.target))
    b.hidden = state.flying && l.id !== state.target
    b.style.transform = `translate(${Math.round(l.x * s + x)}px, ${Math.round(l.y * s + y - 14)}px)`
  }
  for (const [id, b] of buttons) if (!here.has(id)) { b.remove(); buttons.delete(id) }
}

// ---- the hand

const fingers = new Map()
let moved = 0
canvas.onpointerdown = e => { canvas.setPointerCapture(e.pointerId); fingers.set(e.pointerId, e); moved = 0; canvas.classList.add('held') }
canvas.onpointermove = e => {
  const old = fingers.get(e.pointerId)
  if (!old) return
  const dx = e.clientX - old.clientX, dy = e.clientY - old.clientY
  if (fingers.size === 1) { hand.dx += dx / innerHeight; hand.dy += dy / innerHeight } else {
    const other = [...fingers.values()].find(f => f.pointerId !== e.pointerId)
    hand.zoom += Math.log(Math.max(10, Math.hypot(e.clientX - other.clientX, e.clientY - other.clientY)) / Math.max(10, Math.hypot(old.clientX - other.clientX, old.clientY - other.clientY)))
  }
  moved += Math.abs(dx) + Math.abs(dy)
  fingers.set(e.pointerId, e)
}
canvas.onpointerup = canvas.onpointercancel = e => {
  fingers.delete(e.pointerId)
  if (!fingers.size) canvas.classList.remove('held')
  if (e.type === 'pointerup' && moved < 5 && state) { // a click on a world
    const { s, x, y } = fit()
    const px = (e.clientX - x) / s, py = (e.clientY - y) / s
    const hit = state.labels.filter(l => Math.hypot(l.cx - px, l.cy - py) < Math.max(12, l.r)).sort((a, b) => a.r - b.r)[0]
    if (hit && hit.id !== state.trip?.mission && !hopping) visit(hit.id)
  }
}
canvas.addEventListener('wheel', e => { e.preventDefault(); hand.zoom -= e.deltaY * (e.deltaMode ? 0.05 : 0.0022) }, { passive: false })
canvas.onkeydown = e => {
  if (hopping) return
  const step = { ArrowLeft: ['dx', .04], ArrowRight: ['dx', -.04], ArrowUp: ['dy', .04], ArrowDown: ['dy', -.04], '+': ['zoom', .15], '=': ['zoom', .15], '-': ['zoom', -.15] }[e.key]
  if (step) { hand[step[0]] += step[1]; e.preventDefault() }
}

// ---- worlds

async function begin() {
  const start = await (await fetch('/api/worlds')).json()
  for (const w of start.worlds) if (w.story) stories.add(w.id)
  $('planets').replaceChildren(...ROW.map(id => start.worlds.find(w => w.id === id)).filter(Boolean).map(w => { const b = el('button', w.name); b.dataset.id = w.id; b.onclick = () => visit(w.id); return b }))
}

/** Flies there, and tells its story. @param tour true if nobody clicked */
async function visit(id, tour = false) {
  if (watching) { gaze(id); return }
  if (drifting) { travel(id); return }
  if (hopping) leaveHop()
  if (story) closeLife()
  if (!tour) endTour()
  quiet()
  send({ go: id })
  hush()
  const mine = ++telling
  const speaks = stories.has(id) && pressed('voice')
  if (speaks) tell(id, mine) // at once: some browsers allow no sound that comes later than the click
  const reply = await fetch(`/api/world/${encodeURIComponent(id)}`)
  if (!reply.ok || mine !== telling) return
  const world = await reply.json()
  show(world)
  if (!speaks && tour) setTimeout(() => mine === telling && onward(), 14000)
}

const span = days => days >= 730 ? `${good(days / 365.25)} years` : days >= 2 ? `${good(days)} days` : `${good(days * 24)} hours`

function show(w) {
  shown = w
  $('panel').hidden = false; $('panel').scrollTop = 0
  $('name').textContent = w.name
  $('kind').textContent = w.id === 'sun' ? 'Star' : w.parent !== 'sun' ? `Moon of ${w.parentName}` : ['mercury', 'venus', 'earth', 'mars', 'jupiter', 'saturn', 'uranus', 'neptune'].includes(w.id) ? 'Planet' : ['pluto', 'ceres', 'eris', 'haumea', 'makemake'].includes(w.id) ? 'Dwarf planet' : ['halley', '67p'].includes(w.id) ? 'Comet' : 'Small world'
  $('story').hidden = !w.story
  $('text').textContent = w.story
  const facts = []
  if (w.radius) facts.push([w.guess ? 'Width, a guess' : 'Width', `${good(w.radius * 2)} km`])
  if (w.id !== 'earth' && w.radius && !w.guess) facts.push(['Compared with Earth', w.radius > 6371 ? `${good(w.radius / 6371)} times as wide` : `${number(w.radius / 63.71, w.radius < 60 ? 3 : 1)}% as wide`])
  if (w.gravity) facts.push(['Gravity', `${good(w.gravity)} m/s²`], ['If you weigh 60 kg', `it feels like ${good(60 * w.gravity / 9.82)} kg`])
  if (w.escape) facts.push(['Speed to escape', w.escape < 0.1 ? `${number(w.escape * 3600)} km/h` : `${good(w.escape)} km/s`])
  if (w.density) facts.push(['Density, water is 1', good(w.density)])
  if (w.day && w.parent === 'sun' || w.id === 'sun') facts.push(['Turns once in', span(Math.abs(w.day) / 24) + (w.day < 0 ? ', backwards' : '')])
  if (w.year) facts.push([w.parent === 'sun' ? 'Around the Sun in' : `Around ${w.parentName} in`, span(w.year)], [`Distance to ${w.parent === 'sun' ? 'the Sun' : w.parentName}`, w.distance > 1e7 ? `${number(w.distance / 1e6)} million km` : `${number(w.distance)} km`])
  if (w.parent === 'sun') facts.push(['Sunlight needs', w.distance / 299792.458 < 5400 ? `${number(w.distance / 299792.458 / 60, 1)} minutes` : `${number(w.distance / 299792.458 / 3600, 1)} hours`])
  $('facts').replaceChildren(...facts.map(([a, b]) => { const d = el('div'); d.append(el('dt', a), el('dd', b)); return d }))
  $('source').textContent = `Surface: ${w.clouds ? `NASA satellite pictures, with the clouds of ${w.clouds}` : w.source}.`
  $('photos').replaceChildren(...w.photos.map(p => {
    const b = el('button'), img = el('img', null, { src: `photos/${encodeURIComponent(p.id)}.jpg`, alt: p.title, loading: 'lazy' })
    img.onerror = () => { img.replaceWith(el('small', 'This photo did not arrive from NASA.')) }
    b.append(img, el('b', p.title), el('small', `${p.credit}, ${p.date}`))
    b.onclick = () => enlarge(p)
    return b
  }))
  if (!w.photos.length && w.id !== 'sun') $('photos').append(el('p', 'There is no photo from close by in this demo.'))
  $('moons').replaceChildren()
  if (w.moons.length) {
    const all = el('div')
    const fill = most => all.replaceChildren(...w.moons.slice(0, most).map(m => { const b = el('button', m.name); b.onclick = () => visit(m.id); return b }), ...(w.moons.length > most ? [el('button', `Show all ${w.moons.length}`, { onclick: () => fill(1000) })] : []))
    fill(24)
    $('moons').append(el('h3', w.moons.length === 1 ? 'Its moon' : `Its ${w.moons.length} moons`), all)
  }
}
$('close').onclick = () => { $('panel').hidden = true; endTour(); hush() }

function enlarge(p) {
  const box = $('big')
  Object.assign(box.querySelector('img'), { src: `photos/${encodeURIComponent(p.id)}.jpg`, alt: p.title })
  const link = el('a', `${p.id} at NASA`, { href: `https://images.nasa.gov/details/${encodeURIComponent(p.id)}`, target: '_blank', rel: 'noopener' })
  const foot = el('p', `${p.credit}, ${p.date}. `); foot.append(link)
  box.querySelector('div').replaceChildren(el('b', p.title), el('p', p.text), foot)
  box.showModal()
}
$('closebig').onclick = () => $('big').close()

// ---- the voice, and the tour

const narrator = $('narrator')
const radio = $('radio')
function hush() { speech?.cancel(); radio.pause(); narrator.pause(); narrator.onended = narrator.onerror = null; $('say').textContent = 'Listen'; softer(false) }

function tell(id, mine = ++telling) {
  hush()
  $('say').textContent = 'Stop'
  const done = () => { if (mine !== telling) return; $('say').textContent = 'Listen'; if (stop >= 0) setTimeout(() => mine === telling && onward(), 1500) }
  narrator.src = `voice/${id}.mp3`
  narrator.onended = () => { softer(false); done() }
  narrator.onplaying = () => softer(true)
  narrator.onerror = () => { if (mine === telling) { $('said').textContent = 'The narrator could not start.'; $('say').textContent = 'Listen'; if (stop >= 0) setTimeout(() => mine === telling && onward(), 12000) } }
  narrator.play().catch(e => {
    if (mine !== telling || e.name !== 'NotAllowedError') return
    $('say').textContent = 'Listen'
    $('said').textContent = 'Your browser blocked the voice. Press Listen, or allow sound for this page.'
  })
}
$('say').onclick = () => { if ($('say').textContent === 'Stop') { ++telling; hush(); endTour() } else { $('said').textContent = ''; tell(shown.id) } }

const onward = () => stop >= 0 && go(stop + 1)
function go(to) {
  if (to >= TOUR.length) { endTour(); send({ go: 'sun' }); return }
  stop = to
  $('said').textContent = `Grand Tour, stop ${stop + 1} of ${TOUR.length}`
  if (pressed('voice') && TOUR[stop + 1]) fetch(`voice/${TOUR[stop + 1]}.mp3`).catch(() => {}) // so that it is ready
  visit(TOUR[stop], true)
}
function endTour() { if (stop < 0) return; stop = -1; $('tour').textContent = 'Grand Tour'; $('said').textContent = '' }
$('tour').onclick = () => {
  if (stop >= 0) { ++telling; hush(); endTour(); return }
  $('tour').textContent = 'End the tour'; send({ pace: 10 * MINUTE }); go(0)
}

// ---- time and switches

const pressed = id => $(id).getAttribute('aria-pressed') === 'true'
for (const id of ['voice', 'music', 'rocks', 'lines']) $(id).onclick = () => {
  const on = !pressed(id); $(id).setAttribute('aria-pressed', on)
  if (id === 'voice') { $('voice').textContent = on ? 'Voice on' : 'Voice off'; if (watching || drifting) { on ? say(told) : hush() } else if (hopping) hush(); else if (story) resume(); else if (!on && stop < 0) { queue = []; narrator.pause(); softer(false) } }
  if (id === 'music') { $('music').textContent = on ? 'Music on' : 'Music off'; tune() }
}
function fast() { const v = +$('pace').value, p = PACES[Math.abs(v)]; $('fast').textContent = p[1] + (v < 0 ? ', backwards' : '') }
$('pace').oninput = () => { fast(); const v = +$('pace').value; send({ pace: Math.sign(v) * PACES[Math.abs(v)][0] }) }
$('pace').onchange = () => $('pace').blur()
$('now').onclick = () => send({ now: true })
$('eclipse').onclick = async () => {
  endTour(); hush(); quiet(); ++telling
  send({ eclipse: true })
  $('said').textContent = 'Look for the dark spot: the shadow of the Moon crosses the Earth'
  setTimeout(() => { if (stop < 0) $('said').textContent = '' }, 28000)
  const reply = await fetch('/api/world/earth'); if (reply.ok) show(await reply.json())
}

// ---- search

let asked = 0
$('find').oninput = async () => {
  const mine = ++asked, q = $('find').value.trim()
  if (!q) { $('found').hidden = true; return }
  await new Promise(r => setTimeout(r, 120))
  if (mine !== asked) return
  const all = await (await fetch(`/api/find?q=${encodeURIComponent(q)}`)).json()
  if (mine !== asked) return
  $('found').hidden = false
  $('found').replaceChildren(...all.map(w => { const li = el('li'), b = el('button', w.name, { type: 'button' }); b.onclick = () => { $('found').hidden = true; $('find').value = ''; visit(w.id) }; li.append(b); return li }))
  if (!all.length) { const li = el('li'); li.append(el('p', 'Nothing has this name or number.')); $('found').append(li) }
}
$('search').onsubmit = e => { e.preventDefault(); $('found').querySelector('button')?.click() }
$('search').onkeydown = e => { if (e.key === 'Escape') $('found').hidden = true }
document.addEventListener('pointerdown', e => { if (!$('search').contains(e.target)) $('found').hidden = true })

// ---- sentences that are not always the same

let queue = []
const recorded = fetch('voice/sentences.json').then(r => r.ok ? r.json() : {}).catch(() => ({}))
const speech = window.speechSynthesis
const WOMEN = /Samantha|Ava|Allison|Kate|Serena|Karen|Moira|Zira|Aria|Jenny|Female/
/** A voice of this computer. Voices that send the text to a server are not used, because it can say when somebody was born. */
function voice() {
  const worth = v => (/^en[-_]US/i.test(v.lang) ? 2 : 0) + (WOMEN.test(v.name) ? 4 : 0) + (v.default ? 1 : 0)
  return (speech?.getVoices() ?? []).filter(v => v.localService && /^en\b|^en_/i.test(v.lang)).sort((a, b) => worth(b) - worth(a))[0]
}
speech?.getVoices()
addEventListener('pagehide', () => speech?.cancel())

/** Forgets what is still to be said. */
function quiet() { queue = [] }

/** Says the sentence at the head of the queue, then the next one. */
function speak(mine) {
  const on = () => { if (mine !== telling) return; queue.shift(); if (queue.length) speak(mine); else softer(false) }
  if (queue[0].text) {
    const man = voice(), u = new SpeechSynthesisUtterance(queue[0].text)
    if (!man) { queue = []; return }
    u.voice = man; u.lang = man.lang; u.rate = .92
    u.onstart = () => { if (mine === telling) softer(true) }; u.onend = on
    u.onerror = e => { if (e.error !== 'canceled' && e.error !== 'interrupted') { queue = []; softer(false) } }
    speech.speak(u)
    return
  }
  narrator.onended = on; narrator.onerror = on; narrator.onplaying = () => softer(true)
  narrator.src = `voice/${queue[0].file}`
  narrator.play().catch(e => { if (mine === telling && e.name === 'NotAllowedError') queue = [] })
}

// ---- the story of everything

const SUN = 2, HEAVY = 14 // the chapters where the Sun begins, and another Sun
let sun = null, trips = null // the life of the Sun, and the missions
let story = null, playing = false, mine4 = 0, dragging = false, lasting = 20, shows = 0 // shows: the chapter on the page, which the picture may not have reached yet

async function openLife(at) {
  if (hopping) leaveHop()
  if (watching) leaveSky()
  if (drifting) leaveDeep()
  endTour(); ++telling; hush()
  $('panel').hidden = true
  sun ??= await (await fetch('/api/life')).json()
  open(sun, at)
}

/** Whether this mission has a landing in real time. */
const lands = () => story.chapters.some(c => c.radio)

/** Begins one of the stories: the life of the Sun, or a mission. */
function open(what, at) {
  if (hopping) leaveHop()
  if (watching) leaveSky()
  if (drifting) leaveDeep()
  story = what; quiet()
  for (const b of buttons.values()) b.remove()
  buttons.clear()
  $('map').hidden = $('maptext').hidden = !!story.id || at < SUN; $('shot').hidden = true
  $('now4').replaceChildren(); $('age').textContent = $('stage').textContent = ''
  document.body.classList.add('life'); document.body.classList.toggle('lands', !!story.id && lands())
  for (const id of ['chapters', 'play', 'star']) $(id).hidden = false
  $('line').replaceChildren(...story.chapters.map(c => { const d = el('div', null, { title: c.title }); d.append(el('i')); return d }))
  $('line').setAttribute('aria-valuemax', story.chapters.length)
  tune()
  chapter(at)
}

function closeLife(tell = false) {
  story = null; playing = false; ++mine4
  hush()
  document.body.classList.remove('life', 'lands')
  for (const id of ['chapters', 'play', 'star']) $(id).hidden = true
  $('said').textContent = ''
  for (const b of buttons.values()) b.remove()
  buttons.clear()
  if (tell) tale(-1, 20, false)
  tune(); modes('tonight')
}

/** Asks for a moment of the story. */
const tale = (life, lasts, play) => { lasting = lasts; send({ life, lasts, play, ...(story?.id && { mission: story.id }) }) }
const which = at => story.id ? 'missions' : at < HEAVY ? 'bang' : 'heavy'
const last = n => n === story.chapters.length - 1 || !story.id && n === HEAVY - 1

const modes = to => [...$('modes').children].forEach(b => b.setAttribute('aria-current', b.dataset.to === to))

/** Tells a chapter. The picture takes as long as the voice. @param u where to begin, 0 is its first word and 1 its end */
function chapter(n, u = 0) {
  const c = story.chapters[n], mine = ++mine4
  playing = true; shows = n
  $('pause').textContent = 'Pause'
  $('title').textContent = c.title; $('when').textContent = c.when; $('said').textContent = c.text
  modes(which(n)); photo(c)
  hush()
  const guess = Math.max(15, c.text.length / 13.5)
  const after = story.chapters[n + 1]
  const go = seconds => tale(n + u, seconds, true)
  const done = () => { if (mine !== mine4 || !playing) return; if (last(n)) finish(n); else chapter(n + 1) }
  if (c.radio) { landing(n, u, mine, done); return }
  if (!pressed('voice')) { go(guess); silent(mine, guess, done); return }
  go(guess)
  narrator.src = `voice/${c.id}.mp3`
  narrator.onloadedmetadata = () => {
    if (mine !== mine4) return
    if (u > 0) narrator.currentTime = Math.min(narrator.duration - .05, u * (narrator.duration + 1.8))
    go(narrator.duration + 1.8)
  }
  narrator.onplaying = () => softer(true)
  narrator.onended = () => { softer(false); setTimeout(done, 1800) }
  narrator.onerror = () => { if (mine === mine4) silent(mine, guess, done) }
  narrator.play().catch(e => { if (mine === mine4 && e.name === 'NotAllowedError') silent(mine, guess, done) })
  if (after && !after.radio) fetch(`voice/${after.id}.mp3`).catch(() => {}) // so that it is ready
}

/** The way down takes as long as it did. Instead of the narrator we hear the crew and Houston, or mission control in California. */
function landing(n, u, mine, done) {
  const c = story.chapters[n]
  $('said').textContent = ''
  tale(n + u, c.seconds, true); silent(mine, c.seconds, done)
  const next = story.chapters[n + 1]
  if (next) fetch(`voice/${next.id}.mp3`).catch(() => {})
  if (!pressed('voice')) return
  const from = `radio/${story.id}.${story.id === 'perseverance' ? 'mp4' : 'mp3'}`
  if (!radio.src.endsWith(from)) radio.src = from
  radio.volume = 1
  radio.onplaying = () => softer(true)
  radio.onerror = () => { radio.removeAttribute('src') } // the words are still there
  radio.play().catch(() => {})
}

/** Keeps the radio at the same second as the picture, and writes down who speaks. */
function listen(t, c) {
  const at = c.heard + t.u * c.seconds
  if (!radio.paused && !radio.seeking && radio.readyState > 0 && Math.abs(radio.currentTime - at) > .4) radio.currentTime = at
  const words = t.down?.words ? `${t.down.who}: ${t.down.words}` : ''
  if ($('said').textContent !== words) $('said').textContent = words
}

/** The last picture stays. */
function finish(n) { playing = false; ++mine4; $('pause').textContent = 'Again'; tale(n + .9999, 20, false) }

/** Without a voice, the pictures say when a chapter is over. */
function silent(mine, seconds, done) {
  const look = setInterval(() => {
    if (mine !== mine4) clearInterval(look)
    else if (here()?.chapter === shows && here().u >= .999) { clearInterval(look); done() }
  }, 300)
}

const here = () => state?.trip ?? state?.life
const where = () => here() ? here().chapter + here().u : 0

function halt() {
  playing = false; ++mine4; hush()
  $('pause').textContent = 'Play'
  tale(where(), 20, false)
}
const resume = () => { if (story && playing) chapter(Math.floor(where()), where() % 1) }
$('pause').onclick = () => playing ? halt() : chapter($('pause').textContent === 'Again' ? (story.id || where() < HEAVY ? 0 : HEAVY) : Math.floor(where()), $('pause').textContent === 'Again' ? 0 : where() % 1)
$('back').onclick = () => chapter(Math.max(0, shows - (here()?.chapter === shows && here().u > .25 ? 0 : 1)))
$('on').onclick = () => chapter(Math.min(story.chapters.length - 1, shows + 1))

let went = false, dropped = 0 // whether it played before the drag, and where the drag ended
function drag(e) {
  const box = $('line').getBoundingClientRect(), n = story.chapters.length
  const at = Math.min(n - .001, Math.max(0, (e.clientX - box.left) / box.width * n))
  if (playing) halt()
  dropped = at
  const c = story.chapters[shows = Math.floor(at)]
  $('title').textContent = c.title; $('when').textContent = c.when; $('said').textContent = c.text; $('pause').textContent = 'Play'
  modes(which(at)); photo(c)
  tale(at, 20, false)
}
function drop() {
  if (dragging && went && story) chapter(Math.floor(dropped), dropped % 1)
  dragging = false
}
$('line').onpointerdown = e => { dragging = true; went = playing || $('pause').textContent === 'Again'; $('line').setPointerCapture(e.pointerId); drag(e) }
$('line').onpointermove = e => { if (dragging) drag(e) }
$('line').onpointerup = $('line').onpointercancel = drop
$('line').onkeydown = e => { if (e.key === 'ArrowRight') $('on').click(); if (e.key === 'ArrowLeft') $('back').click() }
for (const b of $('modes').children) b.onclick = () => {
  if (b.dataset.to === 'missions') { choose(); return }
  menu(false)
  if (b.dataset.to === 'hop') { openHop(); return }
  if (b.dataset.to === 'sky') { openSky(); return }
  if (b.dataset.to === 'deep') { openDeep(); return }
  if (b.dataset.to === 'tonight' && drifting) { leaveDeep(); send({ life: -1 }); return }
  if (b.dataset.to === 'tonight' && watching) { leaveSky(); send({ life: -1 }); return }
  if (b.dataset.to === 'tonight' && hopping) { leaveHop(); send({ life: -1 }); return }
  b.dataset.to === 'tonight' ? story && closeLife(true) : openLife(b.dataset.to === 'bang' ? 0 : HEAVY)
}

// ---- space missions

function menu(on) { $('missions').hidden = !on; $('modes').querySelector('[data-to=missions]').setAttribute('aria-expanded', on) }

async function choose() {
  if (!$('missions').hidden) { menu(false); return }
  trips ??= await (await fetch('/api/missions')).json()
  $('missions').replaceChildren(...trips.map(t => {
    const b = el('button'); b.append(el('b', t.name), el('span', t.line), el('small', t.who))
    b.onclick = () => { menu(false); endTour(); ++telling; $('panel').hidden = true; open(t, 0) }
    if (story === t) b.setAttribute('aria-current', 'true')
    return b
  }))
  menu(true)
}
document.addEventListener('pointerdown', e => { if (!$('missions').contains(e.target) && !$('modes').contains(e.target)) menu(false) })
document.addEventListener('keydown', e => { if (e.key === 'Escape') menu(false) })

/** What was seen in this chapter, one photo after the other. */
function photo(c, u = 0) {
  const all = c.photos ?? [], p = all[Math.min(all.length - 1, Math.floor(u * all.length))], b = $('shot')
  if (b.dataset.id === (p?.id ?? '') && !b.hidden) return
  b.hidden = !p; b.dataset.id = p?.id ?? ''
  if (!p) return
  Object.assign(b.querySelector('img'), { src: `photos/${encodeURIComponent(p.id)}.jpg`, alt: p.title })
  b.querySelector('img').onerror = () => { b.hidden = true }
  b.querySelector('small').textContent = `${p.title.replace(/^Apollo \d+ Mission image *- */, '')}. ${p.credit}`
  for (const q of all) if (q !== p) new Image().src = `photos/${encodeURIComponent(q.id)}.jpg`
  b.onclick = () => enlarge(p)
}

/** Writes down where the spacecraft is. */
function track(t) {
  $('age').textContent = state.day.split(',')[0]; $('stage').textContent = `${story.name}, ${story.who}`
  const light = t.earth * 499.00478, time = light < 100 ? `${number(light, light < 1 ? 2 : 1)} seconds` : light < 6000 ? `${number(light / 60)} minutes` : `${number(light / 3600, 1)} hours`
  const facts = [['From the Sun', far(t.sun * 149597870.7)], ['From the Earth', far(t.earth * 149597870.7)], ['Radio signal needs', time]]
  if (lands()) {
    const on = t.past === 'Mars' ? 'On Mars' : 'On the Moon', mars = t.past === 'Mars'
    const d = t.down, m = n => `${number(n, n < 20 ? 1 : 0)} m`
    if (d && d.t < 30) {
      const s = Math.max(0, Math.ceil(-d.t))
      $('age').textContent = d.t < 0 ? `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')} to touchdown` : on
      $('stage').textContent = mars ? `${story.name}, ${d.clock} UTC. Heard on the Earth 11 minutes later` : `${story.name}, mission clock ${d.clock}`
      facts.splice(0, 3, ['Above the ground', d.high > 5000 ? `${number(d.high / 1000, 1)} km` : mars ? m(d.high) : `${m(d.high)}, ${number(d.high / .3048)} feet`], ['Still to go', d.way > 5000 ? `${number(d.way / 1000)} km` : m(d.way)], ['Comes down with', `${number(Math.abs(d.falls * 3.6), 1)} km/h`], ['Flies forward with', `${number(Math.abs(d.flies * 3.6), d.flies < 9 ? 1 : 0)} km/h`])
    } else if (d) facts.splice(0, 1, [`${on} for`, d.t < 172800 ? `${number(d.t / 3600, 1)} hours` : `${number(d.t / 86400)} days`])
  } else if (t.past) facts.push([`Above ${t.past.replace('Comet ', '')}`, far(t.height)])
  if (!lands()) facts.push([t.past ? `Speed past ${t.past.replace('Comet ', '')}` : 'Speed past the Sun', t.speed < .01 ? `${number(t.speed * 1e5)} cm/s` : `${number(t.speed * 3600)} km/h`])
  $('now4').replaceChildren(...facts.map(([a, b]) => { const d = el('div'); d.append(el('dt', a), el('dd', b)); return d }))
}

/** Writes down what the star is like at this moment. */
function follow() {
  const s = here()
  if (!s || !!story.id !== !!state.trip) return
  ;[...$('line').children].forEach((d, i) => { d.firstChild.style.width = `${100 * Math.min(1, Math.max(0, s.chapter + s.u - i))}%` })
  $('line').setAttribute('aria-valuenow', (s.chapter + s.u).toFixed(1))
  if (state.trip) {
    const c = story.chapters[s.chapter]
    track(s)
    if (s.chapter !== shows) return
    if (c.photos.length > 1) photo(c, s.u)
    if (c.radio && (playing || s.down?.words)) listen(s, c)
    return
  }
  $('age').textContent = s.age; $('stage').textContent = s.stage
  $('map').hidden = $('maptext').hidden = s.chapter < SUN
  if (s.chapter < SUN) { $('now4').replaceChildren(); return }
  const gone = s.chapter === SUN && s.u < .6, dead = s.radius < .001
  const many = n => n >= 1e6 ? `${number(n / 1e6)} million` : n < 1e-4 ? 'almost 0' : good(n)
  const facts = gone ? [['Mass', '1 Sun, still a cloud']] : [
    ['Width', dead ? 'about 20 km' : s.radius < .1 ? `${good(s.radius * 109.2)} Earths` : `${good(s.radius)} ${s.radius === 1 ? 'Sun' : 'Suns'}`],
    ['Brightness', `${many(s.light)} ${many(s.light) === '1' ? 'Sun' : 'Suns'}`],
    ['Surface', s.star === 20 && s.chapter > HEAVY + 1 && s.light !== 1 && dead ? 'very hot' : `${number(Math.round(s.heat / 10) * 10)} K`],
    ['Mass', `${good(s.mass)} ${good(s.mass) === '1' ? 'Sun' : 'Suns'}`]]
  $('now4').replaceChildren(...facts.map(([a, b]) => { const d = el('div'); d.append(el('dt', a), el('dd', b)); return d }))
  diagram(s, gone || dead)
}

const heatColor = k => k < 3700 ? '#ff8a4d' : k < 5200 ? '#ffb36b' : k < 6500 ? '#ffe2a8' : k < 10000 ? '#f4f3ff' : '#a9c2ff'
function diagram(s, none) {
  const c = $('map').getContext('2d'), W = 560, H = 380, L = 74, B = 330
  c.clearRect(0, 0, W, H)
  const x = k => L + (Math.log10(140000) - Math.log10(k)) / (Math.log10(140000) - Math.log10(2200)) * (W - L - 12)
  const y = l => 16 + (6 - Math.log10(l)) / 10 * (B - 16)
  c.strokeStyle = '#ffffff24'; c.lineWidth = 1; c.fillStyle = '#a9a493'; c.font = '21px "Avenir Next", system-ui, sans-serif'
  c.textAlign = 'right'
  for (const [l, t] of [[1e4, '10,000'], [1, '1'], [1e-4, '0.0001']]) { c.beginPath(); c.moveTo(L, y(l)); c.lineTo(W, y(l)); c.stroke(); c.fillText(t === '10,000' ? '10⁴' : t === '1' ? '1' : '10⁻⁴', L - 10, y(l) + 7) }
  c.textAlign = 'center'
  for (const k of [100000, 30000, 10000, 3000]) c.fillText(`${number(k)} K`, Math.min(W - 40, Math.max(L + 44, x(k))), H - 18)
  const points = s.star === 20 ? story.heavy : story.sun
  for (const [past, color, wide] of [[false, '#ffffff38', 2], [true, '#ffc46b', 3.5]]) {
    c.beginPath(); c.strokeStyle = color; c.lineWidth = wide; let first = true
    for (const [i, k, l] of points) { if (past && i > s.step) break; first ? c.moveTo(x(k), y(l)) : c.lineTo(x(k), y(l)); first = false }
    c.stroke()
  }
  if (none || s.light < 1e-4) return
  c.beginPath(); c.fillStyle = heatColor(s.heat); c.arc(Math.min(W - 12, x(s.heat)), Math.min(B, y(Math.min(1e6, s.light))), 9, 0, 7); c.fill()
  c.strokeStyle = '#000'; c.lineWidth = 2; c.stroke()
}

// ---- the sky above a town

let watching = false, night = null, told = [], towns = null, nights = 0 // night: what the server was asked to show

async function openSky() {
  if (hopping) leaveHop()
  if (story) closeLife()
  if (watching) return
  if (drifting) leaveDeep()
  endTour(); ++telling; hush(); quiet()
  $('panel').hidden = true
  for (const b of buttons.values()) b.remove()
  buttons.clear()
  watching = true
  document.body.classList.add('life', 'above')
  $('lines').textContent = 'Constellations'
  $('sky').hidden = false; $('said').textContent = ''
  modes('sky'); tune()
  towns ??= await (await fetch('/api/towns')).json()
  if (!watching || $('town').value) { if (watching) sky($('skydate').value, $('skytime').value); return }
  let last = null
  try { last = JSON.parse(localStorage.getItem('sky')) } catch { /* then as if it was never there */ }
  const zone = Intl.DateTimeFormat().resolvedOptions().timeZone
  const here = towns.find(t => t.name === last?.town && t.country === last?.country) ?? towns.find(t => t.zone === zone && zone.endsWith(t.name.replaceAll(' ', '_'))) ?? towns.find(t => t.zone === zone) ?? towns.find(t => t.name === 'Athens')
  $('town').value = townName(here)
  sky(last?.date ?? '', last?.time ?? '')
}

function leaveSky() {
  watching = false; night = null; told = []; ++nights; hush()
  document.body.classList.remove('life', 'above')
  $('lines').textContent = 'Orbits'
  $('sky').hidden = true
  for (const b of buttons.values()) b.remove()
  buttons.clear()
  modes('tonight'); tune()
}

const townName = t => `${t.name}, ${t.country}`
const plain = t => t.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase()
const findTown = () => { const q = plain($('town').value.trim()); return q && (towns?.find(t => plain(townName(t)) === q) ?? towns?.find(t => plain(t.name) === q) ?? towns?.find(t => plain(t.name).startsWith(q))) }

/** Asks what stands above the town, shows it and says it. @param date,time empty for now */
async function sky(date, time) {
  const town = findTown(), mine = ++nights
  $('townlist').hidden = true; $('skytrouble').textContent = ''
  if (!town) { $('skytrouble').textContent = 'I do not know this town. Try a larger one close to it.'; return }
  $('town').value = townName(town)
  const reply = await fetch('/api/sky', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ town: town.name, country: town.country, date, time }) })
  if (!watching || mine !== nights) return
  if (!reply.ok) { $('skytrouble').textContent = 'This date does not work. Take a year from 1000 to 2999.'; return }
  const news = await reply.json()
  if (!watching || mine !== nights) return
  localStorage.setItem('sky', JSON.stringify({ town: town.name, country: town.country, date, time: date ? news.clock.slice(11) : '' }))
  ;[$('skydate').value, $('skytime').value] = news.clock.split(' ')
  $('skytext').textContent = news.sky.text
  $('daylight').setAttribute('aria-pressed', 'false')
  night = { town: town.name, country: town.country, jd: news.sky.jd, look: news.sky.look, daylight: false }
  send({ stand: night })
  told = news.voice
  if (pressed('voice')) say(told); else hush()
}

/** Says one sentence after the other: as recorded, or else with a voice of this computer. */
async function say(sentences) {
  hush()
  const mine = ++telling, files = await recorded, known = sentences.every(s => files[s.trim()])
  if (mine !== telling) return
  queue = sentences.map(s => known ? { file: files[s.trim()] } : { text: s.trim() }) // one voice for all of it
  if (queue.length) speak(mine)
}

$('skyform').onsubmit = e => { e.preventDefault(); sky($('skydate').value, $('skytime').value) }
$('skynow').onclick = () => sky('', '')
$('daylight').onclick = () => { const on = !pressed('daylight'); $('daylight').setAttribute('aria-pressed', on); if (night) night.daylight = on; send({ daylight: on }) }
$('town').oninput = () => {
  const q = plain($('town').value.trim()), found = q ? towns?.filter(t => plain(t.name).startsWith(q)).concat(towns.filter(t => !plain(t.name).startsWith(q) && plain(townName(t)).includes(q))).slice(0, 8) ?? [] : []
  $('townlist').hidden = !found.length
  $('townlist').replaceChildren(...found.map(t => { const li = el('li'); li.append(el('button', townName(t), { type: 'button', onclick: () => { $('town').value = townName(t); $('townlist').hidden = true; $('skydate').focus() } })); return li }))
}
$('town').onfocus = () => $('town').select()
document.addEventListener('pointerdown', e => { if (!$('skyform').contains(e.target)) $('townlist').hidden = true })
$('sky').onkeydown = e => { if (e.key === 'Escape') $('townlist').hidden = true }

/** Points the telescope at a world. */
const gaze = id => { if (id[1] !== '-') send({ gaze: id }) }
$('skywide').onclick = () => send({ gaze: '' })

/** Writes down the time there, and what can be seen. */
function above() {
  const a = state.above
  if (!a || !night) return
  const larger = a.closer > 1.3
  $('skyclock').textContent = a.clock + (larger ? `, ${number(a.closer, a.closer < 10 ? 1 : 0)} times larger` : '')
  $('skywide').hidden = !larger && !a.gaze
  const key = a.up.map(u => u.id).join() + a.gaze
  if ($('skyup').dataset.key === key) return
  $('skyup').dataset.key = key
  $('skyup').replaceChildren(el('p', a.up.length ? 'Through the telescope:' : 'No planet is above the horizon now.'), ...a.up.map(u => { const b = el('button', u.name, { type: 'button', onclick: () => gaze(u.id) }); b.setAttribute('aria-current', u.id === a.gaze); return b }))
}

// ---- among the stars

let drifting = false, place = 'sun', trips2 = 0 // place: what we fly to, or look at

function openDeep() {
  if (drifting) return
  if (hopping) leaveHop()
  if (story) closeLife()
  if (watching) leaveSky()
  endTour(); ++telling; hush(); quiet()
  $('panel').hidden = true
  for (const b of buttons.values()) b.remove()
  buttons.clear()
  drifting = true; place = 'sun'; $('years').value = 0
  document.body.classList.add('life', 'among')
  $('lines').textContent = 'Constellations'
  $('deep').hidden = false; $('said').textContent = ''
  modes('deep'); $('modes').querySelector('[data-to=deep]').scrollIntoView({ inline: 'nearest', block: 'nearest' }); tune()
  send({ among: { leave: true } })
  describe('leave')
}

function leaveDeep() {
  drifting = false; told = []; ++trips2; hush()
  document.body.classList.remove('life', 'among')
  $('lines').textContent = 'Orbits'
  $('deep').hidden = true
  for (const b of buttons.values()) b.remove()
  buttons.clear()
  modes('tonight'); tune()
}

/** Flies to a star, looks at a constellation from home, or sees everything from outside. */
function travel(id) {
  place = id
  send({ among: { leave: false, to: id } })
  describe(id)
}

async function describe(id) {
  const mine = ++trips2
  for (const b of $('stars').querySelectorAll('button')) b.setAttribute('aria-current', b.dataset.id === id)
  hush(); told = []
  const reply = await fetch(`/api/star/${encodeURIComponent(id)}`)
  if (!drifting || mine !== trips2 || !reply.ok) return
  const news = await reply.json()
  if (!drifting || mine !== trips2) return
  $('startext').textContent = news.text
  told = news.voice
  if (pressed('voice')) say(told)
}

for (const b of $('stars').querySelectorAll('button')) b.onclick = () => travel(b.dataset.id)
$('years').oninput = () => send({ among: { leave: false, years: Number($('years').value) } })
$('yearsplay').onclick = () => send({ among: { leave: false, play: !state?.deep?.playing } })
$('yearsnow').onclick = () => send({ among: { leave: false, years: 0 } })

const light = ly => ly < .1 ? far(ly * 9.4607e12) : `${number(ly, ly < 100 ? 1 : 0)} light-years`

/** Writes down where we are, and which year the sky shows. */
function among() {
  const d = state.deep
  if (!d) return
  $('starname').textContent = d.name
  rows('starfacts', [['From the Sun', d.sun < 1e-6 ? 'We look from home' : light(d.sun)], d.sun > .1 && ['Our Sun from here', d.bright < 2.2 ? 'a bright star' : d.bright < 6 ? 'a faint star' : 'too faint to see']])
  const y = Math.round(d.years / 100) * 100
  $('yearstext').textContent = y ? `${number(Math.abs(y))} years ${y < 0 ? 'ago' : 'from now'}` : 'Today'
  $('yearsplay').textContent = d.playing ? 'Stop' : 'Let it run'
  if (d.playing) $('years').value = d.years / 1000; else if (document.activeElement !== $('years')) $('years').value = d.years / 1000
}

// ---- land it yourself

let scarce = false // fuel for one minute only
let hopping = false, begun = false, auto = false, ended = false, landings = 0
const keys = new Set()
const KEYS = ['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'KeyW', 'KeyS']
const take = () => send({ hands: { take: true, begin: false, auto: false, ahead: 0, right: 0, up: 0, fuel: scarce ? 60 : 0 } })
const axis = (more, less) => keys.has(more) - keys.has(less)
const hands = () => { if (hopping && begun) send({ hands: { take: false, begin: true, auto, ahead: axis('ArrowUp', 'ArrowDown'), right: axis('ArrowRight', 'ArrowLeft'), up: axis('KeyW', 'KeyS'), fuel: 0 } }) }

function openHop() {
  if (watching) leaveSky()
  if (drifting) leaveDeep()
  if (story) closeLife()
  endTour(); ++telling; hush(); quiet()
  $('panel').hidden = true
  for (const b of buttons.values()) b.remove()
  buttons.clear()
  hopping = true
  document.body.classList.add('life', 'hopping')
  $('hop').hidden = $('sticks').hidden = false
  modes('hop'); $('modes').querySelector('[data-to=hop]').scrollIntoView({ inline: 'nearest', block: 'nearest' }); tune(); restart()
}

function leaveHop() {
  hopping = begun = false; keys.clear(); radio.pause(); softer(false)
  document.body.classList.remove('life', 'hopping')
  $('hop').hidden = $('sticks').hidden = $('brief').hidden = true
  $('said').textContent = ''
  modes('tonight'); tune()
}

function restart() {
  $('brief').classList.remove('result'); $('hop').hidden = false
  begun = ended = false; computer(false); keys.clear(); radio.pause(); softer(false)
  take()
  $('said').textContent = ''
  $('brieftitle').textContent = 'You have control'
  $('brieftext').textContent = 'This is where Neil Armstrong took over: about 140 meters up, and fast. The crater on your left is 165 meters wide, and its walls are steep. Find a flat place and set Eagle down before the fuel runs out.'
  $('briefmore').replaceChildren(el('p', 'Green points: here a computer pilot could still land safely, from exactly where you are now. Red points: the ground is too steep. The GPU flies all 32,768 landings to the end, for every picture.'), el('p', 'Touch down slower than 2 m/s, almost without drifting, on a slope below 12 degrees.'))
  $('keys').hidden = $('tank').hidden = false; $('fly').textContent = 'Take over'; $('watchit').textContent = 'Watch the computer land'
  $('brief').hidden = false; $('fly').focus()
}

function takeOff(byComputer) {
  $('brief').hidden = true; begun = true; computer(byComputer); document.activeElement?.blur()
  if (pressed('voice')) {
    if (!radio.src.endsWith('radio/apollo11.mp3')) radio.src = 'radio/apollo11.mp3'
    radio.onplaying = () => softer(true); radio.onerror = null; radio.volume = .8
    radio.currentTime = state?.hop?.radio ?? 0
    radio.play().catch(() => {})
  }
}
function computer(on) { auto = on; $('auto').setAttribute('aria-pressed', on); hands() }
$('fly').onclick = () => ended ? restart() : takeOff(false)
$('watchit').onclick = () => ended ? leaveAnd('apollo11') : takeOff(true)
for (const r of document.getElementsByName('tank')) r.onchange = () => { scarce = r.value === '60'; take() }
$('again').onclick = () => restart()
$('auto').onclick = () => { if (!begun) takeOff(true); else computer(!auto); document.activeElement?.blur() }

/** From your landing to the real one. */
async function leaveAnd(mission) {
  trips ??= await (await fetch('/api/missions')).json()
  open(trips.find(t => t.id === mission), 2)
}

function key(code, down) {
  if (!KEYS.includes(code) || !begun || ended || keys.has(code) === down) return
  down ? keys.add(code) : keys.delete(code)
  if (down && auto) auto = false
  $('auto').setAttribute('aria-pressed', auto); hands()
}
document.addEventListener('keydown', e => {
  if (!hopping || e.ctrlKey || e.metaKey || e.altKey || document.querySelector('dialog[open]')) return
  if (KEYS.includes(e.code) && begun) { e.preventDefault(); key(e.code, true) }
  if (e.code === 'KeyC' && begun && !ended && !e.repeat) computer(!auto)
})
document.addEventListener('keyup', e => key(e.code, false))
addEventListener('blur', () => { if (keys.size) { keys.clear(); hands() } })
for (const b of $('sticks').querySelectorAll('[data-key]')) {
  b.onpointerdown = e => { b.setPointerCapture(e.pointerId); key(b.dataset.key, true) }
  b.onpointerup = b.onpointercancel = () => key(b.dataset.key, false)
}

const meters = n => `${number(n, n < 20 ? 1 : 0)} m`
function gauge(id, text, bad) { const g = $(id); g.lastElementChild.textContent = text; g.classList.toggle('bad', bad) }

/** Shows the instruments. */
function cockpit() {
  const h = state.hop
  if (!h || h.begun !== begun && !h.end) return // a picture from before
  if (h.end && !ended && begun) finished(h)
  const drift = Math.hypot(h.flies, h.slides), low = h.high < 30
  $('high').textContent = h.end ? 'On the ground' : meters(h.high)
  gauge('g-falls', `${number(h.falls, 1)} m/s`, h.end ? h.end === 'HARD' : h.falls > (low ? 2 : 1 + h.high / 8))
  gauge('g-slides', h.end ? '0 m/s' : `${number(drift, 1)} m/s`, low && drift > 1.2 && !h.end)
  gauge('g-steep', `${number(h.steep, 0)}°`, h.steep > 12)
  gauge('g-away', meters(h.away), false)
  if (!h.end) {
    landings = h.ends.reduce((a, b) => a + b, 0)
    $('safe').textContent = number(h.ends[1]); $('safebar').style.width = `${100 * h.ends[1] / (landings || 1)}%`
    $('safebar').parentElement.parentElement.classList.toggle('bad', h.ends[1] === 0)
  }
  $('fuel').textContent = h.hovers > 0 ? `${number(h.hovers)} s` : 'Empty'
  $('fuelbar').style.width = `${100 * h.hovers / h.full}%`
  $('fuelbar').parentElement.parentElement.classList.toggle('bad', h.hovers < 30)
  $('hopnote').textContent = h.end || !begun ? '' : h.hovers <= 0 ? 'The fuel is gone. You are falling.' : h.ends[1] === 0 ? 'The computer finds no safe landing any more.' : h.auto ? 'The computer flies. Press a key to take over.' : h.hovers < 30 ? 'Land now.' : ''
  cross(h)
  const t = state.trip?.down, words = begun && t?.words ? `1969, ${t.who}: ${t.words}` : ''
  if (!ended && $('said').textContent !== words) $('said').textContent = words
  if (!radio.paused) {
    if (t?.t > 30) { radio.pause(); softer(false) } else if (!radio.seeking && radio.readyState > 0 && Math.abs(radio.currentTime - h.radio) > .5) radio.currentTime = h.radio
  }
}

/** Seen from above: where the lander drifts to. Inside the ring it may touch down. */
function cross(h) {
  const c = $('cross').getContext('2d'), M = 120, size = v => Math.sign(v) * Math.sqrt(Math.min(25, Math.abs(v)) / 25) * 104
  c.clearRect(0, 0, 240, 240); c.lineWidth = 2; c.strokeStyle = '#ffffff30'
  c.beginPath(); c.arc(M, M, 106, 0, 7); c.moveTo(M, 14); c.lineTo(M, 226); c.moveTo(14, M); c.lineTo(226, M); c.stroke()
  const drift = Math.hypot(h.flies, h.slides), good = drift < 1.22, r = size(drift), x = drift ? M + r * h.slides / drift : M, y = drift ? M - r * h.flies / drift : M
  c.strokeStyle = '#4fd08a'; c.lineWidth = 3; c.beginPath(); c.arc(M, M, size(1.22), 0, 7); c.stroke()
  c.strokeStyle = c.fillStyle = good ? '#4fd08a' : '#ffc46b'; c.beginPath(); c.moveTo(M, M); c.lineTo(x, y); c.stroke()
  c.beginPath(); c.arc(x, y, 9, 0, 7); c.fill()
  const to = h.away < 2 ? '' : `Armstrong's spot is ${meters(Math.abs(h.west))} ${h.west > 0 ? 'ahead' : 'behind you'}${Math.abs(h.north) > 2 ? `, ${meters(Math.abs(h.north))} to the ${h.north > 0 ? 'right' : 'left'}` : ''}.`
  $('crosstext').textContent = h.end ? '' : `${good ? 'Hardly any drift.' : Math.abs(h.flies) > Math.abs(h.slides) ? h.flies > 0 ? 'You drift forward. ↓ brakes.' : 'You drift back. ↑ stops it.' : h.slides > 0 ? 'You drift right. ← stops it.' : 'You drift left. → stops it.'} ${to}`
}

function finished(h) {
  ended = true; keys.clear()
  const slides = state.hop.touched
  const [title, text] = {
    SAFE: ['The Eagle has landed', h.helped && auto ? 'The computer did it. Now you.' : h.away < 10 ? 'Right where Armstrong did.' : h.hovers < 15 ? 'With the last drops of fuel.' : 'Everybody is safe.'],
    HARD: ['Too hard', 'The legs gave way. They were made for 3 m/s at most, and for less if it drifts.'],
    SLIDES: ['Too fast over the ground', 'The feet caught the ground, and the lander fell over. It may drift with 1.2 m/s at most.'],
    STEEP: ['Too steep', 'The lander could fall over on this slope, or never start again. 12 degrees is the most.']
  }[h.end]
  $('brieftitle').textContent = title; $('brieftext').textContent = text
  const row = (a, b, c) => { const r = el('tr'), th = el('th', a); th.scope = 'row'; r.append(th, el('td', b), el('td', c)); return r }
  const t = el('table'), top = el('tr'); top.append(el('td'), el('th', 'You'), el('th', 'Armstrong')); t.append(top,
    row('Came down with', `${number(h.falls, 1)} m/s`, '0.5 m/s'), row('Drifted with', `${number(slides, 1)} m/s`, '0.6 m/s'),
    row('Fuel left for', `${number(h.hovers)} s${h.full < 100 ? ` of ${number(h.full)}` : ''}`, '45 s'), row('Time', clock(h.time), '2:18'), row('Slope', `${number(h.steep, 0)}°`, ''), row('From his spot', meters(h.away), ''))
  $('briefmore').replaceChildren(t); if (h.helped && !auto) $('briefmore').append(el('p', 'The computer flew a part of the way.'))
  $('keys').hidden = $('tank').hidden = true; $('fly').textContent = 'Try again'; $('watchit').textContent = 'Watch the real landing'
  $('said').textContent = ''
  setTimeout(() => { if (hopping && ended) { $('brief').classList.add('result'); $('hop').hidden = true; $('brief').hidden = false; $('fly').focus() } }, h.end === 'SAFE' ? 1800 : 3600)
}
const clock = s => `${Math.floor(s / 60)}:${String(Math.floor(s % 60)).padStart(2, '0')}`

// ---- music, made by the graphics card

let sound = null, volume = null, song = '', running = null
const songs = new Map()

/** Plays the right piece, or none. Browsers only allow it after a first click. */
async function tune() {
  if (!sound) return
  const want = pressed('music') ? story || hopping || watching || drifting ? 'life' : 'tonight' : ''
  if (want === song) return
  song = want
  const now = sound.currentTime
  if (running) { const old = running; running = null; old.gain.gain.setTargetAtTime(0, now, 1.2); setTimeout(() => old.source.stop(), 6000) }
  if (!want) return
  if (!songs.has(want)) songs.set(want, fetch(`/api/music/${want}`).then(r => r.arrayBuffer()).then(b => sound.decodeAudioData(b)))
  let piece
  try { piece = await songs.get(want) } catch { songs.delete(want); song = ''; return }
  if (song !== want || running) return
  const source = sound.createBufferSource(), gain = sound.createGain()
  source.buffer = piece; source.loop = true
  gain.gain.value = 0; gain.gain.setTargetAtTime(1, sound.currentTime, 2)
  source.connect(gain).connect(volume); source.start()
  running = { source, gain }
}

/** While the narrator speaks, the music steps back. */
function softer(on) { volume?.gain.setTargetAtTime(on ? .2 : .42, sound.currentTime, on ? .5 : 1.4) }

function wake() {
  if (!sound) { sound = new AudioContext(); volume = sound.createGain(); volume.gain.value = narrator.paused ? .42 : .2; volume.connect(sound.destination) }
  if (sound.state === 'suspended') sound.resume()
  tune()
}
for (const kind of ['pointerup', 'keydown']) document.addEventListener(kind, () => { if (started) wake() })

// ---- under the hood

const STEPS = { fly: ['Possible landings', '#4fd08a'], paint: ['Worlds and light', '#ffc46b'], deep: ['Stars in space', '#8fd0ff'], ground: ['Ground', '#8f8a7e'], craft: ['Spacecraft', '#e6e0d0'], rocks: ['Asteroid orbits', '#e8825a'], gas: ['Gas clouds', '#d86a94'], stars: ['Stars', '#a4b8f0'], air: ['Air and hills', '#7fb0e8'], bang: ['Big Bang', '#ff9b5c'], lines: ['Orbit lines', '#6fa3c8'], dots: ['Far worlds', '#69b7a4'], glow: ['Glow', '#b4a3dc'], develop: ['Colors', '#9aa08c'] }
const curve = []
let looked = performance.now()

async function watch() {
  if ($('techhead').getAttribute('aria-expanded') === 'true' || !curve.length) try {
    const reply = await fetch('/api/tech')
    if (reply.ok) engine(await reply.json())
  } catch { /* the server is away, and connect() says so */ }
  setTimeout(watch, 1000)
}

const rows = (id, all) => $(id).replaceChildren(...all.filter(Boolean).flatMap(([a, b]) => [el('dt', a), el('dd', b)]))
const mb = n => n >= 1e9 ? `${number(n / 1e9, 1)} GB` : `${number(n / 1e6)} MB`

function engine(t) {
  const now = performance.now(), flow = seenBytes * 1000 / (now - looked)
  looked = now; seenBytes = 0
  $('techshort').textContent = `${rate} pictures/s`
  $('load').textContent = t.gpu.load < 0 ? 'GPU' : `${t.gpu.load}%`
  $('gpu').textContent = `${t.gpu.load < 0 ? '' : 'GPU load, '}${t.gpu.name}${t.gpu.cores ? `, ${t.gpu.cores} cores` : ''}`
  curve.push(Math.max(0, t.gpu.load)); if (curve.length > 60) curve.shift()
  const c = $('curve').getContext('2d'); c.clearRect(0, 0, 300, 76)
  c.beginPath(); c.moveTo(300 - (curve.length - 1) * 5, 76)
  curve.forEach((v, i) => c.lineTo(300 - (curve.length - 1 - i) * 5, 74 - v * .7))
  c.lineTo(300, 76); c.closePath(); c.fillStyle = '#ffc46b55'; c.fill()
  c.beginPath(); curve.forEach((v, i) => c.lineTo(300 - (curve.length - 1 - i) * 5, 74 - v * .7)); c.strokeStyle = '#ffc46b'; c.lineWidth = 2.5; c.stroke()
  const orbits = t.orbits * rate
  rows('numbers', [hopping && !state?.hop?.end ? ['Landings flown to the end', `${number(landings * rate / 1e6, 1)} million/s`] : ['Orbits solved', orbits ? `${number(orbits / 1e6)} million/s` : 'none now'], t.gpu.memory > 0 && ['GPU memory in use', mb(t.gpu.memory)], ['Pictures to the browser', `${number(flow / 1e6)} MB/s`]])
  const time = { ...t.steps }
  time.glow = (time.shrink ?? 0) + (time.across ?? 0) + (time.down ?? 0); time.gas = (time.gas ?? 0) + (time.mix ?? 0); time.fly = (time.fly ?? 0) + (time.mark ?? 0); time.lines = (time.lines ?? 0) + (time.trail ?? 0); time.stars = (time.stars ?? 0) + (time.figures ?? 0); time.bang = (time.bang ?? 0) + (time.flash ?? 0); time.deep = (time.deep ?? 0) + (time.ties ?? 0)
  const parts = Object.entries(STEPS).map(([id, [name, color]]) => ({ name, color, ms: time[id] ?? 0 })), all = parts.reduce((a, p) => a + p.ms, 0)
  $('frame').textContent = `${number(all, 1)} ms`
  $('bar').replaceChildren(...parts.map(p => { const d = el('div', null, { title: `${p.name}: ${p.ms.toFixed(2)} ms` }); d.style.cssText = `flex:${p.ms / (all || 1)} 0 0;background:${p.color}`; return d }))
  $('key').replaceChildren(...parts.map(p => { const d = el('div'), i = el('i'); i.style.background = p.color; d.append(i, p.name, el('span', p.ms.toFixed(2))); return d }))
  rows('stack', [
    ['Java on the GPU', `TornadoVM ${t.versions.tornadovm}, ${t.gpu.backend === 'WEBGPU' ? 'WebGPU' : t.gpu.backend}`],
    ['Kernels', `${Object.keys(t.steps).length} for each picture`],
    ['Voice', `recorded with Kokoro in jinfer ${t.versions.jinfer}`],
    ['Music', t.music || 'made with TornadoVM'],
    ['Java', 'compiled for the browser with TeaVM']])
}
$('curve').hidden = true // a browser does not say how busy the GPU is
$('techhead').onclick = () => { const open = $('techhead').getAttribute('aria-expanded') !== 'true'; $('techhead').setAttribute('aria-expanded', open); $('techbody').hidden = !open }
if (innerWidth < 900) $('techhead').click()

// ---- credits

function table(rows) {
  const t = el('table')
  for (const row of rows) { const tr = el('tr'); row.forEach((c, i) => { const cell = el(i ? 'td' : 'th'); if (!i) cell.scope = 'row'; cell.append(c ?? ''); tr.append(cell) }); t.append(tr) }
  return t
}
const link = (text, url) => url ? el('a', text, { href: url, target: '_blank', rel: 'noopener' }) : text
$('thanks').onclick = async () => {
  const { all, maps, photos } = await (await fetch('/api/credits')).json(), c = { ...all, maps, photos }
  const list = texts => texts.map(t => el('p', t))
  $('creditbody').replaceChildren(
    ...list(c.thanks),
    el('h3', 'What is real here'), table(c.honest),
    el('h3', 'Data'), table(c.data.map(d => [link(d.name, d.url), d.by, d.for])),
    el('h3', 'Missions whose pictures and measurements you see'), el('p', c.missions.join(', ') + '.'),
    el('h3', 'Papers and books'), ...c.papers.map(p => { const e = el('p', p.text + ' '); if (p.url) e.append(link('Read it', p.url)); return e }),
    el('h3', 'Software'), table(c.software.map(s => [link(s.name, s.url), s.by, s.for, s.license])),
    el('h3', 'Maps'), table(c.maps.map(m => [{ sky: 'Milky Way', 'earth-night': 'Earth by night', 'earth-today': 'Clouds of the Earth' }[m.name] ?? m.name[0].toUpperCase() + m.name.slice(1), m.thanks])),
    el('h3', `Photos (${c.photos.length})`), table(c.photos.map(p => [p.world, link(p.title, `https://images.nasa.gov/details/${encodeURIComponent(p.id)}`), p.credit, p.date])))
  $('credits').showModal()
  $('creditbody').scrollTop = 0
}
$('closecredits').onclick = () => $('credits').close()

connect()
