// Run both suites with: node --test tests/local_players/*.test.cjs
// The extracted GML uses syntax shared with JavaScript. GameMaker still needs testing.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.join(__dirname, '../..');
const source = fs.readFileSync(path.join(root, 'scripts/scr_startup_parameters/scr_startup_parameters.gml'), 'utf8');
const boot = fs.readFileSync(path.join(root, 'objects/obj_company_logo/Create_0.gml'), 'utf8');
const helper = source.match(/function scr_local_player_capacity\([^]*?\n\}/)[0];
const init = boot.slice(boot.indexOf('/* The eight-seat Windows router'), boot.indexOf('global.company_name'));

function initialize(platform, browser, args, connected = 0) {
  const context = {
    os_windows: 1, browser_not_a_browser: -1, os_type: platform, os_browser: browser,
    global: {}, parameter_count: () => args.length, parameter_string: i => args[i - 1],
    string_lower: s => s.toLowerCase(), string_trim: s => s.trim(),
    gamepad_get_device_count: () => connected, gamepad_is_connected: () => connected > 0
  };
  vm.runInNewContext(helper + '\n' + init, context);
  return [context.global.max_players, context.global.local_players_experiment];
}

test('native Windows and other targets default to four', () => {
  for (const platform of [1, 2, 3, 4, 99]) assert.deepEqual(initialize(platform, -1, []), [4, false]);
});

test('native Windows enables eight only with the experiment flag', () => {
  assert.deepEqual(initialize(1, -1, ['  -LOCAL-PLAYERS=8  ']), [8, true]);
});

test('browser and other platforms reject the eight player flag', () => {
  for (const [platform, browser] of [[1, 0], [2, -1], [3, -1], [4, -1], [99, -1]]) {
    assert.deepEqual(initialize(platform, browser, ['-local-players=8']), [4, false]);
  }
});

test('unrelated or malformed options retain four', () => {
  for (const arg of ['-local-players=4', '-local-players=80', '-local-players', '--local-players=8']) {
    assert.deepEqual(initialize(1, -1, [arg]), [4, false]);
  }
});

test('controller connection counts do not set capacity', () => {
  for (const count of [0, 1, 4, 8, 12]) {
    assert.deepEqual(initialize(1, -1, [], count), [4, false]);
    assert.deepEqual(initialize(1, -1, ['-local-players=8'], count), [8, true]);
  }
  assert.doesNotMatch(helper + init, /gamepad_/);
});

test('capacity is initialized once before player dependent arrays', () => {
  assert.equal((boot.match(/global\.max_players\s*=(?!=)/g) || []).length, 1);
  assert.ok(boot.indexOf('global.max_players =') < boot.indexOf('array_create(max(global.max_players'));
});
