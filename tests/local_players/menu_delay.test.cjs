const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_menu_navigation_with_joystick_delay/scr_menu_navigation_with_joystick_delay.gml'), 'utf8');

function setup() {
  const axes = new Map();
  const connected = new Set([4, 5, 6, 7, 8, 9, 10, 11]);
  const context = {
    global: { max_players: 8, player_slot: [-1, 4, 5, 6, 7, 8, 9, 10, 11], menu_navigation_speed: 50 },
    menu_delay: 1, menu_joystick_delay: 0,
    key_up: false, key_down: false, key_left: false, key_right: false,
    gp_axislh: 0, gp_axislv: 1, gp_axisrv: 2,
    scr_device_is_connected: port => connected.has(port),
    scr_device_axis_value: (port, axis) => axes.get(`${port}:${axis}`) || 0,
    abs: Math.abs, clamp: (v, min, max) => Math.min(max, Math.max(min, v)),
    keyboard_check: () => false, ord: s => s.charCodeAt(0)
  };
  const js = source.replace(/^\s*#(?:end)?region.*$/gm, '')
    .replace('if (stick_moving)', 'if ((stick_moving)')
    .replace('|| (abs(first_right_vertical) > 0.3)', '|| (abs(first_right_vertical) > 0.3))')
    .replace('if (!stick_nonzero)', 'if ((!stick_nonzero)')
    .replace('&& (first_right_vertical == 0)', '&& (first_right_vertical == 0))');
  vm.runInNewContext(js, context);
  return { context, axes, connected, tick: () => context.scr_menu_navigation_with_joystick_delay() };
}

test('player eight can start and release joystick menu repeat', () => {
  const { context, axes, tick } = setup();
  axes.set('11:0', 0.8);
  tick();
  assert.equal(context.global.menu_navigation_speed, 40);
  assert.equal(context.menu_joystick_delay, 49);
  axes.clear();
  tick();
  assert.equal(context.global.menu_navigation_speed, 50);
  assert.equal(context.menu_joystick_delay, 0);
});

test('disconnected seats do not keep menu repeat active', () => {
  const { context, axes, connected, tick } = setup();
  axes.set('11:1', 0.8);
  connected.delete(11);
  context.menu_joystick_delay = 10;
  tick();
  assert.equal(context.global.menu_navigation_speed, 50);
  assert.equal(context.menu_joystick_delay, 0);
});

test('player one right stick still controls repeat', () => {
  const { context, axes, tick } = setup();
  axes.set('4:2', -0.8);
  tick();
  assert.equal(context.global.menu_navigation_speed, 40);
  assert.equal(context.menu_joystick_delay, 49);
});
