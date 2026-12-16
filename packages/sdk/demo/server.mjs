import {createServer} from 'node:http'
import {readFileSync} from 'node:fs'
import {pathToFileURL} from 'node:url'
const files = new Map([
  ['/', ['demo/index.html','text/html']],
  ['/demo/page.css', ['demo/page.css','text/css']],
  ['/demo/page.js', ['demo/page.js','text/javascript']],
  ['/dist/index.js', ['dist/index.js','text/javascript']],
  ['/dist/binding.js', ['dist/binding.js','text/javascript']],
  ['/dist/engine_bg.wasm', ['dist/engine_bg.wasm','application/wasm']]
])
export async function serve(allowWasm=true) {
  const server = createServer((req,res) => {
    const entry = files.get(req.url)
    if (!entry) return res.writeHead(404).end()
    const [file,type] = entry
    const permission = allowWasm ? "'wasm-unsafe-eval'" : ''
    const policy = "default-src 'none'; form-action 'none'; base-uri 'none'; frame-ancestors 'none'; img-src data:; style-src 'self'; script-src 'self' " + permission + "; connect-src " + origin + "/dist/engine_bg.wasm"
    res.writeHead(200, {'Content-Type':type,'Content-Security-Policy':policy,'Cache-Control':'no-store'})
    res.end(readFileSync(new URL('../'+file,import.meta.url)))
  })
  await new Promise((ok,fail) => server.once('error',fail).listen(0,'127.0.0.1',ok))
  const origin = 'http://127.0.0.1:'+server.address().port
  return {origin, close:()=>server.close()}
}
if (import.meta.url===pathToFileURL(process.argv[1]).href) console.log((await serve()).origin)
