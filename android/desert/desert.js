
/* ============ Desert Cult look — Android app only (appended to site.js at build) ============
   Eight-point-star logo in the top bar + slowly drifting stars and gold dust behind the page. */
(function(){
  function mark(){
    var b=document.querySelector('.brand'); if(!b||b.querySelector('.dcmark')) return;
    b.classList.add('dcb');
    var s='<svg class="dcmark" viewBox="0 0 100 100" aria-hidden="true"><g fill="none" stroke="currentColor" stroke-width="6" style="color:var(--dc-gold)">'+
      '<rect x="22" y="22" width="56" height="56"/><rect x="22" y="22" width="56" height="56" transform="rotate(45 50 50)"/></g>'+
      '<circle cx="50" cy="50" r="9" fill="var(--dc-gold)"/></svg>';
    b.insertAdjacentHTML('afterbegin',s);
    // drop the scroll emoji in front of the name, the star replaces it
    b.childNodes.forEach(function(n){ if(n.nodeType===3) n.textContent=n.textContent.replace(/\uD83D\uDCDC\s*/,''); });
  }
  function sky(){
    if(document.getElementById('dcCanvas')) return;
    var RM=matchMedia('(prefers-reduced-motion: reduce)').matches;
    var cv=document.createElement('canvas'); cv.id='dcCanvas'; cv.setAttribute('aria-hidden','true'); document.body.prepend(cv);
    var ctx=cv.getContext('2d'), DPR=Math.min(2,devicePixelRatio||1), W, H, stars=[], dust=[];
    function dark(){var t=document.documentElement.dataset.theme; return t?t==='dark':matchMedia('(prefers-color-scheme: dark)').matches}
    function resize(){
      W=cv.width=innerWidth*DPR; H=cv.height=innerHeight*DPR; cv.style.width=innerWidth+'px'; cv.style.height=innerHeight+'px';
      stars=Array.from({length:7},function(){return {x:Math.random()*W,y:Math.random()*H,r:(40+Math.random()*100)*DPR,a:Math.random()*6,s:(Math.random()-.5)*.002,vy:(Math.random()-.5)*.12}});
      dust=Array.from({length:50},function(){return {x:Math.random()*W,y:Math.random()*H,r:Math.random()*1.5*DPR+.3,v:Math.random()*.22+.05,t:Math.random()*6}});
      draw();
    }
    function star8(x,y,r,a){ctx.save();ctx.translate(x,y);ctx.rotate(a);for(var k=0;k<2;k++){ctx.rotate(Math.PI/4*k);ctx.strokeRect(-r/2,-r/2,r,r)}ctx.beginPath();ctx.arc(0,0,r*.72,0,Math.PI*2);ctx.stroke();ctx.restore()}
    function draw(){
      var d=dark(); ctx.clearRect(0,0,W,H); ctx.lineWidth=DPR; ctx.strokeStyle=d?'rgba(217,180,90,.08)':'rgba(160,115,30,.10)';
      stars.forEach(function(s){star8(s.x,s.y,s.r,s.a)});
      dust.forEach(function(p){ctx.fillStyle=d?'rgba(244,220,148,'+(.25+.25*Math.sin(p.t))+')':'rgba(170,120,30,'+(.18+.15*Math.sin(p.t))+')';ctx.beginPath();ctx.arc(p.x,p.y,p.r,0,Math.PI*2);ctx.fill()});
    }
    var last=0;
    function tick(ts){
      if(document.hidden){requestAnimationFrame(tick);return}
      if(ts-last>33){ last=ts;
        stars.forEach(function(s){s.a+=s.s;s.y+=s.vy;if(s.y<-s.r)s.y=H+s.r;if(s.y>H+s.r)s.y=-s.r});
        dust.forEach(function(p){p.y-=p.v*DPR;p.t+=.02;if(p.y<-4){p.y=H+4;p.x=Math.random()*W}});
        draw(); }
      requestAnimationFrame(tick);
    }
    addEventListener('resize',resize); resize(); if(!RM) requestAnimationFrame(tick);
    new MutationObserver(draw).observe(document.documentElement,{attributes:true,attributeFilter:['data-theme']});
  }
  function go(){mark();sky()}
  if(document.readyState==='loading') document.addEventListener('DOMContentLoaded',function(){setTimeout(go,0)}); else setTimeout(go,0);
  addEventListener('load',mark);
})();
