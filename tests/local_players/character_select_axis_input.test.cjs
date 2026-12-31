const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const read = file => fs.readFileSync(path.join(__dirname, '../..', file), 'utf8').replace(/\r\n/g, '\n');
const source = read('scripts/scr_character_select_menu_step/scr_character_select_menu_step.gml');
const start = source.indexOf('/* A separate neutral-armed state for every player');
const bodyStart = source.indexOf('var select_port = global.player_slot[i];');
const bodyEnd = source.indexOf('\n\n\t\t\tif (can_input_player_name[i]', bodyStart);
const timingStart = source.indexOf('var select_axis_time = get_timer();');
const timingEnd = source.indexOf('\n\n\tif (menu ==', timingStart);
assert.ok(start >= 0 && bodyStart >= 0 && bodyEnd > bodyStart && timingStart >= 0 && timingEnd > timingStart);
const helper = source.slice(start);
const body = source.slice(bodyStart, bodyEnd);
const timing = source.slice(timingStart, timingEnd);

function fixture() {
  const global = {player_slot: Array(9).fill(-1), player_: [[], []]};
  for (let p = 1; p <= 8; p++) {
    global.player_slot[p] = p + 3;
    global.player_[0][p] = [[], [300 + p, 400 + p], [500 + p, 600 + p]];
    global.player_[1][p] = [[], [1001, 1003], [1004, 1006]];
  }
  const ctx = {global, inp: {key: 0, gp: 1}, action: {accept: 0, back: 1, up: 2, down: 3, left: 4, right: 5}, noone: -4,
    JOYSTICK_VALUE: {JOYLEFT_LEFT: 1000, JOYLEFT_RIGHT: 1001, JOYLEFT_DOWN: 1002, JOYLEFT_UP: 1003,
      JOYRIGHT_LEFT: 1004, JOYRIGHT_RIGHT: 1005, JOYRIGHT_DOWN: 1006, JOYRIGHT_UP: 1007},
    player_key_gamepad_accept_pressed: [], player_key_gamepad_back_pressed: [], player_key_a_pressed: [], player_key_b_pressed: [],
    axes: new Set(), buttons: new Set(), connected: new Set(),
    keys: new Set(), buttonChecks: [], time: 0, self: {}, vk_escape: 27, vk_space: 32, blocked: false, focused: true,
    get_timer: () => ctx.time,
    variable_instance_exists: (_self, name) => Object.hasOwn(ctx, name),
    is_array: Array.isArray,
    array_length: array => array.length,
    scr_device_is_connected: port => ctx.connected.has(port),
    scr_device_button_check_pressed: (port, binding) => { ctx.buttonChecks.push(binding); return ctx.buttons.has(`${port}:${binding}`); },
    scr_device_button_check: (port, binding) => { ctx.buttonChecks.push(binding); return ctx.buttons.has(`${port}:${binding}`); },
    scr_key_initialize: (_key, _hold, player, action) => ctx.keys.has(`${player}:${action}`),
    scr_block_menu_input_for_network_request: () => ctx.blocked,
    scr_texture_filtering_blocks_modal: () => false, scr_debug_should_capture_navigation_input: () => false,
    scr_window_focus_options_available: () => true, window_has_focus: () => ctx.focused,
    keyboard_check_pressed: key => ctx.keys.has(key),
    _joystick_axis: (binding, port) => ctx.axes.has(`${port}:${binding}`)};
  vm.createContext(ctx);
  vm.runInContext(helper, ctx);
  function frame({eligible = true, elapsed = 16667} = {}) {
    ctx.time += elapsed;
    vm.runInContext(timing, ctx);
    ctx.select_axis_eligible = eligible;
    ctx.character_select_axis_was_active = eligible;
    for (let p = 1; p <= 8; p++) {
      ctx.i = p;
      vm.runInContext(body, ctx);
    }
  }
  return {ctx, frame};
}

test('first draw handles missing or short sampled arrays without losing keyboard input', () => {
  const {ctx} = fixture();
  delete ctx.player_key_gamepad_accept_pressed;
  assert.equal(ctx.scr_character_select_shared_accept_pressed(1), false);
  ctx.keys.add('1:0');
  assert.equal(ctx.scr_character_select_shared_accept_pressed(1), true);
  ctx.keys.clear();
  ctx.player_key_gamepad_accept_pressed = [false];
  assert.equal(ctx.scr_character_select_shared_accept_pressed(1), false);
  ctx.player_key_gamepad_accept_pressed = 'invalid';
  assert.equal(ctx.scr_character_select_shared_accept_pressed(1), false);
  ctx.player_key_gamepad_accept_pressed = [false, true];
  assert.equal(ctx.scr_character_select_shared_accept_pressed(1), true);
});

test('each selector step initializes and clears sampled gamepad edges for all seats', () => {
  const {ctx} = fixture();
  const begin = source.indexOf('/* Draw can open the selector later in this same frame.');
  const end = source.indexOf('\n\tscr_character_select_sync_header_focus();', begin);
  assert.ok(begin >= 0 && end > begin);
  const prelude = source.slice(begin, end);
  ctx.global.max_players = 8;
  ctx.array_create = (count, value) => Array(count).fill(value);
  ctx.player_key_gamepad_accept_pressed = [false, true];
  delete ctx.player_key_gamepad_back_pressed;
  vm.runInContext(prelude, ctx);
  assert.equal(ctx.player_key_gamepad_accept_pressed.length, 9);
  assert.equal(ctx.player_key_gamepad_back_pressed.length, 9);
  for (let p = 1; p <= 8; p++) {
    assert.equal(ctx.player_key_gamepad_accept_pressed[p], false);
    assert.equal(ctx.player_key_gamepad_back_pressed[p], false);
  }
  ctx.player_key_gamepad_accept_pressed[8] = true;
  ctx.player_key_gamepad_back_pressed[1] = true;
  vm.runInContext(prelude, ctx);
  assert.equal(ctx.player_key_gamepad_accept_pressed[8], false);
  assert.equal(ctx.player_key_gamepad_back_pressed[1], false);
});

test('existing axis reader handles each stick direction and requires its threshold', () => {
  const keys = read('scripts/scr_key_initialize/scr_key_initialize.gml');
  const begin = keys.indexOf('function _joystick_axis(');
  const end = keys.indexOf('function _gamepad_button(', begin);
  assert.ok(begin >= 0 && end > begin);
  const direction = {JOYLEFT_LEFT: 1000, JOYLEFT_RIGHT: 1001, JOYLEFT_DOWN: 1002, JOYLEFT_UP: 1003,
    JOYRIGHT_LEFT: 1004, JOYRIGHT_RIGHT: 1005, JOYRIGHT_DOWN: 1006, JOYRIGHT_UP: 1007};
  const ctx = {JOYSTICK_VALUE: direction, gp_axislh: 0, gp_axislv: 1, gp_axisrh: 2, gp_axisrv: 3,
    noone: -4, axes: [0, 0, 0, 0], scr_device_axis_value: (_port, axis) => ctx.axes[axis]};
  vm.createContext(ctx);
  vm.runInContext(keys.slice(begin, end), ctx);
  for (const [binding, axis, sign] of [[1000, 0, -1], [1001, 0, 1], [1002, 1, 1], [1003, 1, -1],
    [1004, 2, -1], [1005, 2, 1], [1006, 3, 1], [1007, 3, -1]]) {
    ctx.axes.fill(0);
    ctx.axes[axis] = sign * 0.29;
    assert.equal(ctx._joystick_axis(binding, 4), false);
    ctx.axes[axis] = sign * 0.31;
    assert.equal(ctx._joystick_axis(binding, 4), true);
    assert.equal(ctx._joystick_axis(binding, -1), false);
  }
});

test('axis Accept and Back only fire on new neutral-armed presses', () => {
  const {ctx, frame} = fixture();
  ctx.connected.add(4);
  frame();
  ctx.axes.add('4:1001');
  frame();
  assert.equal(ctx.player_key_a_pressed[1], true);
  frame();
  assert.equal(ctx.player_key_a_pressed[1], false);
  ctx.axes.delete('4:1001');
  frame();
  ctx.axes.add('4:1006');
  frame();
  assert.equal(ctx.player_key_gamepad_back_pressed[1], true);
  assert.equal(ctx.player_key_b_pressed[1], true);
});

test('simultaneous seats and primary and secondary bindings retain independent edges', () => {
  const {ctx, frame} = fixture();
  ctx.connected.add(5); ctx.connected.add(11);
  frame();
  ctx.axes.add('5:1001'); ctx.axes.add('5:1004'); ctx.axes.add('11:1004');
  frame();
  assert.equal(ctx.player_key_a_pressed[2], true);
  assert.equal(ctx.player_key_a_pressed[8], true);
  ctx.axes.delete('5:1004'); frame();
  ctx.axes.add('5:1004'); frame();
  assert.equal(ctx.player_key_a_pressed[2], true);
  assert.equal(ctx.player_key_a_pressed[8], false);
});

test('focus loss, blocked selector and disconnect require a new neutral sample', () => {
  for (const kind of ['focus', 'modal', 'disconnect']) {
    const {ctx, frame} = fixture();
    ctx.connected.add(5); frame();
    if (kind === 'disconnect') ctx.connected.delete(5);
    frame({eligible: kind === 'disconnect'});
    ctx.connected.add(5); ctx.axes.add('5:1001'); frame();
    assert.equal(ctx.player_key_a_pressed[2], false, kind);
    ctx.axes.delete('5:1001'); frame();
    ctx.axes.add('5:1001'); frame();
    assert.equal(ctx.player_key_a_pressed[2], true, kind);
  }
});

test('changed ports, remapped bindings and unobserved long gaps do not fire while held', () => {
  for (const kind of ['port', 'binding', 'gap']) {
    const {ctx, frame} = fixture();
    ctx.connected.add(5); frame();
    if (kind === 'port') { ctx.global.player_slot[2] = 9; ctx.connected.add(9); ctx.axes.add('9:1001'); }
    if (kind === 'binding') { ctx.global.player_[1][2][1][0] = 1007; ctx.axes.add('5:1007'); }
    if (kind === 'gap') ctx.axes.add('5:1001');
    frame({elapsed: kind === 'gap' ? 500000 : 16667});
    assert.equal(ctx.player_key_a_pressed[2], false, kind);
  }
});

test('secondary Back button is delivered in accepted and unaccepted selector states', () => {
  const {ctx, frame} = fixture();
  ctx.global.player_[1][2][2][1] = 42;
  ctx.connected.add(5); ctx.buttons.add('5:42'); frame();
  assert.equal(ctx.player_key_gamepad_back_pressed[2], true);
  assert.equal(ctx.player_key_b_pressed[2], true);
  const portrait = read('scripts/scr_character_portrait_for_player_step/scr_character_portrait_for_player_step.gml');
  const leaving = portrait.slice(portrait.indexOf('#region /* Show left and right arrows when selecting character */'), portrait.indexOf('#region /* Tell the player the inputed name */'));
  assert.equal((leaving.match(/if \(player_key_gamepad_back_pressed\[what_player\]\)/g) || []).length, 2);
});

test('only the remapped stick direction is reserved from character, skin or voice navigation', () => {
  const {ctx} = fixture();
  ctx.global.player_[1][2][1][0] = 1004;
  ctx.global.player_[1][2][2][1] = 1001;
  assert.equal(ctx.scr_character_select_gamepad_action_reserved(2, 1004), true);
  assert.equal(ctx.scr_character_select_gamepad_action_reserved(2, 1001), true);
  assert.equal(ctx.scr_character_select_gamepad_action_reserved(2, 1000), false);
  assert.equal(ctx.scr_character_select_gamepad_action_reserved(3, 1000), false);
  const nav = read('scripts/scr_character_select_player_navigation/scr_character_select_player_navigation.gml');
  const portrait = read('scripts/scr_character_portrait_for_player_step/scr_character_portrait_for_player_step.gml');
  assert.equal((nav.match(/!scr_character_select_gamepad_action_reserved\(what_player, JOYSTICK_VALUE\.[A-Z_]+\) && scr_device_axis_value/g) || []).length, 3);
  assert.equal((portrait.match(/!scr_character_select_gamepad_action_reserved\(what_player, JOYSTICK_VALUE\.[A-Z_]+\) && scr_device_axis_value/g) || []).length, 6);
  assert.match(nav, /scr_device_button_check_pressed\(global.player_slot\[what_player\], gp_padl\)/);
});

test('axis tokens and unassigned bindings never reach either gamepad button API', () => {
  const {ctx} = fixture();
  for (const binding of [ctx.noone, ...Object.values(ctx.JOYSTICK_VALUE)]) {
    assert.equal(ctx.scr_character_select_gamepad_button(4, binding, true), false);
    assert.equal(ctx.scr_character_select_gamepad_button(4, binding, false), false);
  }
  assert.deepEqual(ctx.buttonChecks, []);
  ctx.buttons.add('4:42');
  assert.equal(ctx.scr_character_select_gamepad_button(4, 42, true), true);
  assert.deepEqual(ctx.buttonChecks, [42]);
});

test('shared header filters only owner axes reserved for Accept or Back, including held frames', () => {
  const {ctx} = fixture();
  ctx.connected.add(4);
  ctx.global.player_[1][1][1][ctx.action.up] = 1003;
  ctx.global.player_[1][1][2][ctx.action.up] = 42;
  ctx.axes.add('4:1003');
  for (let frame = 0; frame < 5; frame++) assert.equal(ctx.scr_character_select_shared_direction(1, ctx.action.up), false);
  ctx.buttons.add('4:42');
  assert.equal(ctx.scr_character_select_shared_direction(1, ctx.action.up), true);
  ctx.buttons.clear();
  ctx.keys.add('1:2');
  assert.equal(ctx.scr_character_select_shared_direction(1, ctx.action.up), true);
  ctx.keys.clear();
  ctx.global.player_[1][1][1][ctx.action.up] = 1000;
  ctx.axes.add('4:1000');
  assert.equal(ctx.scr_character_select_shared_direction(1, ctx.action.up), true);
  ctx.focused = false;
  assert.equal(ctx.scr_character_select_shared_direction(1, ctx.action.up), false);
  ctx.focused = true; ctx.blocked = true;
  assert.equal(ctx.scr_character_select_shared_direction(1, ctx.action.up), false);
});

test('shared header Accept fires once per neutral-armed axis edge and rearms after focus regain', () => {
  const {ctx, frame} = fixture();
  ctx.connected.add(4); frame();
  ctx.axes.add('4:1001'); frame();
  assert.equal(ctx.scr_character_select_shared_accept_pressed(1), true);
  frame();
  assert.equal(ctx.scr_character_select_shared_accept_pressed(1), false);
  ctx.focused = false; frame({eligible: false});
  assert.equal(ctx.scr_character_select_shared_accept_pressed(1), false);
  ctx.focused = true; frame();
  assert.equal(ctx.scr_character_select_shared_accept_pressed(1), false);
  ctx.axes.delete('4:1001'); frame();
  ctx.axes.add('4:1001'); frame();
  assert.equal(ctx.scr_character_select_shared_accept_pressed(1), true);
  ctx.axes.delete('4:1001'); frame();
  ctx.keys.add('1:0');
  assert.equal(ctx.scr_character_select_shared_accept_pressed(1), true);
  ctx.keys.clear(); ctx.keys.add(ctx.vk_space);
  assert.equal(ctx.scr_character_select_shared_accept_pressed(1), true);
  ctx.blocked = true;
  assert.equal(ctx.scr_character_select_shared_accept_pressed(1), false);
  const draw = read('scripts/scr_character_select_menu_draw/scr_character_select_menu_draw.gml');
  assert.match(draw, /var select_menu_accept = scr_character_select_shared_accept_pressed\(select_menu_owner\);/);
  assert.equal((draw.match(/\(select_menu_accept\)/g) || []).length, 2);
  assert.doesNotMatch(draw, /key_accept_pressed/);
});

test('only a D-pad button reserved by the same player is withheld from header navigation', () => {
  const {ctx} = fixture();
  ctx.connected.add(4); ctx.connected.add(5);
  ctx.global.player_[1][1][1][ctx.action.accept] = 42;
  ctx.global.player_[1][1][1][ctx.action.up] = 42;
  ctx.global.player_[1][2][1][ctx.action.up] = 42;
  ctx.buttons.add('4:42'); ctx.buttons.add('5:42');
  assert.equal(ctx.scr_character_select_shared_direction(1, ctx.action.up), false);
  assert.equal(ctx.scr_character_select_shared_direction(2, ctx.action.up), true);
  ctx.keys.add('1:2');
  assert.equal(ctx.scr_character_select_shared_direction(1, ctx.action.up), true);
  const nav = read('scripts/scr_character_select_player_navigation/scr_character_select_player_navigation.gml');
  const portrait = read('scripts/scr_character_portrait_for_player_step/scr_character_portrait_for_player_step.gml');
  assert.equal((nav.match(/!scr_character_select_gamepad_action_reserved\(what_player, gp_pad[ulr]\)/g) || []).length, 3);
  assert.equal((portrait.match(/!scr_character_select_gamepad_action_reserved\(what_player, gp_pad[udlr]\)/g) || []).length, 6);
});

test('shared header uses P1 on title and pause owner in pause for every layout direction', () => {
  assert.match(source, /var select_menu_owner = room == rm_pause \? clamp\(global.pause_player \+ 1, 1, global.max_players\) : 1;/);
  for (const name of ['up', 'down', 'left', 'right']) {
    assert.match(source, new RegExp(`var select_menu_${name} = scr_character_select_shared_direction\\(select_menu_owner, action\\.${name}\\);`));
  }
  assert.match(source, /if \(select_menu_up \|\| \(character_select_compact && select_menu_left\)\)/);
  assert.match(source, /if \(select_menu_down \|\| \(character_select_compact && select_menu_right\)\)/);
});
