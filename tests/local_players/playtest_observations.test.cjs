const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const debug = fs.readFileSync(path.join(__dirname, '../../scripts/scr_debug/scr_debug.gml'), 'utf8');
const start = debug.indexOf('function scr_playtest_observation_init()');
const end = debug.indexOf('/* Rebuild the wrapped labels', start);
assert.ok(start >= 0 && end > start);
const source = debug.slice(start, end);

function setup() {
  const actions = {left: 0, right: 1, up: 2, down: 3};
  const bindings = Array.from({length: 3}, () => [[], [10, 11, 12, 13], [-4, -4, -4, -4]]);
  const actors = [
    {player: 1, can_move: true, x: 0, y: 0, xprevious: 0, yprevious: 0},
    {player: 2, can_move: true, x: 0, y: 0, xprevious: 0, yprevious: 0}
  ];
  const ctx = {
    gp_face1: 10, gp_face2: 11, gp_face3: 12, gp_face4: 13,
    gp_shoulderl: 14, gp_shoulderr: 15, gp_shoulderlb: 16, gp_shoulderrb: 17,
    gp_select: 18, gp_start: 19, gp_stickl: 20, gp_stickr: 21,
    gp_padu: 22, gp_padd: 23, gp_padl: 24, gp_padr: 25,
    global: {max_players: 2, multiplayer_playtest_overlay: true, player_slot: [-1, 4, 5],
      player_can_play: [false, true, true], player_: [bindings], pause: false},
    inp: {gp: 0}, action: actions, noone: -4, room: 1, gamespeed_fps: 0, game_get_speed: () => 60, obj_player: 1,
    actors, ports: new Set([4, 5]), active: new Set(), buttonCalls: [], focused: true,
    array_create: (n, v) => Array(n).fill(v), max: Math.max, abs: Math.abs,
    lerp: (a, b, t) => a + (b - a) * t,
    instance_number: () => actors.length, instance_find: (_, i) => actors[i],
    scr_window_focus_options_available: () => true,
    window_has_focus: () => ctx.focused,
    scr_device_is_connected: p => ctx.ports.has(p),
    _joystick_axis: (binding, port) => ctx.active.has(`${port}:${binding}`),
    _gamepad_button: binding => { ctx.buttonCalls.push(binding); return false; }
  };
  vm.createContext(ctx);
  vm.runInContext(source + '\nscr_playtest_observation_init();', ctx);
  return ctx;
}
function step(c) { vm.runInContext('scr_playtest_observation_step();', c); }

test('observation functions do not redeclare built-in instance coordinates', () => {
  assert.doesNotMatch(debug.slice(start), /\bvar\s+(?:x|y)\b/);
});

test('mapped inputs are latched by routed port and simultaneous input has its own count', () => {
  const c = setup();
  c.active.add('4:10'); step(c);
  assert.equal(c.playtest_inputs, 1);
  assert.equal(c.playtest_moves, 0);
  assert.equal(c.playtest_peak, 1);
  c.active.add('5:11'); step(c);
  assert.equal(c.playtest_inputs, 2);
  assert.equal(c.playtest_peak, 2);
  assert.equal(c.playtest_denominator, 2);
});

test('capacity growth and shrink rebuild state and clear past evidence', () => {
  const c = setup();
  c.active.add('4:10'); step(c); c.active.clear();
  for (const p of [3, 4]) {
    c.global.player_slot[p] = p + 3;
    c.global.player_can_play[p] = true;
    c.global.player_[0][p] = [[], [10, 11, 12, 13], [-4, -4, -4, -4]];
    c.ports.add(p + 3);
    c.actors.push({player: p, can_move: true, x: 0, y: 0, xprevious: 0, yprevious: 0});
  }
  c.global.max_players = 4; step(c);
  assert.equal(c.playtest_capacity, 4);
  assert.equal(c.playtest_denominator, 4);
  assert.equal(c.playtest_inputs, 0);
  c.active.add('7:10'); step(c); c.active.clear();
  assert.equal(c.playtest_inputs, 1);
  c.global.max_players = 2; step(c);
  assert.equal(c.playtest_capacity, 2);
  assert.equal(c.playtest_denominator, 2);
  assert.equal(c.playtest_inputs, 0);
});

test('neutral axis and unassigned tokens are never sent to the gamepad button API', () => {
  const c = setup();
  c.global.player_[0][1][1][0] = 101;
  c.global.player_[0][1][2][0] = -4;
  step(c);
  assert.ok(!c.buttonCalls.includes(101));
  assert.ok(!c.buttonCalls.includes(-4));
  c.active.add('4:101'); step(c);
  assert.equal(c.playtest_inputs, 1, 'a bound axis still records activity');
  assert.ok(!c.buttonCalls.includes(101));
});

test('movement is a separate position observation and does not imply controller input', () => {
  const c = setup();
  step(c);
  c.actors[0].y = 5; c.actors[0].yprevious = 5; step(c);
  assert.equal(c.playtest_moves, 1, 'sampled positions work even if GameMaker already updated yprevious');
  assert.equal(c.playtest_inputs, 0);
  assert.equal(c.playtest_peak, 0);
});

test('shared port cannot count as two independent routed inputs', () => {
  const c = setup();
  c.global.player_slot[2] = 4;
  c.active.add('4:10'); step(c);
  assert.equal(c.playtest_shared, true);
  assert.equal(c.playtest_denominator, 0);
  assert.equal(c.playtest_peak, 0);
});

test('losing focus discards previous observations, even if a controller is disconnected', () => {
  const c = setup();
  c.active.add('4:10'); step(c);
  c.focused = false; c.ports.delete(5); step(c);
  assert.equal(c.playtest_inputs, 0);
  assert.equal(c.playtest_peak, 0);
  c.focused = true; c.active.clear(); step(c);
  assert.equal(c.playtest_denominator, 1);
  assert.equal(c.playtest_inputs, 0);
});

test('remapping and seat reassignment start a fresh routing epoch', () => {
  const c = setup();
  c.active.add('4:10'); step(c); c.active.clear();
  c.global.player_[0][1][1][0] = 30; step(c);
  assert.equal(c.playtest_inputs, 0);
  c.active.add('4:30'); step(c);
  assert.equal(c.playtest_inputs, 1);
  c.active.clear(); c.global.player_slot[1] = 6; c.ports.add(6); step(c);
  assert.equal(c.playtest_inputs, 0);
});

test('scene changes and replacement player instances clear the epoch', () => {
  const c = setup();
  c.active.add('4:10'); step(c); c.active.clear();
  c.room = 2; step(c);
  assert.equal(c.playtest_inputs, 0);
  c.active.add('4:10'); step(c); c.active.clear();
  c.actors[0] = {...c.actors[0]}; step(c);
  assert.equal(c.playtest_inputs, 0);
});

test('paused or disabled controls cannot produce a reported controller input', () => {
  const c = setup();
  c.active.add('4:10'); c.global.pause = true; step(c);
  assert.equal(c.playtest_inputs, 0);
  c.global.pause = false; c.actors[0].can_move = false; step(c);
  assert.equal(c.playtest_inputs, 0);
});

test('disabling and reopening the overlay discards previous observations', () => {
  const c = setup();
  c.active.add('4:10'); step(c);
  c.global.multiplayer_playtest_overlay = false; step(c);
  assert.equal(c.playtest_inputs, 0);
  c.active.clear(); c.global.multiplayer_playtest_overlay = true; step(c);
  assert.equal(c.playtest_inputs, 0);
});

test('real localization substitutes counts in missing and translated text', () => {
  // Execute the project's actual lookup and fallback logic. Only adapt GML's
  // map/grid accessors and argument built-ins to their JavaScript equivalents.
  const localization = fs.readFileSync(path.join(__dirname, '../../scripts/scr_l10n_text/scr_l10n_text.gml'), 'utf8')
    .replace(/global\.translations\[\? key\]/g, 'global.translations[key]')
    .replace(/global\.language_local_data\[# ([\w.]+), ([^\]]+)\]/g, 'global.language_local_data[$1][$2]')
    .replace(/\bargument_count\b/g, 'arguments.length')
    .replace(/\bargument\[1\]/g, 'arguments[1]');
  const key = 'Inputs: {a} eligible players';
  const c = {
    global: {translations: {}, language_local_data: [[''], ['']], selected_language_id: 1,
      language_column_start: 0, translation_debug: false},
    string_replace_all: (s, find, replacement) => s.split(find).join(replacement),
    ds_grid_width: grid => grid.length,
    scr_initialize_translations: () => {}, scr_log_missing_translation_keyword: () => {},
    show_debug_message: () => {}, string: String, string_char_at: (s, n) => s.charAt(n - 1),
    random: () => 0, round: Math.round
  };
  vm.createContext(c);
  vm.runInContext(localization, c);
  const expected = 'Inputs: 8/8 eligible players';
  assert.equal(c.l10n_text(key, '8/8'), expected, 'missing key');
  c.global.translations[key] = 0;
  assert.equal(c.l10n_text(key, '8/8'), expected, 'both language cells empty');
  c.global.language_local_data[0][0] = 'Default {a}';
  assert.equal(c.l10n_text(key, '8/8'), 'Default 8/8', 'default language fallback');
  c.global.language_local_data[1][0] = 'Translated {a}';
  assert.equal(c.l10n_text(key, '8/8'), 'Translated 8/8', 'selected language');
  c.global.translations = 0;
  assert.equal(c.l10n_text(key, '8/8'), expected, 'translation data unavailable');
  c.global.translations = {};
  c.global.translation_debug = true;
  assert.equal(c.l10n_text(key, '8/8'), 'A? Inputs: 8/8 eligible players0', 'translation debug');
});

test('eight player rows fit within the panel without overlapping at 480 by 270', () => {
  const drawSource = debug.slice(end);
  const output = [];
  let rect = null;
  const c = {playtest_layout_width: -1, playtest_layout_max_lines: -1,
    playtest_heading_cache: '', playtest_position_cache: '', playtest_detail_cache: '',
    playtest_heading_lines: [], playtest_position_lines: [], playtest_detail_lines: [], current_time: 0,
    playtest_alpha: 1, playtest_denominator: 8, playtest_inputs: 8, playtest_moves: 8,
    playtest_peak: 2, playtest_shared: false,
    playtest_eligible: Array(9).fill(true), playtest_port: [-1,4,5,6,7,8,9,10,11],
    playtest_input_now: Array(9).fill(true), playtest_input_seen: Array(9).fill(true),
    playtest_move_now: Array(9).fill(true), playtest_move_seen: Array(9).fill(true),
    global: {max_players: 8, multiplayer_playtest_overlay: true, player_color: Array(9).fill(1)},
    display_get_gui_width: () => 480, display_get_gui_height: () => 270,
    draw_get_color: () => 1, draw_get_alpha: () => 1, draw_get_font: () => -1,
    draw_get_halign: () => 0, draw_get_valign: () => 0,
    draw_set_font: () => {}, draw_set_halign: () => {}, draw_set_valign: () => {},
    draw_set_color: () => {}, draw_set_alpha: () => {},
    draw_rectangle: (l,t,r,b) => {rect = {l,t,r,b};},
    draw_text: (x,y,text) => output.push({x,y,text}),
    string_width: text => String(text).length * 8, string_height: () => 12,
    string: String, l10n_text: (x, arg) => x.replace('{a}', arg), merge_color: () => 1,
    array_length: a => a.length, array_push: (a, v) => a.push(v),
    string_length: s => String(s).length, string_char_at: (s, n) => s.charAt(n - 1),
    string_last_pos: (needle, haystack) => haystack.lastIndexOf(needle) + 1,
    string_copy: (s, start, length) => s.slice(start - 1, start - 1 + length),
    min: Math.min, max: Math.max, ceil: Math.ceil, floor: Math.floor,
    fa_left: 0, fa_top: 0, c_white: 1, c_black: 0
  };
  vm.runInNewContext(drawSource + '\nscr_playtest_observation_draw();', c);
  assert.ok(rect && rect.l >= 0 && rect.r <= 480 && rect.b <= 270);
  assert.equal(output.filter(x => /^P\d+@/.test(x.text)).length, 8);
  for (const item of output) assert.ok(item.x >= rect.l && item.x + item.text.length * 8 <= rect.r, item.text);
  for (const a of output.filter(x => /^P\d+@/.test(x.text))) {
    for (const b of output.filter(x => /^P\d+@/.test(x.text))) {
      if (a !== b && a.y === b.y && a.x < b.x) assert.ok(a.x + a.text.length * 8 <= b.x, `${a.text} overlaps ${b.text}`);
    }
  }

  // Deliberately long translations and a single unbroken word must wrap into
  // the available width. Paging keeps every seat reachable at this height.
  c.l10n_text = (key, arg) => key === 'Page {a}' ? `Page ${arg}`
    : (`An exceptionally long translated description with clear player test information ${'W'.repeat(80)} ` + (arg || ''));
  const seats = new Set();
  for (let page = 0; page < 8; page++) {
    output.length = 0; c.current_time = page * 3000;
    vm.runInNewContext(drawSource + '\nscr_playtest_observation_draw();', c);
    assert.ok(rect.l >= 0 && rect.r <= 480 && rect.b <= 270);
    for (const item of output) {
      assert.ok(item.x >= rect.l && item.x + item.text.length * 8 <= rect.r, item.text);
      assert.ok(item.y + 14 <= rect.b, item.text);
      if (/^P\d+@/.test(item.text)) seats.add(item.text.split('@')[0]);
    }
  }
  assert.equal(seats.size, 8, 'all seats remain visible across automatic pages');
});
