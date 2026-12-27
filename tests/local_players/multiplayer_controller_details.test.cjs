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
function harness({connected = [], family = 1, ports = [], live = [], active = [], eight = true, width = 960, dropdown = false, preferences = {}, waiting = [], waitingNeutral = [], native = false, reported = []} = {}) {
  const global = { max_players: eight ? 8 : 4, local_players_experiment: eight,
    player_can_play: Array(9).fill(false), default_text_size: 1, controls_used_for_navigation: 'keyboard',
    player_slot: [0, 4, 5, 6, 7], player_color: [0, 101, 102, 103, 104, 105, 106, 107, 108] };
  Object.assign(global.player_can_play, active);
  if (eight || native) {
    global.local_player_router = { family, ports: Array(9).fill(-1), live: Array(9).fill(false) };
    Object.assign(global.local_player_router.ports, ports);
    Object.assign(global.local_player_router.live, live);
  }
  const lines = [];
  const draws = [];
  const selectors = [];
  let verticalAlignment = 0;
  const ctx = { scr_device_native_enabled: () => native, global, os_type: 1, os_windows: 1, os_browser: 0, browser_not_a_browser: 0,
    is_undefined: x => x === undefined, variable_global_exists: key => Object.hasOwn(global, key),
    scr_device_is_connected: p => connected.includes(p), scr_device_is_reported: p => reported.includes(p),
    scr_device_reported_name: p => `Controller ${p}`, scr_device_reported_reason: p => "", scr_device_get_device_count: () => 12,
    scr_device_get_description: p => `Controller ${p}`, scr_controller_player_port: p => global.player_slot[p],
    array_length: a => a.length, array_push: (a, v) => a.push(v), string: String,
    string_split: (s, sep) => s.split(sep), string_width: s => s.length * 8, string_pos: (needle, haystack) => haystack.indexOf(needle) + 1,
    string_length: s => s.length, string_copy: (s, i, n) => s.slice(i - 1, i - 1 + n),
    string_delete: (s, i, n) => s.slice(0, i - 1) + s.slice(i - 1 + n),
    string_height: s => s.split('\n').length * 20, l10n_text: s => s, ceil: Math.ceil, min: Math.min, max: Math.max,
    open_dropdown: dropdown, input_key: false, menu: '', menu_y_offset: 0, id: 1,
    can_navigate: true, menu_delay: 0, menu_joystick_delay: 0, mb_left: 0,
    mouse_check_button_released: () => false,
    variable_instance_exists: (id, key) => Object.hasOwn(ctx, key),
    scr_windows_get_port_player_preference: port => preferences[port] ?? 0,
    scr_windows_get_player_port_preference: player => Number(Object.keys(preferences).find(port => preferences[port] === player) ?? -1),
    scr_windows_player_port_waiting_neutral: player => waitingNeutral.includes(player),
    scr_windows_set_port_player: (port, p) => { preferences[port] = p; return true; },
    scr_windows_get_player_port_error: () => 'Unavailable',
    scr_windows_player_port_waiting: p => waiting.includes(p),
    scr_set_default_option_description: (row, value, description) => {
      if (ctx.menu === row) { global.option_default = -2; global.option_description = `${value} - ${description}`; }
    },
    c_white: 0, c_black: 0, c_menu_outline: 0, c_menu_fill: 0, fa_left: 0, fa_top: 0, fa_middle: 1,
    draw_set_halign: () => {}, draw_set_valign: v => { verticalAlignment = v; }, draw_sprite_ext: () => {},
    scr_draw_text_outlined: (x, y, text, scale) => { lines.push(text); draws.push({x, y, text, scale, verticalAlignment}); }, point_in_rectangle: () => false,
    scr_menu_cursor_frame: () => 0, spr_menu_cursor: 0, display_get_gui_width: () => width, floor: Math.floor,
    draw_menu_left_right_buttons: (...args) => { selectors.push(args); verticalAlignment = 1; return args[4]; } };
  vm.runInNewContext(['scr_multiplayer_can_assign_ports', 'scr_multiplayer_port_assignment_choice', 'scr_multiplayer_change_port_assignment', 'scr_multiplayer_reported_ports', 'scr_multiplayer_wrap_details', 'scr_option_multiplayer_controller_details'].map(extract).join('\n').replace(/\bmod\b/g, '%'), ctx);
  return { ctx, lines, draws, global, selectors };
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
  narrow.ctx.scr_device_get_description = () => 'AReallyLongControllerNameWithoutAnySpaces';
  narrow.ctx.scr_option_multiplayer_controller_details(420, 480, 0, 0);
  assert.ok(narrow.draws.every(d => d.x + Math.max(...d.text.split('\n').map(s => s.length * 8 * d.scale)) <= 460));
});

test('four-seat keyboard players do not imply reservations for parked unconnected ports', () => {
  const { ctx } = harness({connected: [], eight: false, active: {1: true}});
  assert.equal(ctx.scr_multiplayer_reported_ports().length, 0);
});
test('independent port choices use the shared selector and player colors', () => {
  const { ctx, selectors } = harness({connected: [0, 4], preferences: {0: 1, 4: 1}});
  ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  assert.equal(ctx.scr_multiplayer_port_assignment_choice(0), 1);
  assert.equal(ctx.scr_multiplayer_port_assignment_choice(4), 1);
  assert.equal(selectors.length, 2);
  assert.match(selectors[0][13], /Assignment: Player 1/);
  assert.equal(selectors[0][10], 0, 'Automatic is the reset value');
  assert.equal(selectors[0][14], 101);
  assert.equal(selectors[0][16], false, 'player choices do not jump ten positions');
  ctx.scr_multiplayer_change_port_assignment(0, 2);
  assert.equal(ctx.scr_multiplayer_port_assignment_choice(4), 1);
  assert.equal(ctx.scr_multiplayer_port_assignment_choice(0), 2);
});
test('a refused choice remains visible and permits trying the next player', () => {
  const { ctx, lines, selectors } = harness({connected: [0]});
  ctx.scr_windows_set_port_player = (port, p) => p > 1;
  ctx.scr_multiplayer_change_port_assignment(0, 1);
  ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  assert.match(selectors[0][13], /Assignment: Player 1/);
  assert.match(lines.join(' '), /Not applied: Unavailable/);
  assert.equal(ctx.controller_port_assignment_error, 'Unavailable');
  ctx.scr_multiplayer_change_port_assignment(0, 2);
  assert.equal(ctx.controller_port_choice, 2);
  assert.equal(ctx.controller_port_assignment_error, '');
});
test('right arrow follows the measured label and stays within the available width', () => {
  const normal = harness({connected: [4], preferences: {4: 1}, width: 1920});
  normal.ctx.scr_option_multiplayer_controller_details(420, 1920, 0, 0);
  const selector = normal.selectors[0];
  const labelWidth = Math.max(...selector[13].split('\n').map(line => line.length * 8 * 1.1));
  assert.ok(selector[2] >= labelWidth + 16, 'arrow clears the text');
  assert.ok(selector[2] <= labelWidth + 25, 'arrow stays near the text on a wide screen');
  const narrow = harness({connected: [4], preferences: {4: 1}, width: 480});
  narrow.ctx.l10n_text = text => text === 'Assignment' ? 'Very long translated assignment label' : text;
  narrow.ctx.scr_option_multiplayer_controller_details(420, 480, 0, 0);
  const smallSelector = narrow.selectors[0];
  assert.ok(smallSelector[13].includes('\n'), 'long translation wraps');
  assert.ok(smallSelector[0] + smallSelector[2] + 16 <= 480, 'arrow stays on screen');
  const longestLine = Math.max(...smallSelector[13].split('\n').map(line => line.length * 8 * 1.1));
  assert.ok(smallSelector[2] >= longestLine + 16, 'arrow clears wrapped text');
  const localized = harness({connected: [4], width: 480});
  localized.ctx.l10n_text = text => text === 'Default' ? 'Very long default translation' : text;
  localized.ctx.scr_option_multiplayer_controller_details(420, 480, 0, 0);
  const localSelector = localized.selectors[0];
  const badgeWidth = Math.max(52, localized.ctx.string_width('Very long default translation') * 0.42 + 20) + 2;
  assert.ok(localSelector[0] + localSelector[2] + 28 + badgeWidth <= 480, 'localized badge stays on screen');
  assert.ok(localSelector[0] + localSelector[2] + 28 + 32 <= 480, 'reset hitbox stays on screen');
});
test('inactive preferences explain when the player is using another port', () => {
  const { ctx, lines } = harness({connected: [4, 5], ports: {1: 5}, preferences: {4: 1, 5: 1}});
  ctx.scr_windows_get_player_port_preference = () => 5;
  ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  assert.match(lines.join(' ').replace(/\n/g, ' '), /Port 4 .* Not used: player has another port/);
});
test('inactive families keep their input type explanation', () => {
  const { ctx, lines } = harness({connected: [0, 4], preferences: {0: 1, 4: 1}});
  ctx.scr_windows_get_player_port_preference = () => 4;
  ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  assert.match(lines.join(' ').replace(/\n/g, ' '), /Port 0 .* Not used: another input type is selected/);
});
test('pending manual and restored ports report the action actually needed', () => {
  const pending = harness({connected: [4], ports: {1: 4}, preferences: {4: 1}, waiting: [1], waitingNeutral: [1]});
  pending.ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  assert.match(pending.lines.join(' ').replace(/\n/g, ' '), /Release controls to activate/);
  assert.doesNotMatch(pending.lines.join(' '), /press Start/);
  const reconnect = harness({connected: [4], ports: {1: 4}, preferences: {4: 1}, waiting: [1]});
  reconnect.ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  assert.match(reconnect.lines.join(' ').replace(/\n/g, ' '), /Release and press Start to reconnect/);
});
test('controller descriptions retain top alignment after drawing the shared selector', () => {
  const { ctx, draws } = harness({connected: [0, 4], preferences: {0: 1}});
  ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  const secondPort = draws.find(d => d.text.startsWith('Port 4'));
  assert.ok(secondPort);
  assert.equal(secondPort.verticalAlignment, ctx.fa_top);
});
test('shared selector changes the port when it returns a new value', () => {
  const { ctx } = harness({connected: [0]});
  ctx.draw_menu_left_right_buttons = (...args) => args[4] + 1;
  ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  assert.equal(ctx.scr_multiplayer_port_assignment_choice(0), 1);
});
test('resetting one port applies Automatic without changing the other port', () => {
  const { ctx } = harness({connected: [0, 4], preferences: {0: 1, 4: 2}});
  ctx.draw_menu_left_right_buttons = (...args) => args[5] === 'controller_details_0' ? args[10] : args[4];
  ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  assert.equal(ctx.scr_multiplayer_port_assignment_choice(0), 0);
  assert.equal(ctx.scr_multiplayer_port_assignment_choice(4), 2);
});
test('resetting a refused choice clears its pending error even when Automatic is already stored', () => {
  const { ctx } = harness({connected: [0]});
  ctx.scr_windows_set_port_player = (port, choice) => choice === 0;
  ctx.scr_multiplayer_change_port_assignment(0, 2);
  assert.equal(ctx.controller_port_assignment_error, 'Unavailable');
  ctx.draw_menu_left_right_buttons = (...args) => args[10];
  ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  assert.equal(ctx.scr_multiplayer_port_assignment_choice(0), 0);
  assert.equal(ctx.controller_port_choice, 0);
  assert.equal(ctx.controller_port_assignment_error, '');
});
test('reset help names Automatic and refused choices retain their reason when focused', () => {
  const { ctx, global, lines, draws } = harness({connected: [0], width: 480});
  ctx.menu = 'controller_details_0';
  ctx.scr_option_multiplayer_controller_details(420, 480, 0, 0);
  assert.equal(global.option_default, -2);
  assert.match(global.option_description, /^Automatic - /);
  ctx.scr_windows_set_port_player = () => false;
  ctx.scr_windows_get_player_port_error = () => 'Leave the other players before changing controller type.';
  ctx.scr_multiplayer_change_port_assignment(0, 2);
  ctx.scr_option_multiplayer_controller_details(420, 480, 0, 0);
  assert.equal(global.option_description, 'Leave the other players before changing controller type.');
  assert.match(lines.join(' ').replace(/\n/g, ' '), /Not applied: Leave the other players before changing controller type\./);
  assert.ok(draws.every(d => d.x + Math.max(...d.text.split('\n').map(s => s.length * 8 * d.scale)) <= 460));
});

// Exercise the shared GameMaker selector itself, including its real arrow hitboxes.
test('shared arrow buttons step by one and respect player limits', () => {
  const helper = fs.readFileSync(path.join(__dirname, '../../scripts/draw_menu_left_right_buttons/draw_menu_left_right_buttons.gml'), 'utf8');
  const ctx = { scr_device_native_enabled: () => false,
    global: {controls_used_for_navigation: 'mouse', default_text_size: 1, player_slot: [0, 0]},
    self: {}, menu: '', menu_delay: 0, menu_joystick_delay: 0, menu_cursor_y_position: 0,
    can_navigate_settings_sidebar: false, key_left: false, key_right: false,
    open_dropdown: false, mouseX: 0, mouseY: 0, click: true,
    c_white: 1, c_black: 0, fa_left: 0, fa_center: 1, fa_middle: 2, spr_keyboard_keys: 0, spr_menu_cursor: 0,
    vk_left: 37, vk_right: 39, vk_control: 17, gp_face3: 0, mb_left: 0,
    is_undefined: x => x === undefined, string: String,
    variable_instance_exists: () => false, scr_block_menu_input_for_network_request: () => false,
    device_mouse_x_to_gui: () => ctx.mouseX, device_mouse_y_to_gui: () => ctx.mouseY,
    mouse_check_button_released: () => ctx.click,
    point_in_rectangle: (x,y,x1,y1,x2,y2) => x >= x1 && x <= x2 && y >= y1 && y <= y2,
    draw_sprite_ext: () => {}, draw_sprite: () => {}, draw_set_alpha: () => {}, draw_rectangle_color: () => {},
    draw_set_halign: v => { ctx.halign = v; }, draw_set_valign: v => { ctx.valign = v; }, scr_draw_text_outlined: () => {},
    scr_menu_cursor_frame: () => 0, keyboard_check: () => true, scr_device_button_check: () => true,
    scr_menu_setting_reset: () => ctx.resetRequested, scr_menu_setting_reset_did_apply: () => { ctx.resetApplied = true; },
    draw_menu_default_badge: () => { ctx.defaultBadge = true; ctx.badgeAlignment = [ctx.halign, ctx.valign]; }, scr_set_default_option_description: () => {}
  };
  const executable = helper.replace(/^\s*#(?:end)?region.*$/gm, '')
    .replace(/if \(([^\n]+)\)\r?\n(\s*(?:&&|\|\|)[\s\S]*?)\r?\n(\s*)\{/g, 'if (($1)\n$2)\n$3{');
  vm.runInNewContext(executable, ctx);
  function select(value, x, y = 120) {
    ctx.mouseX = x; ctx.mouseY = y; ctx.menu_delay = 0;
    return ctx.draw_menu_left_right_buttons(432, 100, 400, '', value, 'row', 1, false, 0, 8,
      undefined, true, '', 'Assignment: Player', 101, 0, false, false, true);
  }
  assert.equal(select(0, 832), 1, 'right arrow increases by one even with fast modifier held');
  assert.equal(select(8, 832), 8, 'right arrow does not exceed maximum');
  assert.equal(select(0, 400), 0, 'left arrow does not go below automatic');
  assert.equal(select(1, 400), 0, 'left arrow returns to automatic');
  assert.equal(select(1, 832, 160), 1, 'a neighboring row does not receive this click');
  ctx.global.controls_used_for_navigation = 'keyboard';
  ctx.click = false; ctx.menu = 'row'; ctx.menu_delay = 0; ctx.key_right = true;
  assert.equal(ctx.draw_menu_left_right_buttons(432, 100, 400, '', 1, 'row', 1, false, 0, 8,
    undefined, true, '', 'Assignment: Player', 101, 0, false, false, true), 2);
  assert.equal(ctx.menu_delay, 3, 'keyboard input observes the shared menu delay');
  ctx.menu_delay = 0; ctx.key_right = false; ctx.key_left = true;
  assert.equal(ctx.draw_menu_left_right_buttons(432, 100, 400, '', 2, 'row', 1, false, 0, 8,
    undefined, true, '', 'Assignment: Player', 101, 0, false, false, true), 1);
  ctx.menu_delay = 0; ctx.menu = 'other';
  assert.equal(ctx.draw_menu_left_right_buttons(432, 100, 400, '', 2, 'row', 1, false, 0, 8,
    undefined, true, '', 'Assignment: Player', 101, 0, false, false, true), 2,
    'keyboard input affects only the focused row');
  ctx.resetRequested = true; ctx.resetApplied = false; ctx.defaultBadge = false;
  assert.equal(ctx.draw_menu_left_right_buttons(432, 100, 400, '', 2, 'row', 1, false, 0, 8,
    0, true, '', 'Assignment: Player 2', 102, 0, false, false, true), 0,
    'the shared reset returns the authored Automatic value');
  assert.equal(ctx.resetApplied, true);
  assert.equal(ctx.defaultBadge, true);
  assert.deepEqual(ctx.badgeAlignment, [ctx.fa_center, ctx.fa_middle], 'badge text is centered inside its pill');
});

test('real reset routing handles a port reset click, Delete and controller shortcut', () => {
  const resetSource = fs.readFileSync(path.join(__dirname, '../../scripts/scr_set_default_option_description/scr_set_default_option_description.gml'), 'utf8');
  const arrowSource = fs.readFileSync(path.join(__dirname, '../../scripts/draw_menu_left_right_buttons/draw_menu_left_right_buttons.gml'), 'utf8');
  function resetFunction(name) {
    const match = resetSource.match(new RegExp(`function ${name}\\([^]*?\\n\\}`));
    assert.ok(match, `${name} exists`);
    return match[0];
  }
  const ctx = { scr_device_native_enabled: () => false,
    global: {controls_used_for_navigation: 'mouse', default_text_size: 1, player_slot: [0, -1]},
    menu: 'controller_details_0', menu_delay: 0, menu_joystick_delay: 0, menu_cursor_y_position: 0,
    can_navigate_settings_sidebar: false, key_left: false, key_right: false,
    key_up: false, key_down: false, key_accept_pressed: false, key_accept_hold: false,
    key_accept_released: false, key_back_pressed: false, in_settings: true, input_key: false,
    open_dropdown: false, setting_reset_frame: 1, current_time: 1000, room: 0, rm_pause: 1, id: 1,
    mouseX: 0, mouseY: 0, click: false, deletePressed: false, connected: false, face4Pressed: false,
    c_white: 1, c_black: 0, c_lime: 2, fa_left: 0, fa_center: 1, fa_middle: 0,
    spr_keyboard_keys: 0, spr_menu_cursor: 0, spr_icon_back: 0,
    vk_left: 37, vk_right: 39, vk_control: 17, vk_delete: 46, gp_face3: 0, gp_face4: 1, mb_left: 0,
    is_undefined: x => x === undefined, is_struct: x => typeof x === 'object' && x !== null,
    string: String, array_push: (a, v) => a.push(v), array_length: a => a.length,
    scr_menu_setting_reset_scope: () => 'settings:multiplayer', scr_menu_setting_reset_style: () => 0,
    scr_window_focus_options_available: () => false, scr_block_menu_input_for_network_request: () => false,
    device_mouse_x_to_gui: () => ctx.mouseX, device_mouse_y_to_gui: () => ctx.mouseY,
    mouse_check_button_released: () => ctx.click,
    point_in_rectangle: (x,y,x1,y1,x2,y2) => x >= x1 && x <= x2 && y >= y1 && y <= y2,
    draw_sprite_ext: () => {}, draw_sprite: () => {}, draw_set_alpha: () => {}, draw_get_alpha: () => 1, draw_get_font: () => 0,
    draw_rectangle_color: () => {}, draw_roundrect_color_ext: () => {}, make_color_rgb: () => 0,
    draw_set_halign: () => {}, draw_set_valign: () => {}, scr_draw_text_outlined: () => {},
    draw_menu_default_badge: () => {}, scr_set_default_option_description: () => {},
    scr_menu_cursor_frame: () => 0, keyboard_check: () => false,
    keyboard_check_pressed: key => key === ctx.vk_delete && ctx.deletePressed,
    scr_device_button_check: () => false, scr_device_is_connected: () => ctx.connected,
    scr_device_button_check_pressed: (slot, button) => ctx.connected && ctx.face4Pressed && slot === 4 && button === ctx.gp_face4
  };
  ctx.self = ctx;
  ctx.variable_instance_exists = (object, key) => Object.hasOwn(ctx, key);
  ctx.variable_global_exists = key => Object.hasOwn(ctx.global, key);
  const executableArrow = arrowSource.replace(/^\s*#(?:end)?region.*$/gm, '')
    .replace(/if \(([^\n]+)\)\r?\n(\s*(?:&&|\|\|)[\s\S]*?)\r?\n(\s*)\{/g, 'if (($1)\n$2)\n$3{');
  vm.runInNewContext(['scr_menu_setting_reset', 'scr_menu_setting_reset_did_apply', 'scr_menu_setting_reset_input']
    .map(resetFunction).join('\n') + '\n' + executableArrow, ctx);
  function draw(value) {
    return ctx.draw_menu_left_right_buttons(280, 100, 100, '', value, 'controller_details_0', 1, false, 0, 8,
      0, true, '', 'Assignment: Player 2', 102, 0, false, false, true);
  }
  assert.equal(draw(2), 2);
  assert.equal(ctx.setting_reset_rects.length, 1, 'draw registers the reset hitbox');
  ctx.mouseX = 280 + 100 + 28 + 16; ctx.mouseY = 120; ctx.click = true;
  ctx.setting_reset_frame++;
  ctx.scr_menu_setting_reset_input(1);
  assert.equal(ctx.setting_reset_requested_mouse, true);
  assert.equal(draw(2), 0, 'pre-consumed click applies Automatic');
  assert.equal(ctx.menu_setting_reset_dirty, true);

  ctx.click = false; ctx.global.controls_used_for_navigation = 'keyboard';
  ctx.menu_delay = 0; ctx.menu_joystick_delay = 0; ctx.setting_reset_frame++;
  assert.equal(draw(2), 2, 'drawing registers the focused shortcut');
  ctx.setting_reset_frame++; ctx.deletePressed = true;
  ctx.scr_menu_setting_reset_input(1);
  assert.equal(draw(2), 0, 'Delete applies Automatic to the focused port');

  ctx.menu_delay = 0; ctx.menu_joystick_delay = 0; ctx.setting_reset_frame++;
  ctx.deletePressed = false;
  assert.equal(draw(2), 2);
  ctx.setting_reset_frame++; ctx.global.player_slot[1] = 4; ctx.connected = true; ctx.face4Pressed = true;
  ctx.menu = 'controller_details_4';
  ctx.scr_menu_setting_reset_input(1);
  assert.equal(ctx.setting_reset_requested, false, 'a shortcut registered for another row is ignored');
  ctx.menu = 'controller_details_0';
  ctx.scr_menu_setting_reset_input(1);
  assert.equal(draw(2), 0, 'the connected controller shortcut applies Automatic to its focused row');
});


test('four-seat native details show pending and disconnected joined reservations', () => {
  const { ctx } = harness({ native: true, eight: false, family: 2,
    connected: [0], ports: {1: 0, 2: 4}, active: {1: true, 2: true}, live: {1: false} });
  const rows = Array.from(ctx.scr_multiplayer_reported_ports());
  assert.equal(rows.length, 2);
  assert.equal(rows[0].player, 1);
  assert.equal(rows[0].reserved, true);
  assert.equal(rows[1].port, 4);
  assert.equal(rows[1].player, 2);
  assert.equal(rows[1].connected, false);
  assert.equal(rows[1].reserved, true);
});


test('native details show a rejected device without making it assignable', () => {
  const { ctx, lines, selectors } = harness({ native: true, eight: false, family: 2, reported: [3] });
  ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  assert.match(lines.join(' ').replace(/\n/g, ' '), /Controller 3 - Not used: controller source could not be verified/);
  assert.equal(selectors.length, 0);
});


test('shows the reported native source rejection reason', () => {
  const { ctx, lines } = harness({native: true, reported: [0]});
  ctx.scr_device_reported_reason = () => 'A controller source is unknown or virtual';
  ctx.scr_option_multiplayer_controller_details(420, 960, 0, 0);
  assert.match(lines.join('\n').replace(/\n/g, ' '), /A controller source is unknown or virtual/);
});
