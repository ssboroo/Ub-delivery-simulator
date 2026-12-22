'use strict';
const icons = {
  play: 'M6 4L20 12L6 20Z',
  garage: 'M3 21V8l9-5 9 5v13M7 21V11h10v10M7 15h10M7 19h10',
  help: 'M22 12a10 10 0 1 1-20 0 10 10 0 1 1 20 0M9 9a3 3 0 1 1 4 3q-1 .4-1 2M12 17h.01',
  audio: 'M3 9H7L12 5V19L7 15H3ZM16 8q4 4 0 8M19 5q7 7 0 14',
  mute: 'M3 9H7L12 5V19L7 15H3ZM16 10l5 5M21 10l-5 5',
  full: 'M4 9V4H9M15 4H20V9M20 15V20H15M9 20H4V15',
  close: 'M6 6L18 18M6 18L18 6',
  pause: 'M8 5V19M16 5V19',
  right: 'M4 12h16M13 5l7 7-7 7',
  left: 'M20 12H4M11 5l-7 7 7 7',
  up: 'M12 20V4M5 11l7-7 7 7',
  down: 'M12 4v16M5 13l7 7 7-7',
  brake: 'M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0M9 9h6v6H9Z',
  money: 'M20 8H4V6l14-3v5M4 8v12h16V8M20 12h-5v4h5',
};
const icon = (name) =>
  '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="' + icons[name] + '"/></svg>';
const cash = (n) => n.toLocaleString('en-US') + ' ₮';
const player = { x: 5.8, z: 64, v: 0, yaw: 0 },
  keys = {};
let profile = { money: 50000, owned: [0], vehicle: 0, count: 0, stars: 0, sound: true, quality: true };
const saveKey = 'ubdelivery-v1';
try {
  Object.assign(profile, JSON.parse(localStorage.getItem(saveKey)));
} catch {}
function save() {
  try {
    localStorage.setItem(saveKey, JSON.stringify(profile));
  } catch {
    $('saveStatus').textContent = 'Хадгалах сан хаалттай';
  }
}
let state = 'menu',
  elapsed = 0,
  job = null,
  clock = 0,
  leg = 0,
  weather = 0;
function resize() {
  const w = innerWidth,
    h = innerHeight;
  camera.aspect = w / h;
  camera.updateProjectionMatrix();
  renderer.setPixelRatio(Math.min(devicePixelRatio, profile.quality ? 1.55 : 1));
  renderer.setSize(w, h, false);
  renderer.shadowMap.enabled = profile.quality;
}
window.addEventListener('resize', resize);
resize();
function render() {
  const menu = state === 'menu',
    portrait = camera.aspect < 0.8;
  const index = menu ? 0 : profile.vehicle;
  models.forEach((m, i) => (m.visible = i === index));
  const m = models[index];
  const x = menu ? 5.8 : player.x,
    z = menu ? 64 : player.z,
    yaw = menu ? 0 : player.yaw;
  m.position.set(x, 0, z);
  m.rotation.order = 'YXZ';
  m.rotation.y = -yaw;
  m.rotation.z =
    index === 2
      ? 0
      : menu
        ? -0.05
        : ((keys.left ? 1 : 0) - (keys.right ? 1 : 0)) * Math.min(0.16, Math.abs(player.v) * 0.02);
  if (menu) {
    const r = portrait ? 7.8 : 4.98 + Math.max(0, 1.4 - camera.aspect) * 2;
    camera.position.set(x + r * 0.683, 1.26, z + r * 0.73);
    camera.fov = portrait ? Math.max(49, (2 * Math.atan(0.197 / camera.aspect) * 180) / PI) : 44;
    camera.lookAt(x, portrait ? 1.42 : 1.36, z);
    if (!portrait) camera.rotateY(Math.atan(0.166 * Math.min(2.35, camera.aspect)));
  } else {
    const r = index === 2 ? 8.1 : 5.7;
    camera.position.set(x - Math.sin(yaw) * r, index === 2 ? 4.7 : 3.42, z + Math.cos(yaw) * r);
    camera.fov = 62 + Math.abs(player.v) * 0.32;
    camera.lookAt(x + Math.sin(yaw) * 5, 1, z - Math.cos(yaw) * 5);
  }
  camera.updateProjectionMatrix();
  sky.position.copy(camera.position);
  sun.position.set(x + 17, !menu && weather === 1 ? 35 : 86, z + 25);
  sun.target.position.set(x, 0, z);
  renderer.render(scene, camera);
}
$('play').innerHTML = icon('play') + 'ТОГЛОХ';
$('garage').innerHTML = icon('garage') + 'Гараж';
$('help').innerHTML = icon('help') + 'Заавар';
for (const id of ['full', 'pause', 'close']) $(id).innerHTML = icon(id);
$('audio').innerHTML = icon(profile.sound ? 'audio' : 'mute');
for (const b of document.querySelectorAll('[data-key]')) b.innerHTML = icon(b.dataset.key);
trafficStep(0, player);
render();
$('loading').hidden = true;
let dialog = '',
  toastTimer,
  audioCtx,
  engine,
  volume;
const target = () => job && (leg ? job.drop : job.pickup);
const time = (t) => Math.floor(t / 60) + ':' + String(Math.floor(t % 60)).padStart(2, '0');
function toast(message) {
  clearTimeout(toastTimer);
  $('toast').textContent = message;
  $('toast').hidden = false;
  toastTimer = setTimeout(() => ($('toast').hidden = true), 2200);
}
function sound(freq = 480) {
  if (!profile.sound || !window.AudioContext) return;
  if (!audioCtx) {
    audioCtx = new AudioContext();
    engine = audioCtx.createOscillator();
    volume = audioCtx.createGain();
    engine.type = 'triangle';
    volume.gain.value = 0;
    engine.connect(volume).connect(audioCtx.destination);
    engine.start();
  }
  if (audioCtx.state === 'suspended') audioCtx.resume();
  const osc = audioCtx.createOscillator(),
    gain = audioCtx.createGain(),
    t = audioCtx.currentTime;
  gain.gain.setValueAtTime(0.075, t);
  gain.gain.exponentialRampToValueAtTime(0.0001, t + 0.3);
  osc.frequency.value = freq;
  osc.connect(gain).connect(audioCtx.destination);
  osc.start();
  osc.stop(t + 0.32);
}
function toggleSound() {
  profile.sound = !profile.sound;
  $('audio').innerHTML = icon(profile.sound ? 'audio' : 'mute');
  sound();
  save();
}
function clearInput() {
  for (const key in keys) keys[key] = false;
  document.querySelectorAll('.pressed').forEach((b) => b.classList.remove('pressed'));
}
function modal(name, title, html) {
  dialog = name;
  $('toast').hidden = true;
  clearInput();
  $('overlay').hidden = false;
  $('title').textContent = title;
  $('content').innerHTML = html;
  $('overlay').querySelector('section').scrollTop = 0;
  if (volume) volume.gain.value = 0;
}
function hide() {
  dialog = '';
  $('overlay').hidden = true;
  clearInput();
}
function resume() {
  hide();
  state = 'drive';
  $('menu').hidden = true;
  $('hud').hidden = false;
  applyWeather();
  refresh();
}
function home() {
  hide();
  state = 'menu';
  job = null;
  player.v = 0;
  $('menu').hidden = false;
  $('hud').hidden = true;
  Object.assign(player, { x: 5.8, z: 64, yaw: 0 });
  applyWeather();
  render();
}
function closeDialog() {
  if (dialog === 'result') return orders();
  if (dialog === 'orders' && state === 'drive') return resume();
  if (dialog === 'pause' || dialog === 'map') return resume();
  if (state === 'drive') return pauseGame();
  hide();
}
function help() {
  modal(
    'help',
    'Хэрхэн тоглох вэ?',
    `
 <p>Захиалгаа сонгоод газрын зураг дээрх <em>улбар шар</em> тэмдэг рүү явна. Бараагаа аваад <em>ногоон</em> тэмдэгтэй хаягт хүргээрэй.</p>
 <p><kbd>W</kbd> Хурдасгах &nbsp; <kbd>S</kbd> Ухрах</p>
 <p><kbd>A</kbd> Зүүн &nbsp; <kbd>D</kbd> Баруун &nbsp; <kbd>Space</kbd> Тоормос</p>
 <p><kbd>E</kbd> Бараа авах, өгөх эсвэл захиалга сонгох</p>
 <p><kbd>M</kbd> Газрын зураг &nbsp; <kbd>Esc</kbd> Түр зогсоох</p>
 <p>Мөн сумтай товч, утасны дэлгэц дээрх удирдлагыг ашиглаж болно. Тойрогт ороход унаа автоматаар зогсоно.</p>
 <p>Мөргөлдвөл 3 секунд хасна. Хоцорвол хөлсний 70%-ийг авна. Цагтаа хүргэвэл нэмэлт урамшуулалтай.</p>
 <button class="primary" id="ok">Ойлголоо</button>`,
  );
  $('ok').onclick = closeDialog;
}
function garage() {
  const score = profile.count ? (profile.stars / profile.count).toFixed(1) : '—';
  modal(
    'garage',
    'Миний гараж',
    `
 <div class="between"><em>${cash(profile.money)}</em><span>${profile.count} хүргэлт &nbsp; ★ ${score}</span></div>
 ${fleet
   .map((v, i) => {
     const owned = profile.owned.includes(i),
       current = profile.vehicle === i;
     const label = current ? 'Сонгосон' : owned ? 'Унах' : cash(v.price);
     return (
       '<button class="card" ' +
       (current || (!owned && profile.money < v.price) ? 'disabled' : '') +
       '><div class="between">' +
       v.name +
       '<em>' +
       label +
       '</em></div><div class="sub">' +
       Math.round(v.speed * 3.6) +
       ' км/ц • ' +
       (owned ? 'Миний унаа' : 'Худалдаж авах') +
       '</div></button>'
     );
   })
   .join('')}
 <p>Хүргэлтийн орлогоороо шинэ унаа аваарай.</p>`,
  );
  $('content')
    .querySelectorAll('button')
    .forEach(
      (b, i) =>
        (b.onclick = () => {
          if (!profile.owned.includes(i)) {
            if (profile.money < fleet[i].price) return;
            profile.money -= fleet[i].price;
            profile.owned.push(i);
          }
          profile.vehicle = i;
          save();
          sound(700);
          garage();
        }),
    );
}
function orders() {
  const choices = [0, 1, 2].map((k) => order((profile.count + k * 11) % 30, player));
  modal(
    'orders',
    'Захиалга сонгох',
    `
 <div class="between"><span>${fleet[profile.vehicle].name}</span><em>${cash(profile.money)}</em></div>
 ${choices
   .map(
     (j) => `<button class="card"><div class="between">${j.item}<em>${cash(j.pay)}</em></div>
 <div class="route">${j.pickup.name} ${icon('right')} ${j.drop.name}</div>
 <div class="sub">${Math.round(j.meters)} м &nbsp; • &nbsp; ${time(j.seconds)} &nbsp; • &nbsp; №${j.id + 1}</div></button>`,
   )
   .join('')}
 <button id="roam">Чөлөөтэй аялах</button>`,
  );
  $('content')
    .querySelectorAll('.card')
    .forEach(
      (b, i) =>
        (b.onclick = () => {
          job = choices[i];
          leg = 0;
          clock = job.seconds;
          player.v = 0;
          resume();
          sound(620);
        }),
    );
  $('roam').onclick = () => {
    job = null;
    resume();
  };
}
const modes = ['Нартай', 'Үдэш', 'Бороотой'];
function pauseGame() {
  modal(
    'pause',
    'Түр зогссон',
    `
 <button class="primary" id="continue">Үргэлжлүүлэх</button>
 <button id="conditions">Орчин · ${modes[weather]}</button>
 <button id="quality">Дүрслэл · ${profile.quality ? 'Өндөр' : 'Хөнгөн'}</button>
 <button id="mute">Дуу · ${profile.sound ? 'Асаалттай' : 'Унтраалттай'}</button>
 <button id="tips">Заавар</button>
 <button id="back">${job ? 'Захиалгыг цуцалж цэс рүү буцах' : 'Үндсэн цэс'}</button>`,
  );
  $('continue').onclick = resume;
  $('back').onclick = home;
  $('tips').onclick = help;
  $('conditions').onclick = () => {
    weather = (weather + 1) % 3;
    applyWeather();
    render();
    pauseGame();
  };
  $('quality').onclick = () => {
    profile.quality = !profile.quality;
    resize();
    save();
    render();
    pauseGame();
  };
  $('mute').onclick = () => {
    toggleSound();
    pauseGame();
  };
}
function mapDialog() {
  if (dialog === 'map') return resume();
  modal(
    'map',
    'Хотын зураг',
    '<canvas id="large" width="900" height="900"></canvas><p>' +
      (job ? job.pickup.name + ' → ' + job.drop.name : 'Чөлөөт аялал') +
      '</p><button id="mapClose">Буцах</button>',
  );
  drawMap($('large'), true);
  $('mapClose').onclick = resume;
}
function interact() {
  if (dialog || state !== 'drive') return;
  if (!job) return orders();
  if (dist(player, target()) > 6) return;
  player.v = 0;
  if (!leg) {
    leg = 1;
    sound(760);
    toast('Бараагаа авлаа');
    refresh();
    return;
  }
  const late = clock <= 0,
    stars = late ? 3 : job.hits ? 4 : 5;
  const pay = late ? Math.round(job.pay * 0.7) : job.pay + Math.floor(clock / 5) * 100;
  profile.money += pay;
  profile.stars += stars;
  profile.count++;
  save();
  sound(950);
  modal(
    'result',
    'Хүргэлт амжилттай!',
    `
 <div class="reward">+ ${cash(pay)}</div>
 <div class="between"><em>${'★'.repeat(stars)}</em>${late ? 'Хугацаа хэтэрсэн' : time(clock) + ' үлдсэн'}</div>
 <p>${job.item} • ${job.drop.name}</p><p>Нийт үлдэгдэл &nbsp; ${cash(profile.money)}</p>
 <button class="primary" id="again">Дараагийн захиалга</button><button id="exit">Үндсэн цэс</button>`,
  );
  job = null;
  $('again').onclick = orders;
  $('exit').onclick = home;
}
$('play').onclick = () => {
  sound();
  orders();
};
$('close').onclick = closeDialog;
$('help').onclick = help;
$('garage').onclick = garage;
$('audio').onclick = toggleSound;
$('full').onclick = async () => {
  try {
    if (document.fullscreenElement) await document.exitFullscreen();
    else await document.documentElement.requestFullscreen();
  } catch {
    toast('Бүтэн дэлгэц дэмжихгүй байна');
  }
};
$('mission').onclick = () => (job ? mapDialog() : orders());
$('mini').onclick = mapDialog;
$('pause').onclick = pauseGame;
$('action').onclick = interact;
const codes = {
  KeyW: 'up',
  ArrowUp: 'up',
  KeyS: 'down',
  ArrowDown: 'down',
  KeyA: 'left',
  ArrowLeft: 'left',
  KeyD: 'right',
  ArrowRight: 'right',
  Space: 'brake',
};
window.addEventListener('keydown', (e) => {
  if (e.code === 'Escape' && !e.repeat) {
    if (dialog) closeDialog();
    else if (state === 'drive') pauseGame();
    return;
  }
  if (state !== 'drive') return;
  if (e.code === 'KeyM' && !e.repeat && (!dialog || dialog === 'map')) return mapDialog();
  if (dialog) return;
  if (e.code === 'KeyE' && !e.repeat) interact();
  if (codes[e.code]) {
    e.preventDefault();
    keys[codes[e.code]] = true;
  }
});
window.addEventListener('keyup', (e) => {
  if (codes[e.code]) keys[codes[e.code]] = false;
});
for (const b of document.querySelectorAll('[data-key]')) {
  b.onpointerdown = (e) => {
    b.setPointerCapture(e.pointerId);
    keys[b.dataset.key] = true;
    b.classList.add('pressed');
  };
  b.onlostpointercapture =
    b.onpointercancel =
    b.onpointerup =
      () => {
        keys[b.dataset.key] = false;
        b.classList.remove('pressed');
      };
}
window.addEventListener('blur', () => {
  clearInput();
  if (state === 'drive' && !dialog) pauseGame();
});

function drawMap(canvas, large) {
  const c = canvas.getContext('2d'),
    w = canvas.width,
    cx = w / 2,
    scale = large ? w / 740 : w / 235;
  const X = (x) => cx + (x - (large ? 0 : player.x)) * scale,
    Z = (z) => cx + (z - (large ? 0 : player.z)) * scale;
  function dot(p, r, color) {
    c.beginPath();
    c.arc(X(p.x), Z(p.z), r, 0, PI * 2);
    c.fillStyle = color;
    c.fill();
  }
  c.fillStyle = '#152238';
  c.fillRect(0, 0, w, w);
  c.fillStyle = '#264f53';
  c.fillRect(X(-90), Z(10), 80 * scale, 80 * scale);
  c.fillStyle = '#445671';
  for (let i = -300; i <= 300; i += 100) {
    c.fillRect(X(i - 8), Z(-308), 16 * scale, 616 * scale);
    c.fillRect(X(-308), Z(i - 8), 616 * scale, 16 * scale);
  }
  for (const p of locations) dot(p, large ? 4 : 5, '#9daec5');
  if (job) {
    let color = leg ? '#35e7a1' : '#ff8728';
    const path = route(player, target()).path;
    c.strokeStyle = color;
    c.lineWidth = large ? 9 : 12;
    c.lineJoin = 'round';
    c.beginPath();
    for (const p of path) c.lineTo(X(p.x), Z(p.z));
    c.stroke();
    for (const p of [job.drop, target()]) {
      dot(p, 16, 'white');
      dot(p, 11, p === job.drop ? '#28cb88' : '#ff8728');
    }
  }
  if (large) {
    c.font = 'bold 18px sans-serif';
    c.textAlign = 'center';
    c.lineWidth = 5;
    c.strokeStyle = '#152238';
    c.fillStyle = 'white';
    locations.forEach((p, i) => {
      if (i === 16 && target() !== p) return;
      const x = clamp(X(p.x), 102, w - 102),
        y = Z(p.z) + (i === 7 || i === 19 ? 29 : -20);
      c.strokeText(p.name, x, y, 184);
      c.fillText(p.name, x, y, 184);
    });
  } else {
    c.font = 'bold 27px sans-serif';
    c.fillStyle = '#fff';
    c.fillText('N', cx - 10, 38);
  }
  c.save();
  c.translate(X(player.x), Z(player.z));
  c.rotate(player.yaw);
  c.strokeStyle = '#fff';
  c.lineWidth = 5;
  c.fillStyle = '#2392ff';
  c.beginPath();
  c.moveTo(0, -26);
  c.lineTo(18, 17);
  c.lineTo(0, 10);
  c.lineTo(-18, 17);
  c.closePath();
  c.fill();
  c.stroke();
  c.restore();
}
const marker = group(scene);
const ringMat = new T.MeshBasicMaterial({ color: 0xff8526 });
mesh(marker, new T.TorusGeometry(5.9, 0.114, 6, 48), ringMat, 0, 0.15, 0).rotation.x = PI / 2;
const beacon = mesh(
  marker,
  new T.CylinderGeometry(0.22, 0.22, 13, 16),
  new T.MeshBasicMaterial({ transparent: true, opacity: 0.42 }),
  0,
  6.5,
  0,
);
const pointer = mesh(marker, new T.CylinderGeometry(1.08, 0, 1.5, 5), ringMat, 0, 4, 0);
marker.traverse((m) => {
  m.castShadow = m.receiveShadow = false;
});
marker.visible = false;
const rain = new T.InstancedMesh(
  cube,
  new T.MeshBasicMaterial({ color: 0xdcecff, transparent: true, opacity: 0.54 }),
  480,
);
const rainMatrix = new T.Matrix4().makeScale(0.013, 0.57, 0.013);
const drops = Array.from({ length: 480 }, () => [random() * 34 - 17, random() * 19, random() * 34 - 17]);
scene.add(rain);
rain.frustumCulled = false;
rain.visible = false;
function applyWeather() {
  const n = state === 'menu' ? 0 : weather;
  sky.material.color.set([0xffffff, 0xff9568, 0xa0b4cc][n]);
  sky.children.forEach((m) => m.material.color.set([0xfffaf1, 0xe9ac9a, 0x8195ad][n]));
  scene.fog.color.set([0xffe6c1, 0xe59972, 0x8a9cad][n]);
  scene.fog.far = n === 2 ? 166 : 370;
  sun.color.set(n === 1 ? 0xff9856 : 0xffe3bb);
  sun.intensity = [2.15, 1.51, 0.65][n];
  ambient.intensity = [1.75, 1.01, 1.45][n];
  roadMat.color.set(n === 2 ? 0x98a8b7 : 0xffffff);
  rain.visible = n === 2;
  marker.visible = state === 'drive' && !!job;
  arrows.visible = marker.visible;
}
// Draw the next turns on the asphalt. Reuse the same mesh and matrices for every order.
const arrowGeo = new T.BufferGeometry();
arrowGeo.setAttribute(
  'position',
  new T.Float32BufferAttribute(
    [
      -1, 0, 0.48, 0, 0, -0.54, 0, 0, 0.03, -1, 0, 0.48, 0, 0, 0.03, -1, 0, 1.05, 1, 0, 0.48, 0, 0,
      -0.54, 0, 0, 0.03, 1, 0, 0.48, 0, 0, 0.03, 1, 0, 1.05,
    ],
    3,
  ),
);
const arrows = new T.InstancedMesh(
  arrowGeo,
  new T.MeshBasicMaterial({ color: 0xff8920, side: T.DoubleSide, transparent: true, opacity: 0.81 }),
  14,
);
arrows.frustumCulled = false;
arrows.count = 0;
scene.add(arrows);
function routeArrows(path, color) {
  arrows.material.color.set(color);
  let count = 0,
    offset = 8;
  const transform = new T.Matrix4();
  for (let i = 1; i < path.length && count < 14; i++) {
    const a = path[i - 1],
      b = path[i],
      length = dist(a, b);
    if (!length) continue;
    const dx = (b.x - a.x) / length,
      dz = (b.z - a.z) / length;
    transform.makeRotationY(Math.atan2(-dx, -dz));
    while (offset < length && count < 14) {
      if (i < path.length - 1 || length - offset > 6)
        arrows.setMatrixAt(count++, transform.setPosition(a.x + dx * offset, 0.064, a.z + dz * offset));
      offset += 7;
    }
    offset -= length;
  }
  arrows.count = count;
  arrows.instanceMatrix.needsUpdate = true;
}
function refresh() {
  $('balance').innerHTML = icon('money') + cash(profile.money);
  $('speed').firstChild.textContent = Math.round(Math.abs(player.v) * 3.6);
  $('progress').hidden = !job;
  marker.visible = !!job;
  if (job) {
    const t = target(),
      near = dist(player, t) <= 6,
      nav = route(player, t);
    const color = leg ? '#45e8b1' : '#ff8c27';
    routeArrows(nav.path, color);
    marker.position.set(t.x, 0, t.z);
    ringMat.color.set(color);
    beacon.material.color.set(color);
    $('mission').innerHTML =
      `<div class="sub"><em style="color:${color}">${leg ? 'ХҮРГЭХ' : 'БАРАА АВАХ'}</em> · ${clock > 0 ? time(clock) : 'Хоцорсон'}</div><div>${t.name}</div><div class="sub">${job.item} · ${cash(job.pay)}</div>`;
    $('progress').firstChild.style.width = (clock / job.seconds) * 100 + '%';
    $('action').hidden = !near;
    $('action').textContent =
      (matchMedia('(pointer:coarse)').matches ? '' : 'E · ') + (leg ? 'Хүлээлгэж өгөх' : 'Бараа авах');
    const next = nav.path.slice(1).find((p) => dist(p, player) > 11) || t;
    const d = Math.atan2(next.x - player.x, player.z - next.z) - player.yaw;
    const turn = Math.atan2(Math.sin(d), Math.cos(d));
    const move =
      Math.abs(turn) > 2.42 ? 'down' : Math.abs(turn) < 0.55 ? 'up' : turn > 0 ? 'right' : 'left';
    $('guide').innerHTML = near ? '' : icon(move) + Math.round(nav.length) + ' м';
  } else {
    $('mission').innerHTML = 'Захиалга авах';
    $('guide').innerHTML = '';
    $('action').hidden = true;
  }
  drawMap($('map'), false);
}
let last = performance.now(),
  lastHud = 0,
  collisionDelay = 0;
function tick(dt) {
  elapsed += dt;
  if (job) clock = Math.max(0, clock - dt);
  if (job && dist(player, target()) <= 6) player.v = 0;
  else drive(player, keys, dt, fleet[profile.vehicle], weather === 2);
  collisionDelay -= dt;
  if (trafficStep(dt, player) && collisionDelay <= 0 && Math.abs(player.v) > 2) {
    player.v *= 0.31;
    collisionDelay = 2;
    if (job) {
      clock = Math.max(0, clock - 3);
      job.hits = true;
      toast('Мөргөлдлөө · −3 сек');
    }
    sound(110);
  }
}
function frame(now) {
  const dt = clamp((now - last) / 1000, 0, 0.16);
  last = now;
  if (state === 'drive' && !dialog) {
    const steps = Math.max(1, Math.ceil(dt * 60));
    for (let i = 0; i < steps; i++) tick(dt / steps);
    if (volume) {
      volume.gain.value = profile.sound ? 0.015 + Math.abs(player.v) * 0.0015 : 0;
      engine.frequency.value = 46 + Math.abs(player.v) * 5.4;
    }
    if (rain.visible) {
      rain.position.copy(camera.position);
      drops.forEach(([x, y, z], i) =>
        rain.setMatrixAt(i, rainMatrix.setPosition(x, ((((y - elapsed * 19) % 19) + 19) % 19) - 5, z)),
      );
      rain.instanceMatrix.needsUpdate = true;
    }
    rearLamp.color.set(keys.brake || keys.down ? 0xff0011 : 0xc52823);
    pointer.position.y = 4.3 + Math.sin(elapsed * 3) * 0.4;
    if (now - lastHud > 90) {
      refresh();
      lastHud = now;
    }
    render();
  }
  requestAnimationFrame(frame);
}
requestAnimationFrame(frame);
window.addEventListener('resize', render);
