// ============================================================================
// ESCENA 1: el viaje. Túnel de ojos y fractales -> hiperespacio -> el Ente.
// El Ente es un diseño propio: máscara colosal de obsidiana con filigrana de
// oro, tercer ojo, seis alas de plumas con ojos, manos abiertas con ojos en
// las palmas. Colosal: emerge de un mar de nubes de luz y ocupa el cielo.
// ============================================================================

const GLSL_COMMON = `
vec3 pal(float t, float h){ return 0.5 + 0.5 * cos(6.28318 * (t + vec3(0.0, 0.33, 0.67) + h)); }
mat2 rot(float a){ float c = cos(a), s = sin(a); return mat2(c, -s, s, c); }
float eyeMask(vec2 p, out float iris, out float pupil){
  float w = max(1.0 - pow(p.x / 0.46, 2.0), 0.0);
  float lid = 0.24 * w;
  float inside = smoothstep(0.012, 0.0, abs(p.y) - lid) * step(abs(p.x), 0.46);
  float r = length(p);
  iris = smoothstep(0.19, 0.16, r);
  pupil = smoothstep(0.075, 0.055, r);
  return inside;
}`;

// ---- Fondo a pantalla completa: túnel (uMode 0) y mandala fractal (uMode 1) --------------
function makeBackground() {
  const mat = new THREE.ShaderMaterial({
    depthWrite: false, depthTest: false,
    uniforms: { uTime: { value: 0 }, uMode: { value: 0 }, uHue: { value: 0 }, uSpeed: { value: 0.6 }, uZoom: { value: 1 }, uWarp: { value: 0 },
      uIntensity: { value: 1 }, uRes: { value: new THREE.Vector2(16, 9) }, uLook: { value: new THREE.Vector2() } },
    vertexShader: "varying vec2 vUv; void main(){ vUv = uv; gl_Position = vec4(position.xy, 0.9999, 1.0); }",
    fragmentShader: GLSL_COMMON + `
uniform float uTime, uMode, uHue, uSpeed, uZoom, uWarp, uIntensity; uniform vec2 uRes, uLook; varying vec2 vUv;
vec3 tunnel(vec2 uv){
  float r = length(uv), a = atan(uv.y, uv.x) + uTime * 0.15;
  float z = 0.32 / (r + 0.002) + uTime * uSpeed;
  float seg = 10.0;
  float ka = abs(fract(a / 6.28318 * seg) - 0.5);
  vec2 p = vec2(ka, fract(z * 0.35)) * 2.6; float f = 0.0, trap = 9.0;
  for (int i = 0; i < 6; i++) { p = abs(p) / clamp(dot(p, p), 0.2, 9.0) - vec2(0.82 + 0.1 * sin(uTime * 0.21), 0.58); trap = min(trap, abs(p.y)); f += exp(-abs(length(p) - 0.9) * 5.0); }
  vec3 col = pal(f * 0.11 + z * 0.04, uHue) * (0.18 + f * 0.28) + pal(z * 0.1 + 0.5, uHue) * exp(-trap * 14.0) * 0.9;
  vec2 cell = vec2(fract(a / 6.28318 * seg * 2.0) - 0.5, fract(z * 1.2) - 0.5);
  float ir, pu; float e = eyeMask(cell * vec2(1.0, 1.5), ir, pu);
  vec3 eyeC = mix(vec3(0.95, 0.92, 0.88), pal(z * 0.07 + 0.55, uHue) * 1.6, ir);
  eyeC = mix(eyeC, vec3(0.0), pu);
  float rowOn = step(0.5, fract(floor(z * 1.2) * 0.5));
  col = mix(col, eyeC, e * rowOn * smoothstep(0.06, 0.3, r));
  col += pal(z * 0.2 + 0.3, uHue) * pow(abs(sin(z * 6.28318)), 60.0) * 0.9;
  col += vec3(1.0, 0.94, 0.82) * smoothstep(0.22, 0.0, r) * 2.2;
  return col;
}
vec3 mandala(vec2 uv){
  uv *= rot(uTime * 0.025);
  uv /= uZoom;
  float r = length(uv), a = atan(uv.y, uv.x);
  float seg = 12.0;
  float ka = abs(mod(a, 6.28318 / seg) - 3.14159 / seg);
  vec2 z = vec2(cos(ka), sin(ka)) * r * 2.0;
  float acc = 0.0, trap = 9.0, trap2 = 9.0;
  for (int i = 0; i < 8; i++) {
    z = abs(z) / clamp(dot(z, z), 0.12, 9.0) - vec2(0.78 + 0.07 * sin(uTime * 0.13), 0.42 + 0.07 * cos(uTime * 0.11));
    z *= rot(0.25 * sin(uTime * 0.05) + uWarp * 0.35);
    trap = min(trap, abs(length(z) - 0.55)); trap2 = min(trap2, abs(z.x * z.y));
    acc += exp(-length(z) * 2.2);
  }
  vec3 col = pal(acc * 0.1 + r * 0.35 - uTime * 0.04, uHue) * (0.1 + acc * 0.2);
  col += pal(r * 0.5 + 0.4, uHue) * exp(-trap * 22.0) * 1.3;
  col += pal(r * 0.3 + 0.1, uHue + 0.5) * exp(-trap2 * 60.0) * 0.6;
  // Anillos de ojos
  float band = r * 5.0 - uTime * 0.12;
  float bi = floor(band), bf = fract(band) - 0.5;
  float n = 7.0 + bi * 7.0;
  float ca = fract(a / 6.28318 * n + bi * 0.37 + uTime * 0.015 * (mod(bi, 2.0) * 2.0 - 1.0)) - 0.5;
  vec2 cell = vec2(ca * (6.28318 * (bi + 0.5) / n), bf);
  float ir, pu; float e = eyeMask(cell * vec2(1.1, 1.5), ir, pu);
  vec3 eyeC = mix(vec3(1.0, 0.97, 0.9), pal(bi * 0.17 + 0.6, uHue) * 1.8, ir);
  eyeC = mix(eyeC, vec3(0.02), pu);
  col = mix(col, eyeC, e * step(0.5, mod(bi, 2.0)) * smoothstep(0.08, 0.3, r) * 0.95);
  col += vec3(1.0, 0.85, 0.6) * exp(-r * 4.0) * 0.6;
  return col;
}
void main(){
  vec2 uv = (vUv - 0.5) * vec2(uRes.x / uRes.y, 1.0) + uLook;
  vec3 c = uMode < 0.01 ? tunnel(uv) : uMode > 0.99 ? mandala(uv) : mix(tunnel(uv), mandala(uv), uMode);
  c *= uIntensity;
  gl_FragColor = vec4(pow(max(c, 0.0), vec3(2.2)), 1.0);
}` });
  const m = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), mat); m.frustumCulled = false;
  const scene = new THREE.Scene(); scene.add(m);
  return { scene, mat, cam: new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1) };
}

// ---- Materiales del Ente -----------------------------------------------------------------
function obsidianMat(scale = 1, rim = 1) {
  return new THREE.ShaderMaterial({
    uniforms: { uTime: { value: 0 }, uHue: { value: 0 }, uGlow: { value: 1 }, uScale: { value: scale }, uRim: { value: rim } },
    vertexShader: `varying vec3 vN, vW, vO;
      void main(){
        #ifdef USE_INSTANCING
          mat4 im = instanceMatrix;
        #else
          mat4 im = mat4(1.0);
        #endif
        vec4 w = modelMatrix * im * vec4(position, 1.0); vW = w.xyz; vO = position;
        vN = normalize(mat3(modelMatrix * im) * normal);
        gl_Position = projectionMatrix * viewMatrix * w; }`,
    fragmentShader: GLSL_COMMON + `uniform float uTime, uHue, uGlow, uScale, uRim; varying vec3 vN, vW, vO;
      void main(){
        vec3 v = normalize(cameraPosition - vW), n = normalize(vN);
        float fres = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 2.2);
        vec3 o = vO * uScale;
        float f = sin(o.x * 2.1 + sin(o.y * 1.7 + uTime * 0.3) * 1.5) * sin(o.y * 2.3 + cos(o.z * 1.9) * 1.5) + 0.4 * sin(o.z * 3.1 + o.x);
        float lines = smoothstep(0.08, 0.0, abs(f)) ;
        float pulse = 0.5 + 0.5 * sin(o.y * 0.9 - uTime * 2.2);
        vec3 base = vec3(0.025, 0.015, 0.05) + vec3(0.06, 0.04, 0.1) * max(dot(n, normalize(vec3(0.3, 0.8, 0.5))), 0.0);
        vec3 irid = pal(fres * 0.7 + o.y * 0.02 + uTime * 0.03, uHue);
        vec3 gold = vec3(1.0, 0.72, 0.28);
        vec3 c = base + irid * fres * 1.6 * uRim + gold * lines * (0.35 + pulse * 0.9) * uGlow;
        gl_FragColor = vec4(pow(c, vec3(2.2)), 1.0);
      }` });
}
function eyeMat() {
  return new THREE.ShaderMaterial({
    uniforms: { uTime: { value: 0 }, uHue: { value: 0 }, uGlow: { value: 1 } },
    vertexShader: `varying vec3 vD; varying vec3 vC; varying vec3 vN, vW;
      void main(){
        #ifdef USE_INSTANCING
          mat4 im = instanceMatrix;
        #else
          mat4 im = mat4(1.0);
        #endif
        #ifdef USE_INSTANCING_COLOR
          vC = instanceColor;
        #else
          vC = vec3(1.0);
        #endif
        vD = normalize(position);
        vec4 w = modelMatrix * im * vec4(position, 1.0); vW = w.xyz; vN = normalize(mat3(modelMatrix * im) * normal);
        gl_Position = projectionMatrix * viewMatrix * w; }`,
    fragmentShader: GLSL_COMMON + `uniform float uTime, uHue, uGlow; varying vec3 vD, vC, vN, vW;
      void main(){
        float d = acos(clamp(vD.z, -1.0, 1.0));
        float ang = atan(vD.y, vD.x);
        vec3 sclera = vec3(0.95, 0.9, 0.86) * (0.6 + 0.4 * dot(normalize(vN), normalize(cameraPosition - vW)));
        vec3 irisC = pal(d * 0.8 + vC.r * 0.5 + uTime * 0.05, uHue) * (0.8 + 0.4 * sin(ang * 36.0 + d * 20.0));
        irisC *= 1.0 + uGlow * 1.2;
        vec3 c = sclera;
        c = mix(c, irisC, smoothstep(0.62, 0.58, d));
        c = mix(c, vec3(1.0, 0.85, 0.4) * (1.5 + uGlow * 2.0), smoothstep(0.03, 0.0, abs(d - 0.58)) * 0.8);
        c = mix(c, vec3(0.0), smoothstep(0.24, 0.2, d));
        c += vec3(1.0, 0.95, 0.9) * smoothstep(0.06, 0.0, length(vD.xy - vec2(-0.18, 0.2))) * 2.0;
        gl_FragColor = vec4(pow(c, vec3(2.2)), 1.0);
      }` });
}
function featherMat() {
  return new THREE.ShaderMaterial({
    side: THREE.DoubleSide, transparent: true, depthWrite: true,
    uniforms: { uTime: { value: 0 }, uHue: { value: 0 }, uGlow: { value: 1 } },
    vertexShader: `varying vec2 vUv; varying vec3 vC;
      void main(){ vUv = uv;
        #ifdef USE_INSTANCING
          mat4 im = instanceMatrix;
        #else
          mat4 im = mat4(1.0);
        #endif
        #ifdef USE_INSTANCING_COLOR
          vC = instanceColor;
        #else
          vC = vec3(1.0);
        #endif
        gl_Position = projectionMatrix * viewMatrix * modelMatrix * im * vec4(position, 1.0); }`,
    fragmentShader: GLSL_COMMON + `uniform float uTime, uHue, uGlow; varying vec2 vUv; varying vec3 vC;
      void main(){
        vec2 p = vUv - vec2(0.5, 0.0);
        float halfW = 0.5 * sin(3.14159 * pow(vUv.y, 0.8)) * (1.0 - 0.25 * vUv.y);
        if (abs(p.x) > halfW) discard;
        float edge = abs(p.x) / max(halfW, 0.001);
        vec3 c = mix(vec3(0.05, 0.02, 0.12), pal(vUv.y * 0.6 + vC.r, uHue) * 0.9, vUv.y);
        c *= 0.7 + 0.3 * sin(edge * 40.0 + vUv.y * 10.0);           // barbas
        c += vec3(1.0, 0.85, 0.5) * smoothstep(0.02, 0.0, abs(p.x)) * 0.8; // raquis
        vec2 e = vec2(p.x / max(halfW, 0.001), (vUv.y - 0.78) * 5.0);
        float r = length(e);
        c = mix(c, vec3(1.0, 0.78, 0.25) * 1.2, smoothstep(0.62, 0.55, r));
        c = mix(c, pal(0.55 + vC.g, uHue) * 1.3, smoothstep(0.45, 0.4, r));
        c = mix(c, vec3(0.02, 0.0, 0.08), smoothstep(0.22, 0.18, r));
        c += vec3(1.0) * smoothstep(0.08, 0.0, length(e - vec2(-0.08, 0.08))) * 1.5;
        c *= 1.0 + uGlow * 0.6 * smoothstep(0.5, 1.0, vUv.y);
        c *= smoothstep(1.0, 0.75, edge) * 0.4 + 0.6;
        gl_FragColor = vec4(pow(c, vec3(2.2)), 1.0);
      }` });
}
function glowMat(color, opacity = 0.5) {
  return new THREE.ShaderMaterial({
    transparent: true, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide,
    uniforms: { uColor: { value: lin(color) }, uOpacity: { value: opacity }, uTime: { value: 0 } },
    vertexShader: "varying vec2 vUv; void main(){ vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",
    fragmentShader: `uniform vec3 uColor; uniform float uOpacity, uTime; varying vec2 vUv;
      void main(){ float a = (1.0 - vUv.y) * smoothstep(0.5, 0.0, abs(vUv.x - 0.5)) ; a *= 0.75 + 0.25 * sin(vUv.y * 30.0 - uTime * 3.0);
        gl_FragColor = vec4(uColor * a * uOpacity * 3.0, 1.0); }` });
}
function particles(count, spread, size, colors) {
  const g = new THREE.BufferGeometry(), pos = new Float32Array(count * 3), col = new Float32Array(count * 3), seed = new Float32Array(count);
  for (let i = 0; i < count; i++) {
    pos[i * 3] = rand(-1, 1) * spread.x; pos[i * 3 + 1] = rand(-1, 1) * spread.y; pos[i * 3 + 2] = rand(-1, 1) * spread.z;
    const c = lin(colors[i % colors.length]); col[i * 3] = c.r; col[i * 3 + 1] = c.g; col[i * 3 + 2] = c.b; seed[i] = Math.random();
  }
  g.setAttribute("position", new THREE.BufferAttribute(pos, 3)); g.setAttribute("color", new THREE.BufferAttribute(col, 3)); g.setAttribute("seed", new THREE.BufferAttribute(seed, 1));
  const m = new THREE.ShaderMaterial({ transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, vertexColors: true,
    uniforms: { uTime: { value: 0 }, uSize: { value: size }, uSwirl: { value: 0 }, uFlow: { value: 0 }, uSpan: { value: spread.z }, uCenter: { value: new THREE.Vector3() } },
    vertexShader: `uniform float uTime, uSize, uSwirl, uFlow, uSpan; uniform vec3 uCenter; attribute float seed; varying vec3 vC; varying float vA;
      void main(){ vC = color; vec3 p = position;
        p.z = mod(p.z + uFlow * (0.6 + seed) + uSpan, 2.0 * uSpan) - uSpan;
        float a = uSwirl * (0.3 + seed) ; vec3 q = p - uCenter; q.xz = mat2(cos(a), -sin(a), sin(a), cos(a)) * q.xz; p = q + uCenter;
        p.y += sin(uTime * (0.3 + seed) + seed * 40.0) * 0.8;
        vec4 mv = modelViewMatrix * vec4(p, 1.0);
        gl_PointSize = uSize * (0.5 + seed) * (300.0 / -mv.z);
        vA = 0.6 + 0.4 * sin(uTime * 3.0 + seed * 60.0);
        gl_Position = projectionMatrix * mv; }`,
    fragmentShader: `varying vec3 vC; varying float vA; void main(){ float d = length(gl_PointCoord - 0.5); float a = smoothstep(0.5, 0.0, d); gl_FragColor = vec4(vC * a * a * vA * 2.0, 1.0); }` });
  const pts = new THREE.Points(g, m); pts.frustumCulled = false; return pts;
}

function glowSprite(color) {
  return new THREE.ShaderMaterial({ transparent: true, blending: THREE.AdditiveBlending, depthWrite: false,
    uniforms: { uColor: { value: lin(color) }, uPower: { value: 1 } },
    vertexShader: "varying vec2 vUv; void main(){ vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",
    fragmentShader: "uniform vec3 uColor; uniform float uPower; varying vec2 vUv; void main(){ vec2 d = vUv - 0.5; float a = exp(-dot(d, d) * 18.0) * 0.9 + exp(-dot(d, d) * 120.0); gl_FragColor = vec4(uColor * a * uPower, 1.0); }" });
}

// ---- Construcción del Ente ---------------------------------------------------------------
function buildEnte(mats) {
  const ente = new THREE.Group();
  const parts = { eyes: [], rings: [], wings: [], hands: [], glows: [] };
  // Máscara: esfera deformada en forma de rostro
  const hg = new THREE.SphereGeometry(1, 96, 72), hp = hg.attributes.position, v = new THREE.Vector3();
  for (let i = 0; i < hp.count; i++) {
    v.fromBufferAttribute(hp, i);
    let { x, y, z } = v;
    y *= 1.32; if (z < 0) z *= 0.75;
    const front = clamp(z, 0, 1);
    if (y < -0.4) x *= 1 - (-0.4 - y) * 0.45;                                   // mandíbula
    z += 0.10 * Math.exp(-Math.pow((y - 0.32) / 0.09, 2)) * front * (1 - Math.abs(x) * 0.8);           // ceja
    for (const s of [-1, 1]) z -= 0.13 * Math.exp(-((x - s * 0.36) ** 2 + (y - 0.12) ** 2) / 0.022) * front; // cuencas
    z += 0.2 * Math.exp(-(x * x) / 0.005) * clamp((0.25 - y) * 2.2, 0, 1) * clamp((y + 0.32) * 4, 0, 1) * front; // nariz
    z += 0.07 * Math.exp(-((x * x) / 0.03 + ((y + 0.56) ** 2) / 0.006)) * front;                       // labios
    for (const s of [-1, 1]) z += 0.06 * Math.exp(-((x - s * 0.55) ** 2 + (y + 0.1) ** 2) / 0.03) * front;  // pómulos
    hp.setXYZ(i, x, y, z);
  }
  hg.computeVertexNormals();
  const headRig = new THREE.Group(); headRig.position.set(0, -6, 0); ente.add(headRig); parts.headRig = headRig;
  const H = new THREE.Group(); H.position.set(0, 6, 0); headRig.add(H);   // pivote en el cuello
  const head = new THREE.Mesh(hg, mats.face || mats.skin); head.scale.setScalar(12); H.add(head); parts.head = head;
  // Ojos principales (en las cuencas) y tercer ojo
  const eyeGeo = new THREE.SphereGeometry(1, 48, 32);
  for (const s of [-1, 1]) { const e = new THREE.Mesh(eyeGeo, mats.eye); e.position.set(s * 4.3, 1.45, 9.0); e.scale.set(2.7, 1.75, 1.4); e.userData.base = e.scale.clone(); H.add(e); parts.eyes.push(e); parts.mainEyes = (parts.mainEyes || []).concat(e);
    const g = new THREE.Mesh(new THREE.PlaneGeometry(22, 10), glowSprite("#ffd9a0")); g.position.set(s * 4.6, 1.4, 10.6); H.add(g); parts.glows.push(g);
  }
  const third = new THREE.Mesh(eyeGeo, mats.eye); third.position.set(0, 7.6, 10.4); third.scale.set(1.2, 2.1, 0.9);
  { const g = new THREE.Mesh(new THREE.PlaneGeometry(14, 18), glowSprite("#ffe9b0")); g.position.set(0, 7.6, 11.5); H.add(g); parts.glows.push(g); } H.add(third); parts.third = third;
  // Rayo del tercer ojo
  const beam = new THREE.Mesh(new THREE.CylinderGeometry(0.6, 9, 120, 24, 1, true), glowMat("#ffe3a3", 0.12));
  beam.position.set(0, 7.4, 70); beam.rotation.x = Math.PI / 2; H.add(beam); parts.beam = beam;
  // Corona de rayos dorados
  const crown = new THREE.Group(); crown.position.set(0, 4, -4); H.add(crown); parts.crown = crown;
  for (let i = 0; i < 31; i++) {
    const a = (i / 30 - 0.5) * Math.PI * 1.25, len = 14 + (i % 2) * 10 + Math.sin(i * 1.7) * 3;
    const s = new THREE.Mesh(new THREE.ConeGeometry(0.7, len, 6), mats.gold);
    s.position.set(Math.sin(a) * (16 + len / 2), Math.cos(a) * (16 + len / 2), 0); s.rotation.z = -a; crown.add(s);
  }
  const halo = new THREE.Mesh(new THREE.PlaneGeometry(200, 200), new THREE.ShaderMaterial({ transparent: true, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide,
    uniforms: { uTime: { value: 0 }, uHue: { value: 0 }, uPower: { value: 1 } },
    vertexShader: "varying vec2 vP; void main(){ vP = position.xy; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",
    fragmentShader: GLSL_COMMON + `uniform float uTime, uHue, uPower; varying vec2 vP;
      float ring(float r, float R, float w){ return smoothstep(w, 0.0, abs(r - R)); }
      void main(){ float r = length(vP), a = atan(vP.y, vP.x);
        float rays = pow(0.5 + 0.5 * sin(a * 48.0 + uTime * 0.4), 8.0) * 0.6 + pow(0.5 + 0.5 * sin(a * 12.0 - uTime * 0.2), 14.0);
        rays *= smoothstep(98.0, 20.0, r) * smoothstep(12.0, 20.0, r);
        // geometría sagrada: anillos concéntricos y flor de la vida
        float g = ring(r, 22.0, 0.35) + ring(r, 30.0, 0.25) + ring(r, 58.0, 0.3) + ring(r, 86.0, 0.4) * 0.8;
        vec2 q = vP * rot(uTime * 0.02);
        for (int i = 0; i < 12; i++) { float an = float(i) * 0.5236; vec2 c = vec2(cos(an), sin(an)) * 30.0; g += ring(length(q - c), 30.0, 0.22) * 0.55 * smoothstep(90.0, 40.0, r); }
        float ticks = step(0.92, fract(a / 6.28318 * 96.0 + uTime * 0.01)) * ring(r, 72.0, 2.5);
        vec3 gold = vec3(1.0, 0.8, 0.45);
        vec3 c = (pal(r * 0.015 + uTime * 0.02, uHue) * 0.6 + gold) * rays * 0.4 + gold * (g * 0.9 + ticks * 0.8) * (0.8 + 0.2 * sin(uTime * 1.5 - r * 0.1));
        c += vec3(1.0, 0.75, 0.5) * exp(-r * 0.045) * 0.45;
        gl_FragColor = vec4(c * uPower, 1.0); }` }));
  halo.position.set(0, 4, -18); ente.add(halo); parts.halo = halo;
  // Cuello, hombros y torso que se deshace en luz
  const torsoPts = [];
  for (let i = 0; i <= 32; i++) { const t = i / 32, y = -90 + t * 82; const r = t < 0.84 ? 15 + 12 * Math.pow(t / 0.84, 1.5) : 7 + 20 * Math.sqrt(Math.max(0, 1 - Math.pow((t - 0.84) / 0.16, 2))); torsoPts.push(new THREE.Vector2(Math.max(0.1, r), y)); }
  const torso = new THREE.Mesh(new THREE.LatheGeometry(torsoPts, 64), mats.skin); torso.scale.z = 0.42; torso.position.y = -9; ente.add(torso); parts.torso = torso;
  // emblema en el pecho: sol con ojo
  const emb = new THREE.Mesh(eyeGeo, mats.eye); emb.position.set(0, -30, 11); emb.scale.set(3.2, 2.2, 1.2); ente.add(emb); parts.eyes.push(emb);
  const embRing = new THREE.Mesh(new THREE.TorusGeometry(6.5, 0.35, 8, 64), mats.gold); embRing.position.set(0, -30, 10.5); ente.add(embRing);
  for (let i = 0; i < 16; i++) { const a = i / 16 * Math.PI * 2, r = new THREE.Mesh(new THREE.ConeGeometry(0.5, i % 2 ? 4 : 7, 4), mats.gold); r.position.set(Math.cos(a) * (8.5 + (i % 2 ? 2 : 3.5)), -30 + Math.sin(a) * (8.5 + (i % 2 ? 2 : 3.5)), 10.2); r.rotation.z = a - Math.PI / 2; ente.add(r); }
  const neck = new THREE.Mesh(new THREE.CylinderGeometry(5.5, 8, 14, 48, 1, true), mats.skin); neck.position.set(0, -13, -2); ente.add(neck);
  // Manos abiertas con un ojo en la palma
  for (const s of [-1, 1]) {
    const hand = new THREE.Group(); hand.position.set(s * 24, -12, 14); hand.rotation.z = -s * 0.22; hand.scale.setScalar(1.25); hand.userData = { s, base: hand.position.clone(), rz: hand.rotation.z, fingers: [] }; ente.add(hand);
    for (let b = 0; b < 3; b++) { const br = new THREE.Mesh(new THREE.TorusGeometry(3.6 - b * 0.15, 0.32, 8, 40), mats.gold); br.position.set(0, -6.5 - b * 1.3, 0); br.rotation.x = Math.PI / 2 - 0.2; hand.add(br); }
    const wrist = new THREE.Mesh(capsuleGeo(3.0, 9, 20), mats.skin); wrist.position.set(0, -8, -0.5); hand.add(wrist);
    const wg = new THREE.Mesh(new THREE.PlaneGeometry(30, 30), glowSprite("#c9a2ff")); wg.position.set(0, 2, -2); hand.add(wg);
    // Palma esculpida (más ancha arriba, almohadillas y montes) + dedos de 3 falanges con nudillos, uñas doradas y anillos
    const pg = new THREE.SphereGeometry(1, 48, 32), pp = pg.attributes.position;
    for (let i = 0; i < pp.count; i++) {
      let x = pp.getX(i), y = pp.getY(i), z = pp.getZ(i);
      x *= 4.6 * (1 + 0.12 * y); y *= 5.2; z *= 1.6 * (1 - 0.25 * Math.abs(x) / 5);
      if (z > 0) z += 0.5 * Math.exp(-((x + s * 2.6) ** 2 + (y + 2.2) ** 2) / 4) + 0.35 * Math.exp(-((y - 3.6) ** 2) / 1.2);
      pp.setXYZ(i, x, y, z);
    }
    pg.computeVertexNormals();
    hand.add(new THREE.Mesh(pg, mats.skin));
    const seg = (r0, r1, len) => { const g = new THREE.CylinderGeometry(r1, r0, len, 16, 1); g.translate(0, len / 2, 0); return g; };
    const knuckle = new THREE.SphereGeometry(1, 16, 12), nail = new THREE.SphereGeometry(1, 12, 8, 0, Math.PI * 2, 0, Math.PI / 2);
    for (let f = 0; f < 4; f++) {
      const len = [0.88, 1, 0.95, 0.76][f], r = [1.0, 1.05, 1.0, 0.86][f];
      let base = new THREE.Group(); base.position.set((f - 1.5) * 2.35, 4.6, 0.2); base.rotation.z = -(f - 1.5) * 0.12 * s; base.rotation.x = 0.08; hand.add(base); const chain = [base];
      const L3 = [3.6, 2.6, 2.0].map(v => v * len);
      let parent = base;
      L3.forEach((l, k) => {
        const rr = r * (1 - k * 0.14);
        parent.add(new THREE.Mesh(seg(rr, rr * 0.9, l), mats.skin));
        const kn = new THREE.Mesh(knuckle, mats.skin); kn.scale.setScalar(rr * 1.05); parent.add(kn);
        if (k === 0 && f === 2) { const ring = new THREE.Mesh(new THREE.TorusGeometry(rr * 1.05, 0.22, 8, 24), mats.gold); ring.position.y = l * 0.45; ring.rotation.x = Math.PI / 2; parent.add(ring); }
        const next = new THREE.Group(); next.position.y = l; next.rotation.x = 0.12 + k * 0.06; parent.add(next); parent = next; chain.push(next);
        if (k === 2) { const tip = new THREE.Mesh(knuckle, mats.skin); tip.scale.setScalar(rr * 0.85); parent.add(tip);
          const n = new THREE.Mesh(nail, mats.gold); n.scale.set(rr * 0.7, rr * 0.25, rr * 0.9); n.position.set(0, -0.3, rr * 0.55); n.rotation.x = Math.PI / 2; parent.add(n); }
      });
      hand.userData.fingers.push(chain.map(g => ({ g, x: g.rotation.x })));
    }
    { // pulgar
      const tb = new THREE.Group(); tb.position.set(-s * 3.6, -1.2, 0.8); tb.rotation.z = s * 0.95; tb.rotation.y = -s * 0.4; hand.add(tb);
      let parent = tb; [3.4, 2.4].forEach((l, k) => { const rr = 1.25 - k * 0.18; parent.add(new THREE.Mesh(seg(rr, rr * 0.9, l), mats.skin)); const kn = new THREE.Mesh(knuckle, mats.skin); kn.scale.setScalar(rr * 1.05); parent.add(kn); const nx = new THREE.Group(); nx.position.y = l; nx.rotation.z = s * 0.15; parent.add(nx); parent = nx; });
      const tip = new THREE.Mesh(knuckle, mats.skin); tip.scale.setScalar(0.95); parent.add(tip);
    }
    const pe = new THREE.Mesh(eyeGeo, mats.eye); pe.scale.set(2.0, 1.3, 0.9); pe.position.z = 1.4; hand.add(pe); parts.eyes.push(pe);
    parts.hands.push(hand);
  }
  // Seis alas de plumas con ojos (serafín)
  const fShape = new THREE.PlaneGeometry(1, 1, 1, 6); fShape.translate(0, 0.5, 0);
  const wingDefs = [[1, 18, 1.25], [-1, 18, 1.25], [1, -4, 1.35], [-1, -4, 1.35], [1, -24, 1.0], [-1, -24, 1.0]];
  wingDefs.forEach(([s, y, sc], wi) => {
    const wing = new THREE.Group(); wing.position.set(s * 12, y, -8); ente.add(wing);
    const rows = 4, per = 16, count = rows * per;
    const im = new THREE.InstancedMesh(fShape, mats.feather, count);
    const m4 = new THREE.Matrix4(), q = new THREE.Quaternion(), e = new THREE.Euler(), c = new THREE.Color();
    let k = 0;
    const baseAng = (wi < 2 ? 0.85 : wi < 4 ? 0.12 : -0.5);
    for (let r = 0; r < rows; r++) for (let j = 0; j < per; j++) {
      const t = j / (per - 1);
      const along = 6 + t * 70 * sc;
      const ang = baseAng + (r - 1.5) * 0.11 + t * 0.15 * (wi < 2 ? 1 : wi < 4 ? 0 : -1);
      const x = s * Math.cos(ang) * along, yy = Math.sin(ang) * along;
      const len = (10 + t * 26 + r * 6) * sc, w = (3.2 + t * 2.5) * sc;
      const spine = Math.atan2(Math.sin(ang), s * Math.cos(ang));
      const phi = spine - s * (0.3 + r * 0.32);
      e.set(0, 0, phi - Math.PI / 2);
      q.setFromEuler(e);
      m4.compose(V(x, yy, -r * 1.2), q, V(w, len, 1)); im.setMatrixAt(k, m4);
      c.setRGB(Math.random(), Math.random(), 0); im.setColorAt(k, c); k++;
    }
    im.instanceMatrix.needsUpdate = true; if (im.instanceColor) im.instanceColor.needsUpdate = true;
    im.frustumCulled = false; wing.add(im); wing.userData = { s, base: wing.rotation.z, phase: wi * 0.7 };
    parts.wings.push(wing);
  });
  return { ente, parts };
}

// ---- Escena ------------------------------------------------------------------------
function EnteTrip() {
  const S = { scene: new THREE.Scene(), phase: "tunnel", t: 0, collapse: 0, talkGlow: 0, look: new THREE.Vector2() };
  const TUNNEL_SECONDS = 30;
  const bg = makeBackground(); S.bg = bg;
  const camera = new THREE.PerspectiveCamera(68, 1, 0.1, 2000); camera.rotation.order = "YXZ"; camera.position.set(0, 1.6, 0);
  S.camera = camera;
  Render.onResize = (w, h) => { camera.aspect = w / h; camera.fov = fitFov(68, camera.aspect, 100); camera.updateProjectionMatrix(); bg.mat.uniforms.uRes.value.set(w, h); };
  Render.resize();
  Render.comp.uniforms.uBloom.value = 1.25; Render.comp.uniforms.uAberr.value = 0.004; Render.comp.uniforms.uVignette.value = 0.5; Render.comp.uniforms.uGrain.value = 0.05;

  // Túnel: estrellas que pasan, poliedros de alambre y aros de luz
  const streak = particles(2500, V(30, 30, 200), 1.4, ["#ffd36b", "#8fd3ff", "#ff7ad9", "#b38cff", "#ffffff"]);
  S.scene.add(streak); S.streak = streak;
  S.wires = [];
  for (let i = 0; i < 26; i++) {
    const geo = [new THREE.IcosahedronGeometry(1.6, 0), new THREE.OctahedronGeometry(1.8, 0), new THREE.DodecahedronGeometry(1.5, 0), new THREE.TorusKnotGeometry(1.2, 0.3, 48, 6)][i % 4];
    const col = lin(new THREE.Color().setHSL(Math.random(), 0.9, 0.6));
    const w = new THREE.LineSegments(new THREE.EdgesGeometry(geo), new THREE.LineBasicMaterial({ color: col.multiplyScalar(3), transparent: true, blending: THREE.AdditiveBlending }));
    w.position.set(rand(-9, 9), 1.6 + rand(-6, 6), -rand(10, 220)); w.userData.spin = V(rand(-2, 2), rand(-2, 2), rand(-2, 2));
    S.scene.add(w); S.wires.push(w);
  }
  S.gates = [];
  for (let i = 0; i < 6; i++) {
    const g = new THREE.Mesh(new THREE.TorusGeometry(9, 0.08, 6, 120), new THREE.MeshBasicMaterial({ color: lin(new THREE.Color().setHSL(i / 6, 1, 0.6)).multiplyScalar(4), transparent: true, blending: THREE.AdditiveBlending }));
    g.position.set(0, 1.6, -40 - i * 40); S.scene.add(g); S.gates.push(g);
  }

  // Hiperespacio: cristales flotantes, polvo y el Ente
  const mats = { skin: obsidianMat(0.5, 0.35), face: obsidianMat(4.5), ringSkin: obsidianMat(2), eye: eyeMat(), feather: featherMat(),
    gold: new THREE.MeshBasicMaterial({ color: lin("#ffcf6b").multiplyScalar(2.2) }) };
  S.mats = mats;
  const crystals = new THREE.InstancedMesh(new THREE.OctahedronGeometry(1, 0), obsidianMat(3), 160);
  { const m4 = new THREE.Matrix4(), q = new THREE.Quaternion();
    for (let i = 0; i < 160; i++) { const d = V(rand(-1, 1), rand(-0.4, 1), rand(-1, -0.15)).normalize().multiplyScalar(rand(260, 620)); q.setFromEuler(new THREE.Euler(rand(0, 6), rand(0, 6), 0)); const s = rand(3, 14); m4.compose(d, q, V(s, s * rand(1.5, 3), s)); crystals.setMatrixAt(i, m4); } }
  crystals.visible = false; S.scene.add(crystals); S.crystals = crystals;
  const dust = particles(5000, V(160, 90, 160), 2.2, ["#ffd36b", "#9ef0ff", "#ff9ae6", "#c3a6ff"]);
  dust.position.set(0, 20, -60); dust.visible = false; S.scene.add(dust); S.dust = dust;
  dust.material.uniforms.uCenter.value.set(0, 0, -40);
  // Mar de nubes de luz bajo el Ente: da escala (es más grande que el horizonte)
  const clouds = new THREE.Mesh(new THREE.PlaneGeometry(5000, 5000, 1, 1), new THREE.ShaderMaterial({ transparent: true, depthWrite: false,
    uniforms: { uTime: { value: 0 }, uHue: { value: 0 }, uGlow: { value: 1 } },
    vertexShader: "varying vec3 vW; void main(){ vec4 w = modelMatrix * vec4(position, 1.0); vW = w.xyz; gl_Position = projectionMatrix * viewMatrix * w; }",
    fragmentShader: GLSL_COMMON + `uniform float uTime, uHue, uGlow; varying vec3 vW;
      float h(vec2 p){ return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
      float n(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
      float fbm(vec2 p){ float a = 0.5, s = 0.0; for (int i = 0; i < 5; i++) { s += a * n(p); p = p * 2.03 + vec2(1.7, 9.2); a *= 0.5; } return s; }
      void main(){
        vec2 p = vW.xz * 0.012; float d = length(vW.xz - vec2(0.0, -140.0));
        float c = fbm(p + vec2(uTime * 0.02, uTime * 0.035)); float c2 = fbm(p * 2.5 - vec2(uTime * 0.05, 0.0));
        float dens = smoothstep(0.35, 0.75, c * 0.75 + c2 * 0.35);
        vec3 deep = vec3(0.05, 0.02, 0.12), lit = vec3(1.0, 0.78, 0.45) * 1.3, tint = pal(c * 0.4 + d * 0.0008, uHue) * 0.6;
        float under = exp(-d * 0.006) * uGlow;               // luz que sube desde donde emerge
        vec3 col = mix(deep + tint * 0.3, lit * (0.35 + c2 * 0.5) + tint * 0.4, dens) + vec3(1.0, 0.85, 0.6) * under * (0.6 + dens);
        float fade = smoothstep(2200.0, 500.0, length(vW.xz)) * smoothstep(0.0, 120.0, length(vW.xz - cameraPosition.xz));
        gl_FragColor = vec4(pow(col, vec3(2.2)) , (0.55 + dens * 0.45) * fade);
      }` }));
  clouds.rotation.x = -Math.PI / 2; clouds.position.y = -70; clouds.visible = false; S.scene.add(clouds); S.clouds = clouds;
  // Columnas de luz que suben del mar de nubes (lejanas, para la escala)
  S.pillars = [];
  for (let i = 0; i < 9; i++) {
    const a = (i / 9 - 0.5) * 2.6, r = rand(380, 700);
    const pl = new THREE.Mesh(new THREE.CylinderGeometry(rand(6, 14), rand(18, 30), 900, 16, 1, true), glowMat(i % 2 ? "#ffd9a0" : "#c9a2ff", 0.05));
    pl.position.set(Math.sin(a) * r, 380, -Math.cos(a) * r - 60); pl.rotation.x = Math.PI; pl.visible = false; S.scene.add(pl); S.pillars.push(pl);
  }
  const { ente, parts } = buildEnte(mats);
  const SCALE = 3.0;                                     // colosal: la cabeza mide ~60 m, el cuerpo se pierde en las nubes
  ente.position.set(0, 60, -140); ente.scale.setScalar(SCALE); ente.visible = false; S.scene.add(ente); S.ente = ente; S.parts = parts;
  const enteHome = ente.position.clone();
  S.open = 0; S.unfold = 0; S.handsUp = 0; S.pitch = 0.38; S.nod = 0; S.gest = [0, 0]; S.sacc = V(0, 0, 0); S.saccT = 2;
  const setOpen = () => {
    parts.mainEyes.forEach(e => e.scale.set(e.userData.base.x, e.userData.base.y * Math.max(0.03, S.open), e.userData.base.z));
    parts.glows.forEach(g => g.visible = S.open > 0.05);
  };

  function arrive() {
    if (S.phase !== "tunnel") return;
    S.phase = "arrive"; UI.skip.classList.remove("on");
    flashSet("#fff", 1); requestAnimationFrame(() => flashTo("#fff", 0, 2.5));
    Sound.sfx("boom"); Sound.music() && Sound.music().setIntensity(0.3); Sound.music() && Sound.music().setPitch(0.75);
    streak.visible = false; S.wires.forEach(w => w.visible = false); S.gates.forEach(g => g.visible = false);
    bg.mat.uniforms.uMode.value = 1; bg.mat.uniforms.uIntensity.value = 0.2; bg.mat.uniforms.uZoom.value = 0.6; Render.comp.uniforms.uBloom.value = 0.9;
    crystals.visible = true; dust.visible = true;
    camera.rotation.set(0, 0, 0);
    clouds.visible = true; S.pillars.forEach(p => p.visible = true);
    const from = enteHome.clone().add(V(0, -270, -60));
    ente.visible = true; ente.position.copy(from);
    S.open = 0; S.unfold = 0; S.handsUp = 0; S.pitch = -0.04; S.rumble = 0.25; setOpen();
    setHud("¿?", "∞", "Hiperespacio");
    // 1) Emerge del mar de nubes mientras la cámara sube la mirada
    tween(7.5, k => { ente.position.lerpVectors(from, enteHome, k); bg.mat.uniforms.uZoom.value = 0.6 + 0.4 * k; }, ease.out);
    tween(8.5, k => { S.pitch = -0.04 + 0.42 * k; }, ease.inOut);
    Sound.sfx("riser", 8);
    wait(8.2)
      // 2) Abre los ojos: golpe de luz y temblor
      .then(() => { S.rumble = 0; Sound.sfx("boom"); Sound.sfx("shimmer"); S.shake = 1.1; S.talkGlow = 1.5;
        Render.comp.uniforms.uWarp.value = 0.8; tween(1.8, k => Render.comp.uniforms.uWarp.value = 0.8 * (1 - k));
        return tween(1.1, k => { S.open = k; setOpen(); }, ease.out); })
      // 3) Despliega las seis alas y levanta las manos
      .then(() => { Sound.sfx("whoosh", 2.6, true); return tween(3, k => { S.unfold = k; S.handsUp = k; }, ease.inOut); })
      .then(() => { Sound.sfx("boom"); S.shake = 0.5; return wait(0.8); })
      .then(() => { S.phase = "talk"; Sound.music() && Sound.music().setIntensity(0.55); Dialogue.start(); });
    tween(3, k => bg.mat.uniforms.uIntensity.value = 0.2 + 0.1 * k);
  }
  S.arrive = arrive; S.shake = 0;

  Dialogue.load(DATA.dialogue.escena1_ente);
  Dialogue.onSpeaker = sp => {
    S.talkGlow = 1;
    if (sp === "ente") { const i = Math.random() < 0.5 ? 0 : 1; tween(1.4, k => S.gest[i] = Math.max(S.gest[i], Math.sin(k * Math.PI * 0.5)), ease.out); }
  };
  Dialogue.onChar = (sp, i) => { if (i % 4 === 0) { Sound.sfx("enteVoice"); S.nod = Math.min(1, S.nod + 0.25); } };
  Dialogue.onFx = fx => {
    if (fx === "palette_shift") {
      const from = S.hue; tween(1.6, k => S.hue = from + 0.33 * k, ease.inOut); Sound.sfx("whoosh", 1.4, true); Sound.sfx("shimmer");
    } else if (fx === "ente_pulse") {
      tween(0.4, k => ente.scale.setScalar(SCALE * (1 + 0.08 * k))).then(() => tween(1.6, k => ente.scale.setScalar(SCALE * (1.08 - 0.08 * k)), ease.elastic));
      S.gest = [1, 1]; S.talkGlow = 1.6;
      S.shake = 0.6; Sound.sfx("boom"); Render.comp.uniforms.uWarp.value = 1; tween(2, k => Render.comp.uniforms.uWarp.value = 1 - k);
    } else if (fx === "geometry_collapse_slow") {
      const c0 = S.collapse; tween(7, k => S.collapse = c0 + (0.75 - c0) * k, ease.inOut);
      Sound.sfx("riser", 7); Sound.music() && Sound.music().setIntensity(0.9);
    } else if (fx === "silence") {
      Sound.stop(1.2);
    } else if (fx === "white_flash") {
      S.phase = "exit"; S.shake = 1.2; Sound.sfx("boom"); Sound.sfx("whoosh", 1.6, true);
      const c0 = S.collapse; tween(1.4, k => S.collapse = c0 + (1 - c0) * k);
      flashTo("#fff", 1, 1.6);
    }
  };
  Dialogue.onFinish = scene => { if (scene) wait(1.6).then(() => goTo(scene)); };

  UI.root.className = "trip";
  flashSet("#000", 1); requestAnimationFrame(() => flashTo("#000", 0, 3));
  Sound.play("trip"); Sound.sfx("riser", TUNNEL_SECONDS * 0.9);
  setHud("VIE", "NOCHE", "Casa de Aleix");
  setTimeout(() => { if (S.phase === "tunnel") UI.skip.classList.add("on"); }, 2500);
  setTimeout(() => { if (S.phase === "tunnel") setHud("¿?", "··:··", "Cayendo"); }, 4000);
  S.hue = 0;

  S.press = () => { if (S.phase === "tunnel" && S.t > 2) { arrive(); return true; } return false; };
  S.update = dt => {
    S.t += dt; const t = S.t, U = bg.mat.uniforms;
    U.uTime.value = t; U.uHue.value = S.hue + (S.phase === "tunnel" ? t * 0.02 : 0);
    const time = t;
    for (const m of [mats.skin, mats.face, mats.ringSkin, mats.eye, mats.feather, crystals.material, parts.halo.material, parts.beam.material, clouds.material]) { if (m.uniforms.uTime) m.uniforms.uTime.value = time; if (m.uniforms.uHue) m.uniforms.uHue.value = S.hue; }
    if (S.phase === "tunnel") {
      const k = Math.min(1, t / TUNNEL_SECONDS);
      U.uSpeed.value = 0.5 + k * 2.2; U.uIntensity.value = 0.8 + k * 0.4;
      streak.material.uniforms.uFlow.value += dt * (40 + k * 160); streak.material.uniforms.uTime.value = t;
      camera.rotation.z = Math.sin(t * 0.4) * 0.3 * k;
      Render.comp.uniforms.uAberr.value = 0.003 + k * 0.01;
      const sp = 25 + k * 120;
      for (const w of S.wires) { w.position.z += sp * dt; w.rotation.x += w.userData.spin.x * dt; w.rotation.y += w.userData.spin.y * dt; if (w.position.z > 6) w.position.set(rand(-9, 9), 1.6 + rand(-6, 6), -220); }
      for (const g of S.gates) { g.position.z += sp * dt; g.rotation.z += dt * 0.5; if (g.position.z > 4) g.position.z -= 240; }
      if (t > TUNNEL_SECONDS) arrive();
    } else {
      Render.comp.uniforms.uAberr.value = 0.003 + S.collapse * 0.01;
      U.uWarp.value = S.collapse * 2;
      U.uSpeed.value = 0;
      dust.material.uniforms.uTime.value = t; dust.material.uniforms.uSwirl.value = t * 0.03 + S.collapse * 4;
      crystals.rotation.y = t * 0.01; crystals.scale.setScalar(1 - S.collapse * 0.5);
      S.talkGlow = Math.max(0, S.talkGlow - dt * 0.8);
      const glow = 0.6 + S.talkGlow * 1.5 + S.collapse;
      mats.eye.uniforms.uGlow.value = glow; mats.skin.uniforms.uGlow.value = 0.8 + S.talkGlow + S.collapse * 1.5; mats.face.uniforms.uGlow.value = 0.9 + S.talkGlow * 1.4 + S.collapse * 1.5;
      parts.glows.forEach(g => g.material.uniforms.uPower.value = 0.35 + S.talkGlow * 0.9 + S.collapse);
      parts.halo.material.uniforms.uPower.value = 0.7 + S.talkGlow * 0.5 + S.collapse; mats.feather.uniforms.uGlow.value = glow + 0.9;
      parts.beam.material.uniforms.uOpacity.value = 0.08 + S.talkGlow * 0.12 + S.collapse * 0.2;
      clouds.material.uniforms.uGlow.value = 0.8 + S.talkGlow * 0.6 + S.collapse;
      S.pillars.forEach((p, i) => { p.material.uniforms.uTime.value = t; p.material.uniforms.uOpacity.value = (0.04 + 0.03 * Math.sin(t * 0.4 + i)) * (1 + S.talkGlow); });
      // Movimiento del Ente: respiración lenta, cabeza que te mira desde arriba, alas y manos vivas
      const breath = Math.sin(t * 0.42);
      if (S.phase !== "arrive") ente.position.y = enteHome.y + breath * 4;
      ente.rotation.y = Math.sin(t * 0.11) * 0.04; ente.rotation.z = Math.sin(t * 0.15) * 0.015;
      parts.torso.scale.x = 1 + breath * 0.02; parts.torso.scale.z = 0.42 * (1 + breath * 0.03);
      S.nod = Math.max(0, S.nod - dt * 1.5);
      const hr = parts.headRig;
      hr.rotation.x = 0.1 + Math.sin(t * 0.23) * 0.03 + S.nod * 0.035 - S.talkGlow * 0.03 + (1 - S.open) * 0.15;
      hr.rotation.z = Math.sin(t * 0.17) * 0.035; hr.rotation.y = Math.sin(t * 0.09) * 0.05 + camera.rotation.y * 0.12;
      // Mirada: los ojos tienen micro-movimientos (sácadas) y siguen hacia donde miras
      S.saccT -= dt; if (S.saccT < 0) { S.saccT = rand(0.6, 2.8); S.sacc.set(rand(-0.12, 0.12), rand(-0.08, 0.08), 0); }
      parts.mainEyes.forEach(e => { e.rotation.y += (S.sacc.x - camera.rotation.y * 0.35 - e.rotation.y) * Math.min(1, dt * 14); e.rotation.x += (S.sacc.y + 0.12 - e.rotation.x) * Math.min(1, dt * 14); });
      // Parpadeo lento de los ojos (cuando ya están abiertos)
      if (S.open >= 1 && S.phase !== "arrive") { const bl = ((t * 0.5) % 9); const k = bl < 0.25 ? Math.abs(Math.cos(bl / 0.25 * Math.PI)) : 1; parts.mainEyes.forEach(e => e.scale.y = e.userData.base.y * Math.max(0.05, k)); }
      parts.crown.rotation.z = Math.sin(t * 0.2) * 0.05;
      parts.halo.rotation.z = t * 0.03;
      parts.wings.forEach((w, i) => {
        const ud = w.userData, folded = 1 - S.unfold, beat = Math.sin(t * 0.55 + ud.phase);
        w.rotation.z = ud.s * (beat * 0.07 - folded * 0.5);
        w.rotation.y = ud.s * (0.25 + beat * 0.1 + folded * 1.35);
        w.scale.setScalar(0.35 + 0.65 * Math.min(1, S.unfold * 1.4 - (i >> 1) * 0.2 + 0.2));
      });
      parts.hands.forEach((h, i) => {
        const ud = h.userData; S.gest[i] = Math.max(0, S.gest[i] - dt * 0.35); const g = S.gest[i];
        h.position.set(ud.base.x - ud.s * g * 6, ud.base.y - (1 - S.handsUp) * 45 + Math.sin(t * 0.5 + i * 2) * 2 + g * 10, ud.base.z + g * 10);
        h.rotation.set(-g * 0.35, Math.sin(t * 0.3 + i) * 0.12 + ud.s * g * 0.3, ud.rz + ud.s * g * 0.25);
        const curl = 0.18 * (1 - g) + Math.sin(t * 0.7 + i) * 0.05 + (1 - S.handsUp) * 0.5;
        ud.fingers.forEach((ch, f) => ch.forEach((j, k) => { if (k) j.g.rotation.x = j.x + curl * (0.6 + k * 0.3) + Math.sin(t * 1.1 + f * 0.7) * 0.03; }));
      });
      parts.third.scale.y = 2.1 * S.open * (((t * 0.7) % 7) < 0.15 ? 0.1 : 1);
      if (S.rumble) S.shake = Math.max(S.shake, S.rumble);
    }
    // Mirada: se puede mirar alrededor con el ratón / dedo
    const tx = (Pointer.x - 0.5), ty = (Pointer.y - 0.5);
    const baseYaw = 0, basePitch = S.phase === "tunnel" ? 0 : S.pitch;
    camera.rotation.y += ((-tx * 0.7 + baseYaw) - camera.rotation.y) * Math.min(1, dt * 2);
    camera.rotation.x += ((-ty * 0.4 + basePitch) - camera.rotation.x) * Math.min(1, dt * 2);
    U.uLook.value.set(camera.rotation.y * -0.25, camera.rotation.x * 0.25);
    S.shake = Math.max(0, S.shake - dt * 0.8);
    camera.position.set(rand(-1, 1) * S.shake * 0.6, 1.6 + rand(-1, 1) * S.shake * 0.6, 0);
  };
  S.layers = () => [[bg.scene, bg.cam], [S.scene, camera]];
  return S;
}
