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
const evaluateGameOver = new Function('global', 'inp', 'action', 'noone', 'gp_padl', 'gp_padr', 'gp_axislh', 'scr_controller_player_port', 'keyboard_check_pressed', 'gamepad_is_connected', 'gamepad_button_check_pressed', 'gamepad_axis_value', 'abs', gameOver.slice(gameOverStart, gameOverEnd) + '\nreturn {player_changes_choice, player_accepts_choice};');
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
const evaluateDoor = new Function('global', 'inp', 'action', 'noone', 'instance_exists', 'instance_nearest', 'scr_controller_player_port', 'gamepad_is_connected', 'scr_draw_gamepad_buttons', 'draw_sprite_ext', 'spr_keyboard_keys', 'x', 'y', 'door_x', 'door_xscale', 'obj_player', 'c_white', door.slice(doorStart, doorEnd).replace(' exit;', ' return;'));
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
