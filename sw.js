const V="ft-v3",SHELL=["./","index.html","config.js","manifest.webmanifest","icon-180.png","icon-192.png","icon-512.png"];
self.addEventListener("install",e=>{e.waitUntil(caches.open(V).then(c=>c.addAll(SHELL)).then(()=>self.skipWaiting()))});
self.addEventListener("activate",e=>{e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==V).map(x=>caches.delete(x)))).then(()=>self.clients.claim()))});
self.addEventListener("fetch",e=>{const r=e.request,u=new URL(r.url);
if(r.method!=="GET"||u.hostname.endsWith("supabase.co"))return;
e.respondWith(caches.open(V).then(async c=>{const m=await c.match(r);
const f=fetch(r).then(n=>{if(n&&(n.ok||n.type==="opaque"))c.put(r,n.clone());return n}).catch(()=>m||(r.mode==="navigate"?c.match("index.html"):Response.error()));
return m||f}))});
