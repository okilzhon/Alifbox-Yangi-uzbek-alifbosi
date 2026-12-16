import {createServer} from 'node:http'
import {readFileSync} from 'node:fs'
import {extname} from 'node:path'
import {pathToFileURL} from 'node:url'
const types={'.html':'text/html','.svg':'image/svg+xml','.js':'text/javascript','.css':'text/css','.wasm':'application/wasm','.webmanifest':'application/manifest+json'}
export async function serve(port=0){
  const server=createServer((req,res)=>{
    const path=req.url==='/'?'index.html':req.url.slice(1)
    if (!/^(sdk\/)?[\w-]+\.[a-z]+$/.test(path)||!types[extname(path)]) return res.writeHead(404).end()
    let body
    try {body=readFileSync(new URL('dist/'+path,import.meta.url))}
    catch {return res.writeHead(404).end()}
    const policy="default-src 'none'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'; script-src 'self' 'wasm-unsafe-eval'; style-src 'self'; img-src 'self'; manifest-src 'self'; worker-src 'self'; connect-src "+(path==='sw.js'?"'self'":origin+'/sdk/engine_bg.wasm')
    res.writeHead(200,{'Content-Type':types[extname(path)],'Content-Security-Policy':policy,'Cache-Control':'no-cache','X-Content-Type-Options':'nosniff'})
    res.end(body)
  })
  await new Promise((resolve,reject)=>server.once('error',reject).listen(port,'127.0.0.1',resolve))
  const origin='http://127.0.0.1:'+server.address().port
  return {origin,close:()=>server.close()}
}
if(import.meta.url===pathToFileURL(process.argv[1]).href) console.log((await serve(Number(process.env.PORT||4173))).origin)
