// Run the actual editor-pause port scan with mocked controller presses.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_draw_level_editor_pause_menu/scr_draw_level_editor_pause_menu.gml'), 'utf8');
const start = source.indexOf('var editor_start_pressed = false;');
const end = source.indexOf('if (keyboard_check_pressed(vk_escape))', start);
assert.ok(start >= 0 && end > start, 'editor-pause input scan exists');
const scan = source.slice(start, end);
function editorStart(ports, pressed, windows = true) {
  const checked = [];
  const ctx = { global: {max_players: ports.length - 1, player_slot: ports}, os_type: windows ? 1 : 2,
    os_windows: 1, gp_start: 10, scr_device_button_check_pressed: port => { checked.push(port); return pressed.includes(port); } };
  vm.runInNewContext(scan, ctx);
  return {value: ctx.editor_start_pressed, checked};
}
test('all assigned seats including P8 can close editor pause', () => {
  assert.equal(editorStart([-1, 4, 5, 6, 7, 8, 9, 10, 11], [11]).value, true);
});
test('Windows ignores raw unassigned port 4 and disconnected seats', () => {
  const result = editorStart([-1, -1, 5, -1, -1, -1, -1, -1, -1], [4]);
  assert.equal(result.value, false);
  assert.deepEqual(result.checked, [5]);
});
test('simultaneous routed presses are observed without reading ignored ports', () => {
  const result = editorStart([-1, 7, -1, 10, -1, -1, -1, -1, 11], [7, 11, 4]);
  assert.equal(result.value, true);
  assert.deepEqual(result.checked, [7, 10, 11]);
});
test('other platforms retain their existing extra-port shortcut', () => {
  assert.equal(editorStart([-1, 0, 1, 2, 3], [4], false).value, true);
});

const editorStep = fs.readFileSync(path.join(__dirname, '../../objects/obj_leveleditor/Step_0.gml'), 'utf8');
const ownershipStart = editorStep.indexOf('\t\tif (pause)', editorStep.indexOf('Need to set the controls early'));
const ownershipEnd = editorStep.indexOf('\n\t\tscr_menu_navigation_initialization', ownershipStart);
assert.ok(ownershipStart >= 0 && ownershipEnd > ownershipStart, 'editor pause ownership exists');
const ownership = editorStep.slice(ownershipStart, ownershipEnd);
function updateOwner(state) {
  state.pause = true;
  state.max = Math.max;
  state.scr_device_is_connected = port => state.connected.includes(port);
  vm.runInNewContext(ownership, state);
  return state;
}
function editorState(ports, connected) {
  return {global: {max_players: ports.length - 1, player_slot: ports}, connected,
    editor_pause_controller_player: 0, editor_pause_controller_port: -1,
    input_key: false, can_remap_key: false, menu_delay: 0, menu_joystick_delay: 0};
}
test('editor falls back to a live routed seat and keeps it when P1 reconnects', () => {
  const state = editorState([-1, -1, 5, -1, 11], [5, 11]);
  updateOwner(state);
  assert.equal(state.editor_pause_controller_player, 2);
  state.global.player_slot[1] = 4;
  state.connected.push(4);
  updateOwner(state);
  assert.equal(state.editor_pause_controller_player, 2);
  assert.deepEqual(state.global.player_slot, [-1, 4, 5, -1, 11]);
});
test('losing editor menu controller cancels capture and transfers to another live seat', () => {
  const state = editorState([-1, 4, 5, -1, 11], [4, 5, 11]);
  updateOwner(state);
  state.input_key = state.can_remap_key = true;
  state.global.player_slot[1] = -1;
  state.connected = [5, 11];
  updateOwner(state);
  assert.equal(state.editor_pause_controller_player, 2);
  assert.equal(state.input_key, false);
  assert.equal(state.can_remap_key, false);
  assert.equal(state.menu_delay, 3);
  assert.equal(state.menu_joystick_delay, 3);
});
test('no controller leaves editor menu available to P1 keyboard', () => {
  const state = editorState([-1, -1, -1], []);
  updateOwner(state);
  assert.equal(state.editor_pause_controller_player, 0);
});

test('fallback navigation retains P1 keyboard without reading the P1 gamepad', () => {
  const navigation = fs.readFileSync(path.join(__dirname, '../../scripts/scr_menu_navigation_initialization/scr_menu_navigation_initialization.gml'), 'utf8');
  const calls = [];
  const ctx = {global: {max_players: 2, player_can_play: [false, true, true]}, room: 0, rm_pause: 99,
    action: {up: 'up', left: 'left', right: 'right', down: 'down', accept: 'accept', back: 'back'},
    noone: -4, self: {}, variable_instance_exists: () => true,
    setting_reset_frame: 0, scr_block_menu_input_for_network_request: () => false,
    scr_key_initialize: (_key, _hold, player, action, allow = true) => {
      calls.push([player, action, allow]);
      return player === 2 && action === 'up' || player === 1 && action === 'back' && !allow;
    }, keyboard_check: () => false, keyboard_check_pressed: () => false, keyboard_check_released: () => false,
    vk_space: 32, vk_escape: 27, scr_menu_setting_reset_input: player => { ctx.resetPlayer = player; }};
  vm.runInNewContext(navigation.replace(/^\s*#(?:end)?region.*$/gm, '') + '\nscr_menu_navigation_initialization(0, true, 2);', ctx);
  assert.equal(ctx.key_up, true);
  assert.equal(ctx.key_back_pressed, true);
  assert.equal(ctx.resetPlayer, 2);
  assert.ok(calls.filter(([player]) => player === 1).every(([, , allow]) => !allow));
});

test('Windows pause vibration visits only routed seats, while other platforms keep the extra port', () => {
  const pause = fs.readFileSync(path.join(__dirname, '../../objects/obj_pause/Step_0.gml'), 'utf8');
  const start = pause.indexOf('for(var i = 1; i <= global.max_players + (os_type == os_windows ? 0 : 1)');
  const end = pause.indexOf('#region /* Set screen size */', start);
  assert.ok(start >= 0 && end > start);
  const run = windows => {
    const visited = [];
    const ctx = {global: {max_players: 4}, os_type: windows ? 1 : 2, os_windows: 1,
      scr_controller_player_port: i => i === 2 ? -1 : i + 3,
      scr_device_set_vibration: port => visited.push(port)};
    vm.runInNewContext(pause.slice(start, end), ctx);
    return visited;
  };
  assert.deepEqual(run(true), [4, 6, 7]);
  assert.deepEqual(run(false), [4, 6, 7, 8]);
});
