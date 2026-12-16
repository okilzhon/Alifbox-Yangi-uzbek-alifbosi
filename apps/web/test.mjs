import {serve} from './server.mjs'
import {execFileSync} from 'node:child_process'
import {mkdirSync,readFileSync,existsSync} from 'node:fs'
import assert from 'node:assert/strict'
import {resolve} from 'node:path'
const tmp=resolve('../../target/web-tests')
mkdirSync(tmp,{recursive:true})
if(existsSync('../../target/browsers')) process.env.PLAYWRIGHT_BROWSERS_PATH=resolve('../../target/browsers')
const {chromium,firefox,webkit}=await import('../../packages/sdk/node_modules/playwright/index.mjs')
const fixtures=execFileSync(process.execPath,['../../tests/fixtures.cjs'],{encoding:'utf8'}).trim().split('\n').map(line=>JSON.parse(line))
assert.ok(fixtures.length>=34)
// PAGES_BASE=/<repo>/ tests the GitHub Pages layout: subpath, no CSP header. BROWSERS=chromium,... limits the run.
const base=process.env.PAGES_BASE
const browsers=process.env.BROWSERS?.split(',')
for(const type of [chromium,webkit,firefox].filter(t=>!browsers||browsers.includes(t.name()))){
  const options={}
  if(type===firefox && process.platform==='darwin'){
    const home=tmp+'/firefox'
    mkdirSync(home+'/Library/Application Support/Firefox/Profiles',{recursive:true})
    mkdirSync(home+'/Library/Caches',{recursive:true})
    options.env={...process.env,HOME:home,CFFIXED_USER_HOME:home}
  }
  const browser=await type.launch(options)
  const server=await serve(0,base?{base,pages:true}:{})
  const context=await browser.newContext({viewport:{width:1440,height:940}})
  const errors=[],all=[]
  context.on('request',r=>all.push(r.url()))
  context.on('page',p=>{
    p.on('pageerror',err=>errors.push(err.message))
    p.on('console',m=>{if(m.type()==='error')console.error(m.text())})
  })
  context.setDefaultTimeout(8000)
  try{
    const page=await context.newPage()
    await page.addInitScript(()=>{
      window.Worker=class extends Worker {
        constructor(...args){ super(...args); window.appWorker=this }
      }
    })
    await page.goto(server.url)
    await page.waitForSelector('#offline.ready')
    await page.waitForFunction(()=>navigator.serviceWorker.controller && document.querySelector('#output').textContent.includes('Özbekiston'))
    assert.equal(await page.evaluate(()=>navigator.serviceWorker.getRegistration().then(r=>r.scope)),server.url)
    const req=[]
    context.on('request',r=>req.push(r.url()))
    for(const [width,height] of [[1440,940],[1024,768],[768,1024],[390,844],[320,640]]){
      await page.setViewportSize({width,height})
      assert(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),type.name()+' '+width)
      if(type===chromium && [1440,390,320].includes(width)) await page.screenshot({path:tmp+'/'+width+'.png',fullPage:true})
    }
    const results=await page.evaluate(async cases=>{
      const w=window.appWorker
      return new Promise((resolve,reject)=>{
        const responses=[]
        const timeout=setTimeout(()=>reject(Error('worker timeout')),5000)
        function receive({data}) {
          if (data.id>=0) return
          responses.push({...data,id:-1-data.id})
          if(responses.length===cases.length){
            clearTimeout(timeout)
            w.removeEventListener('message',receive)
            resolve(responses)
          }
        }
        w.addEventListener('message',receive)
        cases.forEach((r,id)=>w.postMessage({id:-1-id,text:r.source.text,from:r.from,to:r.from.endsWith('1995')?'uz-Latn-2026':'uz-Latn-1995',protectedRanges:r.protected}))
      })
    },fixtures)
    for(const r of results){
      const f=fixtures[r.id]
      assert.equal(r.text,f.output.text,f.id)
      assert.deepEqual(r.warnings,f.warnings.map((code,i)=>({code,sourceRange:f.source.ranges[i],outputRange:f.output.ranges[i]})),f.id)
    }
    const input=page.locator('#input')
    const wait=async value=>page.waitForFunction(v=>document.querySelector('#output').textContent===v,value)
    const sample=await input.inputValue()
    await page.click('#clear')
    await page.click('#restore')
    assert.equal(await input.inputValue(),sample)
    await input.fill("G'isht va cho‘l")
    await wait('Ğişt va çöl')
    await page.click('#swap')
    await wait('Gʻisht va choʻl')
    await page.click('#restore')
    await wait('Ğişt va çöl')
    await input.fill('🙂sh sH')
    await wait('🙂ş sH')
    await page.click('#list button')
    assert.equal(await page.textContent('#output mark'),'sH')
    assert.deepEqual(await input.evaluate(t=>[t.selectionStart,t.selectionEnd]),[5,7])
    await input.fill('<b>sh</b>')
    await wait('<b>ş</b>')
    await input.fill('sh '.repeat(50000))
    await input.fill('Shahar')
    await wait('Şahar')
    await page.click('#theme')
    assert(await page.locator('html.dark').count())
    if(type===chromium) await page.screenshot({path:tmp+'/dark.png',fullPage:true})
    await page.click('.pairs [data-open=alphabet]')
    await page.waitForSelector('dialog[open]')
    await page.keyboard.press('Escape')
    if(type===chromium){
      await context.grantPermissions(['clipboard-read','clipboard-write'])
      await page.click('#copyBtn')
      await page.waitForFunction(()=>document.querySelector('#status').textContent==='Nusxa olindi')
      assert.equal(await page.evaluate(()=>navigator.clipboard.readText()),'Şahar')
      const download=page.waitForEvent('download')
      await page.click('#save')
      assert.equal(readFileSync(await (await download).path(),'utf8'),'Şahar')
    }
    assert.deepEqual(req,[])
    assert.deepEqual(all.filter(url=>/^https?:/.test(url)&&!url.startsWith(server.url)),[])
    // 127.0.0.2 is another origin: CSP must refuse it before any connection.
    assert.equal(await page.evaluate(()=>new Promise(resolve=>{
      addEventListener('securitypolicyviolation',e=>resolve(e.violatedDirective),{once:true})
      fetch('http://127.0.0.2:9/').catch(()=>{})
    })),'connect-src')
    assert(await page.evaluate(()=>!localStorage.length&&!sessionStorage.length))
    console.log(type.name(), results.length,'cases, UI, layouts and zero conversion requests OK')
    await page.close()
    server.close()
    const next=await context.newPage()
    await next.goto(server.url,{waitUntil:'domcontentloaded'})
    await next.waitForFunction(()=>document.querySelector('#output').textContent.includes('Özbekiston'))
    assert.equal(await next.inputValue('#input'),sample)
    await next.fill('#input','O‘zbekiston uchun')
    await next.waitForFunction(()=>document.querySelector('#output').textContent==='Özbekiston uçun')
    await next.click('#swap')
    await next.waitForFunction(()=>document.querySelector('#output').textContent==='Oʻzbekiston uchun')
    await next.click('#restore')
    assert.equal(await next.inputValue('#input'),'O‘zbekiston uchun')
    await next.fill('#input','sh '.repeat(50000))
    await next.waitForFunction(()=>document.querySelector('#output').textContent.length===100000)
    await next.click('#clear')
    assert.equal(await next.textContent('#output'),'')
    assert.deepEqual(errors,[])
    console.log(type.name(),'fresh tab with server stopped OK')
  } finally { server.close(); await browser.close() }
}
