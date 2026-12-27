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


const multiplayerStart = source.indexOf('\t\t\tvar players_to_follow = [];');
const multiplayerEnd = source.indexOf('\n\t\t}\n\t\t#endregion /* Multiplayer Camera END */', multiplayerStart);
assert.ok(multiplayerStart >= 0 && multiplayerEnd > multiplayerStart, 'multiplayer camera block exists');
const multiplayerCamera = source.slice(multiplayerStart, multiplayerEnd);
function multiplayerTarget(points, width, autoX = false, autoY = false) {
  const player = Array(9).fill(-1);
  for (const [seat, x, y, left = x - 16, right = x + 16] of points)
    player[seat] = {x, y, bbox_left: left, bbox_right: right, valueOf: () => 1};
  const ctx = {player, global: {max_players: 8}, xx: 7, yy: 9,
    is_autoscrolling_horizontal: autoX, is_autoscrolling_vertical: autoY,
    array_length: a => a.length, instance_exists: p => p !== -1,
    min: Math.min, max: Math.max, clamp: (v, a, b) => Math.min(b, Math.max(a, v)),
    view_current: 0, view_get_camera: () => 0, camera_get_view_width: () => width};
  vm.runInNewContext(multiplayerCamera, ctx);
  return [ctx.xx, ctx.yy];
}

test('multiplayer camera preserves the average for up to four players', () => {
  assert.deepEqual(multiplayerTarget([[1, 100, 50], [2, 100, 50], [3, 100, 50], [4, 600, 50]], 600), [225, 50]);
});
test('multiplayer camera fits an outlying player when eight masks fit the view', () => {
  const points = Array.from({length: 8}, (_, i) => [i + 1, i === 7 ? 600 : 100, 50]);
  const [x, y] = multiplayerTarget(points, 600);
  assert.equal(x, 340);
  assert.equal(y, 50);
  assert.ok(x - 300 <= 100 - 16 - 24);
  assert.ok(x + 300 >= 600 + 16 + 24);
});
test('multiplayer camera leaves its existing average alone when the party already fits', () => {
  const points = Array.from({length: 8}, (_, i) => [i + 1, 100 + i * 10, 50]);
  assert.deepEqual(multiplayerTarget(points, 600), [135, 50]);
});
test('multiplayer camera balances an oversized party and leaves autoscroll unchanged', () => {
  const points = [[1, 100, 50], [2, 100, 50], [3, 100, 50], [4, 100, 50], [8, 900, 50]];
  assert.deepEqual(multiplayerTarget(points, 500), [500, 50]);
  assert.deepEqual(multiplayerTarget(points, 500, true, true), [7, 9]);
});
test('multiplayer camera uses actual mask edges for nonconsecutive seats', () => {
  const points = [[1, 100, 50, 40, 120], [2, 100, 50], [3, 100, 50], [5, 100, 50], [8, 500, 50, 480, 560]];
  assert.deepEqual(multiplayerTarget(points, 600), [284, 50]);
});
