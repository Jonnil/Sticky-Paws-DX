// Source-derived layout checks. These do not replace a GameMaker visual test.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_draw_show_controls/scr_draw_show_controls.gml'), 'utf8');
const start = source.indexOf('function scr_control_prompt_pages(');
const end = source.indexOf('\n/* Merge matching displayed bindings', start);
assert.ok(start >= 0 && end > start);
const context = { array_length: a => a.length, array_push: (a, v) => a.push(v),
  is_undefined: v => v === undefined, min: Math.min, max: Math.max, floor: Math.floor };
vm.runInNewContext(source.slice(start, end), context);
const clockStart = source.indexOf('function scr_control_prompt_page_number(');
assert.ok(clockStart >= 0 && clockStart < start);
vm.runInNewContext(source.slice(clockStart, start).replace(/\bmod\b/g, '%'), context);

function column(action, players, x) {
  return { action_index: action, x, scale: 1, groups: players.map(p => ({ player: p })) };
}
function band(columns) {
  return { columns, max_rows: Math.max(...columns.map(c => c.groups.length)) };
}

test('eight different bindings retain player order across bounded pages', () => {
  const bands = [band([column(0, [1, 2, 3, 4, 5, 6, 7, 8], 32),
    column(1, [1, 2, 3, 4, 5, 6, 7, 8], 210)])];
  const pages = context.scr_control_prompt_pages(bands, 4);
  assert.equal(pages.length, 2);
  assert.ok(pages.every(p => p.rows <= 4));
  for (const action of [0, 1]) {
    const players = Array.from(pages).flatMap(p => Array.from(p.bands).flatMap(b => Array.from(b.columns)
      .filter(c => c.action_index === action).flatMap(c => Array.from(c.groups, g => g.player))));
    assert.deepEqual(players, [1, 2, 3, 4, 5, 6, 7, 8]);
  }
});

test('short columns are omitted from later slices without repeating their prompts', () => {
  const pages = context.scr_control_prompt_pages([band([
    column(0, [1, 2, 3, 4, 5, 6, 7, 8], 32), column(1, [1, 4], 210)
  ])], 4);
  assert.equal(pages[0].bands[0].columns.length, 2);
  assert.equal(pages[1].bands[0].columns.length, 1);
  assert.equal(pages[1].bands[0].columns[0].x, 32);
});

test('multiple action bands use all available rows without overflowing', () => {
  const bands = [band([column(0, [1, 2], 32)]), band([column(1, [1, 2], 32)]),
    band([column(2, [1, 2, 3], 32)])];
  const pages = context.scr_control_prompt_pages(bands, 4);
  assert.deepEqual(Array.from(pages, p => p.rows), [4, 3]);
  assert.deepEqual(Array.from(pages, p => Array.from(p.bands, b => b.columns[0].action_index)), [[0, 1], [2]]);
});

test('page row allowance leaves the indicator and prompts on a 480 by 270 GUI', () => {
  const height = 270, rowHeight = 42, bottom = height - 22;
  const capacity = Math.max(1, Math.floor((height - 44) / rowHeight));
  const pages = context.scr_control_prompt_pages([band([column(0, [1, 2, 3, 4, 5, 6, 7, 8], 32)])], capacity - 1);
  for (const page of pages) {
    const headingY = bottom - Math.max(0, page.rows - 1) * rowHeight - rowHeight;
    assert.ok(headingY - rowHeight / 2 >= 0);
    assert.ok(bottom + rowHeight / 2 < height);
  }
});

test('a newly visible set starts on page one even after earlier pages advanced', () => {
  let page = context.scr_control_prompt_page_number(1, 0, 3, 1000);
  assert.equal(page.number, 0);
  page = context.scr_control_prompt_page_number(3, page.started, 3, 6000);
  assert.equal(page.number, 1);
  // The draw path resets the previous count to one while the set is hidden.
  page = context.scr_control_prompt_page_number(1, page.started, 3, 20000);
  assert.equal(page.number, 0);
  assert.equal(page.started, 20000);
});

test('capture and clean-screenshot hiding reset the paging state', () => {
  const camera = fs.readFileSync(path.join(__dirname, '../../objects/obj_camera/Draw_64.gml'), 'utf8');
  const pause = fs.readFileSync(path.join(__dirname, '../../objects/obj_pause/Draw_64.gml'), 'utf8');
  assert.match(camera, /if \(capture_mode_hides_ui\)[\s\S]*?grouped_control_page_count = 1;/);
  assert.match(pause, /if \(hide_menu_for_clean_screenshots[^\n]*\) grouped_control_page_count = 1;/);
});
