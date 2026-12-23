const V='areia-v6-gplay',F=['./','index.html','manifest.webmanifest','icon.svg','icon-192.png?v=4','icon-512.png?v=4','icon-maskable-512.png?v=4','apple-touch-icon.png?v=4','privacidade.html','termos.html','excluir-conta.html','legal.css'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(V).then(c=>c.addAll(F.map(u=>new Request(u,{cache:'reload'})))).then(()=>self.skipWaiting()))});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==V).map(x=>caches.delete(x)))).then(()=>self.clients.claim()))});
self.addEventListener('fetch',e=>{if(e.request.method!=='GET')return;const u=new URL(e.request.url);if(u.origin!==location.origin)return;
  const html=e.request.mode==='navigate'||u.pathname.endsWith('/')||u.pathname.endsWith('.html');
  const rede=html?fetch(u.href,{cache:'no-cache',credentials:'same-origin'}):fetch(e.request);
  e.respondWith(rede.then(r=>{const c=r.clone();caches.open(V).then(x=>x.put(e.request,c));return r}).catch(()=>caches.match(e.request).then(r=>r||caches.match('./'))))});
