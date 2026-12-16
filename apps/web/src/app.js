const $ = id => document.getElementById(id)
const input = $('input'), output = $('output')
const sample = 'O‘zbekiston — boy tarix, go‘zal tabiat va mehmondo‘st insonlar yurti.\n\nHar bir shahar o‘ziga xos jozibaga ega.'
const profiles = [['Avvalgi lotin','1995'], ['Yangi lotin','2026']]
const changes = [['Oʻ','Ö'],['Gʻ','Ğ'],['Sh','Ş'],['Ch','Ç']]
const reasons = {
  MIXED_SCRIPT:'Yozuvlar aralashgan', CODE_LIKE:'Kodga o‘xshaydi',
  HIDDEN_CHAR:'Yashirin belgi', EXTRA_MARK:'Qo‘shimcha belgi',
  LOOKALIKE_LETTER:'O‘xshash harf', TUTUQ_AFTER_OG:'Tutuqni tekshiring',
  APOSTROPHE_AMBIGUOUS:'Tirnoq yoki apostrof', MIXED_CASE:'Bosh va kichik harflar',
  CASE_AMBIGUOUS:'Bosh harfni tekshiring', ROUNDTRIP_MISMATCH:'Teskari o‘girishda farq bor'
}
let worker, ready = false, revision = 0, timer, copied
// One conversion in flight: typing during a slow one sends only the latest text when it ends.
let busy = false, queued = false
let dir = 0, result = '', undo = null
function count(text) {
  let length = 0
  for (const character of text) length++
  return length.toLocaleString('en-US').replaceAll(',', ' ') + ' belgi'
}
const status = text => { $('status').textContent = text }
function labels() {
  for (const [key,index] of [['from',dir],['to',1-dir]]) {
    $(key).textContent = profiles[index][0]
    $(key+'Year').textContent = profiles[index][1]
  }
  $('letters').replaceChildren(...changes.map(pair => {
    const item = document.createElement('div')
    item.className = 'pair'
    item.innerHTML = '<div></div><svg aria-hidden="true"><use href="#arrow"/></svg><span></span>'
    item.firstChild.textContent = pair[dir]
    item.lastChild.textContent = pair[1-dir]
    return item
  }))
}
function render(warning) {
  output.replaceChildren()
  if (warning) {
    const [a,b] = warning.outputRange
    const mark = document.createElement('mark')
    mark.textContent = result.slice(a,b)
    output.append(result.slice(0,a),mark,result.slice(b))
    input.focus({preventScroll:true})
    input.setSelectionRange(...warning.sourceRange)
    mark.scrollIntoView({block:'nearest'})
    return
  }
  // Styling only. Copy and download always use the exact SDK result.
  if (dir || result.length > 16000) output.textContent = result
  else {
    const fragment = document.createDocumentFragment()
    let end = 0
    for (const m of result.matchAll(/[ÖĞŞÇöğşç]+/gu)) {
      const bold = document.createElement('b')
      bold.textContent = m[0]
      fragment.append(result.slice(end,m.index),bold)
      end = m.index + m[0].length
    }
    fragment.append(result.slice(end))
    output.append(fragment)
  }
  output.scrollTop = 0
}
function warnings(items) {
  $('warnings').hidden = !items.length
  $('warningTitle').textContent = 'Tekshirish kerak · ' + items.length
  const list = $('list')
  list.replaceChildren()
  let start = 0
  const more = document.createElement('button')
  more.textContent = 'Yana ko‘rsatish'
  more.onclick = () => {
    more.remove()
    for (const item of items.slice(start,start+30)) {
      const button = document.createElement('button')
      button.textContent = (item.sourceRange[0]+1) + ' · ' + reasons[item.code]
      button.onclick = () => render(item)
      list.append(button)
    }
    start += 30
    if (items.length > start) list.append(more)
  }
  more.click()
}
function show(text,items=[]) {
  output.removeAttribute('aria-busy')
  result = text
  render()
  warnings(items)
  $('outCount').textContent = count(text)
  $('said').textContent = text ? 'Natija tayyor, ' + count(text) + (items.length ? ', ogohlantirish: ' + items.length : '') : ''
  $('save').disabled = $('copyBtn').disabled = !text
}
function schedule() {
  const id = ++revision
  clearTimeout(timer)
  clearTimeout(copied)
  $('copyBtn').lastElementChild.textContent = 'Nusxalash'
  $('restore').hidden = !undo
  $('sample').hidden = !!input.value || !!undo
  $('clear').hidden = !input.value
  $('count').textContent = count(input.value)
  $('swap').disabled = !!input.value
  if (!ready || !input.value) show('')
  else {
    $('warnings').hidden = true
    $('copyBtn').disabled = $('save').disabled = true
    output.setAttribute('aria-busy','true')
  }
  if (!ready) return
  status('')
  if (!input.value) return
  timer = setTimeout(send, 55)
}
function send() {
  if (busy) return void (queued = true)
  queued = false
  if (!ready || !input.value) return
  busy = true
  worker.postMessage({id:revision,text:input.value,from:'uz-Latn-'+profiles[dir][1],to:'uz-Latn-'+profiles[1-dir][1]})
}
function fail() {
  ready = false
  show('')
  $('retry').hidden = false
  status('Konvertor yuklanmadi. Kiritilgan matn oynada qoldi.')
}
function start() {
  worker?.terminate()
  ready = busy = queued = false
  $('retry').hidden = true
  status('Konvertor yuklanmoqda…')
  try {
    worker = new Worker('./worker.js',{type:'module'})
    worker.onerror = fail
    worker.onmessage = ({data}) => {
      if (data.failed) return fail()
      if (data.ready) {ready = true; schedule(); return}
      if (data.id !== undefined) { busy = false; if (queued) send() }
      if (data.id !== revision) return
      if (data.error === 'INIT_FAILED') return fail()
      if (data.error) { show(''); status(data.error === 'INVALID_TEXT' ? 'Matnda noto‘g‘ri belgi bor.' : 'Matnni o‘girib bo‘lmadi. Matnni qisqartirib ko‘ring.'); return }
      show(data.text,data.warnings)
      $('swap').disabled = false
    }
  } catch { fail() }
}
$('retry').onclick = start
function setText(text,direction) {
  input.value = text
  dir = direction
  labels()
  schedule()
}
$('swap').onclick = () => {
  if (!undo && input.value) undo = [input.value,dir]
  setText(result,1-dir)
}
$('restore').onclick = () => {
  const original = undo
  undo = null
  setText(...original)
}
$('clear').onclick = () => {
  undo = [input.value,dir]
  setText('',dir)
  input.focus()
}
$('sample').onclick = () => setText(sample,0)
input.oninput = () => {undo = null; schedule()}
input.addEventListener('focus',function selectExample() {
  if (input.value === sample) input.select()
  input.removeEventListener('focus',selectExample)
})
$('copyBtn').onclick = async () => {
  const id = revision
  try {
    await navigator.clipboard.writeText(result)
    if (id !== revision) return
    $('copyBtn').lastElementChild.textContent = 'Nusxalandi'
    status('Nusxa olindi')
    clearTimeout(copied)
    copied = setTimeout(() => {
      $('copyBtn').lastElementChild.textContent = 'Nusxalash'
      status('')
    },1800)
  } catch {
    const selection = getSelection()
    selection.selectAllChildren(output)
    status('Matnni tanladik. Nusxalash buyrug‘idan foydalaning.')
  }
}
$('save').onclick = () => {
  const a = document.createElement('a')
  a.href = URL.createObjectURL(new Blob([result],{type:'text/plain;charset=utf-8'}))
  a.download = 'alifbox-'+profiles[1-dir][1]+'.txt'
  a.click()
  setTimeout(()=>URL.revokeObjectURL(a.href),30000)
}
$('theme').onclick = () => {
  const dark = document.documentElement.classList.toggle('dark')
  $('theme').querySelector('use').setAttribute('href',dark?'#sun':'#moon')
  $('theme').title = dark?'Kunduzgi rejim':'Tungi rejim'
  $('theme').setAttribute('aria-label',$('theme').title)
}
for (const button of document.querySelectorAll('[data-open]')) {
  button.onclick = () => {
    const id = button.dataset.open
    $('title').textContent = {alphabet:'Alifbo jadvali',about:'Loyiha haqida',privacy:'Maxfiylik'}[id]
    $('content').replaceChildren($(id).content.cloneNode(true))
    $('info').showModal()
  }
}
$('closeBtn').onclick = () => $('info').close()
$('info').onclick = e => { if(e.target === $('info')) $('info').close() }
async function offline() {
  try {
    const registration = await navigator.serviceWorker.register('./sw.js')
    if (!registration.active && registration.installing) {
      const installing = registration.installing
      await new Promise((resolve,reject) => {
        function check() {
          if (installing.state === 'redundant') reject()
          else if (installing.state === 'activated') resolve()
        }
        installing.addEventListener('statechange',check)
        check()
      })
    }
    await navigator.serviceWorker.ready
    const update = () => {
      $('offline').textContent = navigator.onLine ? 'Oflayn tayyor' : 'Oflayn rejim'
      $('offline').classList.add('ready')
    }
    addEventListener('online',update)
    addEventListener('offline',update)
    update()
  } catch { $('offline').textContent = 'Faqat onlayn' }
}
addEventListener('pagehide',()=>{undo=null;input.value='';show('');revision++;clearTimeout(timer)})
addEventListener('pageshow',e=>{if(e.persisted) schedule()})
setText(sample,0)
start()
offline()
