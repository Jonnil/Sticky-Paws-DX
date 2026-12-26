const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_portrait_for_player_draw/scr_character_portrait_for_player_draw.gml'), 'utf8');

test('character selection never draws the NONE binding sprite', () => {
  assert.doesNotMatch(source, /spr_keyboard_keys_none/);
});
test('gamepad action prompts use the secondary binding and omit an unassigned button', () => {
  for (const action of ['accept', 'back']) {
    assert.match(source, new RegExp(`if \\(player_gamepad_button_${action} == noone\\) player_gamepad_button_${action} = player_gamepad_button2_${action};`));
    const calls = [...source.matchAll(new RegExp(`scr_draw_gamepad_buttons\\(player_gamepad_button_${action},`, 'g'))];
    assert.ok(calls.length > 0);
    for (const call of calls) assert.match(source.slice(Math.max(0,call.index-70),call.index), new RegExp(`if \\(player_gamepad_button_${action} != noone\\)\\s*$`));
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
  assert.equal((source.match(/else if \(global\.controls_used_for_navigation == "mouse"\)/g) || []).length, 6);
  assert.equal((source.match(/scr_character_select_arrow_hovered\(what_player/g) || []).length, 6);
  for (const label of ['"<"','">"']) assert.ok(source.includes(label));
});
