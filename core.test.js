const { test } = require('node:test');
const assert = require('node:assert/strict');
const { locations, route, order, onRoad, drive, fleet, dist } = require('./core.js');
const spawn = () => ({ x: 5.8, z: 64, v: 0, yaw: 0 });
test('All 30 delivery routes have distinct endpoints, useful payouts and reachable destinations', () => {
  const pairs = new Set();
  for (let i = 0; i < 30; i++) {
    const o = order(i, spawn());
    assert.notEqual(o.pickup, o.drop);
    assert.ok(o.pay > 0 && o.seconds > o.meters / fleet[0].speed);
    pairs.add(o.pickup.name + '/' + o.drop.name);
  }
  assert.equal(pairs.size, 30);
});
test('Navigation stays on roads between every pair of stops', () => {
  for (const from of locations)
    for (const to of locations) {
      const { path, length } = route(from, to);
      assert.ok(length + 0.0001 >= dist(from, to));
      for (let i = 1; i < path.length; i++) {
        const a = path[i - 1],
          b = path[i];
        for (let k = 0; k <= 100; k++) {
          assert.ok(onRoad({ x: a.x + ((b.x - a.x) * k) / 100, z: a.z + ((b.z - a.z) * k) / 100 }));
        }
      }
    }
});
test('Idle input stays still and forward alone completes the starter route', () => {
  const p = spawn(),
    first = order(0, p);
  drive(p, {}, 1 / 60, fleet[0], false);
  assert.deepEqual(p, spawn());
  for (const t of [first.pickup, first.drop]) {
    for (let i = 0; i < 900 && dist(p, t) > 6; i++) drive(p, { up: true }, 1 / 60, fleet[0], false);
    assert.ok(dist(p, t) <= 6);
    p.v = 0;
  }
});
test('Every vehicle can reverse, brake, steer, and stay inside the city', () => {
  for (const vehicle of fleet) {
    const p = spawn();
    drive(p, { down: true }, 1 / 60, vehicle, true);
    assert.ok(p.v < 0);
    drive(p, { brake: true }, 1 / 30, vehicle, true);
    assert.equal(Math.abs(p.v), 0);
    for (let i = 0; i < 3500; i++) {
      drive(p, { up: true, right: i < 90 }, 1 / 60, vehicle, true);
      assert.ok(p.v <= vehicle.speed && onRoad(p));
    }
    assert.ok(p.yaw > 0);
  }
});
