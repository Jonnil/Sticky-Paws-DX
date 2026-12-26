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
