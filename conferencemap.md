---
layout: default
title: Conference Map
permalink: /conferencemap/
---
<style>
#atlas{max-width:1170px;margin:2rem auto;padding:0 4%;color:#18334a;font:16px/1.45 system-ui,sans-serif}
#atlas *{box-sizing:border-box}
#atlas header,#atlas .bar{display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap}
#atlas h1{font-size:clamp(25px,3vw,36px);letter-spacing:-.04em;margin:0}
#atlas button,#atlas select{font:inherit;font-size:14px;color:inherit;background:white;border:1px solid #c9d9df;border-radius:8px;padding:8px 12px;cursor:pointer;width:auto;margin:0}
#atlas button:hover,#atlas button[aria-pressed=true]{background:#e2f5f0;color:#006558}
#atlas .stats{display:grid;grid-template-columns:repeat(4,1fr);margin:22px 0;border-block:1px solid #dce5eb;padding:15px 0;color:#52687a;font-size:14px}
#atlas .stats div{padding-left:14px;border-left:3px solid #1c9787}
#atlas strong{display:block;color:#193952;font-size:30px;line-height:1.2;font-variant-numeric:tabular-nums}
#atlas .grid{display:grid;grid-template-columns:minmax(0,1.8fr) minmax(290px,1fr);gap:24px}
#atlas .stage{position:relative;background:#f3f8fa;border-radius:18px;overflow:hidden;height:clamp(435px,62vh,620px)}
#sphere{position:absolute;inset:0 0 56px}
#sphere canvas{display:block}
#atlas .bar{position:absolute;bottom:14px;left:16px;right:16px;font-size:13px}
#atlas .key:before{content:"";display:inline-block;background:#128d81;width:10px;height:10px;border-radius:50%;margin-right:7px}
#atlas h2{font-size:19px;margin:0 0 10px;padding:0;border:0}
#atlas .list{max-height:clamp(390px,56vh,570px);overflow:auto}
#atlas .row{padding:10px 4px;border-top:1px solid #dde7ea}
#atlas .row.active{background:#effaf7}
#atlas .row button{background:transparent;text-align:left;border:none;padding:2px 0;font-weight:650;font-size:16px}
#atlas .row button:hover{text-decoration:underline}
#atlas small{font-size:13px;font-weight:400;color:#536a7a}
#atlas a{display:flex;justify-content:space-between;gap:8px;color:#007467;font-size:14px;padding:4px 0;text-decoration:none}
#atlas a:hover{text-decoration:underline}
#atlas .scene-tooltip{color:white;background:#14374c;border-radius:7px;padding:6px 10px;font:14px system-ui}
#atlas .atlas-status:empty,#atlas .scene-tooltip:empty,#cm-mini .scene-tooltip:empty{display:none!important}
#atlas .atlas-status{position:absolute;inset:40% 10% auto;text-align:center;pointer-events:none}
@media(max-width:760px){#atlas .grid{grid-template-columns:1fr}#atlas .stage{height:clamp(340px,100vw,470px)}#atlas .stats{grid-template-columns:1fr 1fr;gap:16px}#atlas .list{max-height:none}#atlas .bar{left:10px;right:10px}}
</style>

<main id="atlas">
<header><h1>Conference Map</h1><select aria-label="Filter by year" id="ay"><option value="">All years</option></select></header>
<div class="stats" aria-live="polite">
<div><strong></strong>Host countries</div>
<div><strong></strong>Cities</div>
<div><strong></strong>Conferences</div>
<div><strong></strong>Research visits</div>
</div>
<div class="grid">
<div class="stage">
<div id="sphere"></div>
<div class="atlas-status" role="status">Loading globe…</div>
<div class="bar"><span class="key">Host countries</span><button id="spin" disabled>Pause rotation</button></div>
</div>
<section><h2>Explore by city</h2><div class="list"></div></section>
</div>
</main>

<script>
(function(){
const root=document.querySelector('#atlas'), q=s=>root.querySelector(s);
const mount=q('#sphere'), year=q('#ay'), spin=q('#spin'), list=q('.list');
const events=[
{% for c in site.data.conferences %}
{place:{{ c.place | jsonify }},name:{{ c.name | jsonify }},year:{{ c.year | jsonify }},lat:{{ c.lat | jsonify }},lng:{{ c.lng | jsonify }},url:{{ c.url | relative_url | jsonify }},type:{{ c.type | jsonify }}},
{% endfor %}
].sort((a,b)=>b.year-a.year);
for(const y of new Set(events.map(e=>e.year))) year.add(new Option(y,y));
const reduced=matchMedia('(prefers-reduced-motion: reduce)').matches;
let globe, cities, countries, features=[], rotating=!reduced;
function rotate(on){
 rotating=on;
 spin.textContent=on?'Pause rotation':'Start rotation';
 if(globe) globe.controls().autoRotate=on;
}
function focusCity(city,fromMap){
 rotate(false);
 for(const d of cities){
 d.row.classList.toggle('active',d===city);
 d.row.firstChild.setAttribute('aria-pressed',String(d===city));
 }
 if(globe) globe.pointOfView({lat:city.lat,lng:city.lng,altitude:1.05},reduced?0:750);
 if(fromMap) city.row.scrollIntoView({block:'nearest',behavior:reduced?'auto':'smooth'});
}
const night=()=>document.documentElement.dataset.theme==='dark';
window.addEventListener('site-theme',paint);
function paint(){
 if(!globe)return;
 globe.backgroundColor(night()?'#172433':'#f3f8fa');
 globe.globeMaterial().color.set(night()?'#123e60':'#24567c');
 globe.atmosphereColor(night()?'#47b9d1':'#91cae6');
 globe.polygonStrokeColor(()=>night()?'#91b0bf':'#f5ffff');
 globe.pointsData(cities).polygonCapColor(f=>countries.has(f.properties.name)?(night()?'#46dbc1':'#12988a'):(night()?'#51788a':'#b2c9cc'));
}
function update(){
 const selected=events.filter(e=>!year.value||String(e.year)===year.value);
 const groups=new Map();
 countries=new Set();
 for(const e of selected){
 const parts=e.place.split(',').map(p=>p.trim()), country=parts.pop();
 countries.add(country);
 if(!groups.has(e.place)) groups.set(e.place,{lat:e.lat,lng:e.lng,city:parts.join(', '),country,items:[]});
 groups.get(e.place).items.push(e);
 }
 cities=Array.from(groups.values());
 const visits=selected.filter(e=>e.type==='visit'||/^Visiting Research/i.test(e.name)).length;
 const totals=[countries.size,cities.length,selected.length-visits,visits];
 root.querySelectorAll('strong').forEach((el,i)=>el.textContent=totals[i]);
 list.replaceChildren();
 for(const city of cities){
 const row=city.row=document.createElement('div'), button=document.createElement('button'), country=document.createElement('small');
 row.className='row';
 button.textContent=city.city;
 country.textContent=', '+city.country;
 button.append(country);
 button.onclick=()=>focusCity(city,false);
 row.append(button);
 for(const e of city.items){
 const link=document.createElement('a'), date=document.createElement('small');
 link.href=e.url;
 link.textContent=e.name;
 date.textContent=e.year+' ↗';
 link.append(date);
 row.append(link);
 }
 list.append(row);
 }
 list.scrollTop=0;
 paint();
 if(globe && cities.length){
 const d=cities[0];
 globe.pointOfView(year.value?{lat:d.lat,lng:d.lng,altitude:2.1}:{lat:26,lng:-12,altitude:2.1},reduced?0:650);
 }
}
year.onchange=update;
spin.onclick=()=>rotate(!rotating);
update();
rotate(rotating);
function load(url){
 return new Promise((ok,fail)=>{
 const s=document.createElement('script');
 s.src=url;s.onload=ok;s.onerror=fail;document.head.append(s);
 });
}
async function init(){
 try{
 const [,,world]=await Promise.all([
 load('https://unpkg.com/globe.gl@2.29.1').catch(()=>load('https://cdn.jsdelivr.net/npm/globe.gl@2.29.1')),
 load('https://cdn.jsdelivr.net/npm/topojson-client@3').catch(()=>load('https://unpkg.com/topojson-client@3')),
 fetch('https://cdn.jsdelivr.net/npm/world-atlas@2/countries-110m.json').then(r=>r.json()).catch(()=>fetch('https://unpkg.com/world-atlas@2/countries-110m.json').then(r=>r.json()))
 ]);
 features=topojson.feature(world,world.objects.countries).features;
 globe=Globe({animateIn:false})(mount).backgroundColor('#f3f8fa')
 .atmosphereColor('#91cae6').atmosphereAltitude(.12)
 .polygonsTransitionDuration(0).polygonAltitude(.006).polygonSideColor(()=> '#789aaa')
 .polygonStrokeColor(()=> '#f5ffff').polygonsData(features)
 .pointsTransitionDuration(0).pointAltitude(.024).pointRadius(d=>d.items.length>1?.77:.52)
 .pointColor(()=> '#ff693d').pointLabel(d=>d.city+' · '+d.items.map(e=>e.name).join(' / '))
 .onPointClick(d=>focusCity(d,true));
 globe.globeMaterial().color.set('#24567c');
 globe.renderer().setPixelRatio(Math.min(devicePixelRatio,1.6));
 const controls=globe.controls();
 Object.assign(controls,{enablePan:false,minDistance:130,maxDistance:470,autoRotateSpeed:.42});
 controls.addEventListener('start',()=>rotate(false));
 function resize(){
 const w=mount.clientWidth,h=mount.clientHeight;
 globe.width(w).height(h);
 const camera=globe.camera();
 camera.fov=2*Math.atan(Math.tan(Math.PI/8)*Math.max(1,h/w))*180/Math.PI;
 camera.updateProjectionMatrix();
 }
 new ResizeObserver(resize).observe(mount);
 resize();
 globe.pointOfView({lat:26,lng:-12,altitude:2.1});
 paint();
 rotate(rotating);
 spin.disabled=false;
 q('.atlas-status').textContent='';
 new IntersectionObserver(([entry])=>entry.isIntersecting?globe.resumeAnimation():globe.pauseAnimation()).observe(mount);
 }catch(error){
 console.warn(error);
 globe=null;
 q('.atlas-status').textContent='Globe unavailable. Explore the events by city instead.';
 }
}
init();
})();
</script>
