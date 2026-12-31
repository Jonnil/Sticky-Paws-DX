const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_cant_use_controller_notification/scr_cant_use_controller_notification.gml'), 'utf8')
  .replace(/^\s*#(?:end)?region.*$/gm, '')
  .replace(/if \(menu_owner_player != i\)\s*&& \(scr_device_is_connected\(global.player_slot\[i\]\)\)/, 'if (menu_owner_player != i && scr_device_is_connected(global.player_slot[i]))')
  .replace(/if \(scr_device_button_check\(global.player_slot\[i\], gp_face1\)\)\s*\|\| \(scr_device_button_check\(global.player_slot\[i\], gp_face2\)\)\s*\|\| \(scr_device_button_check\(global.player_slot\[i\], gp_face3\)\)\s*\|\| \(scr_device_button_check\(global.player_slot\[i\], gp_face4\)\)/,
    'if ([gp_face1, gp_face2, gp_face3, gp_face4].some(button => scr_device_button_check(global.player_slot[i], button)))');

function run(options = {}) {
  const ctx = {
    global: {max_players: 3, pause_player: 1, player_slot: [-1, 4, 5, 6], player_color: [0, 1, 2, 3], default_text_size: 1},
    room: 1, rm_pause: 2, in_character_select_menu: false, in_settings: false,
    no_players_are_inputting_names: true, menu: 'continue',
    player_accept_selection: [0, 0, 0, 0], character_select_visible: [false, true, true, true],
    player_menu: ['', 'select_character', 'select_character', 'select_character'],
    show_player_controller_cant_use: [0, 0, 0, 0], show_player_controller_cant_use_y: [1000, 1000, 1000, 1000],
    self: {}, variable_instance_exists: () => true,
    display_get_gui_height: () => 540, display_get_gui_width: () => 960,
    scr_controller_player_port: i => i + 3, scr_device_is_connected: () => true,
    gp_face1: 1, gp_face2: 2, gp_face3: 3, gp_face4: 4,
    pressed: [], scr_device_button_check: (port, button) => ctx.pressed.includes(port) && button === 1,
    clamp: (x, lo, hi) => Math.min(hi, Math.max(lo, x)), lerp: (a, b, t) => a + (b - a) * t,
    draw_set_halign: () => {}, scr_draw_text_outlined: () => {}, l10n_text: x => x,
    draw_sprite_ext: () => {}, fa_center: 0, c_black: 0, spr_icon_gamepad: 0,
    ...options
  };
  vm.runInNewContext(source + '\nscr_cant_use_controller_notification();', ctx);
  return ctx;
}

test('all visible players and unjoined seats can use the character selector without a warning', () => {
  const state = run({in_character_select_menu: true, menu: 'select_character',
    player_accept_selection: [0, 0, 0, -1], character_select_visible: [false, true, true, false],
    show_player_controller_cant_use: [0, 0, 20, 20], pressed: [5, 6]});
  assert.equal(state.show_player_controller_cant_use[2], 0);
  assert.equal(state.show_player_controller_cant_use[3], 0);
  assert.equal(state.show_player_controller_cant_use_y[2], 1080);
});

test('personal player controls continue while another player focuses the shared selector header', () => {
  const state = run({in_character_select_menu: true, menu: 'manage_character',
    player_menu: ['', 'manage_character', 'select_skin', 'select_character'], pressed: [5, 6]});
  assert.equal(state.show_player_controller_cant_use[2], 0);
  assert.equal(state.show_player_controller_cant_use[3], 0);
});

test('shared manage menu and name entry do not incorrectly receive the selector exemption', () => {
  for (const options of [
    {menu: 'click_delete_character'},
    {menu: 'input_name_ok', no_players_are_inputting_names: false},
    {menu: 'select_character', no_players_are_inputting_names: false},
    {menu: 'select_character', in_settings: true}
  ]) {
    const state = run({in_character_select_menu: true, pressed: [5], ...options});
    assert.equal(state.show_player_controller_cant_use[2], 59);
  }
});

test('a joined hidden or non-personal slot does not receive a blanket selector exemption', () => {
  const state = run({in_character_select_menu: true, menu: 'select_character',
    character_select_visible: [false, true, false, true],
    player_menu: ['', 'select_character', 'select_character', 'manage_character'], pressed: [5, 6]});
  assert.equal(state.show_player_controller_cant_use[2], 59);
  assert.equal(state.show_player_controller_cant_use[3], 59);
});

test('title uses P1 ownership even after another player paused', () => {
  const state = run({pressed: [4, 5]});
  assert.equal(state.show_player_controller_cant_use[1], 0);
  assert.equal(state.show_player_controller_cant_use[2], 59);
});

test('pause menu uses the actual pause owner', () => {
  const state = run({room: 2, pressed: [4, 5]});
  assert.equal(state.show_player_controller_cant_use[1], 59);
  assert.equal(state.show_player_controller_cant_use[2], 0);
});
