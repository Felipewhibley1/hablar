// Guarda la app (y los audios grabados) en el teléfono para que funcione sin internet.
const V='hablar-v2';
const FILES=['./','index.html','manifest.webmanifest','audios.json','icon-180.png','icon-192.png','icon-512.png'];
self.addEventListener('install',e=>{e.waitUntil((async()=>{
  const c=await caches.open(V);await c.addAll(FILES);
  try{const m=await (await fetch('audios.json')).json();
    await Promise.all([...new Set(Object.values(m))].map(f=>c.add('audio/'+f).catch(()=>{})))}catch(err){}
  await self.skipWaiting()})())});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==V).map(x=>caches.delete(x)))).then(()=>self.clients.claim()))});
// Primero intenta la red (para recibir mejoras); si no hay internet, usa la copia guardada.
self.addEventListener('fetch',e=>{
  if(e.request.method!=='GET')return;
  e.respondWith(fetch(e.request).then(r=>{if(r.ok&&r.status===200){const cp=r.clone();caches.open(V).then(c=>c.put(e.request,cp)).catch(()=>{})}return r})
    .catch(()=>caches.match(e.request,{ignoreSearch:true}).then(r=>r||caches.match('index.html'))));
});
