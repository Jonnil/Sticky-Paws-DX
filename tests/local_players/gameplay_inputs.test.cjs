const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const source = name => fs.readFileSync(path.join(__dirname, '..', '..', name), 'utf8').replace(/\r\n/g, '\n');
const inp = {key: 0, gp: 1};
const actions = {left: 0, right: 1, accept: 2, up: 0};
const noone = -4;
const bindings = [[], []];
for (let device = 0; device < 2; device++) {
  for (let player = 1; player <= 8; player++) {
    bindings[device][player] = [[], [100 * player + 1, 100 * player + 2, 100 * player + 3], [100 * player + 4, 100 * player + 5, 100 * player + 6]];
  }
}

const gameOver = source('objects/obj_player_lose/Draw_64.gml');
const gameOverStart = gameOver.indexOf('var player_changes_choice = false;');
const gameOverEnd = gameOver.indexOf('\n\t\tif (player_changes_choice)', gameOverStart);
assert.ok(gameOverStart >= 0 && gameOverEnd > gameOverStart);
const evaluateGameOver = new Function('global', 'inp', 'action', 'noone', 'gp_padl', 'gp_padr', 'gp_axislh', 'scr_controller_player_port', 'keyboard_check_pressed', 'scr_device_is_connected', 'scr_device_button_check_pressed', 'scr_device_axis_value', 'abs', gameOver.slice(gameOverStart, gameOverEnd) + '\nreturn {player_changes_choice, player_accepts_choice};');
function gameOverInputs({keys = [], connected = [], buttons = [], axes = {}, ports = {}} = {}) {
  const global = {max_players: 8, player_: bindings};
  return evaluateGameOver(global, inp, actions, noone, 20, 21, 22,
    player => ports[player] ?? player - 1,
    key => keys.includes(key),
    port => { assert.ok(port >= 0); return connected.includes(port); },
    (port, button) => { assert.ok(port >= 0); return buttons.some(pair => pair[0] === port && pair[1] === button); },
    port => axes[port] || 0, Math.abs);
}

test('Game Over accepts both key bindings for all players including P5 and P8', () => {
  assert.deepEqual(gameOverInputs({keys: [501]}), {player_changes_choice: true, player_accepts_choice: false});
  assert.deepEqual(gameOverInputs({keys: [806]}), {player_changes_choice: false, player_accepts_choice: true});
  assert.deepEqual(gameOverInputs({keys: [101, 106]}), {player_changes_choice: true, player_accepts_choice: true});
});
test('Game Over accepts P8 controller direction, stick and secondary accept', () => {
  assert.deepEqual(gameOverInputs({connected: [7], buttons: [[7, 20]]}), {player_changes_choice: true, player_accepts_choice: false});
  assert.deepEqual(gameOverInputs({connected: [7], axes: {7: -0.5}}), {player_changes_choice: true, player_accepts_choice: false});
  assert.deepEqual(gameOverInputs({connected: [7], buttons: [[7, 806]]}), {player_changes_choice: false, player_accepts_choice: true});
});
test('Game Over ignores disconnected and unassigned controller ports', () => {
  assert.deepEqual(gameOverInputs({buttons: [[7, 806]], axes: {7: 0.9}, ports: {8: -1}}), {player_changes_choice: false, player_accepts_choice: false});
});

const door = source('objects/obj_door/Draw_0.gml');
const doorStart = door.indexOf('if (instance_exists(obj_player) && door_xscale > 0)');
const doorEnd = door.indexOf('\n}\n#endregion', doorStart);
assert.ok(doorStart >= 0 && doorEnd > doorStart);
const evaluateDoor = new Function('global', 'inp', 'action', 'noone', 'instance_exists', 'instance_nearest', 'scr_controller_player_port', 'scr_device_is_connected', 'scr_draw_gamepad_buttons', 'draw_sprite_ext', 'spr_keyboard_keys', 'x', 'y', 'door_x', 'door_xscale', 'obj_player', 'c_white', door.slice(doorStart, doorEnd).replace(' exit;', ' return;'));
function doorPrompt({nearest = 8, present = true, connected = false, forceGamepad = false, port = nearest - 1} = {}) {
  let drawn = null;
  const global = {max_players: 8, player_: bindings, always_show_gamepad_buttons: forceGamepad, controls_used_for_navigation: 'gamepad'};
  evaluateDoor(global, inp, actions, noone, () => present, () => ({player: nearest}), () => port,
    p => { assert.ok(p >= 0); return connected; },
    (...args) => { drawn = ['gamepad', args[0], args[8]]; },
    (...args) => { drawn = ['keyboard', args[1]]; }, 0, 0, 0, 0, 1, 1, 0);
  return drawn;
}

test('door uses the nearest player binding and controller glyph owner', () => {
  assert.deepEqual(doorPrompt({nearest: 1, connected: true}), ['gamepad', 101, 1]);
  assert.deepEqual(doorPrompt({nearest: 5, connected: true}), ['gamepad', 501, 5]);
  assert.deepEqual(doorPrompt({nearest: 8, connected: true}), ['gamepad', 801, 8]);
});
test('door falls back to the nearest player keyboard when a controller is disconnected', () => {
  assert.deepEqual(doorPrompt({nearest: 8, port: -1}), ['keyboard', 801]);
  assert.deepEqual(doorPrompt({nearest: 8, port: -1, forceGamepad: true}), ['gamepad', 801, 8]);
});
test('door draws no prompt without a player or with an invalid player', () => {
  assert.equal(doorPrompt({present: false, forceGamepad: true}), null);
  assert.equal(doorPrompt({nearest: 9}), null);
});

const artworkStep = source('objects/obj_artwork_collection/Step_0.gml');
const artworkDraw = source('objects/obj_artwork_collection/Draw_64.gml');
const artworkEntrance = source('objects/obj_artwork_collection/Draw_0.gml');
const folderStep = source('objects/obj_open_folder_text/Step_0.gml');
function block(text, start, end) {
  const first = text.indexOf(start), last = text.indexOf(end, first);
  assert.ok(first >= 0 && last > first, `missing source block ${start}`);
  return text.slice(first, last);
}
const evaluateArtworkBack = new Function('global', 'inp', 'action', 'noone', 'vk_escape', 'scr_controller_player_port', 'keyboard_check_pressed', 'scr_device_is_connected', 'scr_device_button_check_pressed',
  block(artworkStep, 'var back_pressed =', '\nif (back_pressed)') + '\nreturn back_pressed;');
const evaluateArtworkDirection = new Function('global', 'vk_left', 'vk_right', 'ord', 'gp_padl', 'gp_padr', 'gp_axislh', 'scr_controller_player_port', 'keyboard_check_pressed', 'scr_device_is_connected', 'scr_device_button_check_pressed', 'scr_device_axis_value',
  block(artworkDraw, 'var key_left =', '#endregion /* Keyboard Controls END */') + '\nreturn {key_left, key_right};');
const evaluateFolder = new Function('global', 'inp', 'action', 'noone', 'scr_controller_player_port', 'keyboard_check_pressed', 'scr_device_is_connected', 'scr_device_button_check',
  block(folderStep, 'var gamepad_back =', '\nif (keyboard_check_pressed(ord("X")))') + '\nreturn {gamepad_back, gamepad_accept, keyboard_back, keyboard_accept};');
const backRegion = artworkDraw.indexOf('#region /* Draw Back Key */');
assert.ok(backRegion >= 0);
const artworkBackPrompt = block(artworkDraw.slice(backRegion), 'if ((prompt_port >= 0', '#endregion /* Draw Back key END */');
const evaluateArtworkPrompt = new Function('global', 'inp', 'action', 'noone', 'prompt_player', 'prompt_port', 'scr_device_is_connected', 'scr_draw_gamepad_buttons', 'draw_sprite_ext', 'spr_keyboard_keys', 'get_window_width', 'get_window_height', 'c_white', artworkBackPrompt);
const promptSource = source('scripts/scr_draw_show_controls/scr_draw_show_controls.gml');
const createPromptResolver = new Function('global', 'inp', 'action', 'noone', 'spr_keyboard_keys', 'scr_controller_player_port', 'scr_device_is_connected',
  block(promptSource, 'function scr_control_prompt_binding(', '/* Use each player\'s colors') + '\nreturn scr_control_prompt_binding;');
const evaluateArtworkEntrance = new Function('what_player_navigate', 'action', 'x', 'y', 'is_undefined', 'scr_control_prompt_binding', 'scr_ability_draw_binding',
  block(artworkEntrance, 'var enter_binding =', '#endregion /* Draw Enter Gallery Key END */'));

function menuInputs({connected = [], buttons = [], keys = [], axes = {}, ports = {}, profiles = null} = {}) {
  const menuBindings = profiles || Array.from({length: 2}, () => Array.from({length: 9}, (_, player) =>
    [[], [100 * player + 1, 100 * player + 2], [100 * player + 3, 100 * player + 4]]));
  const menuAction = {back: 0, accept: 1, up: 0, crouch: 2, run: 3, crouch_toggle: 4, run_toggle: 5};
  const global = {max_players: 8, player_: menuBindings, controls_used_for_navigation: 'gamepad'};
  const port = player => ports[player] ?? player - 1;
  const keyboard = key => keys.includes(key);
  const connectedPort = value => { assert.ok(value >= 0); return connected.includes(value); };
  const button = (value, key) => buttons.some(pair => pair[0] === value && pair[1] === key);
  return {global, menuAction, port, keyboard, connectedPort, button, axes};
}
function artworkBack(options) {
  const c = menuInputs(options);
  return evaluateArtworkBack(c.global, inp, c.menuAction, noone, 27, c.port, c.keyboard, c.connectedPort, c.button);
}
function artworkDirection(options) {
  const c = menuInputs(options);
  return evaluateArtworkDirection(c.global, 37, 39, s => s.charCodeAt(0), 20, 21, 22, c.port, c.keyboard, c.connectedPort, c.button, p => c.axes[p] || 0);
}
function folderInputs(options) {
  const c = menuInputs(options);
  return evaluateFolder(c.global, inp, c.menuAction, noone, c.port, c.keyboard, c.connectedPort, c.button);
}
function artworkPrompt({player = 8, gamepad = true, primary = 801, secondary = 803} = {}) {
  const c = menuInputs({connected: gamepad ? [player - 1] : []});
  const type = gamepad ? inp.gp : inp.key;
  c.global.controls_used_for_navigation = gamepad ? 'gamepad' : 'keyboard';
  c.global.player_[type][player][1][c.menuAction.back] = primary;
  c.global.player_[type][player][2][c.menuAction.back] = secondary;
  let drawn = null;
  evaluateArtworkPrompt(c.global, inp, c.menuAction, noone, player, player - 1, c.connectedPort,
    (...args) => { drawn = ['gamepad', args[0], args[8]]; },
    (...args) => { drawn = ['keyboard', args[1]]; }, 0, 1000, 500, 0);
  return drawn;
}

test('artwork back accepts both bindings for each routed player including P8', () => {
  assert.equal(artworkBack({connected: [11], ports: {8: 11}, buttons: [[11, 803]]}), true);
  assert.equal(artworkBack({keys: [803]}), true);
  assert.equal(artworkBack({ports: {8: -1}, buttons: [[7, 803]]}), false);
});
test('artwork navigation reads P8 stick and P5 directional buttons', () => {
  assert.deepEqual(artworkDirection({connected: [7], axes: {7: 0.8}}), {key_left: false, key_right: true});
  assert.deepEqual(artworkDirection({connected: [4], buttons: [[4, 20]]}), {key_left: true, key_right: false});
  assert.deepEqual(artworkDirection({axes: {7: 0.8}}), {key_left: false, key_right: false});
});
test('folder dialog reads the actual player profile and secondary bindings', () => {
  assert.deepEqual(folderInputs({connected: [2], buttons: [[2, 301]]}), {gamepad_back: true, gamepad_accept: false, keyboard_back: false, keyboard_accept: false});
  assert.deepEqual(folderInputs({connected: [7], buttons: [[7, 804]]}), {gamepad_back: false, gamepad_accept: true, keyboard_back: false, keyboard_accept: false});
  assert.deepEqual(folderInputs({keys: [803]}), {gamepad_back: false, gamepad_accept: false, keyboard_back: true, keyboard_accept: false});
  assert.deepEqual(folderInputs({ports: {8: -1}, buttons: [[7, 804]]}), {gamepad_back: false, gamepad_accept: false, keyboard_back: false, keyboard_accept: false});
});
test('artwork back prompt uses its player binding, falls back, and hides unassigned bindings', () => {
  assert.deepEqual(artworkPrompt({player: 1, primary: 101}), ['gamepad', 101, 1]);
  assert.deepEqual(artworkPrompt({player: 8, primary: noone}), ['gamepad', 803, 8]);
  assert.equal(artworkPrompt({player: 8, primary: noone, secondary: noone}), null);
  assert.deepEqual(artworkPrompt({player: 8, gamepad: false, primary: noone}), ['keyboard', 803]);
  assert.equal(artworkPrompt({player: 8, gamepad: false, primary: noone, secondary: noone}), null);
  assert.match(artworkDraw, /var prompt_player = clamp\(what_player_navigate, 1, global\.max_players\);/);
});
test('artwork entrance uses the active player routed controller and remapped Up binding', () => {
  const c = menuInputs({connected: [11], ports: {8: 11}});
  c.global.what_controller_sprites_to_use = Array.from({length: 9}, (_, p) => `pad${p}`);
  c.global.always_show_gamepad_buttons = false;
  c.global.player_[inp.gp][8][1][c.menuAction.up] = 844;
  const resolve = createPromptResolver(c.global, inp, c.menuAction, noone, 'keyboard', c.port, c.connectedPort);
  let drawn = null;
  evaluateArtworkEntrance(8, c.menuAction, 20, 100, value => value === undefined, resolve,
    (binding, player) => { drawn = [binding.kind, binding.key, binding.sprite, player]; });
  assert.deepEqual(drawn, [inp.gp, 844, 'pad8', 8]);

  c.global.player_[inp.gp][8][1][c.menuAction.up] = noone;
  c.global.player_[inp.gp][8][2][c.menuAction.up] = 855;
  drawn = null;
  evaluateArtworkEntrance(8, c.menuAction, 20, 100, value => value === undefined, resolve,
    (binding, player) => { drawn = [binding.kind, binding.key, binding.sprite, player]; });
  assert.deepEqual(drawn, [inp.gp, 855, 'pad8', 8]);
  assert.doesNotMatch(artworkEntrance, /player_slot\[what_player_navigate\s*-\s*1\]/);
});
test('artwork entrance hides an entirely unassigned Up prompt', () => {
  const c = menuInputs();
  c.global.what_controller_sprites_to_use = Array(9).fill('pad');
  c.global.always_show_gamepad_buttons = false;
  for (const device of [inp.key, inp.gp]) for (const binding of [1, 2]) c.global.player_[device][8][binding][c.menuAction.up] = noone;
  const resolve = createPromptResolver(c.global, inp, c.menuAction, noone, 'keyboard', c.port, c.connectedPort);
  let drawn = false;
  evaluateArtworkEntrance(8, c.menuAction, 20, 100, value => value === undefined, resolve, () => { drawn = true; });
  assert.equal(drawn, false);
});
