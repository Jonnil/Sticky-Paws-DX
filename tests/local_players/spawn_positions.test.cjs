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
test('uses fallback placement for extra starts but preserves checkpoint and death respawns', () => {
  const create = read('objects/obj_camera/Create_0.gml');
  const join = read('objects/obj_camera/Step_0.gml');
  const alarm = read('objects/obj_player/Alarm_0.gml');
  const step = read('objects/obj_player/Step_0.gml');
  assert.match(create, /find_join_spawn = \(i > 4 \|\| initial_player_count >= 5\) && !\(\(global\.checkpoint_x > 0 \|\| global\.checkpoint_y > 0\)/);
  assert.match(create, /join_spawn_only_if_crowded = i <= 4/);
  assert.match(join, /var joining_for_first_time = !global\.player_can_play\[i\]/);
  assert.match(join, /find_join_spawn = joining_for_first_time/);
  assert.ok(alarm.indexOf('sprite_mask = scr_initialize_character_sprite') < alarm.indexOf('join_spawn_ready = true'));
  assert.match(step, /if \(find_join_spawn && join_spawn_ready\)/);
  assert.match(step, /intro_animation == "" && \(!join_spawn_only_if_crowded \|\| scr_player_join_spawn_is_crowded\(\)\)/);
});
