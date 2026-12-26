// Exercise the real character-select layout with simulated input devices.
// GameMaker runtime and physical controller checks are still required.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_portrait_for_player_step/scr_character_portrait_for_player_step.gml'), 'utf8');
const start = source.indexOf('function scr_character_select_layout()');
const end = source.indexOf('\n/* Use the displayed arrow', start);
assert.ok(start >= 0 && end > start, 'character-select layout must be available');

function fixture() {
  const keyboard = Array.from({ length: 9 }, () => [[], [0], [0]]);
  const connected = new Set();
  const context = {
    global: {
      max_players: 8, enable_keyboard_and_mouse_settings: true,
      character_select_show_all_slots: false, player_: [keyboard],
      player_slot: [-1, 0, 1, 2, 3, 4, 5, 6, 7],
      what_controller_sprites_to_use: Array(9).fill(1)
    },
    inp: { key: 0 }, action: { accept: 0 },
    player_accept_selection: Array(9).fill(-1),
    player_automatically_join: Array(9).fill(false),
    player_display_x: Array(9).fill(0), player_scale: Array(9).fill(0),
    array_create: (length, value) => Array(length).fill(value),
    display_get_gui_width: () => 640,
    gamepad_is_connected: port => {
      assert.ok(port >= 0, 'unassigned ports must not be queried');
      return connected.has(port);
    },
    max: Math.max, min: Math.min,
    sprite_exists: () => true, sprite_get_width: () => 64,
    sprite_get_height: () => 64, sprite_get_xoffset: () => 32,
    sprite_get_yoffset: () => 32,
    spr_select_character_background: 1, spr_keyboard_keys: 1,
    spr_keyboard_keys_none: 1
  };
  vm.createContext(context);
  vm.runInContext(source.slice(start, end), context);
  function visible(expected) {
    context.scr_character_select_layout();
    const actual = Array.from(context.character_select_visible, (shown, player) => shown ? player : 0).filter(Boolean);
    assert.deepEqual(actual, expected);
    assert.equal(context.character_select_visible_count, expected.length);
    const width = 640 / expected.length;
    expected.forEach((player, index) => {
      assert.equal(context.player_display_x[player], (index + 0.5) * width - 320);
      assert.ok(context.player_action_halfwidth * 2 <= width);
      assert.ok(context.arrow_offset + context.arrow_hit_radius <= width / 2);
    });
  }
  return { context, keyboard, connected, visible };
}

test('filtered layout starts with player one, then responds to four connected controllers', () => {
  const f = fixture();
  f.visible([1]);
  for (const port of [0, 1, 2, 3]) f.connected.add(port);
  f.visible([1, 2, 3, 4]);
});

test('all slots displays eight seats with bounded columns', () => {
  const f = fixture();
  f.context.global.character_select_show_all_slots = true;
  f.visible([1, 2, 3, 4, 5, 6, 7, 8]);
});

test('joined players remain visible after disconnect while unused seats hide', () => {
  const f = fixture();
  f.connected.add(3);
  f.visible([1, 4]);
  f.context.player_accept_selection[4] = 0;
  f.connected.clear();
  f.visible([1, 4]);
  f.context.player_accept_selection[4] = -1;
  f.visible([1]);
});

test('assigned Accept keys make keyboard seats visible', () => {
  const f = fixture();
  f.keyboard[6][1][0] = 65;
  f.keyboard[7][2][0] = 66;
  f.visible([1, 6, 7]);
  f.context.global.enable_keyboard_and_mouse_settings = false;
  f.visible([1]);
});

test('unbound or invalid Accept keys do not expose seats', () => {
  const f = fixture();
  f.keyboard[2][1][0] = -4;
  f.keyboard[3][1][0] = 0;
  f.keyboard[4][1][0] = 256;
  f.visible([1]);
});

test('automatic joins stay visible and unassigned ports are not queried', () => {
  const f = fixture();
  f.context.global.player_slot[7] = -1;
  f.context.player_automatically_join[7] = true;
  f.visible([1, 7]);
});
