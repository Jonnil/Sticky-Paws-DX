// Source-derived layout checks. These do not replace a GameMaker visual test.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_draw_show_controls/scr_draw_show_controls.gml'), 'utf8');
const start = source.indexOf('function scr_control_prompt_pages(');
const end = source.indexOf('\n/* Merge matching displayed bindings', start);
assert.ok(start >= 0 && end > start);
const context = { array_length: a => a.length, array_push: (a, v) => a.push(v),
  is_undefined: v => v === undefined, min: Math.min, max: Math.max, floor: Math.floor };
vm.runInNewContext(source.slice(start, end), context);
const clockStart = source.indexOf('function scr_control_prompt_page_number(');
assert.ok(clockStart >= 0 && clockStart < start);
vm.runInNewContext(source.slice(clockStart, start).replace(/\bmod\b/g, '%'), context);

function column(action, players, x) {
  return { action_index: action, x, scale: 1, groups: players.map(p => ({ player: p })) };
}
function band(columns) {
  return { columns, max_rows: Math.max(...columns.map(c => c.groups.length)) };
}

test('eight different bindings retain player order across bounded pages', () => {
  const bands = [band([column(0, [1, 2, 3, 4, 5, 6, 7, 8], 32),
    column(1, [1, 2, 3, 4, 5, 6, 7, 8], 210)])];
  const pages = context.scr_control_prompt_pages(bands, 4);
  assert.equal(pages.length, 2);
  assert.ok(pages.every(p => p.rows <= 4));
  for (const action of [0, 1]) {
    const players = Array.from(pages).flatMap(p => Array.from(p.bands).flatMap(b => Array.from(b.columns)
      .filter(c => c.action_index === action).flatMap(c => Array.from(c.groups, g => g.player))));
    assert.deepEqual(players, [1, 2, 3, 4, 5, 6, 7, 8]);
  }
});

test('short columns are omitted from later slices without repeating their prompts', () => {
  const pages = context.scr_control_prompt_pages([band([
    column(0, [1, 2, 3, 4, 5, 6, 7, 8], 32), column(1, [1, 4], 210)
  ])], 4);
  assert.equal(pages[0].bands[0].columns.length, 2);
  assert.equal(pages[1].bands[0].columns.length, 1);
  assert.equal(pages[1].bands[0].columns[0].x, 32);
});

test('multiple action bands use all available rows without overflowing', () => {
  const bands = [band([column(0, [1, 2], 32)]), band([column(1, [1, 2], 32)]),
    band([column(2, [1, 2, 3], 32)])];
  const pages = context.scr_control_prompt_pages(bands, 4);
  assert.deepEqual(Array.from(pages, p => p.rows), [4, 3]);
  assert.deepEqual(Array.from(pages, p => Array.from(p.bands, b => b.columns[0].action_index)), [[0, 1], [2]]);
});

test('page row allowance leaves the indicator and prompts on a 480 by 270 GUI', () => {
  const height = 270, rowHeight = 42, bottom = height - 22;
  const capacity = Math.max(1, Math.floor((height - 44) / rowHeight));
  const pages = context.scr_control_prompt_pages([band([column(0, [1, 2, 3, 4, 5, 6, 7, 8], 32)])], capacity - 1);
  for (const page of pages) {
    const headingY = bottom - Math.max(0, page.rows - 1) * rowHeight - rowHeight;
    assert.ok(headingY - rowHeight / 2 >= 0);
    assert.ok(bottom + rowHeight / 2 < height);
  }
});

test('gameplay paging leaves space for the level while pause may use the available height', () => {
  for (const [width, height] of [[480, 270], [960, 540], [1280, 720], [1920, 1080]]) {
    const rowHeight = 42 * 1.25;
    const capacity = context.scr_control_prompt_row_capacity(height, rowHeight, false);
    const paused = context.scr_control_prompt_row_capacity(height, rowHeight, true);
    assert.ok(capacity <= 4, `${width}x${height} gameplay`);
    assert.ok(capacity * rowHeight <= height * 0.4, `${width}x${height} uses at most 40% for rows`);
    assert.ok(paused >= capacity, `${width}x${height} pause`);
    const pages = context.scr_control_prompt_pages([band([column(0, [1,2,3,4,5,6,7,8], 32)])], Math.max(1, capacity - 1));
    const bottom = height - Math.max(22, rowHeight * 0.5);
    for (const page of pages) {
      const heading = bottom - page.rows * rowHeight;
      assert.ok(heading - rowHeight * 0.5 >= 0, `${width}x${height} heading fits`);
      assert.ok(bottom + rowHeight * 0.5 <= height, `${width}x${height} prompts fit`);
    }
  }
});

test('very short views use two rows when possible and hide the heading when only one fits', () => {
  const row = 52.5;
  assert.equal(context.scr_control_prompt_row_capacity(270, row, false), 2);
  assert.equal(context.scr_control_prompt_row_capacity(110, row, false), 2);
  assert.equal(context.scr_control_prompt_row_capacity(80, row, false), 1);
  assert.match(source, /_legend_separate = _row_capacity > 1;/);
  assert.match(source, /if \(_paged && _row_capacity > 1\)/);
});

test('a newly visible set starts on page one even after earlier pages advanced', () => {
  let page = context.scr_control_prompt_page_number(1, 0, 3, 1000);
  assert.equal(page.number, 0);
  page = context.scr_control_prompt_page_number(3, page.started, 3, 6000);
  assert.equal(page.number, 1);
  // The draw path resets the previous count to one while the set is hidden.
  page = context.scr_control_prompt_page_number(1, page.started, 3, 20000);
  assert.equal(page.number, 0);
  assert.equal(page.started, 20000);
});

test('capture and clean-screenshot hiding reset the paging state', () => {
  const camera = fs.readFileSync(path.join(__dirname, '../../objects/obj_camera/Draw_64.gml'), 'utf8');
  const pause = fs.readFileSync(path.join(__dirname, '../../objects/obj_pause/Draw_64.gml'), 'utf8');
  assert.match(camera, /if \(capture_mode_hides_ui\)[\s\S]*?grouped_control_page_count = 1;/);
  assert.match(pause, /if \(hide_menu_for_clean_screenshots[^\n]*\) grouped_control_page_count = 1;/);
});

function joinPromptFixture() {
  const noone = -4;
  const actions = {dive: 0, jump: 1, crouch: 2, run: 3, left: 4, right: 5, down: 6, up: 7, accept: 8, crouch_toggle: 9, run_toggle: 10};
  const inputs = {key: 0, gp: 1};
  const bindings = Array.from({length: 2}, () => Array.from({length: 9}, () => Array.from({length: 3}, () => Array(11).fill(noone))));
  const slots = [-1, 0, 4, 5, -1, -1, -1, -1, -1];
  const connected = new Set([0, 4, 5]);
  for (const p of [1, 2, 3]) { bindings[1][p][1][actions.accept] = 100; bindings[1][p][1][actions.jump] = 101; }
  bindings[0][4][1][actions.accept] = 90;
  const objPlayer = Symbol('obj_player'), objDoor = Symbol('obj_door');
  const alive = new Set([101]);
  const actors = new Map([[101, {intro_animation: '', spawned_from_checkpoint: false}]]), doors = [];
  const globals = {max_players: 8, player_: bindings, pause: false, goal_active: false, player_lives: 3,
    controls_used_for_navigation: 'keyboard', always_show_gamepad_buttons: false,
    player_can_play: [false, true, true, false, false, false, false, false, false],
    player_show_controls: Array(9).fill(1), player_run_toggle: Array(9).fill(false),
    what_controller_sprites_to_use: Array(9).fill(5)};
  const ctx = { global: globals, inp: inputs, action: actions, noone, obj_player: objPlayer, obj_door: objDoor,
    instance_number: type => type === objPlayer ? alive.size : doors.length,
    instance_find: (type, index) => type === objPlayer ? actors.get(Array.from(alive)[index]) : doors[index],
    player: [-4, 101, 202, -4, -4, -4, -4, -4, -4], can_spawn_player: Array(9).fill(true),
    player_show_controls_alpha: Array(9).fill(1), fade_in_pause_alpha: 1, delta_time: 1000000 / 60, self: {},
    spr_keyboard_keys: 8, scr_ability_notice_blocks_players: () => false,
    scr_controller_player_port: p => slots[p],
    scr_device_is_connected: p => connected.has(p), instance_exists: id => id === objPlayer ? alive.size > 0 : alive.has(id),
    variable_instance_exists: () => false, is_undefined: v => v === undefined,
    array_length: a => a.length, array_push: (a, v) => a.push(v), array_create: (n, v) => Array(n).fill(v),
    min: Math.min, max: Math.max, power: Math.pow, clamp: (v, a, b) => Math.max(a, Math.min(b, v))};
  const helperStart = source.indexOf('function scr_player_join_blocked_by_scene(');
  const helperEnd = source.indexOf("/* Use each player's colors", helperStart);
  assert.ok(helperStart >= 0 && helperEnd > helperStart);
  vm.runInNewContext(source.slice(helperStart, helperEnd), ctx);
  const groupStart = source.indexOf('function scr_draw_grouped_controls(');
  const groupEnd = source.indexOf('\n\tdraw_set_halign(fa_left);', groupStart);
  assert.ok(groupStart >= 0 && groupEnd > groupStart);
  vm.runInNewContext(source.slice(groupStart, groupEnd) + '\nreturn _groups;\n}', ctx);
  return {ctx, globals, connected, slots, alive, actors, doors, objPlayer, actions, bindings};
}

test('stale positive player IDs show Join Game and share identical controller prompts', () => {
  const f = joinPromptFixture();
  assert.equal(f.ctx.scr_can_player_join_level(2), true);
  const groups = Array.from(f.ctx.scr_draw_grouped_controls(false));
  const joins = groups.filter(g => g.action_index === 8);
  assert.equal(joins.length, 2, 'identical gamepads share one row and a keyboard uses a separate row');
  assert.deepEqual(Array.from(joins[0].players), [2, 3]);
  assert.deepEqual(Array.from(joins[1].players), [4]);
  assert.equal(joins[0].kind, 1, 'connected P2 can see the gamepad even while keyboard navigation is active');
  assert.equal(groups.some(g => g.action_index === 1 && Array.from(g.players).includes(2)), false);
});

test('gameplay prompts fall back to a connected pad for players without a keyboard binding', () => {
  const f = joinPromptFixture();
  f.alive.add(202); f.actors.set(202, {intro_animation: '', spawned_from_checkpoint: false});
  const binding = f.ctx.scr_control_prompt_binding(2, f.actions.jump);
  assert.equal(binding.kind, 1);
  assert.equal(binding.key, 101);
  const groups = Array.from(f.ctx.scr_draw_grouped_controls(false));
  assert.ok(groups.some(g => g.action_index === 1 && Array.from(g.players).includes(2)));
  f.connected.delete(4);
  assert.equal(f.ctx.scr_control_prompt_binding(2, f.actions.jump), undefined);
});

test('only joined players set legend and sizing while join cues identify eligible seats', () => {
  const f = joinPromptFixture();
  f.alive.add(202); f.actors.set(202, {intro_animation: '', spawned_from_checkpoint: false});
  for (let p = 3; p <= 8; p++) {
    f.slots[p] = p + 2; f.connected.add(p + 2);
    f.bindings[1][p][1][f.actions.accept] = 100;
  }
  f.bindings[0][4][1][f.actions.accept] = -4;
  const helperStart = source.indexOf('function scr_control_prompt_is_joined(');
  const helperEnd = source.indexOf('function scr_control_prompt_pages(', helperStart);
  vm.runInNewContext(source.slice(helperStart, helperEnd), f.ctx);
  const start = source.indexOf('var _legend_players = [];');
  const end = source.indexOf('/* Larger groups need readable', start);
  vm.runInNewContext('function currentLegend(_groups, _pause) {\n' + source.slice(start, end) +
    '\nreturn _legend_players;\n}', f.ctx);
  const groups = Array.from(f.ctx.scr_draw_grouped_controls(false));
  const legend = Array.from(f.ctx.currentLegend(groups, false));
  assert.deepEqual(legend, [1, 2]);
  assert.equal(legend.length > 2 ? 1.25 : 1, 1);
  const joins = groups.find(g => g.action_index === 8 && g.players.length === 6);
  assert.deepEqual(Array.from(joins.players), [3, 4, 5, 6, 7, 8]);
  for (const joined of [[], [1], [1, 2]])
    assert.equal(f.ctx.scr_control_prompt_show_cue(joins, joined), true);
  assert.equal(f.ctx.scr_control_prompt_show_cue({action_index: 1, players: [1, 2]}, [1, 2]), false);
  assert.equal(f.ctx.scr_control_prompt_show_cue({action_index: 1, players: [1]}, [1, 2]), true);
  assert.equal(f.ctx.scr_control_prompt_show_cue({action_index: 1, players: [2, 3]}, [1, 2]), true);
  assert.equal(f.ctx.scr_control_prompt_is_joined(2, false), true);
  f.alive.delete(202);
  assert.equal(f.ctx.scr_control_prompt_is_joined(2, false), false, 'selected but absent is not yet joined');
  assert.equal(f.ctx.scr_control_prompt_is_joined(2, true), true, 'pause selection keeps joined seats');
});
test('join prompts require a usable accept binding, a live player, lives and an open spawn gate', () => {
  const f = joinPromptFixture();
  assert.equal(f.ctx.scr_can_player_join_level(1), false, 'already spawned');
  assert.equal(f.ctx.scr_can_player_join_level(5), false, 'no input configured');
  f.connected.delete(4);
  assert.equal(f.ctx.scr_can_player_join_level(2), false, 'disconnected pad and no keyboard');
  f.connected.add(4); f.ctx.can_spawn_player[2] = false;
  assert.equal(f.ctx.scr_can_player_join_level(2), false, 'spawn gate');
  f.ctx.can_spawn_player[2] = true; f.globals.player_lives = 0;
  assert.equal(f.ctx.scr_can_player_join_level(2), false, 'no lives');
  f.globals.player_lives = 3; f.globals.goal_active = true;
  assert.equal(f.ctx.scr_can_player_join_level(2), false, 'goal active');
  f.globals.goal_active = false; f.alive.clear();
  assert.equal(f.ctx.scr_can_player_join_level(2), false, 'no player available as spawn anchor');
});

test('an active scene blocks joining and the prompt until every actor is finished', () => {
  const f = joinPromptFixture();
  const actor = f.actors.get(101);
  for (const scene of ['cake_stolen', 'ending', 'ending_chair', 'ending_chair_eating']) {
    actor.intro_animation = scene;
    assert.equal(f.ctx.scr_can_player_join_level(2), false, scene);
    assert.equal(Array.from(f.ctx.scr_draw_grouped_controls(false)).some(g => g.action_index === 8), false, scene);
  }
  actor.intro_animation = '';
  assert.equal(f.ctx.scr_can_player_join_level(2), true, 'joining resumes after the scene');
  assert.equal(Array.from(f.ctx.scr_draw_grouped_controls(false)).some(g => g.action_index === 8), true);
  f.alive.add(102);
  f.actors.set(102, {intro_animation: 'cake_stolen', spawned_from_checkpoint: false});
  assert.equal(f.ctx.scr_can_player_join_level(2), false, 'another player can own the scene');
  f.alive.delete(102);
  assert.equal(f.ctx.scr_can_player_join_level(2), true, 'a removed actor does not leave a stale lock');
  actor.intro_animation = 'cake_stolen';
  actor.spawned_from_checkpoint = true;
  assert.equal(f.ctx.scr_can_player_join_level(2), true, 'checkpoint spawns skip intro animations');
});
test('door transitions block joining only while the door is open', () => {
  const f = joinPromptFixture();
  f.doors.push({open_door: true});
  assert.equal(f.ctx.scr_can_player_join_level(2), false);
  assert.equal(Array.from(f.ctx.scr_draw_grouped_controls(false)).some(g => g.action_index === 8), false);
  f.doors[0].open_door = false;
  assert.equal(f.ctx.scr_can_player_join_level(2), true);
});

test('camera checks the same eligibility as the hint instead of testing a numeric instance ID', () => {
  const camera = fs.readFileSync(path.join(__dirname, '../../objects/obj_camera/Step_0.gml'), 'utf8');
  assert.match(camera, /if \(scr_can_player_join_level\(i\)\)/);
  assert.doesNotMatch(camera, /if \(player\[i\] <= 0\)/);
});

test('join prompt selects the valid secondary keyboard key and accepts joystick bindings', () => {
  const f = joinPromptFixture();
  f.bindings[0][4][1][f.actions.accept] = 13234;
  f.bindings[0][4][2][f.actions.accept] = 81;
  assert.equal(f.ctx.scr_can_player_join_level(4), true);
  assert.equal(f.ctx.scr_control_prompt_binding(4, f.actions.accept).key, 81);
  f.bindings[0][4][2][f.actions.accept] = -4;
  assert.equal(f.ctx.scr_can_player_join_level(4), false, 'a mouse code is not a keyboard key');
  const camera = fs.readFileSync(path.join(__dirname, '../../objects/obj_camera/Step_0.gml'), 'utf8');
  assert.match(camera, /join_binding = 1; join_binding <= 2/);
  assert.match(camera, /_joystick_axis\(join_axis_binding, join_port\)/);
  assert.match(camera, /join_axis_pressed\[i\]/);
});

function joinAxisFixture() {
  const camera = fs.readFileSync(path.join(__dirname, '../../objects/obj_camera/Step_0.gml'), 'utf8');
  const begin = camera.indexOf('if (!variable_instance_exists(id, "join_axis_states"))');
  const end = camera.indexOf('#region /* Spawn Players in multiplayer */', begin);
  assert.ok(begin >= 0 && end > begin);
  const bindings = Array.from({length: 9}, () => [[], [10], [11]]);
  const f = {connected: new Set([0, 1, 2, 3, 4, 5, 6, 7]), held: new Set(), ports: {},
    focused: true, blocked: false, paused: false, pauseReturn: false};
  const ctx = {id: 1, noone: -4, inp: {gp: 0}, action: {accept: 0}, obj_player: 1,
    global: {max_players: 8, player_: [bindings], pause: false, goal_active: false},
    join_axis_pause_return: false, array_create: (n, v) => Array(n).fill(v), array_length: a => a.length,
    scr_window_focus_options_available: () => true, window_has_focus: () => f.focused,
    scr_ability_notice_blocks_players: () => false, scr_player_join_blocked_by_scene: () => f.blocked,
    instance_exists: () => true, scr_controller_player_port: p => f.ports[p] ?? p - 1,
    scr_device_is_connected: p => f.connected.has(p), _joystick_axis: (binding, port) => f.held.has(`${port}:${binding}`)};
  ctx.variable_instance_exists = (_, name) => Object.hasOwn(ctx, name);
  vm.createContext(ctx);
  f.bindings = bindings;
  f.tick = () => {
    ctx.global.pause = f.paused;
    ctx.join_axis_pause_return = f.pauseReturn;
    vm.runInContext(camera.slice(begin, end), ctx);
    return Array.from(ctx.join_axis_pressed);
  };
  return f;
}

test('joystick accept requires a fresh threshold crossing and never repeats while held', () => {
  const f = joinAxisFixture();
  assert.equal(f.tick()[8], false);
  f.held.add('7:10');
  assert.equal(f.tick()[8], true);
  assert.equal(f.tick()[8], false);
  f.held.delete('7:10');
  assert.equal(f.tick()[8], false);
  f.held.add('7:10');
  assert.equal(f.tick()[8], true);
});
test('holding a joystick through a cutscene, door or pause does not join', () => {
  const f = joinAxisFixture();
  f.blocked = true;
  f.tick();
  f.held.add('7:10');
  assert.equal(f.tick()[8], false);
  f.blocked = false;
  assert.equal(f.tick()[8], false);
  f.held.delete('7:10'); f.tick(); f.held.add('7:10');
  assert.equal(f.tick()[8], true);
  f.held.delete('7:10'); f.tick();
  f.pauseReturn = true; f.held.add('7:10');
  assert.equal(f.tick()[8], false);
  f.pauseReturn = false;
  assert.equal(f.tick()[8], false);
});
test('joystick accept resets after disconnect, remap, port change and focus loss', () => {
  for (const change of ['disconnect', 'remap', 'port', 'focus']) {
    const f = joinAxisFixture(); f.tick();
    if (change === 'disconnect') { f.connected.delete(7); f.tick(); f.connected.add(7); }
    if (change === 'remap') f.bindings[8][1][0] = 12;
    if (change === 'port') { f.ports[8] = 11; f.connected.add(11); }
    if (change === 'focus') { f.focused = false; f.tick(); f.focused = true; }
    const port = f.ports[8] ?? 7, key = f.bindings[8][1][0];
    f.held.add(`${port}:${key}`);
    assert.equal(f.tick()[8], false, `${change} while held`);
    f.held.delete(`${port}:${key}`); f.tick(); f.held.add(`${port}:${key}`);
    assert.equal(f.tick()[8], true, `${change} after release`);
  }
});
test('seats and secondary joystick bindings get independent join edges', () => {
  const f = joinAxisFixture(); f.tick();
  f.held.add('4:11'); f.held.add('7:10');
  const pressed = f.tick();
  assert.equal(pressed[5], true);
  assert.equal(pressed[8], true);
  assert.equal(pressed[6], false);
});
