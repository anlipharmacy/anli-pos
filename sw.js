// 安麗藥局 POS 離線快取：有網路時一律抓最新版，斷網時用上次的版本
const CACHE='anli-pos';
const FILES=['./','index.html','fb.js','manifest.webmanifest','icon.svg','apple-touch-icon.png','icon-192.png','icon-512.png'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(CACHE).then(c=>c.addAll(FILES)).then(()=>self.skipWaiting()))});
self.addEventListener('activate',e=>{e.waitUntil(self.clients.claim())});
self.addEventListener('fetch',e=>{
  const u=new URL(e.request.url);
  if(e.request.method!=='GET')return;
  if(u.pathname.endsWith('version.json'))return; // 版本檢查永遠走網路
  const same=u.origin===location.origin;
  // 同網站的檔案一律向 GitHub 確認是否有新版（不用瀏覽器 10 分鐘的暫存），按「立即更新」才會馬上生效
  e.respondWith((same?fetch(u.href,{cache:'no-cache'}):fetch(e.request)).then(r=>{if(r.ok&&u.origin===location.origin){const cp=r.clone();caches.open(CACHE).then(c=>c.put(e.request,cp))}return r}).catch(()=>caches.match(e.request,{ignoreSearch:true}).then(r=>r||caches.match('index.html'))));
});
