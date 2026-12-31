const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_portrait_for_player_draw/scr_character_portrait_for_player_draw.gml'), 'utf8').replace(/\r\n/g, '\n');

test('character selection never draws the NONE binding sprite', () => {
  assert.doesNotMatch(source, /spr_keyboard_keys_none/);
});
test('gamepad action prompts use the secondary binding and omit an unassigned button', () => {
  for (const action of ['accept', 'back']) {
    assert.match(source, new RegExp(`if \\(player_gamepad_button_${action} == noone\\) player_gamepad_button_${action} = player_gamepad_button2_${action};`));
    assert.match(source, new RegExp(`scr_character_select_draw_prompt\\(what_player, player_gamepad_button_${action},`));
  }
});
test('unbound action buttons remain labeled and clickable, with centered label', () => {
  for (const [label,flag] of [['Accept','show_accept_prompt'],['Cancel','show_back_prompt']]) {
    assert.ok(source.includes(`l10n_text("${label}") + (${flag} ? ": " : "")`));
    assert.ok(source.includes(`draw_set_halign(${flag} ? fa_right : fa_center)`));
  }
  assert.ok((source.match(/point_in_rectangle\(mouse_get_x, mouse_get_y/g) || []).length >= 2);
});
test('unbound arrow prompts retain visible mouse arrows and existing hit regions', () => {
  assert.equal((source.match(/if \(global\.controls_used_for_navigation == "mouse"\)/g) || []).length >= 6, true);
  assert.equal((source.match(/scr_character_select_arrow_hovered\(what_player/g) || []).length, 6);
  for (const label of ['"<"','">"']) assert.ok(source.includes(label));
});

const vm = require('node:vm');
function drawPrompts({connected = true, enabled = true, pad = 32769, key1 = 90, key2 = 0, vertical = false, force = false, navigation = 'keyboard'} = {}) {
  const calls = [];
  const context = {global: {player_slot: [-1, 4], enable_keyboard_and_mouse_settings: enabled, always_show_gamepad_buttons: force, controls_used_for_navigation: navigation}, noone: -4,
    player_prompt_glyph_extent: 32, spr_keyboard_keys: 123, c_white: 0xffffff,
    variable_global_exists: key => Object.hasOwn(context.global, key),
    scr_device_is_connected: () => connected,
    draw_sprite_ext: (...args) => calls.push({type: 'key', args, x: args[2], y: args[3]}),
    scr_draw_gamepad_buttons: (...args) => calls.push({type: 'pad', args, x: args[1], y: args[2]})};
  vm.createContext(context);
  vm.runInContext(source.slice(source.indexOf('function scr_character_select_draw_prompt(')), context);
  const drawn = context.scr_character_select_draw_prompt(1, pad, key1, key2, 100, 200, 0.5, vertical);
  return {calls, drawn};
}
test('last menu input selects one full-size prompt for players with both inputs', () => {
  for (const [navigation, expected] of [['keyboard', 'key'], ['gamepad', 'pad'], ['mouse', 'key']]) {
    const {calls, drawn} = drawPrompts({navigation});
    assert.equal(drawn, true);
    assert.deepEqual(calls.map(c => c.type), [expected]);
    assert.equal(calls[0].x, 100);
    assert.equal(calls[0].y, 200);
    assert.equal(calls[0].type === 'key' ? calls[0].args[4] : calls[0].args[3], 0.5);
  }
});
test('each player falls back to their own available binding', () => {
  for (const navigation of ['keyboard', 'gamepad']) {
    assert.deepEqual(drawPrompts({navigation, key1: 0, key2: 0}).calls.map(c => c.type), ['pad']);
    assert.deepEqual(drawPrompts({navigation, pad: -4}).calls.map(c => c.type), ['key']);
    assert.deepEqual(drawPrompts({navigation, connected: false}).calls.map(c => c.type), ['key']);
    assert.deepEqual(drawPrompts({navigation, enabled: false}).calls.map(c => c.type), ['pad']);
    assert.equal(drawPrompts({navigation, connected: false, key1: 0, key2: 999}).drawn, false);
    assert.equal(drawPrompts({navigation, connected: false, key1: 0, key2: 88}).calls[0].args[1], 88);
  }
});
test('forced controller glyph preference works without a connected device', () => {
  assert.deepEqual(drawPrompts({connected: false, force: true, navigation: 'keyboard'}).calls.map(c => c.type), ['pad']);
  assert.deepEqual(drawPrompts({connected: false, force: true, pad: -4}).calls.map(c => c.type), ['key']);
});
test('direction prompts use the same single-glyph position', () => {
  const {calls} = drawPrompts({vertical: true, navigation: 'gamepad'});
  assert.deepEqual(calls.map(c => [c.x, c.y]), [[100, 200]]);
});

test("direction glyphs follow each player's actual unreserved navigation inputs", () => {
  const selectStep = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_select_menu_step/scr_character_select_menu_step.gml'), 'utf8');
  const start = selectStep.indexOf('function scr_character_select_gamepad_action_reserved(');
  const end = selectStep.indexOf('/* Axis tokens and unassigned values', start);
  assert.ok(start >= 0 && end > start);
  const noone = -4, left = 14, right = 15, stickLeft = 1001, stickRight = 1002;
  const players = [null,
    [null, [31, 32], [noone, noone]],
    [null, [31, 32], [noone, noone]]];
  const ctx = {global: {player_: [players]}, inp: {gp: 0}, action: {accept: 0, back: 1}, noone,
    gp_padl: left, gp_padr: right, JOYSTICK_VALUE: {JOYLEFT_LEFT: stickLeft, JOYLEFT_RIGHT: stickRight}};
  vm.createContext(ctx);
  vm.runInContext(selectStep.slice(start, end) + '\n' + source.slice(source.indexOf('function scr_character_select_draw_prompt(')), ctx);
  assert.equal(ctx.scr_character_select_draw_direction_binding(1, -1), left);
  assert.equal(ctx.scr_character_select_draw_direction_binding(1, 1), right);
  players[1][1][0] = left; // Accept reserves D-pad left.
  players[1][2][1] = right; // Secondary Back reserves D-pad right.
  assert.equal(ctx.scr_character_select_draw_direction_binding(1, -1), stickLeft);
  assert.equal(ctx.scr_character_select_draw_direction_binding(1, 1), stickRight);
  assert.equal(ctx.scr_character_select_draw_direction_binding(2, -1), left, 'reservations do not leak across players');
  players[1][2][0] = stickLeft;
  assert.equal(ctx.scr_character_select_draw_direction_binding(1, -1), noone, 'both gamepad inputs reserved');
  assert.deepEqual(drawPrompts({pad: noone, navigation: 'gamepad'}).calls.map(c => c.type), ['key']);
  assert.equal(drawPrompts({pad: noone, key1: 0, key2: 0, navigation: 'gamepad'}).drawn, false);
  const drawn = drawPrompts({pad: stickRight, navigation: 'gamepad'}).calls[0];
  assert.equal(drawn.type, 'pad'); assert.equal(drawn.args[0], stickRight); assert.equal(drawn.args[8], 1);
  assert.equal(drawPrompts({pad: stickRight, connected: false, navigation: 'gamepad'}).calls[0].type, 'key');
});

test('all six personal selector arrows use the reserved-direction fallback', () => {
  assert.equal((source.match(/scr_character_select_draw_prompt\(what_player, scr_character_select_draw_direction_binding\(what_player, -1\)/g) || []).length, 3);
  assert.equal((source.match(/scr_character_select_draw_prompt\(what_player, scr_character_select_draw_direction_binding\(what_player, 1\)/g) || []).length, 3);
  const glyphs = fs.readFileSync(path.join(__dirname, '../../scripts/scr_draw_gamepad_buttons/scr_draw_gamepad_buttons.gml'), 'utf8');
  assert.match(glyphs, /case JOYSTICK_VALUE\.JOYLEFT_LEFT: what_button_to_display = 16/);
  assert.match(glyphs, /case JOYSTICK_VALUE\.JOYLEFT_RIGHT: what_button_to_display = 17/);
});

test('all seats follow shared navigation with per-player fallback', () => {
  const calls = [];
  const ctx = {global: {player_slot: [-1, 4, 5, 6, -1], enable_keyboard_and_mouse_settings: true, always_show_gamepad_buttons: false,
    controls_used_for_navigation: 'keyboard'}, noone: -4, spr_keyboard_keys: 123, c_white: 0xffffff,
    variable_global_exists: key => Object.hasOwn(ctx.global, key), scr_device_is_connected: () => true,
    draw_sprite_ext: (...args) => calls.push(['key', args[1]]),
    scr_draw_gamepad_buttons: (...args) => calls.push(['pad', args[8]])};
  vm.createContext(ctx); vm.runInContext(source.slice(source.indexOf('function scr_character_select_draw_prompt(')), ctx);
  const drawSeats = () => {
    calls.length = 0;
    ctx.scr_character_select_draw_prompt(1, 32769, 90, 0, 0, 0, 1);
    ctx.scr_character_select_draw_prompt(2, 32769, 88, 0, 0, 0, 1);
    ctx.scr_character_select_draw_prompt(3, 32769, 0, 0, 0, 0, 1);
    ctx.scr_character_select_draw_prompt(4, -4, 67, 0, 0, 0, 1);
    return calls;
  };
  assert.deepEqual(drawSeats(), [['key', 90], ['key', 88], ['pad', 3], ['key', 67]]);
  ctx.global.controls_used_for_navigation = 'gamepad';
  assert.deepEqual(drawSeats(), [['pad', 1], ['pad', 2], ['pad', 3], ['key', 67]]);
});
test('mouse movement preserves the last keyboard or gamepad prompt choice', () => {
  const navigationSource = fs.readFileSync(path.join(__dirname, '../../scripts/scr_set_controls_used_to_navigate/scr_set_controls_used_to_navigate.gml'), 'utf8');
  const fn = navigationSource.slice(navigationSource.indexOf('function scr_set_controls_used_to_navigate()')).replace(/^\s*#(?:end)?region.*$/gm, '');
  const ctx = {global: {controls_used_for_navigation: 'keyboard', max_players: 2, player_slot: [-1, 4, 5]},
    mouse_x_position: 0, mouse_y_position: 0, mx: 0, keyboardPressed: false, gamepadPressed: false,
    obj_camera: 1, obj_player: 2, vk_anykey: 1, mb_any: 0,
    variable_global_exists: key => Object.hasOwn(ctx.global, key),
    device_mouse_x_to_gui: () => ctx.mx, device_mouse_y_to_gui: () => 0,
    point_distance: (x1, y1, x2, y2) => Math.hypot(x1 - x2, y1 - y2),
    keyboard_check_pressed: () => ctx.keyboardPressed, mouse_check_button_pressed: () => false,
    mouse_wheel_down: () => false, mouse_wheel_up: () => false,
    scr_gamepad_any_input: () => ctx.gamepadPressed, instance_exists: () => false};
  vm.createContext(ctx); vm.runInContext(fn, ctx);
  ctx.gamepadPressed = true; ctx.scr_set_controls_used_to_navigate();
  assert.equal(ctx.global.last_keyboard_or_gamepad_navigation, 'gamepad');
  ctx.gamepadPressed = false; ctx.mx = 5; ctx.scr_set_controls_used_to_navigate();
  assert.equal(ctx.global.controls_used_for_navigation, 'mouse');
  assert.equal(ctx.global.last_keyboard_or_gamepad_navigation, 'gamepad');
  ctx.keyboardPressed = true; ctx.scr_set_controls_used_to_navigate();
  assert.equal(ctx.global.last_keyboard_or_gamepad_navigation, 'keyboard');
});
test('mouse mode draws the last keyboard or gamepad prompt when both are available', () => {
  const calls = [];
  const ctx = {global: {player_slot: [-1, 4], enable_keyboard_and_mouse_settings: true, always_show_gamepad_buttons: false,
    controls_used_for_navigation: 'mouse', last_keyboard_or_gamepad_navigation: 'gamepad'}, noone: -4,
    spr_keyboard_keys: 123, c_white: 0xffffff, variable_global_exists: key => Object.hasOwn(ctx.global, key),
    scr_device_is_connected: () => true, draw_sprite_ext: () => calls.push('key'), scr_draw_gamepad_buttons: () => calls.push('pad')};
  vm.createContext(ctx); vm.runInContext(source.slice(source.indexOf('function scr_character_select_draw_prompt(')), ctx);
  ctx.scr_character_select_draw_prompt(1, 32769, 90, 0, 100, 200, 0.5);
  assert.deepEqual(calls, ['pad']);
});

const menuSource = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_select_menu_draw/scr_character_select_menu_draw.gml'), 'utf8');
function joinedSummary({width = 1920, height = 1080, compact = false, accept = [-1, 0, 1, 0, -1, 0, 1, 0, 0], translated = true} = {}) {
  const draws = [];
  const context = {global: {max_players: 8, default_text_size: 1, sprite_select_player: Array(9).fill(1)},
    character_select_compact: compact, character_select_visible_count: 8, no_players_are_inputting_names: true,
    character_select_visible: Array(9).fill(true), player_accept_selection: accept,
    player_display_y: Array(9).fill(height * 0.5), character_select_column_width: width / 8,
    character_select_play_halfheight: 32, get_window_width: width, get_window_height: height,
    l10n_text: (text, arg) => translated && arg ? text.replace('{a}', arg) : text,
    string: String, string_replace_all: (s, a, b) => s.replaceAll(a,b),
    string_width: s => s.length * 16, string_height: () => 32, sprite_exists: () => true,
    sprite_get_height: () => 392, sprite_get_width: () => 392, min: Math.min, max: Math.max,
    c_white: 0xffffff, c_black: 0, scr_draw_text_outlined: (...args) => draws.push(args)};
  vm.createContext(context);
  vm.runInContext(menuSource.slice(menuSource.indexOf('function scr_character_select_joined_count()')), context);
  const start = menuSource.indexOf('if (!character_select_compact && character_select_visible_count > 4');
  const end = menuSource.indexOf('/* Background buttons must not take focus', start);
  assert.ok(start >= 0 && end > start);
  vm.runInContext(menuSource.slice(start, end), context);
  return {draws, count: context.scr_character_select_joined_count()};
}
test('joined count includes selecting and ready players, but excludes empty seats', () => {
  const {draws, count} = joinedSummary();
  assert.equal(count, 7);
  assert.equal(draws[0][2], '7/8 players joined');
  assert.equal(joinedSummary({translated: false}).draws[0][2], '7/8 players joined');
});
test('joined summary hides where toolbar or compact layout leaves insufficient space', () => {
  assert.equal(joinedSummary({compact: true}).draws.length, 0);
  assert.equal(joinedSummary({width: 720, height: 720}).draws.length, 0);
  const {draws} = joinedSummary();
  const [x,y,text,scale] = draws[0];
  assert.ok(x - text.length * 16 * scale / 2 >= 378);
  assert.ok(y + 16 * scale < 1080 / 2 - 100);
});

test('name prompt remains visible while another player uses the mouse', () => {
  const start = source.indexOf('if (player_menu[what_player] == "select_name")', source.indexOf('/* Tell player what button to push to enter a name */'));
  const end = source.indexOf('#endregion /* Tell player what button to push to enter a name END */', start);
  const original = source.slice(start, end);
  const condition = 'if (player_menu[what_player] == "select_name")\n\t&& (no_players_are_inputting_names)\n\t&& (show_accept_prompt)';
  assert.ok(original.includes(condition));
  const block = original.replace(condition, 'if (player_menu[what_player] == "select_name" && no_players_are_inputting_names && show_accept_prompt)').replace(/^\s*#(?:end)?region.*$/gm, '');
  for (const last of ['keyboard', 'gamepad', 'mouse']) {
    const calls = [];
    const ctx = {player_menu: ['', 'select_name'], what_player: 1, no_players_are_inputting_names: true, show_accept_prompt: true,
      global: {controls_used_for_navigation: last, default_text_size: 1}, l10n_text: x => x,
      player_action_halfwidth: 100, player_prompt_glyph_extent: 32, string_width: x => x.length * 8,
      character_select_compact: false, get_window_width: 1920, player_display_x: [0,0], get_window_height: 1080,
      name_input_y: 800, c_black: 0, c_white: 1, player_gamepad_button_accept: 32769, player_key_accept: 90, player_key2_accept: 0,
      min: Math.min, max: Math.max, scr_draw_text_outlined: (...a) => calls.push(['text', ...a]),
      scr_character_select_draw_prompt: (...a) => calls.push(['glyph', ...a])};
    vm.createContext(ctx); vm.runInContext(block, ctx);
    assert.deepEqual(calls.map(c => c[0]), ['text', 'glyph'], last);
  }
});

test('P1 join glyph is displayed while a shared menu item has focus', () => {
  const start = menuSource.indexOf('#region /* Key A */', menuSource.indexOf('/* Player Join Text */'));
  const end = menuSource.indexOf('#endregion /* Key A END */', start);
  const block = menuSource.slice(start, end).replace(/^\s*#(?:end)?region.*$/gm, '');
  for (const menu of ['manage_character', 'back_from_character_select', 'select_character']) {
    const calls = [];
    const keys = [null, [null, [7], [8]]], pads = [null, [null, [32769], [-4]]];
    const ctx = {i: 1, menu, noone: -4, inp: {key: 0, gp: 1}, action: {accept: 0},
      global: {player_: [keys, pads], controls_used_for_navigation: 'keyboard'},
      player_join_x: 100, player_join_y: 200, player_join_scale: 1,
      scr_character_select_draw_prompt: (...args) => calls.push(args)};
    vm.createContext(ctx); vm.runInContext(block, ctx);
    assert.equal(calls.length, 1, menu);
    assert.equal(calls[0][0], 1);
  }
});

test('invalid keyboard bindings never reserve space for a missing prompt', () => {
  const start = source.indexOf('var show_accept_prompt =');
  const end = source.indexOf('#endregion', start);
  const ctx = {show_gamepad_prompts: false, show_keyboard_prompts: true, noone: -4,
    player_gamepad_button_accept: -4, player_gamepad_button_back: -4,
    player_key_accept: 999, player_key2_accept: 0, player_key_back: -4, player_key2_back: 256};
  vm.createContext(ctx); vm.runInContext(source.slice(start, end), ctx);
  assert.equal(ctx.show_accept_prompt, false);
  assert.equal(ctx.show_back_prompt, false);
});
