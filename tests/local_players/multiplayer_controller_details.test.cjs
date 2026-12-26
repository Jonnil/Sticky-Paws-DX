// Exercise the real options-page reporting and drawing functions with runner stubs.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_option_menu/scr_option_menu.gml'), 'utf8');
function extract(name) {
  const match = source.match(new RegExp(`function ${name}\\([^]*?\\n\\}`));
  assert.ok(match, `${name} exists`);
  return match[0];
}
function harness({connected = [], family = 1, ports = [], live = [], active = [], eight = true, width = 960, dropdown = false} = {}) {
  const global = { max_players: eight ? 8 : 4, local_players_experiment: eight,
    player_can_play: Array(9).fill(false), default_text_size: 1, controls_used_for_navigation: 'keyboard',
    player_slot: [0, 4, 5, 6, 7] };
  Object.assign(global.player_can_play, active);
  if (eight) {
    global.local_player_router = { family, ports: Array(9).fill(-1), live: Array(9).fill(false) };
    Object.assign(global.local_player_router.ports, ports);
    Object.assign(global.local_player_router.live, live);
  }
  const lines = [];
  const ctx = { global, os_type: 1, os_windows: 1, os_browser: 0, browser_not_a_browser: 0,
    is_undefined: x => x === undefined, variable_global_exists: key => Object.hasOwn(global, key),
    gamepad_is_connected: p => connected.includes(p), gamepad_get_device_count: () => 12,
    gamepad_get_description: p => `Controller ${p}`, scr_controller_player_port: p => global.player_slot[p],
    array_length: a => a.length, array_push: (a, v) => a.push(v), string: String,
    string_split: (s, sep) => s.split(sep), string_width: s => s.length * 8,
    string_length: s => s.length, string_copy: (s, i, n) => s.slice(i - 1, i - 1 + n),
    string_delete: (s, i, n) => s.slice(0, i - 1) + s.slice(i - 1 + n),
    string_height: s => s.split('\n').length * 20, l10n_text: s => s, ceil: Math.ceil, min: Math.min, max: Math.max,
    open_dropdown: dropdown, input_key: false, menu: '', menu_y_offset: 0,
    c_white: 0, c_menu_outline: 0, c_menu_fill: 0, fa_left: 0, fa_top: 0, fa_middle: 0,
    draw_set_halign: () => {}, draw_set_valign: () => {}, draw_sprite_ext: () => {},
    scr_draw_text_outlined: (x, y, text) => lines.push(text), point_in_rectangle: () => false,
    scr_menu_cursor_frame: () => 0, spr_menu_cursor: 0, display_get_gui_width: () => width };
  vm.runInNewContext(['scr_multiplayer_reported_ports', 'scr_multiplayer_wrap_details', 'scr_option_multiplayer_controller_details'].map(extract).join('\n'), ctx);
  return { ctx, lines, global };
}
test('reports live DirectInput and ignored XInput without treating two ports as one device', () => {
  const { ctx, lines } = harness({connected: [0, 4], ports: {1: 4}, live: {1: true}, active: {1: true}});
  ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  const text = lines.join('\n').replace(/\n/g, ' ');
  assert.match(text, /Port 0 \(XInput\): Controller 0 - Not used: another input type is selected/);
  assert.match(text, /Port 4 \(DirectInput\): Controller 4 - Assigned to Player 1/);
});
test('shows connected reserved seats and disconnected reservations without claiming use', () => {
  const { ctx, lines } = harness({connected: [4], ports: {1: 4, 2: 5}, active: {1: true, 2: true}});
  ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  const text = lines.join('\n').replace(/\n/g, ' ');
  assert.match(text, /Port 4 \(DirectInput\): Controller 4 - Reserved for Player 1 - Release and press Start to reconnect/);
  assert.match(text, /Port 5 \(DirectInput\): Disconnected - Reserved for Player 2/);
});
test('four-seat DirectInput route reports XInput as unused and connected empty seat as available', () => {
  const { ctx, lines } = harness({connected: [0, 4], eight: false});
  ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  assert.match(lines.join('\n').replace(/\n/g, ' '), /Port 0 \(XInput\): Controller 0 - Not used: another input type is selected/);
  assert.match(lines.join('\n').replace(/\n/g, ' '), /Port 4 \(DirectInput\): Controller 4 - Available to Player 1/);
});
test('empty state, dropdown ownership, and wrapped long names keep the menu bounded', () => {
  const empty = harness();
  empty.ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  assert.ok(empty.lines.includes('No controllers detected'));
  const dropdown = harness({connected: [4], dropdown: true});
  dropdown.ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  assert.deepEqual(dropdown.lines, []);
  const narrow = harness({connected: [4], width: 480});
  narrow.ctx.gamepad_get_description = () => 'AReallyLongControllerNameWithoutAnySpaces';
  narrow.ctx.scr_option_multiplayer_controller_details(420, 480, 0, 0);
  assert.ok(narrow.lines.flatMap(s => s.split('\n')).every(s => s.length * 8 <= 40));
});

test('four-seat keyboard players do not imply reservations for parked unconnected ports', () => {
  const { ctx } = harness({connected: [], eight: false, active: {1: true}});
  assert.equal(ctx.scr_multiplayer_reported_ports().length, 0);
});
