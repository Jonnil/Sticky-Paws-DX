// Run with: node --test tests/local_players/public_router.test.cjs
// Exercises the pure four-player GML routing decisions using shared JavaScript syntax.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_debug/scr_debug.gml'), 'utf8');
const context = { array_create: (n, v) => Array(n).fill(v) };
for (const name of ['scr_windows_plan_controller_slots', 'scr_windows_reconnect_slots']) {
  const fn = source.match(new RegExp('function ' + name + '\\([^]*?\\n\\}'));
  assert.ok(fn, name + ' must exist');
  vm.runInNewContext(fn[0], context);
}
const plan = (...args) => Array.from(context.scr_windows_plan_controller_slots(...args));
const reconnect = (...args) => Array.from(context.scr_windows_reconnect_slots(...args));
const ports = () => Array(12).fill(false);

test('public router chooses XInput when both API families are present', () => {
  const connected = ports(); connected[0] = connected[4] = true;
  assert.deepEqual(plan([0, 4, 5, 6, 7], Array(5).fill(false), ports(), connected, false), [0, 0, 1, 2, 3]);
});

test('public router assigns sparse DirectInput ports and parks unused seats uniquely', () => {
  const connected = ports(); connected[7] = connected[11] = true;
  assert.deepEqual(plan([0, 0, 1, 2, 3], Array(5).fill(false), ports(), connected, false).slice(1), [7, 11, 4, 5]);
});

test('public router reserves a joined disconnected port while locked', () => {
  const connected = ports(); connected[5] = connected[8] = true;
  const active = [false, true, true, false, false];
  const result = plan([0, 4, 5, 6, 7], active, ports(), connected, true);
  assert.equal(result[1], 4);
  assert.equal(result[2], 5);
  assert.equal(new Set(result.slice(1)).size, 4);
});

test('public router reclaims a moved unique model but rejects ambiguous models', () => {
  const current = [0, 4, 5, 6, 7], reserved = [false, true, false, false, false];
  const owner = ['', 'A', '', '', ''], guid = Array(12).fill('');
  const connected = ports(), seen = ports();
  guid[9] = 'A'; connected[9] = true;
  assert.equal(reconnect(current, reserved, owner, guid, seen, connected)[1], 9);
  guid[10] = 'A'; connected[10] = true;
  assert.equal(reconnect(current, reserved, owner, guid, seen, connected)[1], 4);
});
