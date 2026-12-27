const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const root = path.join(__dirname, '../..');
const read = p => fs.readFileSync(path.join(root, p), 'utf8');
const source = read('scripts/scr_ability_ui/scr_ability_ui.gml');
const start = source.indexOf('function scr_ability_notice_binding(');
const end = source.indexOf('function scr_ability_notice_draw()', start);
assert.ok(start >= 0 && end > start);
const inp = { key: 0, gp: 1 }, action = { jump: 0, double_jump: 1 }, noone = -4;
let visible = Array(9).fill(false), connections = Array(9).fill(false);
let bindings = Array.from({length: 2}, () => Array.from({length: 9}, () => Array.from({length: 3}, () => [noone, noone])));
const global = {max_players: 8, player_can_play: visible, player_double_jump_uses_jump_key: Array(9).fill(false),
  player_: bindings, what_controller_sprites_to_use: Array(9).fill(10), enable_keyboard_and_mouse_settings: true,
  default_text_size: 1, ability_notice: 0, ability_registry: [{name:'Double Jump'}]};
let guiWidth = 480, guiHeight = 270;
const ctx = { global, inp, action, noone, spr_keyboard_keys: 20,
  array_length: a => a.length, array_push: (a, v) => a.push(v), is_undefined: v => v === undefined,
  min: Math.min, max: Math.max, ceil: Math.ceil, floor: Math.floor, string: String,
  string_width: s => s.length * 8, display_get_gui_width: () => guiWidth, display_get_gui_height: () => guiHeight,
  l10n_text: s => s, scr_controller_player_port: p => p, scr_device_is_connected: p => connections[p],
  scr_control_prompt_binding: (p, a) => {
    const gp = bindings[inp.gp][p][1][a], key = bindings[inp.key][p][1][a];
    if (connections[p] && gp !== noone) return {kind:inp.gp,key:gp,sprite:global.what_controller_sprites_to_use[p]};
    if (key !== noone) return {kind:inp.key,key,sprite:20};
    return undefined;
  },
  scr_get_wrapped_text_metrics: (s, width, sep, scale) => {
    const lines = Math.max(1, Math.ceil(s.length * 8 * scale / width));
    return {text_height:lines * 16 * scale, lines:Array(lines).fill(s),line_box_height:16*scale,line_gap:0};
  }
};
vm.runInNewContext(source.slice(start, end), ctx);
function reset() {
  visible.fill(false); connections.fill(false); global.player_double_jump_uses_jump_key.fill(false);
  global.enable_keyboard_and_mouse_settings = true; guiWidth = 480; guiHeight = 270;
  for (const device of bindings) for (const player of device) for (const slot of player) slot.fill(noone);
}
function groups() { return Array.from(ctx.scr_ability_notice_groups(), g => ({kind:g.kind,key:g.key,sprite:g.sprite,players:Array.from(g.players)})); }
test('unassigned or inactive players never produce a NONE prompt', () => {
  reset(); visible[1] = visible[2] = true; bindings[inp.key][1][1][action.double_jump] = 90;
  bindings[inp.key][3][1][action.double_jump] = 88;
  assert.deepEqual(groups().map(g => g.players), [[1]]);
});
test('identical bound controller prompts group players in player order', () => {
  reset(); for (const p of [1,2,4,8]) { visible[p]=connections[p]=true; bindings[inp.gp][p][1][action.double_jump]=3; }
  assert.deepEqual(groups(), [{kind:inp.gp,key:3,sprite:10,players:[1,2,4,8]}]);
});
test('different buttons and controller glyph styles remain distinct', () => {
  reset(); for (const p of [1,2,3]) { visible[p]=connections[p]=true; bindings[inp.gp][p][1][action.double_jump]=3; }
  bindings[inp.gp][2][1][action.double_jump]=4; global.what_controller_sprites_to_use[3]=11;
  assert.deepEqual(groups().map(g => g.players), [[1],[2],[3]]); global.what_controller_sprites_to_use[3]=10;
});
test('jump-key preference and secondary bindings follow each player', () => {
  reset(); visible[1] = true; global.player_double_jump_uses_jump_key[1] = true;
  bindings[inp.key][1][2][action.jump] = 88;
  assert.deepEqual(groups().map(g => [g.key,g.players]), [[88,[1]]]);
});
test('disconnected gamepad bindings do not turn into phantom prompts', () => {
  reset(); visible[1] = true; bindings[inp.gp][1][1][action.double_jump] = 3;
  assert.equal(groups().length, 0);
  connections[1] = true; assert.equal(groups().length, 1);
  global.enable_keyboard_and_mouse_settings = false; connections[1] = false;
  bindings[inp.key][1][1][action.double_jump] = 90; assert.equal(groups().length, 0);
});
test('eight different prompts are paged in order inside a small GUI', () => {
  reset(); guiWidth=288; guiHeight=162;
  for (let p=1;p<=8;p++) { visible[p]=true; bindings[inp.key][p][1][action.double_jump] = p+60; }
  const layout = ctx.scr_ability_notice_layout();
  assert.ok(layout.page_count > 1); assert.ok(layout.height < guiHeight); assert.ok(layout.width < guiWidth);
  assert.deepEqual(Array.from(layout.groups, g => g.players[0]), [1,2,3,4,5,6,7,8]);
});
test('notice is nonblocking, automatically closes, and does not consume player input', () => {
  const upgrades=read('scripts/scr_ability_upgrades/scr_ability_upgrades.gml');
  const block=upgrades.slice(upgrades.indexOf('function scr_ability_notice_blocks_players()'),upgrades.indexOf('function scr_ability_notice_queue_unseen()'));
  const step=read('objects/obj_ability_notice/Step_0.gml');
  assert.match(block,/return false;/); assert.match(step,/if \(global\.pause\) exit;/);
  assert.match(step,/ability_notice_elapsed >= max\(5,ability_card_layout\.page_count\*3\+1\)/);
  assert.doesNotMatch(step,/scr_key_initialize|mouse_check_button|key_accept/);
  const award=upgrades.slice(upgrades.indexOf('function scr_ability_award('),upgrades.indexOf('function scr_ability_notice_step()'));
  assert.doesNotMatch(award,/scr_player_notice_block_controls/);
});

test('mouse buttons and wheel use mouse glyphs and controller axes use controller glyphs', () => {
  const glyphStart=source.indexOf('function scr_ability_draw_binding(');
  const glyphEnd=source.indexOf('function scr_ability_instruction_layout(',glyphStart);
  const calls=[];
  const mouse={MOUSEB_LEFT:300,MOUSEB_MIDDLE:301,MOUSEB_RIGHT:302,MOUSEB_SIDE1:303,MOUSEB_SIDE2:304,MOUSEWHEEL_DOWN:305,MOUSEWHEEL_UP:306};
  const glyphCtx={inp, MOUSE_BUTTON_VALUE:mouse, c_white:1, spr_mouse_buttons:21, spr_keyboard_keys:20,
    draw_sprite_ext:(...args)=>calls.push(['sprite',...args]), scr_draw_gamepad_buttons:(...args)=>calls.push(['pad',...args])};
  vm.runInNewContext(source.slice(glyphStart,glyphEnd),glyphCtx);
  for (const [i,key] of Object.values(mouse).entries()) {
    calls.length=0; glyphCtx.scr_ability_draw_binding({kind:inp.key,key},1,1,2,0.4,0.7);
    assert.deepEqual(calls[0].slice(0,3),['sprite',21,i+1]);
  }
  calls.length=0; glyphCtx.scr_ability_draw_binding({kind:inp.key,key:90},1,1,2,0.4,0.7);
  assert.deepEqual(calls[0].slice(0,3),['sprite',20,90]);
  calls.length=0; glyphCtx.scr_ability_draw_binding({kind:inp.gp,key:900,sprite:10},3,1,2,0.4,0.7);
  assert.equal(calls[0][0],'pad'); assert.equal(calls[0][1],900); assert.equal(calls[0][9],3); assert.equal(calls[0][10],10);
  assert.match(source,/scr_ability_draw_binding\(binding,layout\.player/);
  assert.match(source,/scr_ability_draw_binding\(group,group\.players\[0\]/);
});
