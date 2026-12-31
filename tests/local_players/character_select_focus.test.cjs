const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const read = file => fs.readFileSync(path.join(__dirname, '../..', file), 'utf8').replace(/\r\n/g, '\n');
const step = read('scripts/scr_character_select_menu_step/scr_character_select_menu_step.gml');
const navigation = read('scripts/scr_character_select_player_navigation/scr_character_select_player_navigation.gml');
const draw = read('scripts/scr_character_select_menu_draw/scr_character_select_menu_draw.gml');
const begin = step.indexOf('function scr_character_select_has_separate_header()');
assert.ok(begin >= 0);

function fixture(pauseOwner = 1, room = 2) {
  const c = {room, rm_pause: 2, global: {pause_player: pauseOwner, max_players: 8},
    self: {}, menu: 'select_character', player_menu: ['', 'select_skin', 'select_character'],
    visible: true, clicked: false, pointer: [0, 0], character_select_visible: [false, true, true],
    player_display_x: [0, -200, 200], player_display_y: [0, 270, 270],
    character_select_column_width: 400, character_select_row_height: 200, character_select_compact: false,
    player_start_game: false, play_the_game_text_y_lerp: 500, character_select_play_halfheight: 20,
    mb_left: 0, variable_instance_exists: (_self, name) => Object.hasOwn(c, name),
    mouse_check_button_released: () => c.clicked,
    device_mouse_x_to_gui: () => c.pointer[0], device_mouse_y_to_gui: () => c.pointer[1],
    display_get_gui_width: () => 800, display_get_gui_height: () => 540,
    point_in_rectangle: (x, y, l, t, r, b) => x >= l && x <= r && y >= t && y <= b};
  vm.createContext(c);
  vm.runInContext(step.slice(begin), c);
  c.scr_character_select_sync_header_focus();
  return c;
}

test('P2 header focus leaves P1 personal row intact and routes only owner away from their panel', () => {
  const c = fixture();
  c.scr_character_select_change_header('manage_character');
  assert.equal(c.menu, 'manage_character');
  assert.equal(c.player_menu[1], 'select_skin');
  assert.equal(c.scr_character_select_header_owns_player(1), false);
  assert.equal(c.scr_character_select_header_owns_player(2), true);
  c.scr_character_select_change_header('back_from_character_select');
  assert.equal(c.player_menu[1], 'select_skin');
  c.scr_character_select_change_header('select_character');
  assert.equal(c.scr_character_select_header_owns_player(2), false);
  assert.equal(c.player_menu[1], 'select_skin');
});

test('P1 personal navigation does not reset P2 header focus, while solo keeps its old behavior', () => {
  const pattern = /if \(what_player == 1\)\s*&& \(menu_delay == 0\)\s*&& \(!scr_character_select_separate_header_focused\(\)\)\s*\{\s*menu = "select_character";\s*\}/;
  const match = navigation.match(pattern);
  assert.ok(match);
  const code = match[0].replace(/if \(what_player == 1\)\s*&& \(menu_delay == 0\)\s*&& \(!scr_character_select_separate_header_focused\(\)\)/,
    'if (what_player == 1 && menu_delay == 0 && !scr_character_select_separate_header_focused())');
  const split = fixture();
  split.what_player = 1; split.menu_delay = 0;
  split.scr_character_select_change_header('manage_character');
  vm.runInContext(code, split);
  assert.equal(split.menu, 'manage_character');
  const solo = fixture(0);
  solo.what_player = 1; solo.menu_delay = 0; solo.menu = 'manage_character';
  vm.runInContext(code, solo);
  assert.equal(solo.menu, 'select_character');
});

test('P1 title and pause-owner header still uses the original P1 menu field', () => {
  for (const c of [fixture(0), fixture(0, 1)]) {
    c.scr_character_select_change_header('manage_character');
    assert.equal(c.player_menu[1], 'manage_character');
    assert.equal(c.scr_character_select_separate_header_focused(), false);
  }
});

test('mouse hover does not steal P2 controller focus, but a mouse click selects the header', () => {
  const match = draw.match(/var header_menu_before_hover = menu;\s*draw_menu_button\(0, back_y,[^\n]+\);\s*if \(scr_character_select_has_separate_header\(\) && !mouse_check_button_released\(mb_left\)\) menu = header_menu_before_hover;/);
  assert.ok(match);
  const c = fixture();
  Object.assign(c, {back_y: 0, c_lime: 0, toolbar_width: 200, noone: -4,
    l10n_text: value => value, draw_menu_button: (...args) => { c.menu = args[3]; }});
  c.scr_character_select_change_header('manage_character');
  vm.runInContext(match[0], c);
  assert.equal(c.menu, 'manage_character');
  assert.equal(c.character_select_header_focus, 'manage_character');
  c.clicked = true;
  vm.runInContext(match[0], c);
  assert.equal(c.menu, 'back_from_character_select');
});

test('only an actual click in the owner panel returns header focus to that panel', () => {
  const c = fixture();
  c.scr_character_select_change_header('manage_character');
  c.pointer = [600, 300];
  assert.equal(c.scr_character_select_pointer_enters_owner_panel(), false);
  c.clicked = true;
  assert.equal(c.scr_character_select_pointer_enters_owner_panel(), true);
  c.pointer = [200, 300];
  assert.equal(c.scr_character_select_pointer_enters_owner_panel(), false);
  c.pointer = [600, 50];
  assert.equal(c.scr_character_select_pointer_enters_owner_panel(), false);
  c.pointer = [600, 500]; c.player_start_game = true;
  assert.equal(c.scr_character_select_pointer_enters_owner_panel(), false);
});

test('name dialog suspends and restores header focus; leaving selection clears it', () => {
  const match = step.match(/if \(scr_character_select_separate_header_focused\(\) && no_players_are_inputting_names\s*&& \(menu == "input_name_ok" \|\| menu == "input_name_cancel"\)\) menu = character_select_header_focus;/);
  assert.ok(match);
  const c = fixture();
  c.scr_character_select_change_header('manage_character');
  c.menu = 'input_name_ok'; c.no_players_are_inputting_names = false;
  c.scr_character_select_sync_header_focus();
  vm.runInContext(match[0], c);
  assert.equal(c.menu, 'input_name_ok');
  assert.equal(c.character_select_header_focus, 'manage_character');
  c.no_players_are_inputting_names = true;
  vm.runInContext(match[0], c);
  assert.equal(c.menu, 'manage_character');
  c.menu = 'click_copy_character';
  c.scr_character_select_sync_header_focus();
  assert.equal(c.character_select_header_focus, '');
});

test('opening a name dialog immediately stops other players and header navigation in split mode', () => {
  const region = step.indexOf('#region /* Menu Navigation */');
  const start = step.indexOf('for(var i = 1; i <= global.max_players; i += 1)', region);
  const end = step.indexOf('\n\n\t\t\tif (no_players_are_inputting_names)', start);
  assert.ok(region >= 0 && start > region && end > start);
  const loop = step.slice(start, end);
  const c = fixture();
  c.global.max_players = 3;
  c.character_select_visible = [false, true, true, true];
  c.no_players_are_inputting_names = true;
  c.calls = [];
  c.scr_character_select_player_navigation = player => { c.calls.push(player); if (player === 1) c.menu = 'input_name_ok'; };
  c.scr_character_select_change_header('manage_character');
  vm.runInContext(loop, c);
  assert.deepEqual(c.calls, [1]);
  assert.equal(c.no_players_are_inputting_names, false);
  assert.match(step.slice(end), /^\s*if \(no_players_are_inputting_names\)\s*\{\s*#region \/\* The buttons in the top left corner/);
  assert.equal(c.character_select_header_focus, 'manage_character');
});

test('changing pause owner clears stale shared focus without replacing P1 personal row', () => {
  const c = fixture();
  c.scr_character_select_change_header('manage_character');
  c.global.pause_player = 0;
  c.scr_character_select_sync_header_focus();
  assert.equal(c.character_select_header_focus, '');
  assert.equal(c.menu, 'select_character');
  assert.equal(c.player_menu[1], 'select_skin');
});
