// Exercise the actual diagnostic drawing branch with mocked GameMaker calls.
// This checks its reported routing states, not controller hardware or visual layout.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const source = fs.readFileSync(path.join(__dirname, '../../objects/obj_debug_manager/Draw_64.gml'), 'utf8');
const branch = source.slice(source.indexOf('if (global.local_players_experiment && local_player_overlay)'));
function overlay({ ports = [], live = [], waiting = [], connected = [], focused = true, router = true, width = 960, description = p => 'Pad ' + p, family = 1, native = false, reported = [] } = {}) {
  const lines = [];
  const state = { family, ports: Array(9).fill(-1), live: Array(9).fill(false), waiting: Array(9).fill(false) };
  Object.assign(state.ports, ports); Object.assign(state.live, live); Object.assign(state.waiting, waiting);
  const global = { local_players_experiment: true, max_players: 8, player_can_play: Array(9).fill(false) };
  if (router) global.local_player_router = state;
  const ctx = { global, local_player_overlay: true, local_player_last_button: Array(12).fill('face1'),
    obj_player: 1, c_black: 0, c_white: 1, fa_left: 0, fa_top: 0, min: Math.min, max: Math.max,
    display_get_gui_width: () => width, display_get_gui_height: () => 540,
    variable_global_exists: key => Object.hasOwn(global, key), is_undefined: x => x === undefined,
    scr_device_is_connected: p => connected.includes(p), scr_device_get_description: description,
    scr_device_native_enabled: () => native, scr_device_is_reported: p => reported.includes(p),
    scr_device_reported_reason: () => 'A controller source is unknown or virtual',
    instance_number: () => 2, string: String, string_length: s => s.length, string_width: s => s.length * 8, string_copy: (s, i, n) => s.slice(i - 1, i - 1 + n),
    window_has_focus: () => focused, draw_text: (x, y, text) => lines.push(text),
    draw_rectangle: () => {}, draw_set_font: () => {}, draw_set_alpha: () => {}, draw_set_color: () => {},
    draw_set_halign: () => {}, draw_set_valign: () => {}, draw_get_font: () => 0, draw_get_alpha: () => 1,
    draw_get_color: () => 0, draw_get_halign: () => 0, draw_get_valign: () => 0 };
  vm.runInNewContext(branch, ctx);
  return lines;
}
test('reports live seats, ignored XInput and unassigned DirectInput', () => {
  const text = overlay({ ports: {1: 4}, live: {1: true}, connected: [0, 4, 8] }).join('\n');
  assert.match(text, /Selected: DirectInput \| Ignored other ports: 0/);
  assert.match(text, /P1 not joined  port 4 \| Pad 4 \| last: face1/);
  assert.match(text, /Unassigned selected-family ports: 8/);
  assert.match(text, /Ports are not physical device identities/);
});
test('distinguishes disconnected, reclaim and release states', () => {
  const text = overlay({ ports: {1: 4, 2: 5, 3: 6}, waiting: {3: true}, connected: [5, 6] }).join('\n');
  assert.match(text, /P1 not joined  port 4 reserved, disconnected/);
  assert.match(text, /P2 not joined  port 5 reserved, release and tap Start/);
  assert.match(text, /P3 not joined  port 6 reserved, release Start/);
});
test('reports unavailable router and stale focus without assuming identities', () => {
  const text = overlay({ connected: [1, 7], focused: false, router: false }).join('\n');
  assert.match(text, /P1 not joined  no controller assigned/);
  assert.match(text, /Ignored other ports: 1, 7/);
  assert.match(text, /Window unfocused: controller state may be stale/);
});

test('fits long diagnostic lines inside a 480-unit GUI width', () => {
  const lines = overlay({ ports: {1: 4}, live: {1: true}, connected: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11], width: 480, description: () => 'An intentionally very long controller model name' });
  assert.ok(lines.some(s => s.endsWith('...')), 'long content is shortened');
  assert.ok(lines.every(s => s.length * 8 <= 480 - 48), 'text stays within horizontal margins');
});


test('reports XInput seats and ignores DirectInput while XInput is selected', () => {
  const text = overlay({ family: 0, ports: {1: 0}, live: {1: true}, connected: [0, 1, 4] }).join('\n');
  assert.match(text, /Selected: XInput \| Ignored other ports: 4/);
  assert.match(text, /P1 not joined  port 0 \| Pad 0 \| last: face1/);
  assert.match(text, /Unassigned selected-family ports: 1/);
});


test('records XInput and DirectInput button activity only while focused', () => {
  const step = fs.readFileSync(path.join(__dirname, '../../objects/obj_debug_manager/Step_0.gml'), 'utf8');
  const body = step.slice(step.indexOf('if (global.local_players_experiment)'), step.indexOf('scr_screenshot_step();'));
  const ctx = { global: { local_players_experiment: true }, local_player_overlay: true,
    local_player_last_button: Array(12).fill(''), vk_f8: -1, keyboard_check_pressed: () => false,
    window_has_focus: () => true, scr_device_is_connected: p => p === 0 || p === 7,
    scr_device_button_check_pressed: (p, b) => (p === 0 || p === 7) && b === 0,
    array_length: a => a.length, scr_playtest_observation_step: () => {} };
  const names = ['gp_face1', 'gp_face2', 'gp_face3', 'gp_face4', 'gp_start', 'gp_select',
    'gp_shoulderl', 'gp_shoulderr', 'gp_shoulderlb', 'gp_shoulderrb', 'gp_padu', 'gp_padd', 'gp_padl', 'gp_padr'];
  names.forEach((name, i) => { ctx[name] = i; });
  vm.runInNewContext(body, ctx);
  assert.equal(ctx.local_player_last_button[0], 'face1');
  assert.equal(ctx.local_player_last_button[7], 'face1');
  ctx.local_player_last_button.fill(''); ctx.window_has_focus = () => false;
  vm.runInNewContext(body, ctx);
  assert.ok(ctx.local_player_last_button.every(x => x === ''));
});


test('native diagnostic displays the reason a reported controller is unavailable', () => {
  const text = overlay({ native: true, family: 2, reported: [3] }).join('\n');
  assert.match(text, /Unavailable ports: 3: A controller source is unknown or virtual/);
});
