/* „დღეს“ გვერდის პერსონაჟი (ვექტორული, ნაწილებად აწყობილი):
   ითვლის 5 წმ → ამთქნარებს → თვლემს → იძინებს. აღვიძებს მხოლოდ მაუსი: შეხტება, ტელეფონი აუვარდება და დაიჭერს. */
(()=>{
const clamp=v=>v<0?0:v>1?1:v,sm=(a,b,v)=>{const t=clamp((v-a)/(b-a));return t*t*(3-2*t)},lerp=(a,b,t)=>a+(b-a)*t;
const curls=[[112,150,21],[108,124,22],[122,101,25],[146,86,26],[174,79,27],[203,83,26],[229,95,25],[248,117,23],[253,144,19],[128,128,23],[152,110,25],[181,103,26],[209,109,24],[231,130,22],[160,72,17],[195,65,18],[215,76,15]]
 .map(([x,y,r])=>`<circle cx="${x}" cy="${y}" r="${r}" fill="url(#mcH)"/><path d="M${x-r*.5} ${y}q${r*.1} ${-r*.55} ${r*.7} ${-r*.45}" fill="none" stroke="#f3a572" stroke-width="2.5" stroke-linecap="round" opacity=".55"/>`).join('');
const eye=(n,x)=>`<clipPath id="mcC${n}"><ellipse cx="${x}" cy="181" rx="15" ry="17"/></clipPath>
<g data-p="open${n}"><ellipse cx="${x}" cy="181" rx="15" ry="17" fill="#fffaf3"/><g clip-path="url(#mcC${n})"><g data-p="pup${n}"><circle cx="${x}" cy="183" r="9.5" fill="#6a3a22"/><circle cx="${x}" cy="183" r="5.5" fill="#241310"/><circle cx="${x+3.5}" cy="179" r="3.2" fill="#fff"/><circle cx="${x-3}" cy="186.5" r="1.5" fill="#fff"/></g><rect data-p="lid${n}" x="${x-18}" y="128" width="36" height="36" fill="#f4b394"/></g></g>
<path data-p="shut${n}" d="M${x-14} 182q14 12 28 0" fill="none" stroke="#5a2c20" stroke-width="4" stroke-linecap="round"/>`;
const hand=s=>`<g data-p="hand${s}"><g transform="scale(${s=='L'?1:-1} 1)"><ellipse cx="-3" cy="4" rx="17" ry="19" fill="url(#mcS)"/>${[-10,3,16].map(y=>`<rect x="-4" y="${y-6}" width="31" height="12" rx="6" fill="url(#mcS)" stroke="#d98466" stroke-width="1.2"/>`).join('')}</g></g>`;
const SVG=`<svg viewBox="0 0 360 440" preserveAspectRatio="xMidYMax meet" aria-hidden="true">
<defs>
<radialGradient id="mcS" cx=".38" cy=".32" r=".8"><stop offset="0" stop-color="#ffd2b8"/><stop offset=".65" stop-color="#f6b495"/><stop offset="1" stop-color="#e08e70"/></radialGradient>
<radialGradient id="mcH" cx=".35" cy=".3" r=".8"><stop offset="0" stop-color="#e5844a"/><stop offset=".6" stop-color="#bf5a29"/><stop offset="1" stop-color="#8e3a18"/></radialGradient>
<radialGradient id="mcW" cx=".42" cy=".25" r=".85"><stop offset="0" stop-color="#ffc545"/><stop offset=".65" stop-color="#efa01c"/><stop offset="1" stop-color="#c87a0c"/></radialGradient>
<linearGradient id="mcP" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#efe3d0"/><stop offset="1" stop-color="#c4ae8f"/></linearGradient>
<radialGradient id="mcG"><stop offset="0" stop-color="#cdeeff" stop-opacity=".9"/><stop offset="1" stop-color="#cdeeff" stop-opacity="0"/></radialGradient>
<radialGradient id="mcB" cx=".32" cy=".28" r=".75"><stop offset="0" stop-color="#fff" stop-opacity=".95"/><stop offset=".35" stop-color="#d9f1ff" stop-opacity=".35"/><stop offset="1" stop-color="#7cc3ec" stop-opacity=".75"/></radialGradient>
</defs>
<g data-p="body">
<path d="M180 262C126 262 96 292 88 346L76 446H284L272 346C264 292 234 262 180 262Z" fill="url(#mcW)"/>
<path d="M104 418h152M101 400q79 14 158 0" fill="none" stroke="#c87a0c" stroke-width="3" stroke-linecap="round" opacity=".35"/>
<rect x="163" y="232" width="34" height="44" rx="15" fill="#ee9f80"/>
<path d="M146 266q34 28 68 0" fill="none" stroke="#d8870f" stroke-width="15" stroke-linecap="round"/>
<g data-p="head">
<circle cx="99" cy="188" r="19" fill="url(#mcS)"/><circle cx="261" cy="188" r="19" fill="url(#mcS)"/><path d="M101 180q-10 7 0 17M259 180q10 7 0 17" fill="none" stroke="#d98466" stroke-width="3.5" stroke-linecap="round"/>
<path d="M180 90C128 90 102 126 102 178C102 232 136 262 180 262C224 262 258 232 258 178C258 126 232 90 180 90Z" fill="url(#mcS)"/>
<ellipse data-p="glow" cx="180" cy="248" rx="62" ry="38" fill="url(#mcG)"/>
<g fill="#f2776b" opacity=".38"><ellipse cx="130" cy="214" rx="15" ry="9"/><ellipse cx="230" cy="214" rx="15" ry="9"/></g>
${eye(1,148)}${eye(2,212)}
<g data-p="brows" fill="none" stroke="#a44a22" stroke-width="6" stroke-linecap="round"><path data-p="brow1" d="M134 149q13-8 27-2"/><path data-p="brow2" d="M199 147q14-6 27 2"/></g>
<g data-p="smile"><path d="M163 229q17 15 34 0" fill="none" stroke="#8d2f2a" stroke-width="4.5" stroke-linecap="round"/><path data-p="tongue" d="M184 236q2 12 11 8q5-4 1-12Z" fill="#ef7b78"/></g>
<g data-p="yawn"><ellipse cx="180" cy="236" rx="17" ry="21" fill="#4a1517"/><path d="M168 222q12-8 24 0l-3 6h-18Z" fill="#fff6e6"/><ellipse cx="180" cy="249" rx="11" ry="7" fill="#ef7b78"/></g>
<ellipse data-p="oo" cx="180" cy="234" rx="7" ry="8" fill="#6b2222"/>
<g fill="#fff" fill-opacity=".08" stroke="#3a2b27" stroke-width="6"><circle cx="148" cy="181" r="27"/><circle cx="212" cy="181" r="27"/></g>
<path d="M175 175q5-6 10 0M121 177l-18 3M239 177l18 3" fill="none" stroke="#3a2b27" stroke-width="6" stroke-linecap="round"/>
<path d="M134 168q6-9 15-10M198 168q6-9 15-10" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" opacity=".7"/>
<ellipse cx="180" cy="205" rx="13" ry="11" fill="#ee927a"/><ellipse cx="176" cy="201" rx="4.5" ry="3" fill="#ffd0bc"/>
<g data-p="hair">${curls}</g>
<circle data-p="bubble" r="20" fill="url(#mcB)" stroke="#7cc3ec" stroke-opacity=".6"/>
</g>
</g>
<g fill="none" stroke-linecap="round"><path data-p="rimL" stroke="#bd7208" stroke-width="46"/><path data-p="armL" stroke="#eb9d1c" stroke-width="40"/><path data-p="rimR" stroke="#bd7208" stroke-width="46"/><path data-p="armR" stroke="#eb9d1c" stroke-width="40"/><path data-p="hiL" stroke="#ffc545" stroke-width="12" opacity=".55"/><path data-p="hiR" stroke="#ffc545" stroke-width="12" opacity=".55"/></g>
<g data-p="phone"><rect x="-37" y="-58" width="74" height="116" rx="14" fill="url(#mcP)" stroke="#ab9373" stroke-width="2"/><rect x="-28" y="-49" width="19" height="34" rx="9" fill="#d3c0a2"/><circle cx="-18.5" cy="-40" r="6" fill="#2b2422"/><circle cx="-18.5" cy="-24" r="6" fill="#2b2422"/><circle cx="-20" cy="-42" r="1.8" fill="#fff"/><circle cx="0" cy="12" r="11" fill="#8c1c3a"/><text y="17" text-anchor="middle" font-size="14" font-weight="800" fill="#fff">₾</text></g>
${hand('L')}${hand('R')}
<g font-weight="800" text-anchor="middle">${['+25','×3','=','%','+8','₾'].map((t,i)=>`<g data-p="num${i}"><circle r="19" fill="#fff" stroke="#ead9de" stroke-width="2"/><text y="6" font-size="17" fill="${i%2?'#8c1c3a':'#1f8a4c'}">${t}</text></g>`).join('')}
${[0,1,2].map(i=>`<text data-p="z${i}" font-size="30" fill="#8c1c3a">z</text>`).join('')}<text data-p="bang" font-size="52" fill="#d1921c">!</text></g>
</svg>`;

const root=document.createElement('div');root.className='tdmr';root.innerHTML=SVG;
const P={};root.querySelectorAll('[data-p]').forEach(e=>P[e.dataset.p]=e);
const set=(n,k,v)=>P[n].setAttribute(k,v),op=(n,v)=>set(n,'opacity',+v.toFixed(3));
const tr=(n,x,y,a=0,sx=1,sy=sx)=>set(n,'transform',`translate(${x.toFixed(2)} ${y.toFixed(2)}) rotate(${a.toFixed(2)}) scale(${sx.toFixed(3)} ${sy.toFixed(3)})`);
const still=matchMedia('(prefers-reduced-motion:reduce)').matches;

/* ზამბარები: [საწყისი, სიხშირე, ჩაქრობა] */
const S={};
for(const[k,v,f,z]of[['ha',0,1.5,.65],['hx',0,1.5,.8],['hy',0,1.8,.6],['hair',0,2.4,.22],['lid',0,5,.9],['lx',0,6,.8],['ly',5,6,.8],['px',180,2.4,.7],['py',350,2.4,.65],['pa',0,2.4,.55],
 ['lhx',143,3,.75],['lhy',356,3,.7],['rhx',217,3,.75],['rhy',356,3,.7],['yawn',0,2,.9],['oo',0,3,.9],['brow',0,2.5,.6],['sq',0,3,.28],['jy',0,2.6,.38]])S[k]={x:v,v:0,t:v,f,z};

let state='count',t0=0,now=0,blink=1.5,breath=0,woke=-9,look=0,lookX=0;
const go=s=>{state=s;t0=now};
function wake(){if(state=='count')return;const deep=state!='yawn';woke=deep?now:-9;go('count');S.sq.v+=2.2;S.jy.v-=230;S.hair.v-=70;S.lid.x=0;S.lid.v=0}
for(const e of['pointerenter','pointermove','pointerdown'])root.addEventListener(e,wake);

function step(dt){
  now+=dt;const t=now-t0;
  if(state=='count'&&t>5)go('yawn');else if(state=='yawn'&&t>2.6)go('nod');else if(state=='nod'&&t>3.2)go('sleep');
  breath+=dt*(state=='sleep'?1.7:2.3);
  const T={ha:0,hx:0,hy:0,lid:0,lx:0,ly:5,px:180,py:350,pa:0,lhx:143,lhy:356,rhx:217,rhy:356,yawn:0,oo:0,brow:0,sq:0,jy:0};
  if(state=='count'){
    const w=now-woke,tap=Math.max(0,Math.sin(t*11)),side=Math.floor(t*11/6.283)%2,aha=sm(2.9,3.1,t)*(1-sm(3.7,3.9,t));
    look-=dt;if(look<0){look=.35+Math.random()*.5;lookX=(Math.random()-.5)*8}
    T.ha=2.5*Math.sin(t*1.8)-7*aha;T.hy=4-8*aha;T.hx=1.5*Math.sin(t*1.1);
    T.lx=lookX*(1-aha);T.ly=lerp(6,-6,aha);T.brow=lerp(1.5*Math.sin(t*2.7),-9,aha);
    T.py=350-3*tap;T.pa=(side?1:-1)*2.2*tap;
    T.lhy=356-(side?0:9*tap);T.rhy=356-(side?9*tap:0);
    if(aha>.5){T.rhx=262;T.rhy=268}
    /* გაღვიძებისას ტელეფონი ჰაერში ადის, ბრუნავს და ხელში უბრუნდება */
    if(w<.9){T.lhy=T.rhy=322;T.lhx=128;T.rhx=232;T.ly=-6;T.brow=-12}
  }else if(state=='yawn'){
    const o=sm(.1,.8,t)*(1-sm(1.9,2.5,t));
    T.yawn=o;T.lid=.96*o;T.ha=-9*o;T.hy=-10*o;T.brow=-7*o;T.sq=.045*o;
    if(t>.35&&t<2){T.rhx=205+3*Math.sin(t*9);T.rhy=246;T.px=163;T.pa=-9}
  }else if(state=='nod'){
    const d=t<1.5?sm(0,1.5,t):t<1.85?0:sm(1.85,3.2,t),jerk=t>=1.5&&t<1.85;
    T.lid=jerk?.05:lerp(.45,1,d);T.ha=13*d;T.hy=22*d;T.brow=jerk?-11:4*d;T.oo=jerk?1:0;
    T.py=350+30*d;T.pa=9*d;T.lhy=356+30*d;T.rhy=356+30*d;
  }else{
    const b=Math.sin(breath);
    T.lid=1;T.ha=15+2*b;T.hy=24+4*b;T.hx=4;T.brow=4;T.oo=.55+.3*b;T.sq=.012*b;
    T.py=389+3*b;T.pa=13;T.lhy=390+3*b;T.rhy=396+3*b;T.rhx=212;
  }
  for(const k in S){const s=S[k];if(k!='hair')s.t=T[k];const w=6.283*s.f;if(k=='hair')s.t=0;s.v+=(w*w*(s.t-s.x)-2*s.z*w*s.v)*dt;s.x+=s.v*dt}
  S.hair.v-=(S.ha.v*.9+S.hy.v*.25)*dt*14;
  blink-=dt;if(blink<-.14)blink=1.8+Math.random()*2.4;
}

function draw(){
  const v=k=>S[k].x,t=now-t0,w=now-woke,b=Math.sin(breath),sq=v('sq'),jy=Math.min(8,v('jy'));
  const by=jy-1.6*b;
  set('body','transform',`translate(180 ${440+jy}) scale(${(1-sq*.5).toFixed(4)} ${(1+sq+.006*b).toFixed(4)}) translate(-180 -440)`);
  tr('head',0,0);set('head','transform',`translate(${v('hx').toFixed(2)} ${v('hy').toFixed(2)}) rotate(${v('ha').toFixed(2)} 180 256)`);
  set('hair','transform',`rotate(${Math.max(-8,Math.min(8,v('hair'))).toFixed(2)} 180 160)`);
  const lid=clamp(Math.max(v('lid'),state=='count'&&blink<0?Math.sin(-blink/.14*Math.PI)*1.1:0));
  for(const n of[1,2]){set('lid'+n,'y',128+lid*36);op('open'+n,lid>.9?0:1);op('shut'+n,lid>.9?1:0);tr('pup'+n,v('lx'),v('ly'))}
  tr('brows',0,v('brow'));
  const y=clamp(v('yawn')),o=clamp(v('oo'));
  set('yawn','transform',`translate(180 232) scale(${(.45+.55*y).toFixed(3)} ${Math.max(.05,y).toFixed(3)}) translate(-180 -232)`);op('yawn',sm(.05,.25,y));
  set('oo','rx',7*o+.1);set('oo','ry',8*o+.1);op('oo',sm(.1,.3,o)*(1-y));
  op('smile',(1-sm(.05,.3,y))*(1-sm(.1,.3,o)));op('tongue',state=='count'&&t>.8&&t<2.6?1:0);
  op('glow',state=='count'?.28+.08*Math.sin(now*13):.1);

  const toss=w<.9?Math.sin(w/.9*Math.PI):0;
  const px=v('px'),py=v('py')+by-105*toss,pa=v('pa')+(w<.9?360*sm(.05,.85,w):0);
  tr('phone',px,py,pa);
  for(const[s,sx,ex,hk]of[['L',118,76,'lh'],['R',242,284,'rh']]){
    const hx=v(hk+'x'),hy=v(hk+'y')+by,ey=lerp(392,372,clamp((356-v(hk+'y'))/100))+by;
    const d=`M${sx} ${(305+by).toFixed(1)}Q${ex} ${ey.toFixed(1)} ${(hx+(s=='L'?-12:12)).toFixed(1)} ${(hy+10).toFixed(1)}`;
    set('rim'+s,'d',d);set('arm'+s,'d',d);set('hi'+s,'d',d);tr('hand'+s,hx,hy,(s=='L'?-1:1)*(8-(356-v(hk+'y'))*.25));
  }
  P.num0.parentNode.style.fontFamily='inherit';
  for(let i=0;i<6;i++){
    const q=t*.55-i/6,p=q-Math.floor(q),on=state=='count'&&q>0&&w>.9,side=i%2?1:-1;
    tr('num'+i,180+side*(62+70*sm(0,1,p))+6*Math.sin(p*9+i),338-215*p,side*10*Math.sin(p*5),sm(0,.18,p)*(.85+.2*p)+.01);
    op('num'+i,on?(1-sm(.7,1,p))*(1-sm(4.4,5,t)):0);
  }
  /* ბუშტი ცხვირთან: ჩასუნთქვაზე პატარავდება, ამოსუნთქვაზე იბერება */
  const sl=state=='sleep'?sm(.4,1.6,t):0,r=sl*(15-9*b);
  set('bubble','r',Math.max(.1,r));set('bubble','cx',191+r*.8);set('bubble','cy',212+r*.55);op('bubble',sl);
  for(let i=0;i<3;i++){const p=(t*.32+i/3)%1;tr('z'+i,262+58*p+8*Math.sin(p*8),150-105*p,10*Math.sin(p*6),.45+.8*p);op('z'+i,sl*Math.sin(p*Math.PI))}
  tr('bang',296,92,12,w<1.1?sm(0,.15,w)*(1.3-.3*sm(.15,.4,w))+.01:.01);op('bang',w<1.1?1-sm(.8,1.1,w):0);
}

let last=0;
function loop(ts){
  requestAnimationFrame(loop);
  const h=document.querySelector('.tdma');
  if(!h){last=0;return}
  if(root.parentNode!==h)h.appendChild(root);
  if(!h.offsetHeight){last=0;return}
  let dt=last?Math.min(.1,(ts-last)/1000):.016;last=ts;
  if(still){draw();return}
  for(;dt>1e-4;dt-=.012)step(Math.min(dt,.012));
  draw();
}
draw();requestAnimationFrame(loop);
window.TDM={state:()=>state};
})();
