import * as THREE from 'three';

// The dungeon look uses 10×10 blocks in the 720p export.
const dungeonLook = new URLSearchParams(location.search).get('look') === 'dungeon';
const canvas = document.querySelector('canvas');
const renderer = new THREE.WebGLRenderer({ canvas, antialias: false, preserveDrawingBuffer: true });
renderer.setSize(dungeonLook ? 128 : 320, dungeonLook ? 72 : 180, false);

const road = await new THREE.TextureLoader().loadAsync('./road.png');
road.minFilter = THREE.NearestFilter;
road.magFilter = THREE.NearestFilter;
road.generateMipmaps = false;

const beatSeconds = 60 / 116;
const passageSeconds = 16 * beatSeconds;
const reverseAt = 11 * beatSeconds;
const pianoAt = 12 * beatSeconds;
const pianoOff = 14 * beatSeconds;

const uniforms = {
  road: { value: road },
  dungeonLook: { value: dungeonLook },
  time: { value: 0 },
  lightPosition: { value: new THREE.Vector2() },
  pianoBloom: { value: 0 },
  reversal: { value: 0 }
};

const vertexShader = `
varying vec2 uvPosition;
void main() {
  uvPosition = uv;
  gl_Position = vec4(position.xy, 0.0, 1.0);
}`;

const fragmentShader = `
precision highp float;
varying vec2 uvPosition;
uniform sampler2D road;
uniform bool dungeonLook;
uniform float time, pianoBloom, reversal;
uniform vec2 lightPosition;

float hash(vec2 p) {
  return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5453);
}
float noise(vec2 p) {
  vec2 cell = floor(p), part = fract(p);
  part = part * part * (3.0 - 2.0 * part);
  return mix(mix(hash(cell),hash(cell+vec2(1,0)),part.x),
             mix(hash(cell+vec2(0,1)),hash(cell+vec2(1,1)),part.x),part.y);
}
float cloud(vec2 p) {
  return noise(p)*.55 + noise(p*2.13)*.30 + noise(p*4.36)*.15;
}
float glow(vec2 p, vec2 radius) {
  vec2 q = p / radius;
  return exp(-dot(q,q));
}
vec3 dungeonPalette(vec3 colour, vec2 pixel) {
  // An authored 16-colour ramp gives the forest deep ink shadows and cold magic.
  vec3 palette[16];
  palette[0] = vec3(0.,0.,0.);
  palette[1] = vec3(3.,5.,10.);
  palette[2] = vec3(6.,9.,19.);
  palette[3] = vec3(10.,14.,28.);
  palette[4] = vec3(17.,18.,37.);
  palette[5] = vec3(12.,28.,33.);
  palette[6] = vec3(22.,30.,47.);
  palette[7] = vec3(29.,29.,56.);
  palette[8] = vec3(30.,47.,57.);
  palette[9] = vec3(47.,34.,68.);
  palette[10] = vec3(40.,57.,78.);
  palette[11] = vec3(63.,57.,96.);
  palette[12] = vec3(57.,88.,97.);
  palette[13] = vec3(92.,86.,127.);
  palette[14] = vec3(104.,144.,149.);
  palette[15] = vec3(171.,182.,186.);
  float checker = mod(pixel.x+pixel.y,2.)-.5;
  vec3 target = pow(max(colour,vec3(0.)),vec3(1.38))*vec3(.78,.78,.84);
  target += checker*.018;
  vec3 chosen = palette[0];
  float nearest = 10.;
  for(int i=0;i<16;i++) {
    vec3 delta = target-palette[i]/255.;
    float distance = dot(delta*delta,vec3(.30,.59,.11));
    if(distance<nearest) {
      nearest=distance;
      chosen=palette[i];
    }
  }
  return chosen/255.;
}
vec3 magic(vec2 p) {
  vec2 q = p-lightPosition;
  vec3 light = vec3(0.0);
  // Several overlapping strokes make a blurred moving gesture with an uneven edge.
  float breath = .94 + .06*sin(time*2.3);
  light += vec3(.20,.18,.72) * glow(q,vec2(28.,13.)) * .35;
  light += vec3(.18,.57,.95) * glow(q,vec2(13.,5.)) * .64*breath;
  light += vec3(.43,.84,.94) * glow(q,vec2(5.4,2.0)) * .85;
  light += vec3(.86,.80,1.) * glow(q-vec2(1.,-.3),vec2(2.1,1.1)) * .40;
  for(int i=0; i<16; i++) {
    float index = float(i), age = index/15.;
    float direction = mix(-1.,1.,reversal);
    vec2 bend = vec2(direction*(3.+33.*age), -2.-5.*sin(age*3.2+time*1.2));
    bend.y += 2.*sin(index*.8+time*2.2);
    float thickness = mix(2.3,.6,age);
    vec3 colour = mix(vec3(.19,.68,.90),vec3(.46,.20,.68),age);
    light += colour * glow(q-bend,vec2(4.3,thickness)) * (1.-age)*.25;
  }
  // Quiet wandering motes, with fades at both ends of their lives.
  for(int i=0; i<12; i++) {
    float index = float(i);
    float seed = hash(vec2(index,116.));
    float age = fract(time*.24+seed);
    float opacity = sin(age*3.14159265);
    opacity *= opacity;
    vec2 mote = vec2((seed-.5)*42.+sin(time*.8+index)*3., -4.-18.*age);
    vec3 colour = mix(vec3(.33,.63,.76),vec3(.61,.32,.84),seed);
    light += colour * glow(q-mote,vec2(.65,.48)) * opacity*.55;
  }
  // The D5 answer opens the same light into a broad lavender bloom.
  light += pianoBloom * vec3(.58,.32,.86) * glow(q,vec2(21.,8.)) * .8;
  light += pianoBloom * vec3(.64,.91,.93) * glow(q,vec2(8.,2.7)) * .55;
  return light;
}
void main() {
  vec2 p = floor(vec2(uvPosition.x,1.-uvPosition.y)*vec2(320.,180.))+.5;
  vec2 view = p/vec2(320.,180.);
  // A slow push down the road, centred on its vanishing point.
  vec2 vanish = vec2(.56,.55);
  float zoom = 1.035+time*.006;
  vec2 coordinate = (view-vanish)/zoom+vanish;
  vec3 colour = texture2D(road,vec2(coordinate.x,1.-coordinate.y)).rgb;
  // Low fog drifts across the bend at a slower rate than the light.
  float fog = cloud(p/vec2(39.,11.)+vec2(time*.065,0.));
  float fogBand = glow(p-vec2(179.,102.),vec2(104.,11.));
  colour = mix(colour,vec3(.27,.25,.48),fogBand*fog*.13);
  vec3 light = magic(p);
  // Wet asphalt carries broken, lengthened reflections under the hovering light.
  float ground = lightPosition.y+12.;
  float distanceBelow = p.y-ground;
  float ripple = .38+.62*noise(vec2(p.x*.30,floor(p.y)*1.6));
  vec2 reflected = vec2(p.x+sin(p.y*.7+time*.6)*1.4,lightPosition.y-distanceBelow*.54);
  vec3 reflection = magic(reflected) * smoothstep(-1.,2.,distanceBelow) *
    exp(-max(0.,distanceBelow)*.10)*ripple*.30;
  colour = 1.-(1.-colour)*exp(-light-reflection);
  if(dungeonLook) {
    colour = dungeonPalette(colour, floor(vec2(uvPosition.x,1.-uvPosition.y)*vec2(128.,72.)));
  } else {
    // The earlier road study has a softer 320×180 treatment.
    float dither = mod(mod(p.x,2.)+mod(p.y,2.)*2.,4.)/4.-.375;
    colour = floor(clamp(colour+dither/48.,0.,1.)*48.+.5)/48.;
  }
  gl_FragColor = vec4(colour,1.);
}`;

const material = new THREE.ShaderMaterial({
  uniforms, vertexShader, fragmentShader, depthTest: false, depthWrite: false
});
const scene = new THREE.Scene();
scene.add(new THREE.Mesh(new THREE.PlaneGeometry(2, 2), material));
const camera = new THREE.Camera();

function smooth(value) {
  const x = Math.max(0, Math.min(1, value));
  return x * x * (3 - 2 * x);
}

function drawFrame(seconds) {
  const time = Math.min(passageSeconds, Math.max(0, seconds));
  const reverseProgress = smooth((time - reverseAt) / (pianoAt - reverseAt));
  const reverseGesture = smooth((time - reverseAt) / .08) *
    (1 - smooth((time - pianoAt) / .18));
  const sincePiano = Math.max(0, time - pianoAt);
  const bloom = smooth(sincePiano / .08) * Math.exp(-sincePiano * .85) *
    Math.exp(-Math.max(0, time - pianoOff) * 2.4);
  const x = 147 + 6 * time - 32 * reverseProgress;
  const y = 118 + Math.sin(time * 1.08) * 1.8 - bloom * 1.4;
  uniforms.time.value = time;
  uniforms.lightPosition.value.set(x, y);
  uniforms.pianoBloom.value = bloom;
  uniforms.reversal.value = reverseGesture;
  renderer.render(scene, camera);
  return { time, lightX: x, lightY: y, bloom, reversal: reverseGesture };
}

window.drawFrame = drawFrame;
drawFrame(0);
if (!new URLSearchParams(location.search).has('capture')) {
  const origin = performance.now();
  renderer.setAnimationLoop(now => drawFrame(((now - origin) / 1000) % passageSeconds));
}
