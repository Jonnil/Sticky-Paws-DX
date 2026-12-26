// Exercise the shared GML helper in JavaScript. GameMaker runtime checks remain separate.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_option_control_menu/scr_option_control_menu.gml'), 'utf8');
const helper = source.match(/function scr_keyboard_conflict_in_remaining_players\([^]*?\n\}/);
assert.ok(helper, 'keyboard conflict helper is present');
const context = { array_length: array => array.length };
vm.runInNewContext(helper[0], context);
const findConflict = context.scr_keyboard_conflict_in_remaining_players;
const actions = Array.from({ length: 13 }, (_, index) => index);

function emptyBindings() {
  return Array.from({ length: 9 }, () => [[], Array(13).fill(-1), Array(13).fill(-1)]);
}
function legacyOthers(selected) {
  return selected <= 4 ? [1, 2, 3, 4].filter(player => player !== selected) : [2, 3, 4];
}
function conflict(bindings, selected, key, maxPlayers = 8) {
  return findConflict(bindings, maxPlayers, selected, key, ...legacyOthers(selected), actions);
}

test('keyboard conflicts are detected in both directions between players one and eight', () => {
  for (const [selected, other] of [[1, 8], [8, 1]]) {
    for (const column of [1, 2]) {
      const bindings = emptyBindings();
      bindings[other][column][12] = 77;
      assert.equal(conflict(bindings, selected, 77), true, `P${selected} vs P${other}, binding ${column}`);
    }
  }
});

test('remaining peers are checked for every selected player and either binding column', () => {
  for (let selected = 1; selected <= 8; selected++) {
    for (let other = 1; other <= 8; other++) {
      for (const column of [1, 2]) {
        const bindings = emptyBindings();
        bindings[other][column][4] = 88;
        const expected = other !== selected && !legacyOthers(selected).includes(other);
        assert.equal(conflict(bindings, selected, 88), expected,
          `P${selected} vs P${other}, binding ${column}`);
      }
    }
  }
});

test('selected player and legacy profiles are excluded from the supplemental warning', () => {
  for (let selected = 1; selected <= 8; selected++) {
    for (const other of [selected, ...legacyOthers(selected)]) {
      const bindings = emptyBindings();
      bindings[other][1][0] = 70;
      assert.equal(conflict(bindings, selected, 70), false, `P${selected} skips P${other}`);
    }
  }
});

test('empty bindings, different keys and players beyond capacity do not conflict', () => {
  const bindings = emptyBindings();
  bindings[8][1][0] = 65;
  assert.equal(conflict(bindings, 1, -1), false);
  assert.equal(conflict(bindings, 1, 0), false);
  assert.equal(conflict(bindings, 1, 66), false);
  assert.equal(conflict(bindings, 1, 65, 7), false);
});

test('supplemental warning is limited to keyboard and extended capacity', () => {
  assert.match(source, /global\.settings_sidebar_menu == "keyboard_and_mouse_settings" && global\.max_players > 4/);
});
