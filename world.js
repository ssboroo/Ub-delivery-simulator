'use strict';
const $ = (id) => document.getElementById(id);
const scene = new T.Scene(),
  camera = new T.PerspectiveCamera(52, 1, 0.06, 1300);
const renderer = new T.WebGLRenderer({ canvas: $('view'), antialias: true, alpha: false });
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = T.PCFSoftShadowMap;
scene.fog = new T.Fog(0xffe6c1, 65, 370);
const sun = new T.DirectionalLight(0xffe3bb, 2.15),
  ambient = new T.HemisphereLight(0xfffaff, 0xb4c3e5, 1.75);
sun.castShadow = true;
Object.assign(sun.shadow.camera, { near: 1, far: 220, left: -44, right: 44, top: 44, bottom: -44 });
sun.shadow.mapSize.set(1536, 1536);
sun.shadow.normalBias = 0.025;
sun.shadow.bias = -0.0002;
scene.add(sun, sun.target, ambient);
let seed = 2467;
function random() {
  seed = (seed * 16807) % 2147483647;
  return seed / 2147483647;
}
const pick = (a) => a[Math.floor(random() * a.length)];
function group(parent, x = 0, y = 0, z = 0) {
  const g = new T.Group();
  parent.add(g);
  g.position.set(x, y, z);
  return g;
}
const cube = new T.BoxGeometry(),
  sphere = new T.SphereGeometry(0.5, 24, 16),
  rock = new T.IcosahedronGeometry(0.5, 0),
  cylinder = new T.CylinderGeometry(0.5, 0.5, 1, 16),
  flat = new T.PlaneGeometry(),
  materials = new Map();
function paint(c) {
  if (typeof c === 'object') return c;
  if (!materials.has(c)) materials.set(c, new T.MeshLambertMaterial({ color: c }));
  return materials.get(c);
}
function mesh(g, geo, c, x, y, z, w = 1, h = 1, d = 1) {
  const m = new T.Mesh(geo, paint(c));
  m.position.set(x, y, z);
  m.scale.set(w, h, d);
  m.castShadow = m.receiveShadow = true;
  g.add(m);
  return m;
}
function box(g, c, ...args) {
  return mesh(g, cube, c, ...args);
}
function ball(g, c, ...args) {
  return mesh(g, sphere, c, ...args);
}
function rod(g, c, start, end, r) {
  const a = new T.Vector3(...start),
    b = new T.Vector3(...end),
    mid = a.clone().lerp(b, 0.5);
  const m = mesh(g, cylinder, c, ...mid.toArray(), r, a.distanceTo(b), r);
  m.quaternion.setFromUnitVectors(new T.Vector3(0, 1, 0), b.sub(a).normalize());
  return m;
}
function texture(w, h, draw) {
  const el = document.createElement('canvas');
  el.width = w;
  el.height = h;
  draw(el.getContext('2d'), w, h);
  const t = new T.CanvasTexture(el);
  t.colorSpace = T.SRGBColorSpace;
  t.anisotropy = 4;
  return t;
}
function panel(g, map, x, y, z, w, h, angle = 0) {
  const m = mesh(
    g,
    flat,
    new T.MeshBasicMaterial({ map, transparent: true, side: T.DoubleSide }),
    x,
    y,
    z,
    w,
    h,
    1,
  );
  m.rotation.y = angle;
  m.castShadow = m.receiveShadow = false;
  return m;
}
const groundShadow = texture(128, 128, (c) => {
  const a = c.createRadialGradient(64, 64, 2, 64, 64, 63);
  a.addColorStop(0, '#141329cd');
  a.addColorStop(0.5, '#14132983');
  a.addColorStop(1, '#14132900');
  c.fillStyle = a;
  c.fillRect(0, 0, 128, 128);
});
function shade(g, x, z, w, h) {
  const m = panel(g, groundShadow, x, 0.035, z, w, h);
  m.rotation.x = -PI / 2;
  m.material.depthWrite = false;
  return m;
}
// Combine repeating scenery into instanced meshes, split by district for culling.
const white = new T.MeshLambertMaterial({ color: 0xffffff });
function batch(g) {
  const lists = new Map();
  g.updateWorldMatrix(true, true);
  g.traverse((m) => {
    if (!m.isMesh || m.material.map || !m.material.isMeshLambertMaterial) return;
    if (!lists.has(m.geometry)) lists.set(m.geometry, []);
    lists.get(m.geometry).push(m);
  });
  for (const [geo, objects] of lists) {
    const inst = new T.InstancedMesh(geo, white, objects.length);
    objects.forEach((m, i) => {
      inst.setMatrixAt(i, m.matrixWorld);
      inst.setColorAt(i, m.material.color);
      m.removeFromParent();
    });
    inst.receiveShadow = inst.castShadow = true;
    scene.add(inst);
  }
}
const skyMap = texture(16, 512, (c) => {
  const grad = c.createLinearGradient(0, 0, 0, 512);
  for (const [stop, col] of [
    [0, '#1763cd'],
    [0.32, '#389cf5'],
    [0.43, '#75ccff'],
    [0.48, '#ffe4be'],
    [0.5, '#fff2d9'],
    [1, '#fee4ab'],
  ])
    grad.addColorStop(stop, col);
  c.fillStyle = grad;
  c.fillRect(0, 0, 16, 512);
});
const sky = mesh(
  scene,
  new T.SphereGeometry(950, 48, 48),
  new T.MeshBasicMaterial({ map: skyMap, side: T.DoubleSide, fog: false }),
  0,
  0,
  0,
);
sky.castShadow = false;
const backdrop = group(scene);
for (let i = 0; i < 42; i++) {
  const a = i * 2.4,
    cloud = group(backdrop, Math.sin(a) * 510, 45 + random() * 159, Math.cos(a) * 510);
  for (let j = 0; j < 7; j++) {
    let puff = mesh(
      cloud,
      rock,
      0xffffff,
      random() * 74,
      random() * 10,
      random() * 25,
      40 + random() * 50,
      8 + random() * 17,
      40,
    );
    puff.rotation.y = random() * PI;
  }
}
batch(backdrop);
for (const obj of [...scene.children])
  if (obj.isInstancedMesh) {
    obj.material = new T.MeshBasicMaterial({ fog: false, color: 0xfffaf1 });
    obj.castShadow = false;
    sky.add(obj);
    break;
  }
for (let i = 0; i < 3; i++) {
  const vertices = [];
  for (let k = 0; k < 110; k++) {
    const vertex = (n, top) => {
      const a = (2 * PI * n) / 110,
        r = 540 - i * 65;
      return [
        Math.sin(a) * r,
        top ? 54 - i * 13 + Math.sin(7 * a) * 13 + Math.cos(13 * a) * 8 + Math.sin(a * 33) * 4 : -20,
        Math.cos(a) * r,
      ];
    };
    vertices.push(
      ...vertex(k, false),
      ...vertex(k, true),
      ...vertex(k + 1, true),
      ...vertex(k, false),
      ...vertex(k + 1, true),
      ...vertex(k + 1, false),
    );
  }
  const geo = new T.BufferGeometry();
  geo.setAttribute('position', new T.Float32BufferAttribute(vertices, 3));
  mesh(
    sky,
    geo,
    new T.MeshBasicMaterial({
      color: [0xbccfe3, 0x99b5cc, 0x839fae][i],
      side: T.DoubleSide,
      fog: false,
    }),
    0,
    0,
    0,
  ).castShadow = false;
}
const asphalt = texture(512, 512, (c, w, h) => {
  c.fillStyle = '#555968';
  c.fillRect(0, 0, w, h);
  for (let i = 0; i < 55000; i++) {
    c.fillStyle = random() < 0.5 ? '#1d283c38' : '#f6ded037';
    c.fillRect(random() * w, random() * h, random() * 2, 1.4);
  }
});
asphalt.wrapS = asphalt.wrapT = T.RepeatWrapping;
asphalt.repeat.set(96, 96);
const roadMat = new T.MeshLambertMaterial({ map: asphalt });
box(scene, roadMat, 0, -0.11, 0, 760, 0.22, 760).castShadow = false;
const marks = group(scene);
for (let dir = 0; dir < 2; dir++) {
  const axis = group(marks);
  axis.rotation.y = (dir * PI) / 2;
  for (let i = -300; i <= 300; i += 100) {
    for (let j = -300; j < 300; j += 100) {
      for (const s of [-1, 1]) {
        box(axis, 0xffc636, i + s * 0.13, 0.012, j + 50, 0.12, 0.02, 73);
        box(axis, 0xf5efe0, i + s * 8.6, 0.012, j + 50, 0.18, 0.02, 80);
        for (let k = 17; k < 88; k += 8) box(axis, 0xfdf8ef, i + s * 4.4, 0.011, j + k, 0.17, 0.02, 3.7);
      }
      for (const z of [j + 11, j + 89])
        for (let k = -8; k <= 8; k += 1.25) box(axis, 0xf6f3e9, i + k, 0.012, z, 0.67, 0.02, 3.2);
    }
  }
}
batch(marks);
const labels = [
  'НОМЫН ДЭЛГҮҮР',
  'КОФЕ',
  'ХҮНС',
  'ЦАЙНЫ ГАЗАР',
  'ТҮРГЭН ХООЛ',
  'ЭМИЙН САН',
  'БУУЗ',
  'ЗООГИЙН ГАЗАР',
  'БАНК',
  'СҮҮ • ТАЛХ',
];
function sign(text, col) {
  return texture(512, 96, (c) => {
    c.fillStyle = col;
    c.fillRect(0, 0, 512, 96);
    c.font = 'bold 51px sans-serif';
    c.fillStyle = '#fff';
    c.textAlign = 'center';
    c.fillText(text, 256, 66, 478);
  });
}
const signs = labels.map((s, i) =>
  sign(s, ['#e14627', '#192a40', '#16857a', '#db5822', '#225eaa'][i % 5]),
);
function tree(g, x, z, h) {
  const y = 0.2,
    green = pick([0x438b60, 0x87b33e, 0x539647, 0x94be4a, 0xffb237]);
  box(g, 0x614842, x, y + h * 0.29, z, 0.32, h * 0.58, 0.32);
  for (let j = 0; j < 3; j++) {
    const m = mesh(
      g,
      rock,
      green,
      x + (j - 1) * 0.83,
      y + h * (j === 1 ? 0.81 : 0.62),
      z + random() - 0.5,
      h * 0.55,
      h * 0.64,
      h * 0.5,
    );
    m.rotation.y = random() * 5;
  }
}
function lamp(g, x, z, s) {
  const c = 0x28394b;
  box(g, c, x, 3.6, z, 0.14, 7, 0.14);
  box(g, c, x, 0.65, z, 0.32, 1.3, 0.32);
  rod(g, c, [x, 7, z], [x + 1.6 * s, 7.6, z], 0.14);
  box(g, c, x + 2 * s, 7.59, z, 1.1, 0.18, 0.46);
  box(g, 0xfff2bc, x + 2 * s, 7.47, z, 1, 0.08, 0.41);
}
function building(g, x, z, w, d, h, glass) {
  const base = pick([0xe5c5a1, 0xfff2e2, 0xffcf99, 0xf3e8d1, 0xdbc5b4, 0xc47254]);
  const glassCol = pick([0x4985a3, 0x537a99, 0x306389, 0x71a9bf]);
  box(g, glass ? glassCol : base, x, h / 2, z, w, h, d);
  box(g, 0xede2cf, x, h + 0.2, z, w + 0.6, 0.6, d + 0.6);
  box(g, 0x797783, x + 2, h + 1, z, w * 0.5, 1.9, d * 0.46);
  box(g, 0x364258, x, 1.9, z, w + 0.15, 3.65, d + 0.15);
  box(g, 0xf9e6cf, x, 3.9, z, w + 0.65, 0.48, d + 0.65);
  for (let y = 5.6; y < h - 0.7; y += 3.25) {
    if (glass) box(g, 0xadc5d1, x, y, z, w + 0.2, 0.19, d + 0.2);
    else {
      box(g, glassCol, x, y, z, w + 0.1, 1.8, d - 1.4);
      box(g, glassCol, x, y, z, w - 1.4, 1.8, d + 0.1);
    }
  }
  for (let i = -w / 2 + 3; i < w / 2; i += glass ? 4 : 3)
    box(g, glass ? 0xc1d6d8 : base, x + i, h / 2, z, glass ? 0.17 : 1.1, h, d + 0.23);
  for (let i = -d / 2 + 3; i < d / 2; i += glass ? 4 : 3)
    box(g, glass ? 0xc1d6d8 : base, x, h / 2, z + i, w + 0.23, h, glass ? 0.17 : 1.1);
}
function tower(g) {
  const b = group(g, -54, 0, -23);
  b.rotation.y = 0.5;
  for (let i = 0; i < 22; i++) {
    let t = i / 22,
      w = 20 * (1 - t * t * 0.9),
      x = -9 + w / 2;
    box(b, 0x2877a3, x, 1 + i * 2, 0, w, 2, 12);
    box(b, 0xa5e6f4, x, 2 + i * 2, 0, w + 0.24, 0.14, 12.24);
    for (let k = 1; k < w; k += 2) box(b, 0x78cce5, k - 9, 1 + i * 2, 0, 0.1, 2, 12.2);
    box(b, 0xf4f0d9, x + w / 2, 1 + i * 2, 0, 0.66, 2.3, 12.6);
  }
  box(b, 0xfbf2da, -9, 22, 0, 0.88, 44, 12.65);
}
function plaza(g) {
  box(g, 0xe7d9c8, -50, 0.24, 50, 74, 0.16, 74);
  for (let i = -80; i < -11; i += 6) box(g, 0xc9bcaf, i, 0.33, 50, 0.12, 0.03, 74);
  const palace = group(g, -78, 0, 50);
  palace.rotation.y = PI / 2;
  box(palace, 0xf5dfc5, 0, 6, 0, 70, 12, 17);
  for (let i = -34; i <= 34; i += 3) {
    box(palace, 0x50647a, i, 6, 8.55, 1.7, 9, 0.2);
    mesh(palace, cylinder, 0xfff1dc, i, 6, 10, 1.3, 11, 1.3);
  }
  for (const s of [-1, 1]) box(palace, 0xe0cdad, s * 26, 12, 0, 18, 2, 19);
  box(palace, 0xfff5e1, 0, 12, 8, 71, 1.2, 8);
  for (let k = 0; k < 6; k++) box(palace, 0xffedce, 0, 12.7 + k * 0.47, 9, 27 - k * 4, 0.53, 7);
  for (let k = 0; k < 6; k++) box(palace, 0xc4bcb1, 0, 0.4 + k * 0.35, 12, 29, 0.4, 10 - k);
  for (const z of [26, 74]) {
    const x = -25;
    mesh(g, cylinder, 0xd4d5d7, x, 9, z, 0.17, 18, 0.17);
    const flag = group(g, x, 17, z);
    flag.rotation.y = 1.23;
    for (let k = 0; k < 3; k++) box(flag, k === 1 ? 0x0063b1 : 0xe4273c, 1 + k * 2, 0, 0, 2, 3, 0.08);
    for (let k of [-0.5, 0, 0.5]) box(flag, 0xffcc24, 1 + k, -0.22, 0, 0.23, 1.25, 0.14);
    ball(flag, 0xffcc24, 1, 0.75, 0, 0.55, 0.55, 0.2);
  }
  for (let i = 16; i < 90; i += 9) {
    tree(g, -59, i, 5);
    if (i < 36 || i > 62) tree(g, -14, i, 5);
  }
}
for (let x = -350; x <= 350; x += 100)
  for (let z = -350; z <= 350; z += 100) {
    const g = group(scene);
    box(g, 0xc1bbc0, x, 0.08, z, 81.8, 0.16, 81.8);
    box(g, 0xd8d4cb, x, 0.14, z, 80.9, 0.09, 80.9);
    if (x === -50 && z === 50) plaza(g);
    else {
      for (let dx of [-18, 18])
        for (let dz of [-18, 18]) {
          if (x === -50 && z === -50 && dz === 18) {
            if (dx === -18) tower(g);
            continue;
          }
          const tall = random() < 0.27;
          building(g, x + dx, z + dz, 30, 30, 6.8 + 3.25 * Math.floor(random() * (tall ? 12 : 5)), tall);
          if (Math.abs(x) < 301 && Math.abs(z) < 301)
            panel(
              g,
              pick(signs),
              x + dx + Math.sign(dx) * 15.4,
              2.99,
              z + dz,
              9,
              1.38,
              (Math.sign(dx) * PI) / 2,
            );
        }
      for (let k of [-1, 1])
        for (let j of [-29, -10, 13, 30]) {
          tree(g, x + k * 37, z + j, 4 + random() * 4);
          tree(g, x + j, z + k * 37, 4 + random() * 4);
        }
    }
    for (let s of [-1, 1]) {
      lamp(g, x + s * 39, z - 23, s);
      lamp(g, x + s * 39, z + 23, s);
      box(g, 0x344657, x + s * 39, 2.5, z + s * 39, 0.18, 5, 0.18);
      box(g, 0x202938, x + s * 39, 4.4, z + s * 39, 0.65, 1.6, 0.58);
      for (let i = 0; i < 3; i++)
        mesh(
          g,
          rock,
          [0xef4334, 0xffb332, 0x35e89a][i],
          x + s * 39,
          4.85 - i * 0.46,
          z + s * 39,
          0.33,
          0.33,
          0.68,
        );
    }
    batch(g);
  }
