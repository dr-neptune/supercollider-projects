import * as THREE from 'three';

const width = 1280, height = 720;
const canvas = document.querySelector('canvas');
const renderer = new THREE.WebGLRenderer({ canvas, antialias: false, preserveDrawingBuffer: true });
renderer.setSize(width, height, false);

function seededRandom(seed) {
  return () => {
    seed = (Math.imul(1664525, seed) + 1013904223) >>> 0;
    return seed / 4294967296;
  };
}

function carriageTexture() {
  const surface = document.createElement('canvas');
  surface.width = width;
  surface.height = height;
  const ctx = surface.getContext('2d');
  const random = seededRandom(116);
  // Slight perspective on the wooden jamb and the sill, in the passenger's focal plane.
  const pane = new Path2D('M 114 26 Q 79 27 75 68 L 51 590 Q 49 622 80 624 L 1259 651 Q 1288 650 1289 620 L 1310 40 Q 1311 15 1285 15 Z');
  const surround = new Path2D();
  surround.rect(0, 0, width, height);
  surround.addPath(pane);
  const wood = ctx.createLinearGradient(0, 0, 1280, 610);
  [[0,'#4f3434'],[.13,'#312a2a'],[.40,'#181e24'],[.78,'#382b2c'],[1,'#49302c']].forEach(([k,c]) => wood.addColorStop(k,c));
  ctx.save();
  ctx.clip(surround, 'evenodd');
  ctx.fillStyle = wood;
  ctx.fillRect(0,0,width,height);
  for (let i=0; i<5500; i++) {
    const x=random()*width, y=random()*height, l=3+random()**2*120;
    ctx.strokeStyle = random()<.58 ? 'rgba(244,172,123,.058)' : 'rgba(3,12,20,.16)';
    ctx.lineWidth = .4+random();
    ctx.beginPath(); ctx.moveTo(x,y); ctx.bezierCurveTo(x+l*.4,y+random()*2,x+l*.7,y-1,x+l,y+1); ctx.stroke();
  }
  ctx.restore();
  // Alternating rubber, painted metal, and a narrow edge that catches the sky.
  for (const [w,c] of [[21,'#221e22'],[15,'#64524a'],[11,'#333738'],[7,'#111c24'],[2,'#687075']]) {
    ctx.lineWidth=w; ctx.strokeStyle=c; ctx.stroke(pane);
  }
  function polygon(coords, fill) {
    ctx.beginPath(); ctx.moveTo(...coords[0]);
    coords.slice(1).forEach(p=>ctx.lineTo(...p)); ctx.closePath(); ctx.fillStyle=fill; ctx.fill();
  }
  const sill=ctx.createLinearGradient(700,635,697,690);
  [[0,'#8a6554'],[.22,'#634a40'],[.50,'#423738'],[.82,'#352e30'],[1,'#211f26']].forEach(([k,c])=>sill.addColorStop(k,c));
  polygon([[0,630],[1280,660],[1280,695],[0,662]],sill);
  ctx.save();
  ctx.transform(1,.024,0,1,0,634);
  for(let i=0;i<1200;i++){
    const x=random()*width,y=random()*26;
    ctx.fillStyle=random()>.5?'rgba(241,182,139,.11)':'rgba(25,18,24,.15)';
    ctx.fillRect(x,y,random()**3*80+.8,random()*.9+.25);
  }
  ctx.restore();
  // A recessed brass workplate and a sliding window catch.
  ctx.save(); ctx.translate(1024,645); ctx.rotate(.023);
  ctx.fillStyle='#171e24'; ctx.beginPath(); ctx.roundRect(-65,-2,130,13,5); ctx.fill();
  const metal=ctx.createLinearGradient(0,-10,0,10);
  [[0,'#c9b08a'],[.14,'#87735d'],[.34,'#b8a28c'],[.6,'#514843'],[1,'#302d2d']].forEach(([k,c])=>metal.addColorStop(k,c));
  ctx.fillStyle=metal; ctx.beginPath(); ctx.roundRect(-63,-4,126,12,5); ctx.fill();
  ctx.fillStyle='#353130';
  for (const x of [-53,53]) { ctx.beginPath(); ctx.arc(x,1,2.4,0,2*Math.PI); ctx.fill(); }
  ctx.beginPath(); ctx.roundRect(-21,-13,48,16,4); ctx.fillStyle=metal; ctx.fill(); ctx.restore();
  // Near corner of a woven seat, deliberately below the musical action.
  const seat=new Path2D('M -8 454 C 19 447 36 463 47 489 C 77 560 111 601 130 659 Q 142 695 146 725 L -8 725 Z');
  ctx.save(); ctx.clip(seat);
  const upholstery=ctx.createLinearGradient(0,540,110,520);
  [[0,'#201d2b'],[.52,'#49343d'],[.84,'#563e45'],[1,'#342c35']].forEach(([k,c])=>upholstery.addColorStop(k,c));
  ctx.fillStyle=upholstery; ctx.fillRect(0,445,155,280);
  for(let i=0;i<30000;i++){
    const x=random()*153,y=448+random()*274;
    ctx.fillStyle=random()>.48?'rgba(233,160,125,.14)':'rgba(7,14,20,.32)';
    ctx.fillRect(x,y,1.5,1);
  }
  ctx.lineWidth=6;ctx.strokeStyle='#977467';ctx.stroke(seat);
  ctx.lineWidth=3;ctx.strokeStyle='#513f42';ctx.stroke(seat);
  ctx.restore();
  return new THREE.CanvasTexture(surface);
}

const vertexShader = `
varying vec2 vUv;
void main() {
  vUv = uv;
  gl_Position = vec4(position.xy, 0.0, 1.0);
}`;

const fragmentShader = `
precision highp float;
uniform sampler2D valley, carriage;
uniform float t, lampX, reply, imageAspect, lastTime;
varying vec2 vUv;

float hash(vec2 p) {
  return fract(sin(mod(dot(p,vec2(127.1,311.7)),6.2831853))*43758.5453);
}
float squared(float x) { return x*x; }
float mask(float d, float blur) { return 1.0 - smoothstep(-blur,blur,d); }
// Sconce reflected in two sheets of glass. The silk shade has a rolled rim and vertical pleats.
vec3 sconce(vec2 p, vec2 center, float size) {
  vec2 q=(p-center)/size;
  float halfWidth=mix(30.,52.,clamp((q.y+33.)/63.,0.,1.));
  float top=-31.+2.5*pow(clamp(abs(q.x)/31.,0.,1.),2.);
  float bottom=32.-4.8*pow(clamp(abs(q.x)/51.,0.,1.),2.);
  float panel=mask(max(abs(q.x)-halfWidth,max(top-q.y,q.y-bottom)),1.3);
  float u=clamp(q.x/halfWidth,-1.,1.);
  float fold=.5+.5*cos(asin(u)*27.);
  float fabric=.80+.16*fold+.035*sin(q.y*2.5);
  float lit=(.65+.35*(1.-u*u))*(.78+.22*smoothstep(-30.,28.,q.y));
  vec3 shade=vec3(.97,.62,.30)*panel*fabric*lit;
  float rim=exp(-squared((q.y-bottom+1.4)/1.7))*mask(abs(q.x)-halfWidth,1.);
  float topRing=exp(-squared((q.y-top-1.)/1.7))*mask(abs(q.x)-halfWidth,1.);
  float stem=mask(abs(q.x-1.)-1.8,1.1)*smoothstep(29.,34.,q.y)*(1.-smoothstep(66.,71.,q.y));
  float ferrule=mask(length((q-vec2(1.,40.))/vec2(5.,6.))-1.,.16);
  float halo=exp(-dot(q/vec2(86.,74.),q/vec2(86.,74.))*1.45);
  return shade + vec3(1.,.67,.33)*(rim*.42+topRing*.19+ferrule*.32+stem*.31+halo*.17);
}
void main() {
  vec2 p=vec2(vUv.x*1280., (1.-vUv.y)*720.);
  float filmT=min(t,lastTime);
  float bounce=sin(4.9*filmT)*.65+sin(14.2*filmT)*.24;
  // The farther bank moves slowly, the wires and nearer bank travel faster.
  vec2 view=p/vec2(1280.,720.);
  float scale=.86;
  vec2 crop=vec2(scale,scale);
  crop.x*=min(1.,(1280./720.)/imageAspect);
  crop.y*=min(1.,imageAspect/(1280./720.));
  vec2 coord=(view-.5)*crop+.5;
  coord.x+=(filmT-4.15)*.012 + .002*pow(view.y,3.)*filmT;
  coord.y+=bounce*.0008;
  vec3 col=texture2D(valley,vec2(coord.x,1.-coord.y)).rgb;
  col=mix(col*vec3(.89,.94,1.01),vec3(.12,.18,.24),.055);
  // A few reeds and telegraph wires skim the lower pane, with their own travelling perspective.
  float world=p.x+filmT*172.;
  float wireY=486.+23.*sin(world*.0027)+bounce;
  col=mix(col,vec3(.095,.14,.17),.27*exp(-squared((p.y-wireY)/1.05)));
  float worldPole=mod(world+180.,1580.)-790.;
  float pole=mask(abs(worldPole+(p.y-480.)*.045)-4.4,1.8)*smoothstep(458.,462.,p.y);
  col=mix(col,vec3(.13,.15,.17),pole*.73);
  vec2 grassCell=vec2(floor(world/12.),.5);
  float grassH=17.+hash(grassCell)*58.+14.*sin(world*.009);
  float grassBase=638.+14.*sin(world*.017);
  float bladeP=clamp((grassBase-p.y)/grassH,0.,1.);
  float blade=mask(abs(mod(world+bladeP*10.,12.)-6.)-(1.35-bladeP),1.)*
    smoothstep(grassBase-grassH,grassBase-grassH+6.,p.y);
  col=mix(col,vec3(.075,.13,.15),.55*blade);
  // A thin glass wash and small stationary flecks catch only the light near the reflection.
  col+=vec3(.017,.027,.042)*exp(-squared((p.x-.15*p.y-346.)/139.));
  vec2 at=vec2(lampX,215.+bounce*1.5+sin(filmT*.75)*3.);
  vec3 glow=sconce(p,at,1.12)*.84+sconce(p,at+vec2(9.,3.),1.12)*.12;
  vec2 echo=at+vec2(196.,32.);
  glow+=reply*(sconce(p,echo,.83)*.94+sconce(p,echo+vec2(7.,2.),.83)*.10)*vec3(1.,.94,.80);
  col=1.-(1.-col)*exp(-1.58*glow);
  vec2 cell=floor(p/13.);
  vec2 speck=fract(p/13.)-vec2(hash(cell),hash(cell+23.));
  float fleck=mask(length(speck*vec2(13.,9.))-.55,.45)*step(.78,hash(cell+3.));
  col+=fleck*(.021+.105*glow);
  col*=1.-.22*clamp(dot((view-.5)*1.45,(view-.5)*1.45),0.,1.);
  vec4 frame=texture2D(carriage,vUv);
  col=mix(col,frame.rgb,frame.a);
  col+=(hash(floor(p)+floor(t*24.)*vec2(1.,.13))-.5)*.012;
  gl_FragColor=vec4(col,1.);
}`;

const valley = await new THREE.TextureLoader().loadAsync('./valley.jpg');
const scene = new THREE.Scene();
const camera = new THREE.Camera();
const beatSeconds = 60/116;
const clipSeconds = 16*beatSeconds;
// Beats 107 and 108 in the printed performance, relative to the cut at beat 96.
const reverseAt=11*beatSeconds, pianoAt=12*beatSeconds, pianoOff=14*beatSeconds;
const uniforms = {
  valley: {value:valley}, carriage:{value:carriageTexture()},
  imageAspect:{value:valley.image.width/valley.image.height}, lastTime:{value:clipSeconds},
  t:{value:0}, lampX:{value:0}, reply:{value:0}
};
scene.add(new THREE.Mesh(new THREE.PlaneGeometry(2,2),
  new THREE.ShaderMaterial({uniforms,vertexShader,fragmentShader,depthTest:false,depthWrite:false})));

function smooth(x) { x=Math.max(0,Math.min(1,x)); return x*x*(3-2*x); }

function drawFrame(timeSeconds) {
  const t=Math.min(clipSeconds,Math.max(0,timeSeconds));
  const reverse=smooth((t-reverseAt)/(pianoAt-reverseAt));
  const catchUp=smooth((t-pianoAt)/(clipSeconds-pianoAt));
  const x=395+36*t-111*reverse+21*catchUp;
  const sincePiano=Math.max(0,t-pianoAt);
  const answer=smooth(sincePiano/.085)*Math.exp(-sincePiano*.64)*
    Math.exp(-Math.max(0,t-pianoOff)*3.5);
  uniforms.t.value=t;
  uniforms.lampX.value=x;
  uniforms.reply.value=answer;
  renderer.render(scene,camera);
  return {time:t,lampX:x,reply:answer};
}
window.drawFrame=drawFrame;
drawFrame(0);
if (!new URLSearchParams(location.search).has('capture')) {
  const start=performance.now();
  renderer.setAnimationLoop(now=>drawFrame(((now-start)/1000)%clipSeconds));
}
