import {createConverter} from './sdk/index.js'
const ready = createConverter()
ready.then(() => postMessage({ready:true}), () => postMessage({failed:true}))
onmessage = async ({data:{id,text,from,to,protectedRanges}}) => {
  try {
    const engine = await ready
    postMessage({id,...engine.convert(text,{from,to,protectedRanges})})
  } catch (error) {
    postMessage({id,error:error.code || 'CONVERT_FAILED'})
  }
}
