import assert from 'node:assert/strict'
import {execFileSync} from 'node:child_process'
import {mkdirSync,readFileSync} from 'node:fs'
import {gzipSync} from 'node:zlib'
import {chromium, firefox, webkit} from 'playwright'
import {createRequire} from 'node:module'
import {serve} from './demo/server.mjs'
import * as sdk from 'alifbox'

const support = createRequire(import.meta.url)('@mdn/browser-compat-data').http.headers['Content-Security-Policy']['script-src']['wasm-unsafe-eval'].__compat.support
console.log('CSP versions', Object.fromEntries(['chrome','firefox','safari'].map(k=>[k,support[k].version_added])))
const lines = s => s.trim().split('\n').map(line=>JSON.parse(line))
const raw = execFileSync(process.execPath,['../../tests/fixtures.cjs'],{encoding:'utf8'})
const rows = lines(raw)
assert.ok(rows.length>=34)
const native = lines(execFileSync('cargo',['run','--quiet','--locked','-p','alifbox-core','--example','reference'],
  {input:raw,encoding:'utf8'}))
assert.equal(native.length, rows.length)
const inputs = rows.map((row,i)=>{
  const {source,output,warnings,id,from}=row
  const expected={text:output.text,rulesVersion:native[i].rulesVersion,warnings:warnings.map((code,k)=>({
    code,sourceRange:source.ranges[k],outputRange:output.ranges[k]
  }))}
  assert.deepEqual(native[i],expected,'Rust vs corpus '+id)
  return [source.text,{from,to:from==='uz-Latn-1995'?'uz-Latn-2026':'uz-Latn-1995',protectedRanges:row.protected}]
})

// This function runs unchanged in Node and in each browser.
async function exercise([inputs,api]) {
  const {createConverter,AlifboxError}=api ?? await import('/dist/index.js')
  const converter=await createConverter()
  const result=inputs.map(args=>converter.convert(...args))
  const opts={from:'uz-Latn-1995',to:'uz-Latn-2026'}
  const failures=[]
  for (const action of [
    ()=>converter.convert('secret',{...opts,to:opts.from}),
    ()=>converter.convert('🙂\ud800secret',opts),
    ()=>converter.convert('\udc00',opts),
    ...[[1,2],[-1,2],[3,2],[0,20],[0,1.5],[0],[0,4294967296]].map(r=>
      ()=>converter.convert('🙂secret',{...opts,protectedRanges:[r]})),
    ()=>createConverter({wasm:new Uint8Array([1,2])})
  ]) {
    try { await action(); throw Error('missing rejection') }
    catch (e) {
      if (!(e instanceof AlifboxError) || e.message!==e.code) throw e
      failures.push([e.code,e.index??null])
    }
  }
  const last=converter.convert('🙂sh ch',{...opts,protectedRanges:[[2,4],[2,3]]})
  return {result,failures,last}
}
function verify(label,{result,failures,last}){
  assert.equal(result.length,rows.length)
  result.forEach((v,i)=>assert.deepEqual(v,native[i],label+' '+rows[i].id))
  assert.deepEqual(failures,[['UNSUPPORTED_PAIR',null],['INVALID_TEXT',2],['INVALID_TEXT',0],
    ...Array(7).fill(['INVALID_RANGE',null]),['INIT_FAILED',null]])
  assert.equal(last.text,'🙂sh ç')
  console.log(label, result.length+'/'+rows.length,'Rust matches,',failures.length,'error checks')
}
verify('Node '+process.version, await exercise([inputs,sdk]))
const bytes=readFileSync('dist/engine_bg.wasm')
const module=await WebAssembly.compile(bytes)
for(const wasm of [bytes,module,new URL('./dist/engine_bg.wasm',import.meta.url)]){
  const converter=await sdk.createConverter({wasm})
  inputs.forEach((args,i)=>assert.deepEqual(converter.convert(...args),native[i]))
}
console.log('gzip bytes', ['index.js','binding.js','engine_bg.wasm'].reduce((n,f)=>n+gzipSync(readFileSync('dist/'+f)).length,0))
if (process.argv.includes('--node-only')) process.exit(0)
const server=await serve()
const blocked=await serve(false)
try {
  for (const type of [chromium,webkit,firefox]){
    const options = {}
    if (type === firefox && process.platform === 'darwin') {
      // Keep Firefox application data separate from the macOS user's browser.
      const home = process.env.TMPDIR + '/firefox-home'
      mkdirSync(home+'/Library/Application Support/Firefox/Profiles',{recursive:true})
      mkdirSync(home+'/Library/Caches',{recursive:true})
      options.env = {...process.env, HOME:home, CFFIXED_USER_HOME:home}
    }
    const browser=await type.launch(options)
    try {
      const page=await browser.newPage()
      page.setDefaultTimeout(10000)
      await page.goto(server.origin)
      await page.getByText('Tayyor',{exact:true}).waitFor()
      assert.equal(await page.locator('#result').inputValue(),'Özbekiston uçun')
      const requests=[]
      const track=req=>requests.push(req.url())
      page.on('request',track)
      verify(type.name()+' '+browser.version(),await page.evaluate(exercise,[inputs,null]))
      await page.locator('#direction').selectOption('reverse')
      await page.locator('#input').fill('Şahar')
      assert.equal(await page.locator('#result').inputValue(),'Shahar')
      assert.deepEqual(requests,[])
      page.off('request',track)
      await page.goto(blocked.origin)
      await page.getByText('INIT_FAILED',{exact:true}).waitFor()
      console.log('No conversion requests, CSP denial handled')
    } finally { await browser.close() }
  }
} finally { server.close(); blocked.close() }
