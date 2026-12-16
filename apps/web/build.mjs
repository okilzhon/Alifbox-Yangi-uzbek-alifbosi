import {mkdirSync,readFileSync,writeFileSync,readdirSync} from 'node:fs'
import {createHash} from 'node:crypto'
mkdirSync('dist/sdk',{recursive:true})
const files = ['./']
const hash = createHash('sha256')
function copy(source,path) {
  const data=readFileSync(source)
  hash.update(path).update(data)
  writeFileSync('dist/'+path,data)
  files.push('./'+path)
}
for(const file of readdirSync('src').sort()) {
  if (file !== 'sw.js' && !file.startsWith('.')) copy('src/'+file,file)
}
for(const file of ['index.js','binding.js','engine_bg.wasm']) copy('../../packages/sdk/dist/'+file,'sdk/'+file)
const sw=readFileSync('src/sw.js','utf8')
const version=hash.update(sw).digest('hex').slice(0,16)
writeFileSync('dist/sw.js',sw.replace('__VERSION__',version).replace('__FILES__',JSON.stringify(files)))
console.log('Built',version,files.length,'offline resources')
