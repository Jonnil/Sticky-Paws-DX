// Exercise the real startup Options routing functions with a small title-room harness.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.join(__dirname, '../..');
const source = fs.readFileSync(path.join(root, 'scripts/scr_startup_route/scr_startup_route.gml'), 'utf8');
const startup = fs.readFileSync(path.join(root, 'scripts/scr_startup_parameters/scr_startup_parameters.gml'), 'utf8');
function extract(text, name) {
  const match = text.match(new RegExp(`function ${name}\\([^]*?\\n\\}`));
  assert.ok(match, `${name} exists`);
  return match[0];
}

function titleRoom(available = true) {
  const messages = [];
  const state = {
    global: {
      max_players: 8, player_can_play: Array(9).fill(true),
      enable_multiplayer_settings: available, settings_sidebar_menu: 'game_settings'
    },
    player_accept_selection: Array(9).fill(1), player_automatically_join: Array(9).fill(true),
    room: 'title', rm_title: 'title', menu: 'old_menu', menu_delay: 0,
    in_settings: false, in_character_select_menu: true, can_navigate: false,
    can_navigate_settings_sidebar: true,
    menu_cursor_y_position: 100, menu_cursor_y_position_end: 100,
    string_lower: value => value.toLowerCase(), string_trim: value => value.trim(),
    string: String, is_struct: value => !!value && typeof value === 'object',
    scr_load_storage_variables: () => { state.storageLoads++; }, storageLoads: 0,
    show_debug_message: value => messages.push(value), messages
  };
  vm.runInNewContext([
    extract(startup, 'scr_startup_parameters_fail'),
    extract(source, 'scr_startup_route_restore_title'),
    extract(source, 'scr_startup_route_options'),
    extract(source, 'scr_startup_route')
  ].join('\n'), state);
  return state;
}
function request(page) {
  return { destination: 'options', options_page: page, requested: true, applied: false,
    stage: 'pending', error: '' };
}

test('both multiplayer aliases open the same settings row and complete the request', () => {
  for (const alias of ['multiplayer', 'multiplayer_settings', '  MULTIPLAYER  ']) {
    const state = titleRoom();
    const startupRequest = request(alias);
    state.scr_startup_route(startupRequest);
    assert.equal(state.global.settings_sidebar_menu, 'multiplayer_settings');
    assert.equal(state.menu, 'character_select_show_all_slots');
    assert.equal(state.in_settings, true);
    assert.equal(state.can_navigate_settings_sidebar, false);
    assert.equal(state.menu_delay, 3);
    assert.equal(state.menu_cursor_y_position, 0);
    assert.equal(state.menu_cursor_y_position_end, 0);
    assert.equal(state.storageLoads, 1);
    assert.equal(startupRequest.stage, 'complete');
    assert.equal(startupRequest.applied, true);
    state.scr_startup_route(startupRequest);
    assert.equal(state.storageLoads, 1, 'already applied requests do not reopen the page');
  }
});

test('unavailable multiplayer settings fail once and restore normal title navigation', () => {
  for (const alias of ['multiplayer', 'multiplayer_settings']) {
    const state = titleRoom(false);
    const startupRequest = request(alias);
    state.scr_startup_route(startupRequest);
    assert.equal(startupRequest.stage, 'failed');
    assert.equal(startupRequest.applied, true);
    assert.match(startupRequest.error, /Options page is unavailable or still locked/);
    assert.equal(state.menu, 'main_game');
    assert.equal(state.can_navigate, true);
    assert.equal(state.in_settings, false);
    assert.equal(state.in_character_select_menu, false);
    assert.equal(state.global.settings_sidebar_menu, 'game_settings');
    assert.equal(state.storageLoads, 0);
    for (let player = 1; player <= 8; player++) {
      assert.equal(state.global.player_can_play[player], false);
      assert.equal(state.player_accept_selection[player], -1);
      assert.equal(state.player_automatically_join[player], false);
    }
    state.scr_startup_route(startupRequest);
    assert.equal(state.messages.length, 1);
  }
});

test('unknown Options pages also return to the title without opening a settings page', () => {
  const state = titleRoom();
  const startupRequest = request('does-not-exist');
  state.scr_startup_route(startupRequest);
  assert.match(startupRequest.error, /Unknown Options page/);
  assert.equal(state.menu, 'main_game');
  assert.equal(state.storageLoads, 0);
});

test('startup Options route waits for the title room', () => {
  const state = titleRoom();
  state.room = 'logo';
  const startupRequest = request('multiplayer');
  state.scr_startup_route(startupRequest);
  assert.equal(startupRequest.applied, false);
  assert.equal(startupRequest.stage, 'pending');
  assert.equal(state.storageLoads, 0);
});

test('multiplayer settings navigation cycles through the visible rows', () => {
  const menuSource = fs.readFileSync(path.join(root, 'scripts/scr_option_menu/scr_option_menu.gml'), 'utf8');
  const fn = extract(menuSource, 'scr_option_multiplayer_settings_navigation').replace(/\bmod\b/g, '%');
  let reportedPorts = [{ port: 0 }, { port: 4 }];
  const state = {
    global: { settings_sidebar_menu: 'multiplayer_settings', player_labels_mode: 0 },
    can_navigate_settings_sidebar: false, can_navigate: true, input_key: false,
    menu_delay: 0, menu_joystick_delay: 0, open_dropdown: false,
    menu: 'character_select_show_all_slots', key_up: false, key_down: true,
    os_type: 1, os_windows: 1, os_browser: -1, browser_not_a_browser: -1,
    scr_block_menu_input_for_network_request: () => false,
    scr_multiplayer_reported_ports: () => reportedPorts,
    string: String, string_pos: (needle, haystack) => haystack.indexOf(needle) + 1,
    array_length: a => a.length, array_push: (a, ...values) => a.push(...values), clamp: (v, min, max) => Math.max(min, Math.min(max, v)),
    menu_dropdown_variable_to_change: (oldValue, newValue) => { state.global.player_labels_mode = newValue; }
  };
  vm.runInNewContext(fn, state);
  for (const expected of ['players_can_collide', 'experimental_eight_players', 'player_labels_mode', 'controller_details_header', 'controller_details_0', 'controller_details_4', 'character_select_show_all_slots']) {
    state.key_down = true;
    state.menu_delay = 0;
    state.scr_option_multiplayer_settings_navigation();
    assert.equal(state.menu, expected);
  }
  // Removing the focused port must recover to the heading and continue navigation.
  state.menu = 'controller_details_4';
  reportedPorts = [{ port: 0 }];
  state.menu_delay = 0;
  state.key_down = true;
  state.scr_option_multiplayer_settings_navigation();
  assert.equal(state.menu, 'controller_details_0');
  state.menu = 'player_labels_mode';
  state.open_dropdown = true;
  state.menu_delay = 0;
  state.key_down = true;
  state.scr_option_multiplayer_settings_navigation();
  assert.equal(state.global.player_labels_mode, 1);
  assert.equal(state.menu, 'player_labels_mode');
  state.global.settings_sidebar_menu = 'game_settings';
  state.menu_delay = 0;
  state.key_down = true;
  state.scr_option_multiplayer_settings_navigation();
  assert.equal(state.global.player_labels_mode, 1);
  state.global.settings_sidebar_menu = 'multiplayer_settings';
  state.os_type = 2;
  state.menu = 'players_can_collide';
  state.open_dropdown = false;
  state.menu_delay = 0;
  state.key_down = true;
  state.scr_option_multiplayer_settings_navigation();
  assert.equal(state.menu, 'player_labels_mode', 'unsupported platforms skip experimental Windows option');
});

test('a focused controller row accepts and consumes left or right menu input', () => {
  const menuSource = fs.readFileSync(path.join(root, 'scripts/scr_option_menu/scr_option_menu.gml'), 'utf8');
  const fn = extract(menuSource, 'scr_option_multiplayer_settings_navigation').replace(/\bmod\b/g, '%');
  const changes = [];
  const state = {
    global: {settings_sidebar_menu: 'multiplayer_settings', max_players: 8, local_players_experiment: true},
    can_navigate_settings_sidebar: false, can_navigate: true, input_key: false,
    menu_delay: 0, menu_joystick_delay: 0, open_dropdown: false,
    menu: 'controller_details_4', key_up: false, key_down: false, key_left: false, key_right: true,
    os_type: 1, os_windows: 1, os_browser: -1, browser_not_a_browser: -1,
    scr_block_menu_input_for_network_request: () => false,
    scr_multiplayer_reported_ports: () => [{port: 4, connected: true}],
    scr_multiplayer_can_assign_ports: () => true,
    scr_multiplayer_change_port_assignment: (port, step) => changes.push([port, step]),
    string: String, string_pos: (needle, haystack) => haystack.indexOf(needle) + 1,
    array_length: a => a.length, array_push: (a, ...values) => a.push(...values)
  };
  vm.runInNewContext(fn, state);
  state.scr_option_multiplayer_settings_navigation();
  assert.deepEqual(changes, [[4, 1]]);
  assert.equal(state.key_right, false);
  state.menu_delay = 0;
  state.key_left = true;
  state.scr_option_multiplayer_settings_navigation();
  assert.deepEqual(changes, [[4, 1], [4, -1]]);
  assert.equal(state.key_left, false);
});

test('new profiles default to configured slots while saved preferences remain authoritative', () => {
  const init = fs.readFileSync(path.join(root, 'objects/obj_company_logo/Create_0.gml'), 'utf8');
  const load = fs.readFileSync(path.join(root, 'scripts/scr_config_load/scr_config_load.gml'), 'utf8');
  const menu = fs.readFileSync(path.join(root, 'scripts/scr_option_menu/scr_option_menu.gml'), 'utf8');
  assert.match(init, /global\.character_select_show_all_slots\s*=\s*false\s*;/);
  assert.match(load, /ini_key_exists\("config", "character_select_show_all_slots"\).*ini_read_real\("config", "character_select_show_all_slots", 0\)/);
  assert.match(menu, /"character_select_show_all_slots", global\.character_select_show_all_slots, false/);
});

test('player labels caption clears the experimental checkbox at larger text scales', () => {
  const menu = fs.readFileSync(path.join(root, 'scripts/scr_option_menu/scr_option_menu.gml'), 'utf8');
  const expression = menu.match(/player_labels_y \+= ([^;]+);/);
  assert.ok(expression, 'the dropdown is positioned after the experimental checkbox');
  for (const [height, scale, origin] of [[24, 1, 21], [48, 1.5, 21], [96, 2, 21], [48, 1.5, 12]]) {
    const gap = vm.runInNewContext(expression[1], {
      max: Math.max, ceil: Math.ceil, string_height: () => height, l10n_text: value => value,
      sprite_get_yoffset: () => origin, spr_menu_button: {}, global: { default_text_size: scale }
    });
    const captionTop = gap + origin - 32 - height * scale * 0.75 * 0.5;
    assert.ok(captionTop >= 32 + 12, `caption top ${captionTop} clears the 32-pixel checkbox`);
  }
});
