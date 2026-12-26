const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.join(__dirname, '..', '..');
const source = fs.readFileSync(path.join(root, 'scripts/scr_start_intro_animations/scr_start_intro_animations.gml'), 'utf8').replace(/^#(?:end)?region.*$/gm, '');
const cameraCreate = fs.readFileSync(path.join(root, 'objects/obj_camera/Create_0.gml'), 'utf8');

function makeRoom(hasCamera = true, hasGoal = false) {
  const camera = hasCamera ? {intro_scene_initialized: false} : null;
  const created = [];
  const state = {x: 100, y: 200, player: 1, cutscene_time: 1, sprite_width: 32,
    sprite_run: 'run', sprite_sitting_eat_closed_mouth: 'sitting',
    obj_camera: 'camera', obj_goal: 'goal', obj_chair_and_table: 'chair', obj_cake: 'cake',
    obj_cake_stealing_enemy: 'thief', obj_catlyn_working: 'npc',
    instance_nearest: (_x, _y, object) => object === 'camera' ? camera : (object === 'goal' && hasGoal ? {x: 900, bbox_bottom: 650} : null),
    instance_exists: instance => instance !== null && (instance !== 'goal' || hasGoal),
    instance_create_depth: (x, y, depth, object) => { created.push({x, y, depth, object}); return {}; },
    instance_destroy: () => { if (!hasGoal) throw new Error('an authored goal was unexpectedly destroyed'); state.destroyed = (state.destroyed || 0) + 1; }};
  vm.createContext(state);
  vm.runInContext(source, state);
  return {state, camera, created};
}

test('cake scene is created once for nonconsecutive players and all players animate', () => {
  const {state, created} = makeRoom();
  for (const player of [2, 5, 8]) {
    state.player = player;
    state.intro_animation_sprite = null;
    state.intro_animation_cake_stolen();
    assert.equal(state.intro_animation_sprite, 'sitting');
  }
  assert.deepEqual(created.map(item => item.object), ['chair', 'cake', 'thief']);
});
test('ending scene creates one NPC and thief but initializes every player', () => {
  const {state, created} = makeRoom();
  for (const player of [1, 4, 8]) {
    state.player = player;
    state.intro_animation_sprite = null;
    state.intro_animation_ending();
    assert.equal(state.intro_animation_sprite, 'run');
    assert.equal(state.x, -48);
  }
  assert.deepEqual(created.map(item => item.object), ['npc', 'thief']);
});
test('ending retains the existing goal replacement once for the shared scene', () => {
  const {state, created} = makeRoom(true, true);
  state.intro_animation_ending();
  state.intro_animation_ending();
  assert.deepEqual(created.map(item => item.object), ['npc', 'chair', 'thief']);
  assert.equal(state.destroyed, 1);
});
test('a fresh camera starts a fresh scene after reentering a room', () => {
  assert.match(cameraCreate, /intro_scene_initialized = false/);
  const first = makeRoom();
  first.state.intro_animation_cake_stolen();
  const second = makeRoom();
  second.state.intro_animation_cake_stolen();
  assert.equal(first.created.length, 3);
  assert.equal(second.created.length, 3);
});
test('single-player scene still initializes when no camera exists', () => {
  const {state, created} = makeRoom(false);
  state.intro_animation_cake_stolen();
  assert.deepEqual(created.map(item => item.object), ['chair', 'cake', 'thief']);
});
