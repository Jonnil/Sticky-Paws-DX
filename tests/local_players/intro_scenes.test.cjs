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


const pauseSource = fs.readFileSync(path.join(root, 'scripts/scr_player_move_pause/scr_player_move_pause.gml'), 'utf8');
const returnSource = fs.readFileSync(path.join(root, 'objects/obj_player/Other_4.gml'), 'utf8');

function runRoomReturn({scene = 'cake_stolen', selected = false, connected = true, hadPad = true, checkpoint = false} = {}) {
  const state = {player: 1, controller_connected: hadPad, spawned_from_checkpoint: checkpoint,
    intro_animation: scene, scene_departure_pending: false,
    global: {max_players: 8, player_slot: [0, 0], player_can_play: [false, selected]},
    scr_device_is_connected: () => connected, instance_destroy: () => { state.destroyed = true; }};
  const end = returnSource.indexOf('#endregion');
  const region = returnSource.slice(0, end).replace(/\r\n/g, '\n').replace(/^#region.*$/gm, '').replace(/\bexit;/g, 'return;')
    .replace('if (player == i && controller_connected && !scr_device_is_connected(global.player_slot[i]))\n\t|| (player == i && !global.player_can_play[i])',
      'if ((player == i && controller_connected && !scr_device_is_connected(global.player_slot[i])) || (player == i && !global.player_can_play[i]))');
  vm.runInNewContext('(function () {\n' + region + '\n})();', state);
  return state;
}
function departureFixture({selected = false, blocked = false, activeSeats = []} = {}) {
  const live = new Set(activeSeats.map(seat => `instance${seat}`));
  const camera = {player: Array.from({length: 9}, (_, i) => `instance${i}`)};
  const playing = Array(9).fill(false); playing[1] = selected;
  activeSeats.forEach(seat => { playing[seat] = true; });
  const state = {scene_departure_pending: true, scene_departure_scene_lock: false, scene_departure_restore_move: false, intro_animation: 'cake_stolen', can_move: false, player: 1,
    global: {max_players: 8, player_can_play: playing}, obj_camera: camera,
    scr_player_join_blocked_by_scene: () => blocked,
    instance_exists: value => value === camera || live.has(value),
    instance_destroy: () => { state.destroyed = true; }};
  const start = pauseSource.indexOf('function scr_player_finish_scene_departure()');
  const end = pauseSource.indexOf('/* Called by the persistent level camera', start);
  assert.ok(start >= 0 && end > start);
  vm.runInNewContext(pauseSource.slice(start, end), state);
  return {state, live, camera, setBlocked: value => { blocked = value; }};
}
test('deselection and controller loss keep a scene actor until the intro completes', () => {
  for (const options of [{selected: false, connected: true}, {selected: true, connected: false}]) {
    const actor = runRoomReturn(options);
    assert.equal(actor.scene_departure_pending, true);
    assert.equal(actor.destroyed, undefined);
    if (!options.connected) assert.equal(actor.controller_connected, false);
  }
  assert.equal(runRoomReturn({scene: '', selected: false}).destroyed, true, 'ordinary deselection retains the existing behavior');
  assert.equal(runRoomReturn({selected: false, checkpoint: true}).destroyed, true, 'a skipped checkpoint scene is not retained');
});
test('a retained actor stays locked while another player is still in a scene', () => {
  const f = departureFixture({blocked: true});
  assert.equal(f.state.scr_player_finish_scene_departure(), false, 'the actor has not finished its own scene');
  f.state.intro_animation = ''; f.state.can_move = true;
  assert.equal(f.state.scr_player_finish_scene_departure(), true);
  assert.equal(f.state.can_move, false);
  assert.equal(f.state.destroyed, undefined);
  f.setBlocked(false);
  assert.equal(f.state.scr_player_finish_scene_departure(), false);
  assert.equal(f.state.can_move, true);
  assert.equal(f.state.scene_departure_pending, true, 'keep an anchor while replacement is missing');
  f.state.can_move = false;
  assert.equal(f.state.scr_player_finish_scene_departure(), false);
  assert.equal(f.state.can_move, false, 'another movement lock is not overwritten while waiting');
});
test('a deselected actor leaves only after the selected replacement actually exists', () => {
  const f = departureFixture(); f.state.intro_animation = '';
  f.state.global.player_can_play[2] = true;
  assert.equal(f.state.scr_player_finish_scene_departure(), false);
  assert.equal(f.state.destroyed, undefined, 'selected but missing is not a replacement');
  f.live.add(f.camera.player[2]);
  assert.equal(f.state.scr_player_finish_scene_departure(), true);
  assert.equal(f.state.destroyed, true);
});
test('a selected actor survives controller loss or reselection after the scene', () => {
  const f = departureFixture({selected: true}); f.state.intro_animation = ''; f.state.can_move = true;
  assert.equal(f.state.scr_player_finish_scene_departure(), false);
  assert.equal(f.state.scene_departure_pending, false);
  assert.equal(f.state.destroyed, undefined);
  assert.equal(f.state.can_move, true);
});
test('repeated pause keeps the original pending seat snapshot', () => {
  const camera = {pause_join_pending: false, pause_join_previous: Array(9).fill(false)};
  const state = {obj_camera: camera, x: 500, y: 400, bbox_left: 484, bbox_right: 516, bbox_top: 378, bbox_bottom: 437,
    global: {max_players: 8, player_can_play: [false, true, false, false, false, false, false, false, false]}};
  const start = pauseSource.indexOf('function scr_pause_capture_join_state()');
  const end = pauseSource.indexOf('/* Keep a departed scene actor', start);
  assert.ok(start >= 0 && end > start);
  vm.runInNewContext(pauseSource.slice(start, end), state);
  state.scr_pause_capture_join_state();
  assert.equal(camera.pause_join_x, 500);
  assert.equal(camera.pause_join_previous[1], true);
  state.x = 800; state.global.player_can_play[1] = false; state.global.player_can_play[2] = true;
  state.scr_pause_capture_join_state();
  assert.equal(camera.pause_join_x, 500);
  assert.equal(camera.pause_join_previous[1], true);
  assert.equal(camera.pause_join_previous[2], false);
  camera.pause_join_pending = false;
  state.scr_pause_capture_join_state();
  assert.equal(camera.pause_join_x, 800);
  assert.equal(camera.pause_join_previous[2], true);
});
