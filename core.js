'use strict';
// Coordinates are metres. North is -Z and yaw increases clockwise.
const clamp = (v, a, b) => Math.max(a, Math.min(b, v)),
  PI = Math.PI;
const locations = [
  ['Төв шуудан', 6, 22],
  ['Их дэлгүүр', -122, 6],
  ['Сөүлийн гудамж', -180, 106],
  ['Цирк', -94, 173],
  ['Богд хааны музей', -6, 274],
  ['Үндэсний цэцэрлэгт хүрээлэн', 245, 206],
  ['Шангри-Ла', 106, 145],
  ['Бөхийн өргөө', 235, -6],
  ['Зүүн дөрвөн зам', 294, 64],
  ['Сансар', 206, -177],
  ['100 айл', 94, -255],
  ['МУИС', 6, -127],
  ['Тэнгис', -155, -106],
  ['Гандан', -264, -194],
  ['Баруун дөрвөн зам', -294, 42],
  ['Төв номын сан', 6, 147],
  ['УИД • Арын хаалга', -128, -6],
  ['Багшийн дээд', 115, -6],
  ['Дуурийн театр', 6, -66],
  ['Хүүхдийн парк', 136, 194],
  ['Нарантуул', 294, 172],
  ['Зайсан', 39, 294],
  ['Хүннү хороолол', -180, 294],
  ['Вокзал', -238, 206],
].map(([name, x, z]) => ({ name, x, z }));
const cargo = [
  'Халуун кофе',
  'Пицца',
  'Бууз',
  'Цэцгийн баглаа',
  'Ном',
  'Бэлэг',
  'Бичиг баримт',
  'Хүнсний багц',
  'Бялуу',
  'Илгээмж',
];
const fleet = [
  { name: 'Скүүтер', price: 0, speed: 16, acc: 7, turn: 2.1 },
  { name: 'Спорт мото', price: 75000, speed: 24, acc: 10, turn: 2.35 },
  { name: 'Хотын гибрид', price: 125000, speed: 30, acc: 12, turn: 1.75 },
];
const grid = (v) => clamp(Math.round(v / 100) * 100, -300, 300);
const dist = (a, b) => Math.hypot(a.x - b.x, a.z - b.z);
function onRoad(p) {
  return (
    Math.abs(p.x) <= 308 &&
    Math.abs(p.z) <= 308 &&
    Math.min(Math.abs(p.x - grid(p.x)), Math.abs(p.z - grid(p.z))) <= 8
  );
}
function route(a, b) {
  const ax = grid(a.x),
    az = grid(a.z),
    bx = grid(b.x),
    bz = grid(b.z);
  const av = Math.abs(ax - a.x) < Math.abs(az - a.z),
    bv = Math.abs(bx - b.x) < Math.abs(bz - b.z);
  const path = [a];
  function add(x, z) {
    path.push({ x, z });
  }
  if (av !== bv) av ? add(ax, bz) : add(bx, az);
  else if (av && ax !== bx) {
    const k =
      Math.abs(az - a.z) + Math.abs(az - b.z) <= Math.abs(bz - a.z) + Math.abs(bz - b.z) ? az : bz;
    add(ax, k);
    add(bx, k);
  } else if (!av && az !== bz) {
    const k =
      Math.abs(ax - a.x) + Math.abs(ax - b.x) <= Math.abs(bx - a.x) + Math.abs(bx - b.x) ? ax : bx;
    add(k, az);
    add(k, bz);
  }
  path.push(b);
  return { path, length: path.slice(1).reduce((s, p, i) => s + dist(p, path[i]), 0) };
}
function order(id, from) {
  const pickup = locations[(id * 7) % locations.length];
  const drop = locations[id === 0 ? 18 : (id * 5 + 7 + 2 * Math.floor(id / 24)) % locations.length];
  const meters = route(from, pickup).length + route(pickup, drop).length;
  return {
    id,
    pickup,
    drop,
    meters,
    item: cargo[id % 10],
    pay: 5000 + 500 * Math.ceil(meters / 65) + (id % 3) * 1000,
    seconds: Math.ceil(30 + meters / 7),
  };
}
function drive(p, keys, dt, vehicle, wet) {
  const forward = Number(!!keys.up) - Number(!!keys.down);
  const turn = Number(!!keys.right) - Number(!!keys.left);
  const slowdown = keys.brake ? 19 : forward && Math.sign(p.v) !== forward ? 14 : 3.2;
  if (keys.brake || !forward || p.v * forward < 0)
    p.v = Math.sign(p.v) * Math.max(0, Math.abs(p.v) - slowdown * dt * (wet ? 0.8 : 1));
  else p.v = clamp(p.v + forward * vehicle.acc * dt, -6, vehicle.speed);
  p.yaw +=
    (turn * vehicle.turn * dt * (wet ? 0.87 : 1) * Math.sign(p.v) * clamp(Math.abs(p.v) / 2, 0, 1)) /
    (1 + Math.abs(p.v) * 0.027);
  const nx = p.x + Math.sin(p.yaw) * p.v * dt,
    nz = p.z - Math.cos(p.yaw) * p.v * dt;
  if (onRoad({ x: nx, z: nz })) {
    p.x = nx;
    p.z = nz;
    return;
  }
  // Slide along the kerb so a head-on turn never traps the player.
  if (onRoad({ x: nx, z: p.z })) p.x = nx;
  if (onRoad({ x: p.x, z: nz })) p.z = nz;
  p.v *= 0.95;
}
if (typeof module !== 'undefined')
  module.exports = { order, route, drive, locations, fleet, onRoad, dist };
