const prefix = 'alifbox:' + self.registration.scope + ':'
const name = prefix + '__VERSION__'
const files = __FILES__.map(path => new URL(path,self.registration.scope).href)
self.addEventListener('install', event => {
  event.waitUntil(caches.open(name).then(cache=>cache.addAll(files.map(url=>new Request(url,{cache:'reload'})))))
})
// A new version waits until old tabs close. A failed install leaves the last version intact.
self.addEventListener('activate',event=>{
  event.waitUntil((async()=>{
    for(const key of await caches.keys()) {
      if(key.startsWith(prefix) && key !== name) await caches.delete(key)
    }
    await self.clients.claim()
  })())
})
self.addEventListener('fetch',event=>{
  if(event.request.method !== 'GET' || !files.includes(event.request.url)) return
  event.respondWith(caches.open(name).then(async cache=>
    (await cache.match(event.request)) || fetch(event.request)))
})
