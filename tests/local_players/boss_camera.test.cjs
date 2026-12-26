const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_camera_logic/scr_camera_logic.gml'), 'utf8').replace(/\r\n/g, '\n');
const start = source.indexOf('\t\t\tvar boss_players = 0;');
const end = source.indexOf('\n\t\t}\n\t\t#endregion /* Boss Battle Camera END */', start);
assert.ok(start >= 0 && end > start, 'boss camera block exists');
const camera = source.slice(start, end);
function target(points, autoX = false, autoY = false) {
  const player = Array(9).fill(-1);
  for (const [seat, x, y] of points) player[seat] = { x, y, valueOf: () => 1 };
  const context = { player, global: {max_players: 8}, obj_boss: {x: 400, y: 200},
    is_autoscrolling_horizontal: autoX, is_autoscrolling_vertical: autoY, xx: 7, yy: 9,
    instance_exists: p => p !== -1, mean: (a, b) => (a + b) / 2 };
  vm.runInNewContext(camera, context);
  return [context.xx, context.yy];
}
test('boss camera keeps its solo center', () => {
  assert.deepEqual(target([[1, 200, 100]]), [300, 150]);
});
test('boss camera considers nonconsecutive active players', () => {
  assert.deepEqual(target([[2, 100, 100], [8, 300, 300]]), [300, 200]);
});
test('boss camera considers all eight seats and respects autoscrolling', () => {
  const players = Array.from({length: 8}, (_, i) => [i + 1, i * 20, i * 10]);
  assert.deepEqual(target(players), [235, 117.5]);
  assert.deepEqual(target(players, true, true), [7, 9]);
});
test('boss camera keeps its existing target without active players', () => {
  assert.deepEqual(target([]), [7, 9]);
});
