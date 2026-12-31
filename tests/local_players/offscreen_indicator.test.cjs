const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const source = fs.readFileSync(path.join(__dirname, '../../objects/obj_player/Draw_0.gml'), 'utf8').replace(/\r\n/g, '\n');
const start = source.indexOf('#region /* Off-screen player indicator */');
const end = source.indexOf('#endregion /* Off-screen player indicator END */', start);
assert.ok(start >= 0 && end > start);
const indicator = source.slice(source.indexOf('\n', start) + 1, end);
function render({x = 0, y = 100, player = 1, capture = false, previousSide = 0, previousAlpha = 0, height = 270, maxPlayers = 8} = {}) {
  const calls = [];
  const ctx = {x, y, player, view_x: 0, view_y: 0, view_width: 480, view_height: height, view_bottom_y: height,
    room_height: 1000, capture_mode_hides_ui: capture, draw_arrow_outside_view_side: previousSide,
    draw_arrow_outside_view_alpha: previousAlpha, global: {max_players: maxPlayers, default_text_size: 1, player_color: Array.from({length:maxPlayers + 1}, (_, i) => i)},
    min: Math.min, max: Math.max, lerp: (a, b, t) => a + (b - a) * t,
    c_black: 0, c_white: 1, fa_center: 1, fa_middle: 1, string: String,
    string_height: () => 16, string_width: text => text.length * 8,
    draw_set_alpha: () => {}, draw_set_color: () => {}, draw_set_halign: () => {}, draw_set_valign: () => {},
    draw_get_halign: () => 0, draw_get_valign: () => 0,
    draw_arrow: (...args) => calls.push(['arrow', ...args]),
    draw_circle_color: (...args) => calls.push(['circle', ...args]),
    scr_draw_text_outlined: (...args) => calls.push(['label', ...args])};
  vm.runInNewContext(indicator, ctx);
  return {ctx, calls};
}
test('all eight left-edge players have distinct on-screen colored rows', () => {
  const ys = [];
  for (let player = 1; player <= 8; player++) {
    const {ctx, calls} = render({x:-10, player});
    assert.equal(ctx.draw_arrow_outside_view_side, 1);
    const label = calls.find(c => c[0] === 'label');
    const circle = calls.find(c => c[0] === 'circle');
    assert.equal(label[3], `P${player}`);
    assert.equal(label[6], player);
    assert.ok(circle[1] - circle[3] > 0);
    assert.ok(label[2] > 0 && label[2] < 270);
    ys.push(label[2]);
  }
  for (let i=1; i<ys.length; i++) assert.ok(ys[i] - ys[i-1] >= 20);
});
test('right and diagonal players point to the horizontal edge', () => {
  const {ctx, calls} = render({x:490, y:-40, player:8});
  assert.equal(ctx.draw_arrow_outside_view_side, 2);
  const arrow = calls.find(c => c[0] === 'arrow');
  assert.ok(arrow[3] > arrow[1]);
  assert.ok(arrow[3] <= 480);
});
test('capture mode hides horizontal cues without discarding the side', () => {
  const {ctx, calls} = render({x:-1, capture:true});
  assert.equal(ctx.draw_arrow_outside_view_side, 1);
  assert.equal(calls.length, 0);
});
test('markers fade when players return, and vertical cues keep their sides', () => {
  let r = render({x:100, previousSide:1, previousAlpha:1});
  assert.equal(r.ctx.draw_arrow_outside_view_side, 1);
  assert.ok(r.ctx.draw_arrow_outside_view_alpha < 1);
  assert.ok(r.calls.some(c => c[0] === 'label'));
  r = render({x:100, y:-10});
  assert.equal(r.ctx.draw_arrow_outside_view_side, 3);
  assert.equal(r.calls.length, 0);
  r = render({x:100, y:280});
  assert.equal(r.ctx.draw_arrow_outside_view_side, 4);
});
test('side indicators stay within small views and respect larger seat counts', () => {
  for (let player = 1; player <= 16; player++) {
    const {calls} = render({x:-1, player, height:270, maxPlayers:16});
    const circle = calls.find(c => c[0] === 'circle');
    assert.ok(circle[2] - circle[3] >= 0 && circle[2] + circle[3] <= 270);
  }
});


const verticalStart = source.indexOf('#region /* Vertical indicator positions */');
const verticalEnd = source.indexOf('#endregion /* Vertical indicator positions END */', verticalStart);
assert.ok(verticalStart >= 0 && verticalEnd > verticalStart);
const verticalCode = source.slice(source.indexOf('\n', verticalStart) + 1, verticalEnd);
function vertical({player=1, side=3, width=480, maxPlayers=8, activePlayers=8, x=200} = {}) {
  const ctx = {player, x, view_x:0, view_width:width, draw_arrow_outside_view_side:side,
    global:{max_players:maxPlayers, playergame:activePlayers}, min:Math.min, max:Math.max};
  vm.runInNewContext(verticalCode, ctx);
  return ctx;
}
test('eight players sharing a vertical edge get nonoverlapping positions', () => {
  for (const side of [3, 4]) {
    const positions = Array.from({length:8}, (_, i) => vertical({player:i+1, side}));
    for (let i=0; i<positions.length; i++) {
      const p=positions[i];
      assert.ok(p.draw_arrow_outside_view_x - 24*p.draw_arrow_vertical_scale >= 0);
      assert.ok(p.draw_arrow_outside_view_x + 24*p.draw_arrow_vertical_scale <= 480);
      if (i) assert.ok(p.draw_arrow_outside_view_x - positions[i-1].draw_arrow_outside_view_x >= 48*p.draw_arrow_vertical_scale);
    }
  }
});
test('vertical indicators scale for more seats and preserve solo placement', () => {
  const positions = Array.from({length:16}, (_, i) => vertical({player:i+1, maxPlayers:16}));
  assert.ok(positions[0].draw_arrow_vertical_scale < 1);
  for (let i=1; i<positions.length; i++) assert.ok(positions[i].draw_arrow_outside_view_x - positions[i-1].draw_arrow_outside_view_x >= 48*positions[i].draw_arrow_vertical_scale);
  const solo = vertical({activePlayers:1, x:123});
  assert.equal(solo.draw_arrow_outside_view_x, 123);
  assert.equal(solo.draw_arrow_vertical_scale, 1);
});
test('vertical labels use the player color and retain Capture Mode suppression', () => {
  const spriteRegion = source.slice(source.indexOf('if (sprite_exists(sprite_index))'), source.indexOf('#endregion /* Draw Self END */'));
  assert.match(spriteRegion, /!capture_mode_hides_ui/);
  assert.match(spriteRegion, /global\.playergame >= 2/);
  assert.match(spriteRegion, /global\.player_color\[player\]/);
  assert.match(spriteRegion, /"P" \+ string\(player\)/);
});

test('vertical layout values are initialized before use at event scope', () => {
  assert.match(source, /var draw_arrow_outside_view_y = view_y \+ 32;/);
  assert.match(verticalCode, /var vertical_indicator_row_width = max\(1,/);
  assert.ok(source.indexOf('var draw_arrow_vertical_scale = 1;') < source.indexOf('draw_arrow_vertical_scale;', source.indexOf('var draw_arrow_vertical_scale = 1;')));
});
