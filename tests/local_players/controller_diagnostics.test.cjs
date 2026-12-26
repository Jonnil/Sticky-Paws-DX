// Exercise the actual diagnostic drawing branch with mocked GameMaker calls.
// This checks its reported routing states, not controller hardware or visual layout.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const source = fs.readFileSync(path.join(__dirname, '../../objects/obj_debug_manager/Draw_64.gml'), 'utf8');
const branch = source.slice(source.indexOf('if (global.local_players_experiment && local_player_overlay)'));
function overlay({ ports = [], live = [], waiting = [], connected = [], focused = true, router = true, width = 960, description = p => 'Pad ' + p } = {}) {
  const lines = [];
  const state = { ports: Array(9).fill(-1), live: Array(9).fill(false), waiting: Array(9).fill(false) };
  Object.assign(state.ports, ports); Object.assign(state.live, live); Object.assign(state.waiting, waiting);
  const global = { local_players_experiment: true, max_players: 8, player_can_play: Array(9).fill(false) };
  if (router) global.local_player_router = state;
  const ctx = { global, local_player_overlay: true, local_player_last_button: Array(12).fill('face1'),
    obj_player: 1, c_black: 0, c_white: 1, fa_left: 0, fa_top: 0, min: Math.min, max: Math.max,
    display_get_gui_width: () => width, display_get_gui_height: () => 540,
    variable_global_exists: key => Object.hasOwn(global, key), is_undefined: x => x === undefined,
    gamepad_is_connected: p => connected.includes(p), gamepad_get_description: description,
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
  assert.match(text, /Ignored XInput ports: 0/);
  assert.match(text, /P1 not joined  port 4 \| Pad 4 \| last: face1/);
  assert.match(text, /Unassigned DirectInput ports: 8/);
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
  assert.match(text, /Unassigned DirectInput ports: 7/);
  assert.match(text, /Window unfocused: controller state may be stale/);
});

test('fits long diagnostic lines inside a 480-unit GUI width', () => {
  const lines = overlay({ ports: {1: 4}, live: {1: true}, connected: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11], width: 480, description: () => 'An intentionally very long controller model name' });
  assert.ok(lines.some(s => s.endsWith('...')), 'long content is shortened');
  assert.ok(lines.every(s => s.length * 8 <= 480 - 48), 'text stays within horizontal margins');
});
