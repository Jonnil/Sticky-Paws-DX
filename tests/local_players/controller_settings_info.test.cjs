const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_option_control_menu/scr_option_control_menu.gml'), 'utf8');
const helper = source.slice(source.indexOf('function scr_control_player_device_text('), source.indexOf('/* Check keyboard profiles'));
function textFor({ port = -1, joined = false, reserved = -1, connected = [], description = 'Xbox 360 Controller', count = 12 } = {}) {
  const global = { player_can_play: [false, joined], local_player_router: { ports: [-1, reserved] } };
  const ctx = { global, l10n_text: s => s, scr_controller_player_port: () => port,
    os_type: 1, os_windows: 1, max: Math.max, scr_device_get_device_count: () => count, scr_device_is_connected: p => { assert.ok(p >= 0 && p < 12); return connected.includes(p); },
    scr_device_get_description: p => { assert.ok(connected.includes(p)); return description; }, string: String,
    variable_global_exists: key => Object.hasOwn(global, key), array_length: a => a.length };
  vm.runInNewContext(helper, ctx);
  return ctx.scr_control_player_device_text(1);
}
test('shows the routed connected controller and port', () => {
  assert.equal(textFor({ port: 0, connected: [0] }), 'Controller: Xbox 360 Controller (Port 0)');
});
test('does not query an unavailable port for its description', () => {
  assert.equal(textFor(), 'Controller: Not assigned');
  assert.equal(textFor({ port: 4, joined: true }), 'Controller: Not assigned');
  assert.equal(textFor({ port: 99, joined: true }), 'Controller: Not assigned');
});
test('reports a reserved disconnected controller without claiming it is active', () => {
  assert.equal(textFor({ joined: true, reserved: 5 }), 'Controller: Disconnected');
  assert.equal(textFor({ joined: true, reserved: 5, connected: [5] }), 'Controller: Xbox 360 Controller (Port 5) - Release and press Start to reconnect');
});
test('reserves measured space for the controller line and shifts the controls', () => {
  assert.match(source, /string_height\(controller_info/);
  assert.match(source, /menu_y_remap_key_jump = 8 \+ 64 \* 3 \+ controller_info_height/);
  assert.match(source, /120 \+ controller_info_height \+ menu_y_offset/);
});

test('shows sparse Windows DirectInput ports above the reported count', () => {
  assert.equal(textFor({ port: 4, connected: [4], count: 1 }), 'Controller: Xbox 360 Controller (Port 4)');
});


test('wraps long unbroken descriptions within the available 480-wide GUI', () => {
  const menuSource = fs.readFileSync(path.join(__dirname, '../../scripts/scr_option_menu/scr_option_menu.gml'), 'utf8');
  const wrap = menuSource.slice(menuSource.indexOf('function scr_multiplayer_wrap_details('), menuSource.indexOf('function scr_option_multiplayer_controller_details('));
  const ctx = { string: String, string_split: (s, sep) => s.split(sep), array_length: a => a.length,
    string_width: s => s.length * 8, string_length: s => s.length,
    string_copy: (s, i, n) => s.slice(i - 1, i - 1 + n), string_delete: (s, i, n) => s.slice(0, i - 1) + s.slice(i - 1 + n) };
  vm.runInNewContext(wrap, ctx);
  const width = 480 - 410 - 12;
  const lines = ctx.scr_multiplayer_wrap_details('Controller: SuperLongControllerModelWithoutSpaces (Port 4)', width).split('\n');
  assert.ok(lines.length > 1);
  assert.ok(lines.every(line => ctx.string_width(line) <= width));
  assert.match(source, /display_get_gui_width\(\) - 410 - 12/);
  assert.match(source, /scr_multiplayer_wrap_details\(scr_control_player_device_text/);
});

test('native button labels preserve generic shape and forced glyph choices', () => {
  let script = fs.readFileSync(path.join(__dirname, '../../scripts/set_controller_sprites_to_use/set_controller_sprites_to_use.gml'), 'utf8')
    .replace(/^\s*#(?:end)?region.*$/gm, '')
    .replace(/if \((scr_device_get_description\(global\.player_slot\[i\]\) == "Joy-Con \(L\)")\)\s*\|\| \((scr_device_get_description\(global\.player_slot\[i\]\) == "Joy-Con \(R\)")\)/g, 'if (($1) || ($2))');
  function pick(description, shape, chosen) {
    const global = {max_players: 1, player_slot: [-1, 0], chosen_controller_used: [0, chosen],
      what_controller_sprites_to_use: [null, null], resource_pack_sprite_buttons_playstation4: 'ps4',
      resource_pack_sprite_buttons_playstation5: 'ps5', resource_pack_sprite_buttons_xboxone: 'xbox',
      resource_pack_sprite_buttons_xboxseriesxs: 'series', resource_pack_sprite_buttons_nintendoswitch_vertical: 'switch',
      resource_pack_sprite_buttons_nintendoswitch_horizontal: 'switch-horizontal'};
    const ctx = {global, os_type: 1, os_switch: 2, scr_device_get_description: () => description,
      scr_device_shape_prompts: () => shape, string_pos: (needle, haystack) => haystack.indexOf(needle) + 1,
      string_lower: s => s.toLowerCase(), spr_noone: -1};
    vm.runInNewContext(script, ctx); ctx.set_controller_sprites_to_use();
    return global.what_controller_sprites_to_use[1];
  }
  assert.equal(pick('Wireless Controller', true, 0), 'ps4', 'generic shapes use shape glyphs');
  assert.equal(pick('DualSense Wireless Controller', true, 0), 'ps5');
  assert.equal(pick('PowerA Core Controller', false, 0), 'xbox', 'unknown letters do not claim Nintendo');
  assert.equal(pick('PowerA Core Controller', false, 3), 'switch', 'explicit player choice remains authoritative');
});
