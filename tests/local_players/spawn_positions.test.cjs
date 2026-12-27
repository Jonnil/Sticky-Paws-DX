const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.join(__dirname, '..', '..');
const read = file => fs.readFileSync(path.join(root, file), 'utf8');
const script = read('scripts/scr_player_find_join_spawn/scr_player_find_join_spawn.gml');

function runSpawn({others = [{id: 1, player: 1, x: 500, y: 500}], floor = 538, solid = [], spikes = [], lava = [], enemies = [], abilityPickups = [], regularPickups = [], wallBetween = () => false, width = 1200, height = 900, levelWidth = 0, levelHeight = 0, startX = 500, startY = 500, seat = 8, entry = 'scr_player_find_join_spawn'} = {}) {
  const noone = -4;
  const state = {x: startX, y: startY, id: seat, player: seat, room_width: width, room_height: height, mask_index: -1, sprite_mask: 1,
    spr_player_stand: 2, obj_player: 1, obj_wall: 2, obj_lava: 3, obj_enemy: 4, obj_spikes: 5, obj_spikes_emerge: 6, obj_semisolid_platform: 7,
    obj_ability_upgrade: 8, obj_basic_collectible: 9, obj_big_collectible: 10, obj_key_fragment: 11, obj_extra_life_pickup: 12, obj_hp_pickup: 13,
    obj_level_width: {x: levelWidth}, obj_level_height: {y: levelHeight},
    noone, abs: Math.abs, max: Math.max, min: Math.min, ceil: Math.ceil, sprite_exists: () => true, instance_exists: obj => obj.x > 0 || obj.y > 0,
    instance_number: type => type === 1 ? others.length : type === 8 ? abilityPickups.length : 0,
    instance_find: (type, i) => type === 1 ? others[i] : abilityPickups[i],
    collision_line: (x1, y1, x2, y2) => wallBetween(x1, y1, x2, y2) ? 42 : noone,
    show_debug_message: message => { state.message = message; }, string: String};
  for (const [key, fn] of Object.entries({bbox_left: () => state.x - 16, bbox_right: () => state.x + 15, bbox_top: () => state.y - 22, bbox_bottom: () => state.y + 37})) {
    Object.defineProperty(state, key, {get: fn});
  }
  function intersects(x, y, r) { return x + 15 >= r[0] && x - 16 <= r[2] && y + 37 >= r[1] && y - 22 <= r[3]; }
  state.place_meeting = (x, y, type) => {
    state.collisionQueries = (state.collisionQueries || 0) + 1;
    if (typeof type === 'object') return Math.abs(x - type.x) < 32 && Math.abs(y - type.y) < 60;
    if (type === state.obj_wall) return y + 37 >= floor || solid.some(r => intersects(x, y, r));
    if (type === state.obj_spikes) return spikes.some(r => intersects(x, y, r));
    if (type === state.obj_lava) return lava.some(r => intersects(x, y, r));
    if (type === state.obj_enemy) return enemies.some(r => intersects(x, y, r));
    if ([9, 10, 11, 12, 13].includes(type)) return regularPickups.some(r => intersects(x, y, r));
    return false;
  };
  state.result = vm.runInNewContext(script + '\n' + entry + '();', state);
  return state;
}

test('new player finds supported space away from existing players', () => {
  const state = runSpawn();
  assert.equal(state.result, true);
  assert.equal(state.y, 500);
  assert.ok(Math.abs(state.x - 500) >= 64);
  assert.equal(state.mask_index, 1);
});
test('finds an uneven floor without requiring grid-aligned height', () => {
  const state = runSpawn({floor: 541});
  assert.equal(state.result, true);
  assert.equal(state.y, 503);
});
test('avoids walls, unsafe floor, enemies and an obstructed route', () => {
  const state = runSpawn({spikes: [[400, 538, 450, 550]], lava: [[530, 538, 580, 550]], enemies: [[365, 470, 399, 537]], wallBetween: (_x1, _y1, x2) => x2 > 500});
  assert.equal(state.result, true);
  assert.ok(state.x < 350, `unexpected x ${state.x}`);
});
test('avoids triggering the ability upgrade rectangle and ordinary pickups', () => {
  const state = runSpawn({abilityPickups: [{x: 436, y: 500}], regularPickups: [[548, 470, 580, 537]]});
  assert.equal(state.result, true);
  assert.ok(state.x <= 388 || state.x >= 612, `unexpected x ${state.x}`);
});
test('spreads eight players near a room boundary without collecting the nearby upgrade', () => {
  const players = [{id: 1, player: 1, x: 160, y: 500}];
  for (let seat = 2; seat <= 8; seat++) {
    const state = runSpawn({startX: 160, startY: 500, seat, others: players, abilityPickups: [{x: 288, y: 500}]});
    assert.equal(state.result, true, `no safe position for player ${seat}`);
    for (const other of players) assert.ok(Math.abs(state.x - other.x) >= 64, `players ${seat} and ${other.player} overlap`);
    assert.ok(state.x + 15 < 270 || state.x - 16 > 306, `player ${seat} overlaps the upgrade`);
    players.push({id: seat, player: seat, x: state.x, y: state.y});
  }
  assert.ok(players.some(player => player.x > 160 + 256));
});
test('spreads visually crowded authored starts in an eight-player group', () => {
  const starts = [160, 128, 96, 64, 160, 160, 160, 160];
  const players = starts.map((x, index) => ({id: index + 1, player: index + 1, x, y: 500}));
  for (let seat = 1; seat <= 8; seat++) {
    const self = players[seat - 1];
    const others = players.filter(other => other.id !== seat);
    const options = {startX: self.x, startY: self.y, seat, others, abilityPickups: [{x: 288, y: 500}]};
    const crowded = seat > 4 || runSpawn({...options, entry: 'scr_player_join_spawn_is_crowded'}).result;
    if (crowded) {
      const state = runSpawn(options);
      assert.equal(state.result, true, `no safe position for player ${seat}`);
      self.x = state.x;
      self.y = state.y;
    }
  }
  for (let i = 0; i < players.length; i++) {
    for (let j = 0; j < i; j++) assert.ok(Math.abs(players[i].x - players[j].x) >= 64, `players ${i + 1} and ${j + 1} are crowded`);
  }
});
test('rejects a path where the collision mask clips a thin wall even if the center line is clear', () => {
  const state = runSpawn({solid: [[450, 478, 450, 485]], wallBetween: (_x1, _y1, x2) => x2 > 500});
  assert.equal(state.result, false);
  assert.deepEqual([state.x, state.y], [500, 500]);
});
test('keeps separated authored starts and identifies only earlier overlapping seats', () => {
  const same = runSpawn({entry: 'scr_player_join_spawn_is_crowded', others: [{id: 2, player: 2, x: 500, y: 500}]});
  const adjacent = runSpawn({entry: 'scr_player_join_spawn_is_crowded', others: [{id: 2, player: 2, x: 532, y: 500}]});
  const apart = runSpawn({entry: 'scr_player_join_spawn_is_crowded', others: [{id: 2, player: 2, x: 564, y: 500}]});
  const later = runSpawn({entry: 'scr_player_join_spawn_is_crowded', others: [{id: 9, player: 9, x: 500, y: 500}]});
  assert.equal(same.result, true);
  assert.equal(adjacent.result, true);
  assert.equal(apart.result, false);
  assert.equal(later.result, false);
});
test('falls back to the original start when there is no nearby floor', () => {
  const state = runSpawn({floor: Infinity});
  assert.equal(state.result, false);
  assert.deepEqual([state.x, state.y], [500, 500]);
  assert.match(state.message, /No clear supported join position/);
  assert.ok(state.collisionQueries <= 16000, `unexpected ${state.collisionQueries} collision queries`);
});
test('keeps room boundaries and never teleports through a wall', () => {
  const state = runSpawn({width: 550, wallBetween: (_x1, _y1, x2) => x2 < 500});
  assert.equal(state.result, false);
  assert.deepEqual([state.x, state.y], [500, 500]);
});
test('respects authored level dimensions inside the larger editor room', () => {
  const state = runSpawn({levelWidth: 550, wallBetween: (_x1, _y1, x2) => x2 < 500});
  assert.equal(state.result, false);
  assert.deepEqual([state.x, state.y], [500, 500]);
});
test('uses fallback placement for crowded checkpoints and preserves death respawns', () => {
  const create = read('objects/obj_camera/Create_0.gml');
  const join = read('objects/obj_camera/Step_0.gml');
  const alarm = read('objects/obj_player/Alarm_0.gml');
  const step = read('objects/obj_player/Step_0.gml');
  assert.match(create, /find_join_spawn = checkpoint_start \? initial_player_count > 1 : \(i > 4 \|\| initial_player_count >= 5\)/);
  assert.match(create, /join_spawn_only_if_crowded = checkpoint_start \|\| i <= 4/);
  assert.match(create, /intro_animation = checkpoint_start \? "" :/);
  assert.match(join, /var joining_for_first_time = !global\.player_can_play\[i\]/);
  assert.match(join, /find_join_spawn = joining_for_first_time/);
  assert.ok(alarm.indexOf('sprite_mask = scr_initialize_character_sprite') < alarm.indexOf('join_spawn_ready = true'));
  assert.match(step, /if \(find_join_spawn && join_spawn_ready\s*&& \(!join_spawn_wait_for_cake_scene \|\| !scr_player_join_blocked_by_scene\(\)\)\)/);
  assert.match(step, /intro_animation == "" && \(!join_spawn_only_if_crowded \|\| scr_player_join_spawn_is_crowded\(\)\)/);
});


function checkpointInitialFlags({x = 500, y = 500, inLevel = true, count = 8, seat = 2} = {}) {
  const create = read('objects/obj_camera/Create_0.gml');
  const checkpoint = create.match(/var checkpoint_start = ([^;]+);/);
  const find = create.match(/find_join_spawn = ([^;]+);/);
  const crowded = create.match(/join_spawn_only_if_crowded = ([^;]+);/);
  assert.ok(checkpoint && find && crowded, 'camera spawn flag expressions are present');
  const ctx = {global: {actually_play_edited_level: inLevel, checkpoint_x: x, checkpoint_y: y},
    initial_player_count: count, i: seat};
  return vm.runInNewContext(`var checkpoint_start = ${checkpoint[1]};
    [checkpoint_start, ${find[1]}, ${crowded[1]}]`, ctx);
}
test('checkpoint position uses either axis and skips scenes even without a saved direction', () => {
  assert.deepEqual(Array.from(checkpointInitialFlags({x: 500, y: 0})), [true, true, true]);
  assert.deepEqual(Array.from(checkpointInitialFlags({x: 0, y: 500})), [true, true, true]);
  assert.deepEqual(Array.from(checkpointInitialFlags({x: 0, y: 0})), [false, true, true]);
  assert.deepEqual(Array.from(checkpointInitialFlags({inLevel: false})), [false, true, true]);
  const create = read('objects/obj_camera/Create_0.gml');
  assert.match(create, /if \(checkpoint_start\)\s*\{\s*start_x = global\.checkpoint_x;\s*start_y = global\.checkpoint_y;/);
});
test('checkpoint solo stays put and crowded parties spread for each count up to eight', () => {
  assert.deepEqual(Array.from(checkpointInitialFlags({count: 1, seat: 1})), [true, false, true]);
  for (let count = 2; count <= 8; count++) {
    const players = Array.from({length: count}, (_, i) => ({id: i + 1, player: i + 1, x: 500, y: 500}));
    for (const self of players) {
      const flags = Array.from(checkpointInitialFlags({count, seat: self.player}));
      const options = {seat: self.player, startX: self.x, startY: self.y, others: players.filter(p => p !== self)};
      if (flags[1] && (!flags[2] || runSpawn({...options, entry: 'scr_player_join_spawn_is_crowded'}).result)) {
        const result = runSpawn(options);
        assert.equal(result.result, true, `no safe checkpoint space for ${count} players`);
        self.x = result.x; self.y = result.y;
      }
    }
    assert.deepEqual([players[0].x, players[0].y], [500, 500]);
    for (let i = 1; i < count; i++) for (let j = 0; j < i; j++)
      assert.ok(Math.abs(players[i].x - players[j].x) >= 64, `checkpoint players ${i + 1} and ${j + 1} overlap`);
  }
});
test('first checkpoint seat ignores later seats even if they process first', () => {
  const players = [3, 5, 8].map(seat => ({id: seat, player: seat, x: 500, y: 500}));
  const earlier = runSpawn({seat: 3, startX: 500, startY: 500, others: players.slice(1), entry: 'scr_player_join_spawn_is_crowded'});
  assert.equal(earlier.result, false, 'the first occupied seat ignores later seats');
  assert.equal(runSpawn({seat: 5, startX: 500, startY: 500, others: [players[0], players[2]], entry: 'scr_player_join_spawn_is_crowded'}).result, true);
  for (const self of [...players].reverse()) {
    const flags = Array.from(checkpointInitialFlags({count: players.length, seat: self.player}));
    const options = {seat: self.player, startX: self.x, startY: self.y, others: players.filter(p => p !== self)};
    if (flags[1] && (!flags[2] || runSpawn({...options, entry: 'scr_player_join_spawn_is_crowded'}).result)) {
      const result = runSpawn(options);
      assert.equal(result.result, true); self.x = result.x; self.y = result.y;
    }
  }
  assert.deepEqual([players[0].x, players[0].y], [500, 500]);
  assert.equal(new Set(players.map(p => p.x)).size, 3);
});
test('nonconsecutive checkpoint seats use the first occupied seat as anchor', () => {
  const players = [3, 5, 8].map(seat => ({id: seat, player: seat, x: 500, y: 500}));
  for (const self of players) {
    const options = {seat: self.player, startX: self.x, startY: self.y, others: players.filter(p => p !== self)};
    if (runSpawn({...options, entry: 'scr_player_join_spawn_is_crowded'}).result) {
      const result = runSpawn(options);
      assert.equal(result.result, true); self.x = result.x; self.y = result.y;
    }
  }
  assert.equal(players[0].x, 500);
  assert.equal(new Set(players.map(p => p.x)).size, 3);
});

function pauseReconcile({previous = [1], selected = [2], existing = [], lives = 3, blocked = [], goal = false, paused = false, notice = false, scene = false} = {}) {
  const source = read('scripts/scr_player_move_pause/scr_player_move_pause.gml');
  const start = source.indexOf('function scr_pause_reconcile_players()');
  assert.ok(start >= 0, 'pause reconciliation function missing');
  const maxPlayers = 8, objPlayer = Symbol('obj_player');
  const joined = Array(maxPlayers + 1).fill(false), old = joined.slice();
  previous.forEach(p => { old[p] = true; });
  selected.forEach(p => { joined[p] = true; });
  const slots = Array(maxPlayers + 1).fill(-4), present = [];
  existing.forEach(({seat, x = 420, y = 350}) => { const inst = {player: seat, x, y}; slots[seat] = inst; present.push(inst); });
  const globals = {max_players: maxPlayers, player_can_play: joined, player_lives: lives, goal_active: goal, pause: paused,
    character_for_player: Array.from({length: 9}, (_, i) => `char${i}`),
    voicepack_for_player: Array.from({length: 9}, (_, i) => `voice${i}`),
    skin_for_player: Array.from({length: 9}, (_, i) => `skin${i}`)};
  const canSpawn = Array(9).fill(true); blocked.forEach(p => { canSpawn[p] = false; });
  const ctx = {global: globals, pause_join_pending: true, pause_join_previous: old,
    pause_join_x: 500, pause_join_y: 400, pause_join_left: -2, pause_join_top: -2,
    pause_join_right: 2, pause_join_bottom: 2, can_spawn_player: canSpawn, player: slots, obj_player: objPlayer,
    scr_ability_notice_blocks_players: () => notice,
    scr_player_join_blocked_by_scene: () => scene,
    instance_exists: value => value === objPlayer ? present.length > 0 : present.includes(value),
    instance_nearest: () => present[0],
    instance_create_depth: (x, y) => { const obj = {x, y}; present.push(obj); return obj; }};
  vm.runInNewContext(source.slice(start) + '\nscr_pause_reconcile_players();', ctx);
  return {ctx, present, slots};
}

test('changing to only player 2 in pause spawns at the departing player position', () => {
  const {ctx, present, slots} = pauseReconcile();
  assert.equal(present.length, 1);
  assert.deepEqual([slots[2].x, slots[2].y, slots[2].player], [500, 400, 2]);
  assert.deepEqual([slots[2].custom_character, slots[2].selected_voicepack, slots[2].selected_skin], ['char2', 'voice2', 'skin2']);
  assert.equal(slots[2].find_join_spawn, false);
  assert.equal(slots[2].pause_replacement_recovery, true);
  assert.equal(slots[2].pause_previous_left, -2);
  assert.equal(slots[2].pause_previous_right, 2);
  assert.equal(ctx.pause_join_pending, false);
});
test('newly selected players join near a surviving player and use safe placement', () => {
  const {present, slots} = pauseReconcile({previous: [1], selected: [1, 2], existing: [{seat: 1}]});
  assert.equal(present.length, 2);
  assert.deepEqual([slots[2].x, slots[2].y], [420, 350]);
  assert.equal(slots[2].find_join_spawn, true);
});
test('pause return does not revive an existing dead seat or ignore spawn gates', () => {
  assert.equal(pauseReconcile({previous: [1, 2], selected: [2]}).present.length, 0);
  assert.equal(pauseReconcile({blocked: [2]}).present.length, 0);
  assert.equal(pauseReconcile({lives: 0}).present.length, 0);
  assert.equal(pauseReconcile({goal: true}).present.length, 0);
});
test('pause and an active ability notice defer reconciliation', () => {
  for (const options of [{paused: true}, {notice: true}, {scene: true}]) {
    const {ctx, present} = pauseReconcile(options);
    assert.equal(present.length, 0);
    assert.equal(ctx.pause_join_pending, true);
  }
});

test('pause reconciliation resumes after the scene ends', () => {
  const result = pauseReconcile({scene: true});
  assert.equal(result.present.length, 0);
  assert.equal(result.ctx.pause_join_pending, true);
  result.ctx.scr_player_join_blocked_by_scene = () => false;
  result.ctx.scr_pause_reconcile_players();
  assert.equal(result.slots[2].player, 2);
  assert.equal(result.ctx.pause_join_pending, false);
});

test('a scene actor anchors pause reconciliation until the selected replacement spawns', () => {
  const {ctx, present, slots} = pauseReconcile({previous: [1], selected: [2], existing: [{seat: 1}], scene: true});
  assert.equal(ctx.pause_join_pending, true);
  assert.equal(present.length, 1);
  ctx.scr_player_join_blocked_by_scene = () => false;
  const pauseSource = read('scripts/scr_player_move_pause/scr_player_move_pause.gml');
  const start = pauseSource.indexOf('function scr_player_finish_scene_departure()');
  const end = pauseSource.indexOf('/* Called by the persistent level camera', start);
  const camera = {player: slots};
  const actor = {global: ctx.global, obj_camera: camera, player: 1, scene_departure_pending: true, scene_departure_scene_lock: false, scene_departure_restore_move: false,
    intro_animation: '', can_move: false, scr_player_join_blocked_by_scene: () => false,
    instance_exists: value => value === camera || present.includes(value),
    instance_destroy: () => { actor.destroyed = true; }};
  vm.runInNewContext(pauseSource.slice(start, end), actor);
  assert.equal(actor.scr_player_finish_scene_departure(), false, 'keep the only actor while P2 is absent');
  ctx.scr_pause_reconcile_players();
  assert.equal(present.length, 2);
  assert.equal(slots[2].player, 2);
  assert.equal(actor.scr_player_finish_scene_departure(), true);
  assert.equal(actor.destroyed, true);
});

test('temporarily blocked newly selected seat retries without another player present', () => {
  const {ctx, present, slots} = pauseReconcile({blocked: [2]});
  assert.equal(present.length, 0);
  assert.equal(ctx.pause_join_pending, true);
  ctx.can_spawn_player[2] = true;
  ctx.scr_pause_reconcile_players();
  assert.equal(present.length, 1);
  assert.deepEqual([slots[2].x, slots[2].y, slots[2].player], [500, 400, 2]);
  assert.equal(ctx.pause_join_pending, false);
});


function runReplacementRecovery({walls = [], startX = 500, startY = 500, oldWidth = 2, newWidth = 5, hazards = [], pickups = [], levelWidth = 0, levelHeight = 0} = {}) {
  const state = {x: startX, y: startY, mask_index: 2, sprite_mask: 2, spr_player_stand: 2,
    image_index: 3, image_xscale: 1, image_yscale: 1, image_angle: 0,
    room_width: 1000, room_height: 1000, obj_wall: 10, obj_lava: 11, obj_enemy: 12, obj_spikes: 13, obj_spikes_emerge: 14,
    obj_ability_upgrade: 20, obj_basic_collectible: 15, obj_big_collectible: 16, obj_key_fragment: 17, obj_extra_life_pickup: 18, obj_hp_pickup: 19,
    instance_number: () => 0, obj_level_width: {x: levelWidth}, obj_level_height: {y: levelHeight},
    instance_exists: obj => obj.x > 0 || obj.y > 0, min: Math.min,
    sprite_exists: id => id === 2, noone: -4,
    ds_list_create: () => [], ds_list_destroy: () => {}, ds_list_clear: list => { list.length = 0; },
    ds_list_size: list => list.length, ds_list_find_value: (list, i) => list[i],
    ds_list_find_index: (list, value) => list.indexOf(value), array_create: (n, value) => Array(n).fill(value),
    show_debug_message: message => { state.message = message; }, calls: 0};
  const half = () => newWidth * Math.abs(state.image_xscale);
  for (const [key, fn] of Object.entries({bbox_left: () => state.x - half(), bbox_right: () => state.x + half(),
    bbox_top: () => state.y - 2, bbox_bottom: () => state.y + 2})) Object.defineProperty(state, key, {get: fn});
  const intersects = (x, y, r) => x + half() >= r.x1 && x - half() <= r.x2 && y + 2 >= r.y1 && y - 2 <= r.y2;
  state.place_meeting = (x, y, type) => { state.calls++; return (type === 10 ? walls : type === 15 ? pickups : hazards.filter(r => r.type === type)).some(r => intersects(x, y, r)); };
  state.instance_place_list = (x, y, type, list) => { state.calls++; for (const wall of walls) if (intersects(x, y, wall)) list.push(wall); return list.length; };
  state.collision_rectangle = (x1, y1, x2, y2) => { state.calls++; return walls.some(w => x2 >= w.x1 && x1 <= w.x2 && y2 >= w.y1 && y1 <= w.y2) ? 1 : -4; };
  state.oldWidth = oldWidth;
  state.result = vm.runInNewContext(script + '\nscr_player_recover_pause_spawn(-oldWidth, -2, oldWidth, 2);', state);
  return state;
}

test('pause replacement keeps the exact position when its new mask is clear', () => {
  const state = runReplacementRecovery();
  assert.equal(state.result, true);
  assert.deepEqual([state.x, state.y], [500, 500]);
});
test('pause replacement moves a larger mask away from an overlapping wall', () => {
  const state = runReplacementRecovery({walls: [{x1: 504, x2: 520, y1: 0, y2: 999}]});
  assert.equal(state.result, true);
  assert.deepEqual([state.x, state.y], [498, 500]);
  assert.equal(state.mask_index, 2);
  assert.deepEqual([state.image_index, state.image_xscale, state.image_yscale, state.image_angle], [3, 1, 1, 0]);
});
test('pause replacement does not cross a wall when neither side has room', () => {
  const state = runReplacementRecovery({walls: [{x1: 496, x2: 497, y1: 0, y2: 999}, {x1: 503, x2: 504, y1: 0, y2: 999}]});
  assert.equal(state.result, false);
  assert.deepEqual([state.x, state.y], [500, 500]);
  assert.match(state.message, /No safe route/);
  assert.ok(state.calls < 800, `unexpected ${state.calls} collision queries`);
});
test('pause replacement stays put when old bounds cannot prove a clear path', () => {
  const state = runReplacementRecovery({oldWidth: 6, walls: [{x1: 504, x2: 520, y1: 0, y2: 999}]});
  assert.equal(state.result, false);
  assert.deepEqual([state.x, state.y], [500, 500]);
  assert.match(state.message, /Cannot verify the previous player bounds/);
});
test('pause replacement does not enter a new wall while escaping another', () => {
  const state = runReplacementRecovery({walls: [{x1: 504, x2: 520, y1: 0, y2: 999}, {x1: 480, x2: 494, y1: 0, y2: 999}]});
  assert.equal(state.result, false);
  assert.deepEqual([state.x, state.y], [500, 500]);
});

for (const [label, type] of [['lava', 11], ['enemy', 12], ['spikes', 13], ['emerging spikes', 14]]) {
  test(`pause replacement refuses ${label} at candidate positions`, () => {
    const state = runReplacementRecovery({walls: [{x1: 504, x2: 520, y1: 0, y2: 999}],
      hazards: [{type, x1: 0, x2: 499, y1: 0, y2: 999}]});
    assert.equal(state.result, false);
    assert.deepEqual([state.x, state.y], [500, 500]);
  });
}
test('pause replacement refuses nearby pickups at candidate positions', () => {
  const state = runReplacementRecovery({walls: [{x1: 504, x2: 520, y1: 0, y2: 999}],
    pickups: [{x1: 0, x2: 499, y1: 0, y2: 999}]});
  assert.equal(state.result, false);
  assert.deepEqual([state.x, state.y], [500, 500]);
});
test('pause replacement respects authored bounds within the larger room', () => {
  const state = runReplacementRecovery({levelWidth: 500, walls: [{x1: 504, x2: 520, y1: 0, y2: 999}]});
  assert.equal(state.result, true);
  assert.deepEqual([state.x, state.y], [494, 500]);
});

for (const [label, type] of [['lava', 11], ['enemy', 12], ['spikes', 13], ['emerging spikes', 14]]) {
  test(`pause replacement avoids initial ${label} overlap even without a wall`, () => {
    const state = runReplacementRecovery({hazards: [{type, x1: 504, x2: 520, y1: 0, y2: 999}]});
    assert.equal(state.result, true);
    assert.deepEqual([state.x, state.y], [498, 500]);
  });
}
test('pause replacement avoids an initial pickup overlap without a wall', () => {
  const state = runReplacementRecovery({pickups: [{x1: 504, x2: 520, y1: 0, y2: 999}]});
  assert.equal(state.result, true);
  assert.deepEqual([state.x, state.y], [498, 500]);
});
test('pause replacement moves inside authored bounds even without a wall overlap', () => {
  const state = runReplacementRecovery({levelWidth: 500});
  assert.equal(state.result, true);
  assert.deepEqual([state.x, state.y], [494, 500]);
});


function pendingSceneSpawn({waiting = true, scene = true, intro = 'cake_stolen', crowded = true} = {}) {
  const step = read('objects/obj_player/Step_0.gml');
  const start = step.indexOf('if (find_join_spawn && join_spawn_ready');
  const end = step.indexOf('\nability_jumped_this_step', start);
  assert.ok(start >= 0 && end > start, 'pending spawn block exists');
  const create = read('objects/obj_camera/Create_0.gml');
  const playerCreate = read('objects/obj_player/Create_0.gml');
  assert.match(create, /join_spawn_wait_for_cake_scene = intro_animation == "cake_stolen"/);
  assert.match(playerCreate, /join_spawn_wait_for_cake_scene = false/);
  const state = {find_join_spawn: true, join_spawn_ready: true, join_spawn_wait_for_cake_scene: waiting,
    intro_animation: intro, join_spawn_only_if_crowded: true, scene, calls: 0,
    scr_player_join_blocked_by_scene() { return state.scene; },
    scr_player_join_spawn_is_crowded: () => crowded,
    scr_player_find_join_spawn() { state.calls++; }};
  state.tick = () => vm.runInNewContext(step.slice(start, end), state);
  return state;
}
test('cake intro keeps initial spacing pending until every scene actor finishes', () => {
  const state = pendingSceneSpawn();
  state.tick();
  assert.equal(state.find_join_spawn, true);
  assert.equal(state.calls, 0);
  state.intro_animation = '';
  state.tick();
  assert.equal(state.find_join_spawn, true, 'another active scene actor still blocks placement');
  state.scene = false;
  state.tick();
  assert.equal(state.find_join_spawn, false);
  assert.equal(state.calls, 1);
  state.tick();
  assert.equal(state.calls, 1, 'placement is only attempted once');
});
test('other scripted scenes keep their previous placement behavior', () => {
  const state = pendingSceneSpawn({waiting: false, intro: 'ending'});
  state.tick();
  assert.equal(state.find_join_spawn, false);
  assert.equal(state.calls, 0);
});
test('the first uncrowded seat remains on its authored start after the scene', () => {
  const state = pendingSceneSpawn({scene: false, intro: '', crowded: false});
  state.tick();
  assert.equal(state.find_join_spawn, false);
  assert.equal(state.calls, 0);
});
