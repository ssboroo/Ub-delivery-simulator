'use strict';
const ink = 0x152138,
  rubber = 0x182030,
  chrome = 0xa8bcc9,
  orange = 0xff5908,
  cream = 0xfff4d7,
  red = 0xff2027;
const enamel = new T.MeshStandardMaterial({ color: orange, roughness: 0.28, metalness: 0.12 });
const visor = new T.MeshStandardMaterial({ color: 0x122646, roughness: 0.22, metalness: 0.24 });
const rearLamp = new T.MeshBasicMaterial({ color: 0xff3725 });
const decal = texture(512, 384, (c) => {
  c.strokeStyle = 'white';
  c.lineWidth = 13;
  c.lineCap = 'round';
  c.lineJoin = 'round';
  c.beginPath();
  c.moveTo(266, 35);
  c.lineTo(370, 89);
  c.lineTo(370, 202);
  c.lineTo(266, 258);
  c.lineTo(162, 202);
  c.lineTo(162, 89);
  c.closePath();
  c.lineTo(266, 144);
  c.lineTo(370, 89);
  c.moveTo(266, 144);
  c.lineTo(266, 258);
  c.moveTo(214, 63);
  c.lineTo(315, 116);
  c.stroke();
  for (let i = 0; i < 3; i++) {
    c.beginPath();
    c.moveTo(68 + i * 16, 112 + i * 35);
    c.lineTo(130, 112 + i * 35);
    c.stroke();
  }
  c.fillStyle = 'white';
  c.font = 'italic 1000 60px sans-serif';
  c.textAlign = 'center';
  c.fillText('UB DELIVERY', 256, 335, 440);
});
const plate = texture(384, 100, (c) => {
  c.fillStyle = '#fff';
  c.fillRect(0, 0, 384, 100);
  c.fillStyle = '#142438';
  c.font = 'bold 72px sans-serif';
  c.fillText('  0001 УБ', 0, 78);
  c.fillStyle = '#ed3244';
  c.fillRect(6, 16, 21, 66);
  c.fillStyle = '#168bd9';
  c.fillRect(13, 16, 7, 66);
});
function round(g, c, x, y, z, w, h, d, r = 0.05) {
  return mesh(g, new T.RoundedBoxGeometry(w, h, d, 2, r), c, x, y, z);
}
function bike(sport) {
  const g = group(scene),
    body = sport ? 0x2375cd : enamel;
  shade(g, 0, 0.06, 1.7, 3.7);
  for (const s of [-1, 1]) {
    const wheel = group(g, 0, 0.321, s * 0.79);
    mesh(wheel, new T.TorusGeometry(0.242, 0.083, 12, 36), rubber, 0, 0, 0).rotation.y = PI / 2;
    mesh(wheel, new T.TorusGeometry(0.18, 0.018, 6, 24), chrome, 0, 0, 0).rotation.y = PI / 2;
    for (let i = 0; i < 5; i++) box(wheel, ink, 0, 0, 0, 0.09, 0.037, 0.39).rotation.x = (i * PI) / 5;
    mesh(wheel, cylinder, chrome, 0, 0, 0, 0.17, 0.22, 0.17).rotation.z = PI / 2;
    rod(g, chrome, [s * 0.11, 0.32, -0.79], [s * 0.11, 0.93, -0.62], 0.063);
    rod(g, ink, [s * 0.12, 0.32, 0.79], [s * 0.12, 0.48, 0.24], 0.105);
    rod(g, chrome, [s * 0.14, 0.34, 0.77], [s * 0.14, 0.71, 0.6], 0.055);
    for (let j = 0; j < 7; j++)
      mesh(
        g,
        new T.TorusGeometry(0.045, 0.011, 5, 10),
        orange,
        s * 0.14,
        0.37 + j * 0.039,
        0.76 - j * 0.018,
      ).rotation.x = 1.16;
  }
  round(g, ink, 0, 0.37, -0.08, 0.53, 0.17, 1.04);
  round(g, body, 0, 0.46, -0.05, 0.54, 0.085, 1.09);
  ball(g, body, 0, 0.55, -0.8, 0.32, 0.29, 0.76);
  round(g, body, 0, 0.79, -0.58, 0.5, 0.82, 0.29, 0.14).rotation.x = 0.29;
  round(g, body, 0, 0.68, 0.49, 0.61, 0.47, 1.16, 0.19);
  round(g, ink, 0, 0.915, 0.39, 0.58, 0.17, 1.05, 0.1);
  round(g, ink, 0, 0.61, 1.092, 0.32, 0.41, 0.065).rotation.x = 0.19;
  round(g, rearLamp, 0, 0.8, 1.066, 0.37, 0.103, 0.055, 0.022);
  panel(g, plate, 0, 0.484, 1.111, 0.29, 0.086).rotation.x = 0.19;
  round(g, ink, 0.266, 0.344, 0.707, 0.16, 0.18, 0.64).rotation.x = -0.14;
  round(g, chrome, 0.35, 0.35, 0.71, 0.013, 0.12, 0.49).rotation.x = -0.14;
  round(g, ink, 0, 1.03, 0.819, 0.77, 0.1, 0.77);
  round(g, enamel, 0, 1.398, 0.819, 0.76, 0.69, 0.74, 0.068);
  round(g, ink, 0, 1.667, 0.819, 0.78, 0.042, 0.751, 0.02);
  round(g, enamel, 0, 1.733, 0.819, 0.795, 0.107, 0.774, 0.04);
  panel(g, decal, 0, 1.393, 1.191, 0.61, 0.46);
  for (let s of [-1, 1]) {
    panel(g, decal, s * 0.382, 1.393, 0.819, 0.6, 0.45, (s * PI) / 2);
    round(g, cream, s * 0.382, 1.152, 0.82, 0.012, 0.038, 0.61);
    round(g, 0xffa12f, s * 0.242, 0.797, 1.034, 0.068, 0.053, 0.045);
    rod(g, ink, [s * 0.41, 1.21, -0.48], [0, 1.238, -0.59], 0.061);
    rod(g, ink, [s * 0.31, 1.24, -0.53], [s * 0.47, 1.491, -0.59], 0.019);
    ball(g, ink, s * 0.47, 1.51, -0.594, 0.191, 0.121, 0.07);
    ball(g, chrome, s * 0.47, 1.51, -0.572, 0.164, 0.096, 0.046);
  }
  round(g, body, 0, 1.213, -0.639, 0.46, 0.251, 0.32, 0.11);
  round(g, cream, 0, 1.22, -0.794, 0.327, 0.145, 0.052);
  if (sport) {
    ball(g, body, 0, 0.9, -0.24, 0.48, 0.45, 0.69);
    round(g, visor, 0, 1.35, -0.73, 0.414, 0.39, 0.063).rotation.x = 0.36;
  }
  // Seated courier
  const navy = 0x213456,
    jacket = 0xff6813;
  ball(g, navy, 0, 1.046, 0.123, 0.491, 0.34, 0.458);
  for (let s of [-1, 1]) {
    const x = 0.212 * s;
    rod(g, navy, [s * 0.136, 1.069, 0.141], [x, 0.869, -0.289], 0.222);
    ball(g, navy, x, 0.869, -0.289, 0.219, 0.22, 0.221);
    rod(g, navy, [x, 0.87, -0.289], [x, 0.551, -0.133], 0.176);
    round(g, cream, x, 0.562, -0.19, 0.176, 0.155, 0.32, 0.064);
    round(g, ink, x, 0.503, -0.2, 0.185, 0.055, 0.348);
    round(g, orange, s * 0.301, 0.577, -0.148, 0.012, 0.049, 0.104);
  }
  round(g, jacket, 0, 1.381, 0.043, 0.539, 0.719, 0.416, 0.188).rotation.x = -0.16;
  round(g, ink, 0, 1.112, 0.087, 0.532, 0.097, 0.413, 0.047);
  round(g, cream, 0, 1.289, 0.065, 0.552, 0.061, 0.431, 0.03);
  ball(g, ink, 0, 1.699, 0.01, 0.49, 0.177, 0.401);
  for (let s of [-1, 1]) {
    const a = [s * 0.205, 1.566, 0.003],
      b = [s * 0.329, 1.271, -0.183],
      d = [s * 0.36, 1.21, -0.479];
    ball(g, jacket, ...a, 0.227, 0.239, 0.232);
    rod(g, jacket, a, b, 0.219);
    rod(g, cream, [s * 0.254, 1.451, -0.069], [s * 0.276, 1.405, -0.098], 0.224);
    ball(g, jacket, ...b, 0.213, 0.218, 0.218);
    rod(g, jacket, b, d, 0.182);
    rod(g, ink, [s * 0.354, 1.223, -0.406], d, 0.172);
    ball(g, ink, ...d, 0.156, 0.143, 0.168);
  }
  const head = group(g, 0, 1.995, -0.093);
  head.rotation.x = 0.08;
  ball(head, ink, 0, -0.022, 0, 0.597, 0.586, 0.594);
  ball(head, enamel, 0, 0.016, 0, 0.626, 0.622, 0.643);
  ball(head, visor, 0, -0.017, -0.118, 0.644, 0.391, 0.564);
  ball(head, 0x48648b, 0, 0.045, -0.145, 0.641, 0.149, 0.545);
  ball(head, ink, 0, -0.205, -0.123, 0.482, 0.166, 0.464);
  for (let s of [-1, 1]) {
    mesh(head, cylinder, chrome, s * 0.312, -0.032, -0.042, 0.089, 0.028, 0.089).rotation.z = PI / 2;
    mesh(head, cylinder, ink, s * 0.327, -0.032, -0.042, 0.059, 0.01, 0.059).rotation.z = PI / 2;
    mesh(
      head,
      new T.TorusGeometry(0.312, 0.012, 6, 40),
      cream,
      s * 0.06,
      0.016,
      0,
      1,
      1.01,
      1,
    ).rotation.y = PI / 2;
  }
  return g;
}
function car(color, player = false) {
  const g = group(scene);
  const part = player ? round : box;
  part(g, color, 0, 0.663, 0, 1.91, 0.69, 4.26, 0.18);
  part(g, ink, 0, 0.381, 0, 1.92, 0.16, 4.13);
  part(g, 0x233954, 0, 1.129, 0.12, 1.734, 0.708, 2.545, 0.25);
  part(g, color, 0, 1.493, 0.11, 1.62, 0.101, 2.079);
  part(g, 0x324664, 0, 1.179, -1.099, 1.666, 0.107, 1.03).rotation.x = -0.61;
  for (const s of [-1, 1]) {
    box(g, color, s * 0.865, 1.227, 0.091, 0.05, 0.512, 0.1);
    box(g, cream, s * 0.626, 0.754, -2.124, 0.488, 0.168, 0.061);
    box(g, player ? rearLamp : red, s * 0.626, 0.775, 2.124, 0.49, 0.194, 0.063);
    for (const j of [-1, 1]) {
      mesh(g, cylinder, rubber, s * 0.891, 0.341, j * 1.32, 0.68, 0.24, 0.68).rotation.z = PI / 2;
      mesh(g, cylinder, chrome, s * 1.016, 0.341, j * 1.32, 0.39, 0.033, 0.39).rotation.z = PI / 2;
    }
  }
  if (player) {
    panel(g, plate, 0, 0.671, 2.14, 0.591, 0.166);
    panel(g, decal, 0, 1.218, 1.396, 0.58, 0.42);
    shade(g, 0, 0, 3.6, 6.8);
  }
  return g;
}
const models = [bike(false), bike(true), car(enamel, true)];
const traffic = Array.from({ length: 32 }, (_, i) => {
  const along = i % 2 === 0,
    s = i % 4 < 2 ? 1 : -1;
  const lane = ((Math.floor(i / 4) % 7) - 3) * 100 + (along ? -1 : 1) * s * 2.6;
  const obj = car(pick([0xfefefe, 0xe44531, 0x2d79af, 0xffb626, 0xd4d4cc, 0x6a8797]));
  obj.rotation.y = along ? (s === 1 ? PI : 0) : (-s * PI) / 2;
  return { obj, along, s, lane, pos: random() * 608 - 304, speed: 6 + random() * 5 };
});
function trafficStep(dt, p) {
  let hit = false;
  for (const t of traffic) {
    t.pos += t.s * t.speed * dt;
    if (Math.abs(t.pos) > 306) t.pos = -t.s * 306;
    const { obj, along, lane, pos } = t;
    obj.position.set(along ? lane : pos, 0, along ? pos : lane);
    obj.visible = dist(p, obj.position) < 137;
    if (
      Math.abs(p.x - obj.position.x) < (along ? 1.6 : 2.6) &&
      Math.abs(p.z - obj.position.z) < (along ? 2.6 : 1.6)
    )
      hit = true;
  }
  return hit;
}
