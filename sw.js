/* Page disponible sans Internet : le réseau d'abord, la copie gardée en secours */
const BOITE="dauphin-v1";
self.addEventListener("install",()=>self.skipWaiting());
self.addEventListener("fetch",e=>{
const r=e.request;
if(r.method!=="GET"||!(r.mode==="navigate"||r.url.includes("supabase-js")))return;
e.respondWith(fetch(r).then(x=>{if(x.ok){const c=x.clone();caches.open(BOITE).then(b=>b.put(r,c))}return x})
.catch(()=>caches.match(r,{ignoreSearch:true}).then(x=>x||(r.mode==="navigate"?caches.match("./"):undefined)).then(x=>x||Response.error())));
});
