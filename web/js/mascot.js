/* „დღეს“ გვერდის პერსონაჟი: ითვლის → ამთქნარებს → თვლემს → ანგარიშს თავს ანებებს და იძინებს; აღვიძებს მხოლოდ მაუსი.
   ერთი სურათი WebGL-ის ბადეზე (თავი, ხელები და სუნთქვა რბილად იღუნება), 3 გამომეტყველება ერთმანეთში გადადის. */
(()=>{
const me=document.currentScript,BASE=me.dataset.base||'',W=468,H=881,NX=36,NY=68;
const clamp=v=>v<0?0:v>1?1:v,sm=(a,b,v)=>{const t=clamp((v-a)/(b-a));return t*t*(3-2*t)};
const el=(c,p,t)=>{const e=document.createElement('div');e.className=c;if(t)e.textContent=t;p.appendChild(e);return e};
const root=document.createElement('div');root.className='tdmr';
const cv=document.createElement('canvas');root.appendChild(cv);
const bub=el('tdmbub',root),bang=el('tdmbang',root,'!');
const calc=['+25₾','×2','=','%'].map(t=>el('tdmcalc',root,t)),zz=[0,1,2].map(()=>el('tdmz',root,'z'));

/* ---------- WebGL ---------- */
const gl=cv.getContext('webgl',{premultipliedAlpha:true,antialias:true});
const still=matchMedia('(prefers-reduced-motion:reduce)').matches;
let pos,mix,ready=0;
const V=new Float32Array((NX+1)*(NY+1)*2),P=new Float32Array(V.length);
function fallback(){cv.remove();const i=new Image();i.src=BASE+'mascot-awake-v2.webp';i.alt='';root.prepend(i)}
function init(){
  const sh=(t,s)=>{const o=gl.createShader(t);gl.shaderSource(o,s);gl.compileShader(o);return o};
  const pr=gl.createProgram();
  gl.attachShader(pr,sh(gl.VERTEX_SHADER,'attribute vec2 p,u;varying vec2 v;void main(){v=u;gl_Position=vec4(p.x/'+W+'.*2.-1.,1.-p.y/'+H+'.*2.,0,1);}'));
  gl.attachShader(pr,sh(gl.FRAGMENT_SHADER,'precision mediump float;varying vec2 v;uniform sampler2D a,s,y;uniform vec3 m;void main(){gl_FragColor=texture2D(a,v)*m.x+texture2D(s,v)*m.y+texture2D(y,v)*m.z;}'));
  gl.linkProgram(pr);gl.useProgram(pr);
  const U=[],I=[];
  for(let j=0,k=0;j<=NY;j++)for(let i=0;i<=NX;i++,k+=2){V[k]=i/NX*W;V[k+1]=j/NY*H;U.push(i/NX,j/NY)}
  for(let j=0;j<NY;j++)for(let i=0;i<NX;i++){const a=j*(NX+1)+i,b=a+NX+1;I.push(a,a+1,b,a+1,b+1,b)}
  const buf=(n,d,use)=>{const b=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,b);gl.bufferData(gl.ARRAY_BUFFER,d,use);const l=gl.getAttribLocation(pr,n);gl.enableVertexAttribArray(l);gl.vertexAttribPointer(l,2,gl.FLOAT,false,0,0);return b};
  buf('u',new Float32Array(U),gl.STATIC_DRAW);pos=buf('p',V,gl.DYNAMIC_DRAW);
  gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,gl.createBuffer());gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,new Uint16Array(I),gl.STATIC_DRAW);
  gl.count=I.length;mix=gl.getUniformLocation(pr,'m');gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL,true);
  ['awake','sleep','yawn'].forEach((n,u)=>{const img=new Image();img.onload=()=>{gl.activeTexture(gl.TEXTURE0+u);gl.bindTexture(gl.TEXTURE_2D,gl.createTexture());
    gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,img);
    for(const[k,v]of[[gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE],[gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE],[gl.TEXTURE_MIN_FILTER,gl.LINEAR]])gl.texParameteri(gl.TEXTURE_2D,k,v);
    gl.uniform1i(gl.getUniformLocation(pr,'asy'[u]),u);ready++};img.src=BASE+'mascot-'+n+'-v2.webp'});
}
if(gl&&!still)init();else fallback();

/* ---------- მოძრაობა: ზამბარები, რომ არაფერი „ხტებოდეს“ ---------- */
const S={};['ha','hx','hy','px','py','pa','sq','ma','ms','my'].forEach(k=>S[k]={x:k=='ma'?1:0,v:0});
const spring=(k,to,f,z,dt)=>{const s=S[k],w=6.283*f;s.v+=(w*w*(to-s.x)-2*z*w*s.v)*dt;s.x+=s.v*dt;return s.x};
let state='work',t0=0,now=0,blink=2,breath=0,woke=-9;
const go=s=>{state=s;t0=now};
function wake(){if(state=='work')return;woke=now;S.sq.v+=1.9;S.ha.v-=1.6;S.hy.v-=150;go('work')}
root.addEventListener('pointerenter',wake);root.addEventListener('pointermove',wake);root.addEventListener('pointerdown',wake);

function step(dt){
  now+=dt;const t=now-t0;
  if(state=='work'&&t>5)go('yawn');else if(state=='yawn'&&t>2.4)go('doze');else if(state=='doze'&&t>3)go('sleep');
  const T={ha:0,hx:0,hy:0,px:0,py:0,pa:0,sq:0},F={ha:[1.5,.62],hx:[1.5,.8],hy:[1.7,.6],px:[3,.7],py:[3.2,.55],pa:[2.6,.6],sq:[2.8,.32]};
  let face='ma';
  breath+=dt*(state=='sleep'?1.55:2.2);
  if(state=='work'){
    /* კითხულობს ეკრანს, ცერით აკაკუნებს, ხანდახან „აჰა!“ თავის დაქნევით */
    const beat=(t*2.6)%1,tap=Math.sin(Math.min(1,beat*3)*Math.PI),aha=sm(3,3.3,t)*(1-sm(3.7,4.1,t));
    T.ha=.028*Math.sin(t*1.7)+.016*Math.sin(t*3.9)+.035-.09*aha;T.hx=3*Math.sin(t*1.1);T.hy=2.5*tap-5*aha;
    T.py=3.5*tap-9*aha;T.px=1.2*Math.sin(t*5.3);T.pa=.016*tap*(Math.floor(t*2.6)%2?1:-1);
  }else if(state=='yawn'){
    const o=sm(.15,.8,t)*(1-sm(1.75,2.25,t));
    T.ha=-.13*o;T.hy=-9*o;T.hx=-5*o;T.sq=.035*o;T.py=22*o;T.pa=.05*o;
    face=t>.3&&t<2.05?'my':'ms';F.ha=[.9,.75];
  }else if(state=='doze'){
    /* თავი ნელა ეშვება, უცებ წამოსწევს, და ისევ ეშვება */
    const d=t<1.5?sm(0,1.5,t):t<1.75?.05:.1+.9*sm(1.75,3,t);
    T.ha=.38*d;T.hy=20*d;T.hx=6*d;T.py=48*d;T.pa=.12*d;
    face=t>1.5&&t<1.95?'ma':'ms';if(t>1.5&&t<1.75){F.ha=[3,.4];F.hy=[3,.4]}
  }else{
    const b=Math.sin(breath);
    T.ha=.43+.03*b;T.hy=22+3*b;T.hx=6;T.py=58+2*b;T.pa=.15;face='ms';F.ha=[.8,.9];F.hy=[.9,.9];
  }
  for(const k in T)spring(k,T[k],F[k][0],F[k][1],dt);
  blink-=dt;if(blink<-.13)blink=2+Math.random()*2.5;
  const want={ma:0,ms:0,my:0};want[state=='work'&&blink<0?'ms':face]=1;
  const a=1-Math.exp(-dt*(face=='my'||S.my.x>.1?11:28));for(const k in want)S[k].x+=(want[k]-S[k].x)*a;
}

/* ბადის ერთი წერტილის ახალი ადგილი */
function warp(x,y,out,k){
  const b=Math.sin(breath),up=sm(H,H-300,y),sq=S.sq.x;
  let X=x,Y=y;
  const head=(1-sm(392,452,y))*(1-sm(298,322,x)*sm(380,402,y));
  if(head>0){
    const a=S.ha.x*head,c=Math.cos(a),s=Math.sin(a),dx=x-244,dy=y-420;
    X+=(dx*c-dy*s-dx)+S.hx.x*head;Y+=(dx*s+dy*c-dy)+S.hy.x*head;
  }
  const hand=sm(205,262,x)*(1-sm(432,466,x))*sm(386,410,y)*(1-sm(600,690,y));
  if(hand>0){
    const a=S.pa.x*hand,c=Math.cos(a),s=Math.sin(a),dx=x-290,dy=y-590;
    X+=(dx*c-dy*s-dx)+S.px.x*hand;Y+=(dx*s+dy*c-dy)+S.py.x*hand;
  }
  X+=(X-234)*(.007*b-sq*.45)*up;Y-=(H-y)*(.0055*b+sq*.6);
  out[k]=X;out[k+1]=Y;
}

const pt=new Float32Array(2);
const place=(e,x,y,o,s)=>{e.style.left=x/W*100+'%';e.style.top=y/H*100+'%';e.style.opacity=o;e.style.transform='translate(-50%,-50%) scale('+s+')'};
function draw(){
  if(ready==3){
    const r=Math.min(2,devicePixelRatio||1),w=Math.round(cv.clientWidth*r),h=Math.round(cv.clientHeight*r);
    if(cv.width!=w||cv.height!=h){cv.width=w;cv.height=h;gl.viewport(0,0,w,h)}
    for(let k=0;k<V.length;k+=2)warp(V[k],V[k+1],P,k);
    gl.bindBuffer(gl.ARRAY_BUFFER,pos);gl.bufferSubData(gl.ARRAY_BUFFER,0,P);
    const n=S.ma.x+S.ms.x+S.my.x;gl.uniform3f(mix,S.ma.x/n,S.ms.x/n,S.my.x/n);
    gl.drawElements(gl.TRIANGLES,gl.count,gl.UNSIGNED_SHORT,0);
  }
  const t=now-t0,u=root.clientHeight/420;
  root.style.setProperty('--u',u);
  calc.forEach((e,i)=>{const p=(t*.62+i/4)%1,on=state=='work'&&t*.62+i/4>=1;place(e,360+(i%2?55:5)+12*Math.sin(p*6),440-190*p,on?Math.sin(p*Math.PI)*(1-sm(4.5,5,t)):0,.7+.45*sm(0,.3,p))});
  /* ცხვირის ბუშტი სუნთქვასთან ერთად იბერება */
  warp(292,252,pt,0);
  const sl=state=='sleep'?sm(.3,1.4,t):0,bs=sl*(.55-.45*Math.sin(breath));
  place(bub,pt[0]+30*bs,pt[1]+24*bs,sl*.95,.15+bs);
  zz.forEach((e,i)=>{const p=(t*.36+i/3)%1;place(e,330+90*p+9*Math.sin(p*8),170-135*p,sl*Math.sin(p*Math.PI),.5+.8*p)});
  const w=now-woke;place(bang,390,90,w<1.1?1-sm(.7,1.1,w):0,w<1.1?sm(0,.18,w)*(1.25-.25*sm(.18,.4,w)):0);
}

let last=0;
function loop(ts){
  requestAnimationFrame(loop);
  const h=document.querySelector('.tdma');
  if(!h){last=0;return}
  if(root.parentNode!==h)h.appendChild(root);
  if(!h.offsetHeight||still){last=0;return}
  let dt=last?Math.min(.1,(ts-last)/1000):.016;last=ts;
  for(;dt>0;dt-=.016)step(Math.min(dt,.016));
  draw();
}
requestAnimationFrame(loop);
window.TDM={state:()=>state};
})();
