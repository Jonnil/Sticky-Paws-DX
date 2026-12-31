// Exercise the real startup parser in a JavaScript-compatible harness.
// GameMaker compilation and runtime testing are still required.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.join(__dirname, '../..');
const source = fs.readFileSync(path.join(root, 'scripts/scr_startup_parameters/scr_startup_parameters.gml'), 'utf8');
const boot = fs.readFileSync(path.join(root, 'objects/obj_company_logo/Create_0.gml'), 'utf8');

function initialize(platform, browser, args, environment = {}, connected = 0, savedCapacity = undefined, savedGameInput = undefined) {
  const messages = [];
  const context = {
    os_windows: 1, os_macosx: 2, os_linux: 3, browser_not_a_browser: -1,
    os_type: platform, os_browser: browser, global: {},
    parameter_count: () => args.length, parameter_string: i => args[i - 1],
    environment_get_variable: key => environment[key] || '',
    variable_global_exists: key => Object.hasOwn(context.global, key),
    string_lower: s => s.toLowerCase(), string_trim: s => s.trim(),
    string_pos: (needle, haystack) => haystack.indexOf(needle) + 1,
    string_copy: (s, first, count) => s.slice(first - 1, first - 1 + count),
    string_delete: (s, first, count) => s.slice(0, first - 1) + s.slice(first - 1 + count),
    string_replace_all: (s, from, to) => s.split(from).join(to),
    string: String, real: Number, array_length: a => a.length,
    show_debug_message: message => messages.push(message),
    scr_device_get_device_count: () => connected, scr_device_is_connected: () => connected > 0,
    game_save_id: 'profile/', file_exists: () => savedCapacity !== undefined || savedGameInput !== undefined,
    ini_open: () => {}, ini_close: () => {}, ini_read_real: (section, key, fallback) =>
      key === 'experimental_eight_players' ? (savedCapacity ?? fallback) :
      key === 'gameinput_requested' ? (savedGameInput ?? fallback) : fallback
  };
  vm.runInNewContext(source, context);
  const request = context.scr_startup_parameters_read();
  return { context, request, messages };
}

for (const [label, args] of [
  ['equals form', ['-local-players=8']],
  ['case and whitespace', ['  -LOCAL-PLAYERS=8  ']],
  ['double dash', ['--local-players=8']],
  ['separate value', ['-local-players', '8']]
]) test(`native Windows accepts ${label}`, () => {
  const { context } = initialize(1, -1, args);
  assert.equal(context.global.max_players, 8);
  assert.equal(context.global.local_players_experiment, true);
});

test('backend choice is saved separately from capacity and fixed for the session', () => {
  let result = initialize(1, -1, [], {}, 0, 1);
  assert.equal(result.context.global.max_players, 8);
  assert.equal(result.context.global.gameinput_requested, false, 'existing profiles default to the runner');
  result = initialize(1, -1, [], {}, 0, 1, 1);
  assert.equal(result.context.global.gameinput_requested, true);
  assert.equal(result.context.global.gameinput_startup_requested, true);
  result.context.global.gameinput_requested = false;
  assert.equal(result.context.global.gameinput_startup_requested, true);
  assert.equal(result.context.global.max_players, 8);
  result = initialize(1, -1, ['-local-players=4'], {}, 0, 1, 1);
  assert.equal(result.context.global.max_players, 4);
  assert.equal(result.context.global.gameinput_requested, true, 'capacity override does not overwrite the saved choice');
  for (const [platform, browser] of [[1, 0], [2, -1], [3, -1]]) {
    result = initialize(platform, browser, [], {}, 0, 1, 1);
    assert.equal(result.context.global.gameinput_requested, false);
  }
});

test('new native Windows profiles default to eight and other targets default to four', () => {
  assert.equal(initialize(1, -1, []).context.global.max_players, 8);
  assert.equal(initialize(1, -1, [], {}, 0, undefined, 0).context.global.max_players, 8,
    'existing config files without the capacity key receive the new default');
  assert.equal(initialize(1, 0, []).context.global.max_players, 4);
  for (const platform of [2, 3, 4, 99]) {
    assert.equal(initialize(platform, -1, []).context.global.max_players, 4);
  }
});

test('the Windows capacity checkbox resets to the new profile default', () => {
  const menu = fs.readFileSync(path.join(root, 'scripts/scr_option_menu/scr_option_menu.gml'), 'utf8');
  assert.match(menu, /"experimental_eight_players", global\.experimental_eight_player_setting, true/);
});

test('saved experimental setting enables Windows capacity before arrays without a startup argument', () => {
  let result = initialize(1, -1, [], {}, 0, 1);
  assert.equal(result.context.global.max_players, 8);
  assert.equal(result.context.global.experimental_eight_player_setting, true);
  assert.equal(result.request.requested, false);
  result = initialize(1, -1, [], {}, 0, 0);
  assert.equal(result.context.global.max_players, 4);
  assert.equal(result.context.global.experimental_eight_player_setting, false);
  for (const [platform, browser] of [[1, 0], [2, -1], [3, -1], [4, -1]])
    assert.equal(initialize(platform, browser, [], {}, 0, 1).context.global.max_players, 4);
});

test('explicit local-players overrides the saved preference only for this launch', () => {
  let result = initialize(1, -1, ['-local-players=4'], {}, 0, 1);
  assert.equal(result.context.global.max_players, 4);
  assert.equal(result.context.global.experimental_eight_player_setting, true);
  result = initialize(1, -1, ['-local-players=8'], {}, 0, 0);
  assert.equal(result.context.global.max_players, 8);
  assert.equal(result.context.global.experimental_eight_player_setting, false);
  result = initialize(1, -1, [], {}, 0, 0);
  result.context.global.experimental_eight_player_setting = true;
  assert.equal(result.context.global.max_players, 4, 'changing preference does not resize this session');
});

test('browser and other platforms keep four when eight is requested', () => {
  for (const [platform, browser] of [[1, 0], [2, -1], [3, -1], [4, -1], [99, -1]]) {
    const { context, messages } = initialize(platform, browser, ['-local-players=8']);
    assert.equal(context.global.max_players, 4);
    assert.match(messages.join('\n'), /only available on native Windows/);
  }
});

test('invalid and missing capacity values fall back to four and report the error', () => {
  for (const args of [['-local-players=80'], ['-local-players'], ['-local-players=']]) {
    const { context, request } = initialize(1, -1, args);
    assert.equal(context.global.max_players, 4);
    assert.equal(request.stage, 'failed');
    assert.match(request.error, /local-players/);
  }
});

test('capacity alone does not request a startup destination', () => {
  const { request } = initialize(1, -1, ['-local-players=8']);
  assert.equal(request.requested, false);
  assert.equal(request.stage, 'pending');
});

test('players chooses the joining count and capacity controls validation', () => {
  let result = initialize(1, -1, ['-official-level=level1', '-players=8', '-local-players=8']);
  assert.equal(result.context.global.max_players, 8);
  assert.equal(result.request.players, 8);
  assert.equal(result.request.stage, 'pending');
  result = initialize(1, -1, ['-official-level=level1', '-players=8', '-local-players=4']);
  assert.equal(result.context.global.max_players, 4);
  assert.equal(result.request.stage, 'failed');
  assert.match(result.request.error, /1 to 4/);
});

test('existing environment defaults and command-line overrides still work', () => {
  const { request } = initialize(1, -1, ['-players=3', '-official-level=level2'], {
    STICKY_PAWS_STARTUP_MODE: 'official-level', STICKY_PAWS_STARTUP_LEVEL: 'level1',
    STICKY_PAWS_STARTUP_PLAYERS: '2'
  });
  assert.equal(request.level, 'level2');
  assert.equal(request.players, 3);
});

test('startup help reports the selected capacity regardless of argument order', () => {
  const { messages } = initialize(1, -1, ['-startup-help', '-local-players=8']);
  assert.match(messages.join('\n'), /-players=1\.\.8/);
});

test('controller connection counts do not set capacity', () => {
  for (const count of [0, 1, 4, 8, 12]) {
    assert.equal(initialize(1, -1, [], {}, count).context.global.max_players, 8);
    assert.equal(initialize(1, -1, [], {}, count, 0).context.global.max_players, 4);
    assert.equal(initialize(1, -1, ['-local-players=8'], {}, count).context.global.max_players, 8);
  }
  assert.doesNotMatch(source, /gamepad_/);
});

test('parameters are read before player-dependent arrays and cached', () => {
  assert.ok(boot.indexOf('scr_startup_parameters_read();') < boot.indexOf('array_create(max(global.max_players'));
  assert.equal((boot.match(/scr_startup_parameters_read\(\);/g) || []).length, 1);
  const { context, request } = initialize(1, -1, ['-local-players=8']);
  assert.equal(context.scr_startup_parameters_read(), request);
});
