// Run with node --test tests/local_players/router.test.cjs.
// The marked GML function deliberately uses syntax shared with JavaScript.
// This exercises the actual routing decisions; GameMaker integration still needs a runner.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_debug/scr_debug.gml'), 'utf8');
const marked = source.split('// BEGIN LOCAL PLAYER ROUTER')[1].split('// END LOCAL PLAYER ROUTER')[0];
const context = { array_length: a => a.length, array_create: (n, v) => Array(n).fill(v) };
vm.runInNewContext(marked, context);
const route = context.scr_windows_experimental_route;
function setup(count = 8, first = 4, end = 12) {
  const state = { ports: Array(count + 1).fill(-1), owners: Array(count + 1).fill(''),
    live: Array(count + 1).fill(false), waiting: Array(count + 1).fill(false), armed: Array(count + 1).fill(-1), output: [] };
  const active = Array(count + 1).fill(false);
  const connected = Array(12).fill(false), guid = Array(12).fill(''), confirm = Array(12).fill(false);
  function plug(port, id) { connected[port] = true; guid[port] = id; }
  function unplug(port) { connected[port] = false; guid[port] = ''; confirm[port] = false; }
  function tick() {
    route(state, active, connected, guid, confirm, first, end);
    const out = Array.from(state.output);
    const assigned = out.slice(1).filter(p => p >= 0);
    assert.equal(new Set(assigned).size, assigned.length, 'a port has at most one owner');
    for (const p of assigned) assert.ok(connected[p] && p >= first && p < end);
    return out;
  }
  return {state, active, connected, guid, confirm, plug, unplug, tick};
}
test('every count 1–8, sparse ports and XInput aliases excluded', () => {
  for (let count = 1; count <= 8; count++) {
    const s = setup(count);
    for (let p = 0; p < 4; p++) s.plug(p, 'alias');
    for (let p = 4; p < 4 + count; p++) s.plug(p, 'device' + p);
    assert.deepEqual(s.tick().slice(1), Array.from({length: count}, (_, i) => i + 4));
    assert.deepEqual(s.tick().slice(1), Array.from({length: count}, (_, i) => i + 4));
  }
  const s = setup(); s.plug(11, 'last'); s.plug(7, 'middle');
  assert.deepEqual(s.tick().slice(1, 4), [7, 11, -1]);
});
test('disconnect preserves other owners and requires Start release to reclaim', () => {
  const s = setup(); for (let p = 4; p < 12; p++) s.plug(p, 'id' + p);
  s.tick(); s.active.fill(true); s.unplug(6);
  assert.deepEqual(s.tick().slice(1), [4,5,-1,7,8,9,10,11]);
  s.plug(6, 'id6'); assert.equal(s.tick()[3], -1);
  s.confirm[6] = true; assert.equal(s.tick()[3], -1);
  s.confirm[6] = false; assert.equal(s.tick()[3], 6);
});
test('unique moved model requires confirmation and keeps other seats', () => {
  const s = setup(); s.plug(4, 'A'); s.plug(5, 'B'); s.tick(); s.active[1] = s.active[2] = true;
  s.unplug(4); s.tick(); s.plug(9, 'A');
  assert.deepEqual(s.tick().slice(1, 3), [-1, 5]);
  s.confirm[9] = true; s.tick(); s.confirm[9] = false;
  assert.deepEqual(s.tick().slice(1, 3), [9, 5]);
});
test('replacement cannot take a joined seat and identical moved models stay ambiguous', () => {
  const s = setup(); s.plug(4, 'same'); s.plug(5, 'same'); s.tick(); s.active[1] = s.active[2] = true;
  s.unplug(4); s.unplug(5); s.tick(); s.plug(4, 'different'); s.plug(9, 'same'); s.confirm[9] = true;
  assert.deepEqual(s.tick().slice(1, 3), [-1, -1]);
  // The original port can be explicitly confirmed even for identical models.
  s.plug(4, 'same'); s.tick(); s.confirm[4] = true; s.tick(); s.confirm[4] = false;
  assert.equal(s.tick()[1], 4);
});
test('unjoined unplug frees a seat, joined reservations cannot be stolen', () => {
  const s = setup(); s.plug(4, 'A'); s.plug(8, 'B'); s.tick(); s.active[1] = true;
  s.unplug(4); s.unplug(8); s.plug(10, 'C');
  assert.deepEqual(s.tick().slice(1, 4), [-1, 10, -1]);
});
test('same model on original port requires deliberate confirmation', () => {
  const s = setup(); s.plug(4, 'same'); s.tick(); s.active[1] = true;
  s.unplug(4); s.tick(); s.plug(4, 'same'); assert.equal(s.tick()[1], -1);
  s.confirm[4] = true; s.tick(); s.confirm[4] = false; assert.equal(s.tick()[1], 4);
});
test('unidentified device can reclaim only its original port', () => {
  const s = setup(); s.plug(4, ''); s.tick(); s.active[1] = true;
  s.unplug(4); s.tick(); s.plug(8, ''); s.confirm[8] = true;
  assert.equal(s.tick()[1], -1);
  s.plug(4, ''); s.tick(); s.confirm[4] = true; s.tick(); s.confirm[4] = false; assert.equal(s.tick()[1], 4);
});
test('two simultaneous reconnects do not share a port', () => {
  const s = setup(); s.plug(4, 'A'); s.plug(5, 'B'); s.tick(); s.active[1] = s.active[2] = true;
  s.unplug(4); s.unplug(5); s.tick(); s.plug(8, 'A'); s.plug(9, 'B'); s.tick();
  s.confirm[8] = s.confirm[9] = true; s.tick(); s.confirm[8] = s.confirm[9] = false;
  assert.deepEqual(s.tick().slice(1, 3), [8, 9]);
});

test('a held Start during reconnection must be released before a fresh press', () => {
  const s = setup(); s.plug(4, 'A'); s.tick(); s.active[1] = true;
  s.unplug(4); s.tick(); s.plug(4, 'A'); s.confirm[4] = true;
  assert.equal(s.tick()[1], -1);
  assert.equal(s.tick()[1], -1);
  s.confirm[4] = false; assert.equal(s.tick()[1], -1);
  s.confirm[4] = true; assert.equal(s.tick()[1], -1);
  s.confirm[4] = false; assert.equal(s.tick()[1], 4);
});

test('release must be observed on the same candidate port', () => {
  const s = setup(); s.plug(4, 'A'); s.tick(); s.active[1] = true;
  s.unplug(4); s.tick(); s.plug(8, 'A'); s.tick();
  s.unplug(8); s.plug(9, 'A'); s.confirm[9] = true;
  assert.equal(s.tick()[1], -1);
  s.confirm[9] = false; s.tick(); s.confirm[9] = true; s.tick();
  s.confirm[9] = false; assert.equal(s.tick()[1], 9);
});


test('XInput-only fallback assigns each of its four ports once', () => {
  const s = setup(8, 0, 4);
  for (let p = 0; p < 4; p++) s.plug(p, 'x' + p);
  s.plug(4, 'duplicate-or-other');
  assert.deepEqual(s.tick().slice(1), [0, 1, 2, 3, -1, -1, -1, -1]);
  s.active[1] = true; s.unplug(0); assert.equal(s.tick()[1], -1);
  s.plug(0, 'x0'); s.tick(); s.confirm[0] = true; s.tick();
  s.confirm[0] = false; assert.equal(s.tick()[1], 0);
});

test('family selection cannot route duplicate API ports and protects active reservations', () => {
  const select = context.scr_windows_select_controller_family;
  const ports = Array(9).fill(-1), active = Array(9).fill(false), connected = Array(12).fill(false);
  assert.equal(select(-1, ports, active, connected), -1);
  connected[0] = true; assert.equal(select(-1, ports, active, connected), 0);
  connected[4] = true; assert.equal(select(0, ports, active, connected), 0, 'hotplug does not switch the selected family');
  assert.equal(select(-1, ports, active, connected), 1, 'DirectInput keeps priority at initial selection');
  ports[1] = 0; active[1] = true; connected[0] = false;
  assert.equal(select(0, ports, active, connected), 0, 'disconnected joined seat preserves its reservation');
  active[1] = false; assert.equal(select(0, ports, active, connected), 1, 'switch only when no current device or joined owner remains');
});
