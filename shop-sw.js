/* Rutab shop PWA service worker — build 20261218-final5.
   Scope: /rutab-dry-fruits/ (shop). Admin app uses its own sw.js with narrow scope. */
var CACHE='rutab-shop-20261218-final5';
var ASSETS=['manifest.json','icon-192.png','icon-512.png'];
self.addEventListener('install',function(e){
  self.skipWaiting();
  e.waitUntil(caches.open(CACHE).then(function(c){return c.addAll(ASSETS)}).catch(function(){}));
});
self.addEventListener('activate',function(e){
  e.waitUntil(caches.keys().then(function(ks){
    return Promise.all(ks.filter(function(k){return k.indexOf('rutab-shop-')===0&&k!==CACHE}).map(function(k){return caches.delete(k)}));
  }).then(function(){return self.clients.claim()}));
});
self.addEventListener('fetch',function(e){
  if(e.request.method!=='GET')return;
  var u;
  try{u=new URL(e.request.url)}catch(err){return}
  if(u.origin!==self.location.origin)return;
  /* never handle the Admin app — it has its own service worker */
  if(/\/admin\.html$/.test(u.pathname)||/\/admin-manifest\.json$/.test(u.pathname)||/\/admin-icon-/.test(u.pathname))return;
  if(e.request.mode==='navigate'||/\.html$/.test(u.pathname)||u.pathname.endsWith('/rutab-dry-fruits/')){
    /* network-first HTML so updates apply immediately; cache fallback offline */
    e.respondWith(fetch(e.request).then(function(r){
      if(r&&r.ok){var c=r.clone();caches.open(CACHE).then(function(cc){cc.put(e.request,c)})}
      return r;
    }).catch(function(){return caches.match(e.request).then(function(m){return m||caches.match('./')})}));
    return;
  }
  if(ASSETS.some(function(a){return u.pathname.endsWith('/'+a)})){
    e.respondWith(caches.match(e.request).then(function(m){
      return m||fetch(e.request).then(function(r){
        if(r&&r.ok){var c=r.clone();caches.open(CACHE).then(function(cc){cc.put(e.request,c)})}
        return r;
      });
    }));
  }
});
