// Run with node --test tests/local_players/router.test.cjs.
// The marked GML function deliberately uses syntax shared with JavaScript.
// This exercises the actual routing decisions; GameMaker integration still needs a runner.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_debug/scr_debug.gml'), 'utf8');
const marked = source.split('// BEGIN LOCAL PLAYER ROUTER')[1].split('// END LOCAL PLAYER ROUTER')[0];
const context = { array_length: a => a.length, array_create: (n, v) => Array(n).fill(v), variable_struct_exists: (obj, key) => Object.hasOwn(obj, key) };
vm.runInNewContext(marked, context);
const route = context.scr_windows_experimental_route;
function setup(count = 8, first = 4, end = 12) {
  const state = { ports: Array(count + 1).fill(-1), owners: Array(count + 1).fill(''),
    preferences: Array(count + 1).fill(-1), live: Array(count + 1).fill(false), waiting: Array(count + 1).fill(false), armed: Array(count + 1).fill(-1), output: [] };
  const active = Array(count + 1).fill(false);
  const connected = Array(12).fill(false), guid = Array(12).fill(''), confirm = Array(12).fill(false), neutral = Array(12).fill(true);
  function plug(port, id) { connected[port] = true; guid[port] = id; }
  function unplug(port) { connected[port] = false; guid[port] = ''; confirm[port] = false; }
  function tick() {
    route(state, active, connected, guid, confirm, neutral, first, end);
    const out = Array.from(state.output);
    const assigned = out.slice(1).filter(p => p >= 0);
    assert.equal(new Set(assigned).size, assigned.length, 'a port has at most one owner');
    for (const p of assigned) assert.ok(connected[p] && p >= first && p < end);
    return out;
  }
  return {state, active, connected, guid, confirm, neutral, plug, unplug, tick};
}
test('every count 1–8, sparse ports and XInput aliases excluded', () => {
  for (let count = 1; count <= 8; count++) {
    const s = setup(count);
    for (let p = 0; p < 4; p++) s.plug(p, 'alias');
    for (let p = 4; p < 4 + count; p++) s.plug(p, 'device' + p);
    assert.deepEqual(s.tick().slice(1), Array.from({length: count}, (_, i) => i + 4));
    assert.deepEqual(s.tick().slice(1), Array.from({length: count}, (_, i) => i + 4));
  }
  const s = setup(); s.plug(11, 'last'); s.plug(7, 'middle');
  assert.deepEqual(s.tick().slice(1, 4), [7, 11, -1]);
});
test('disconnect preserves other owners and requires Start release to reclaim', () => {
  const s = setup(); for (let p = 4; p < 12; p++) s.plug(p, 'id' + p);
  s.tick(); s.active.fill(true); s.unplug(6);
  assert.deepEqual(s.tick().slice(1), [4,5,-1,7,8,9,10,11]);
  s.plug(6, 'id6'); assert.equal(s.tick()[3], -1);
  s.confirm[6] = true; assert.equal(s.tick()[3], -1);
  s.confirm[6] = false; assert.equal(s.tick()[3], 6);
});
test('unique moved model requires confirmation and keeps other seats', () => {
  const s = setup(); s.plug(4, 'A'); s.plug(5, 'B'); s.tick(); s.active[1] = s.active[2] = true;
  s.unplug(4); s.tick(); s.plug(9, 'A');
  assert.deepEqual(s.tick().slice(1, 3), [-1, 5]);
  s.confirm[9] = true; s.tick(); s.confirm[9] = false;
  assert.deepEqual(s.tick().slice(1, 3), [9, 5]);
});
test('replacement cannot take a joined seat and identical moved models stay ambiguous', () => {
  const s = setup(); s.plug(4, 'same'); s.plug(5, 'same'); s.tick(); s.active[1] = s.active[2] = true;
  s.unplug(4); s.unplug(5); s.tick(); s.plug(4, 'different'); s.plug(9, 'same'); s.confirm[9] = true;
  assert.deepEqual(s.tick().slice(1, 3), [-1, -1]);
  // The original port can be explicitly confirmed even for identical models.
  s.plug(4, 'same'); s.tick(); s.confirm[4] = true; s.tick(); s.confirm[4] = false;
  assert.equal(s.tick()[1], 4);
});
test('unjoined unplug frees a seat, joined reservations cannot be stolen', () => {
  const s = setup(); s.plug(4, 'A'); s.plug(8, 'B'); s.tick(); s.active[1] = true;
  s.unplug(4); s.unplug(8); s.plug(10, 'C');
  assert.deepEqual(s.tick().slice(1, 4), [-1, 10, -1]);
});
test('same model on original port requires deliberate confirmation', () => {
  const s = setup(); s.plug(4, 'same'); s.tick(); s.active[1] = true;
  s.unplug(4); s.tick(); s.plug(4, 'same'); assert.equal(s.tick()[1], -1);
  s.confirm[4] = true; s.tick(); s.confirm[4] = false; assert.equal(s.tick()[1], 4);
});
test('unidentified device can reclaim only its original port', () => {
  const s = setup(); s.plug(4, ''); s.tick(); s.active[1] = true;
  s.unplug(4); s.tick(); s.plug(8, ''); s.confirm[8] = true;
  assert.equal(s.tick()[1], -1);
  s.plug(4, ''); s.tick(); s.confirm[4] = true; s.tick(); s.confirm[4] = false; assert.equal(s.tick()[1], 4);
});
test('two simultaneous reconnects do not share a port', () => {
  const s = setup(); s.plug(4, 'A'); s.plug(5, 'B'); s.tick(); s.active[1] = s.active[2] = true;
  s.unplug(4); s.unplug(5); s.tick(); s.plug(8, 'A'); s.plug(9, 'B'); s.tick();
  s.confirm[8] = s.confirm[9] = true; s.tick(); s.confirm[8] = s.confirm[9] = false;
  assert.deepEqual(s.tick().slice(1, 3), [8, 9]);
});

test('a held Start during reconnection must be released before a fresh press', () => {
  const s = setup(); s.plug(4, 'A'); s.tick(); s.active[1] = true;
  s.unplug(4); s.tick(); s.plug(4, 'A'); s.confirm[4] = true;
  assert.equal(s.tick()[1], -1);
  assert.equal(s.tick()[1], -1);
  s.confirm[4] = false; assert.equal(s.tick()[1], -1);
  s.confirm[4] = true; assert.equal(s.tick()[1], -1);
  s.confirm[4] = false; assert.equal(s.tick()[1], 4);
});

test('release must be observed on the same candidate port', () => {
  const s = setup(); s.plug(4, 'A'); s.tick(); s.active[1] = true;
  s.unplug(4); s.tick(); s.plug(8, 'A'); s.tick();
  s.unplug(8); s.plug(9, 'A'); s.confirm[9] = true;
  assert.equal(s.tick()[1], -1);
  s.confirm[9] = false; s.tick(); s.confirm[9] = true; s.tick();
  s.confirm[9] = false; assert.equal(s.tick()[1], 9);
});


test('XInput-only fallback assigns each of its four ports once', () => {
  const s = setup(8, 0, 4);
  for (let p = 0; p < 4; p++) s.plug(p, 'x' + p);
  s.plug(4, 'duplicate-or-other');
  assert.deepEqual(s.tick().slice(1), [0, 1, 2, 3, -1, -1, -1, -1]);
  s.active[1] = true; s.unplug(0); assert.equal(s.tick()[1], -1);
  s.plug(0, 'x0'); s.tick(); s.confirm[0] = true; s.tick();
  s.confirm[0] = false; assert.equal(s.tick()[1], 0);
});

test('family selection cannot route duplicate API ports and protects active reservations', () => {
  const select = context.scr_windows_select_controller_family;
  const ports = Array(9).fill(-1), active = Array(9).fill(false), connected = Array(12).fill(false);
  assert.equal(select(-1, ports, active, connected), -1);
  connected[0] = true; assert.equal(select(-1, ports, active, connected), 0);
  connected[4] = true; assert.equal(select(0, ports, active, connected), 0, 'hotplug does not switch the selected family');
  assert.equal(select(-1, ports, active, connected), 1, 'DirectInput keeps priority at initial selection');
  ports[1] = 0; active[1] = true; connected[0] = false;
  assert.equal(select(0, ports, active, connected), 0, 'disconnected joined seat preserves its reservation');
  active[1] = false; assert.equal(select(0, ports, active, connected), 1, 'switch only when no current device or joined owner remains');
});

test('manual reservation survives disconnect and waits for neutral before activation', () => {
  const s = setup(); s.plug(4, 'A'); s.tick();
  s.state.preferences[1] = 4; s.state.live[1] = false;
  s.unplug(4); s.tick(); assert.equal(s.state.ports[1], 4);
  s.plug(4, 'A'); s.neutral[4] = false; s.tick();
  s.confirm[4] = true; s.tick();
  s.confirm[4] = false;
  assert.equal(s.tick()[1], -1, 'held controls must not leak on activation');
  s.neutral[4] = true; assert.equal(s.tick()[1], 4);
  s.unplug(4); s.tick(); s.plug(9, 'A');
  assert.equal(s.tick()[1], -1, 'a pinned port does not silently move');
  assert.equal(s.state.ports[1], 4);
});

function manualRouter() {
  const api = source.split('function scr_windows_get_player_port_preference')[1]
    .split('function scr_windows_route_experimental_slots')[0];
  const connected = Array(12).fill(false), ids = Array(12).fill('');
  const globals = { max_players: 8, local_players_experiment: true,
    player_can_play: Array(9).fill(false), player_slot: Array(9).fill(-1) };
  const ctx = { scr_device_native_enabled: () => false, global: globals, os_windows: 1, os_type: 1,
    variable_global_exists: name => Object.hasOwn(globals, name),
    variable_struct_exists: (obj, key) => Object.hasOwn(obj, key),
    array_length: a => a.length, array_create: (n, v) => Array(n).fill(v),
    window_has_focus: () => true, scr_device_is_connected: p => connected[p],
    scr_device_get_guid: p => ids[p], string_length: s => s.length };
  vm.runInNewContext('function scr_windows_get_player_port_preference' + api, ctx);
  const state = { family: 1, ports: Array(9).fill(-1), preferences: Array(9).fill(-1),
    owners: Array(9).fill(''), live: Array(9).fill(false), waiting: Array(9).fill(false),
    armed: Array(9).fill(-1), output: Array(9).fill(-1), connected: Array(12).fill(false) };
  globals.local_player_router = state;
  return { ctx, state, globals, connected, ids };
}
test('manual transfer reserves one port and waits for neutral controls', () => {
  const { ctx, state, globals, connected } = manualRouter();
  connected[4] = connected[5] = true;
  state.ports[1] = 4; state.live[1] = true; globals.player_can_play[1] = true;
  state.ports[2] = 5; state.live[2] = true;
  assert.equal(ctx.scr_windows_set_player_port(1, 5), true);
  assert.equal(state.ports[1], 5); assert.equal(state.ports[2], -1);
  assert.equal(ctx.scr_windows_get_player_port_preference(1), 5);
  assert.equal(ctx.scr_windows_player_port_waiting(1), true);
  assert.equal(ctx.scr_windows_set_player_port(1, -1), true);
  assert.equal(ctx.scr_windows_get_player_port_preference(1), -1);
  assert.equal(state.ports[1], 5, 'Auto does not rearrange current seats');
});
test('manual transfer refuses to steal a joined player or change their family', () => {
  const { ctx, state, globals, connected } = manualRouter();
  connected[0] = connected[4] = connected[5] = true;
  state.ports[1] = 4; state.ports[2] = 5; globals.player_can_play[1] = globals.player_can_play[2] = true;
  assert.equal(ctx.scr_windows_set_player_port(1, 5), false);
  assert.equal(ctx.scr_windows_get_player_port_error(), 'That controller is already used by another player.');
  assert.equal(ctx.scr_windows_set_player_port(1, 0), false);
  assert.equal(ctx.scr_windows_get_player_port_error(), 'Leave the other players before changing controller type.');
  assert.deepEqual(Array.from(state.ports).slice(1, 3), [4, 5]);
  assert.equal(ctx.scr_windows_set_player_port(1, 4), true);
  assert.equal(ctx.scr_windows_get_player_port_error(), '');
});
test('sole joined player can explicitly switch family without routing both', () => {
  const { ctx, state, globals, connected } = manualRouter();
  connected[0] = connected[4] = true;
  state.ports[1] = 4; state.live[1] = true; globals.player_can_play[1] = true;
  assert.equal(ctx.scr_windows_set_player_port(1, 0), true);
  assert.equal(state.family, 0); assert.equal(state.ports[1], 0);
  assert.equal(state.live[1], false); assert.equal(ctx.scr_windows_player_port_waiting(1), true);
  assert.deepEqual(Array.from(state.ports).slice(2), Array(7).fill(-1));
});
test('manual selection rejects disconnected ports without moving the player', () => {
  const { ctx, state } = manualRouter(); state.ports[1] = 4;
  assert.equal(ctx.scr_windows_set_player_port(1, 0), false);
  assert.equal(state.ports[1], 4);
  assert.equal(ctx.scr_windows_get_player_port_error(), 'Choose a connected controller.');
});

test('four-seat snapshot refreshes after a refused selection and ignores keyboard-only parked ports', () => {
  const { ctx, globals, connected } = manualRouter();
  globals.max_players = 4; globals.local_players_experiment = false;
  globals.player_can_play = [false, true, true, false, false];
  globals.player_slot = [0, 0, 1, 2, 3];
  globals.local_player_legacy_reserved = [false, false, false, false, false];
  assert.equal(ctx.scr_windows_set_player_port(1, 4), false, 'disconnected target cannot be selected');
  connected[4] = true;
  assert.equal(ctx.scr_windows_set_player_port(1, 4), true, 'parked keyboard slots are not reservations');
  assert.equal(globals.local_player_router.family, 1);
  assert.equal(globals.local_player_router.ports[1], 4);
  assert.equal(globals.local_player_manual_router_enabled, true);
});
test('four-seat snapshot preserves another joined disconnected reservation', () => {
  const { ctx, globals, connected } = manualRouter();
  globals.max_players = 4; globals.local_players_experiment = false;
  globals.player_can_play = [false, true, true, false, false];
  globals.player_slot = [0, 0, 1, 2, 3];
  globals.local_player_legacy_reserved = [false, false, true, false, false];
  globals.local_player_legacy_owner_guid = ['', '', 'old owner', '', ''];
  connected[4] = true;
  assert.equal(ctx.scr_windows_set_player_port(1, 4), false);
  assert.equal(globals.local_player_router.ports[2], 1);
  assert.equal(globals.local_player_router.owners[2], 'old owner');
  assert.equal(globals.local_player_manual_router_enabled, undefined);
});

test('Auto releases an unjoined pending transfer for automatic allocation', () => {
  const { ctx, state, connected } = manualRouter(); connected[4] = true;
  assert.equal(ctx.scr_windows_set_player_port(2, 4), true);
  assert.equal(ctx.scr_windows_player_port_waiting(2), true);
  assert.equal(ctx.scr_windows_set_player_port(2, -1), true);
  assert.equal(state.ports[2], -1); assert.equal(state.preferences[2], -1);
  assert.equal(ctx.scr_windows_player_port_waiting(2), false);
});


test('manual port choices persist across families and can name the same player', () => {
  const { ctx, state, connected } = manualRouter(); connected[0] = connected[4] = true;
  assert.equal(ctx.scr_windows_set_port_player(4, 1), true);
  assert.equal(ctx.scr_windows_set_port_player(0, 1), true);
  assert.equal(ctx.scr_windows_get_port_player_preference(4), 1);
  assert.equal(ctx.scr_windows_get_port_player_preference(0), 1);
  assert.equal(state.family, 0); assert.equal(state.ports[1], 0);
  assert.equal(ctx.scr_windows_set_port_player(4, 2), true);
  assert.equal(ctx.scr_windows_get_port_player_preference(0), 1);
  assert.equal(ctx.scr_windows_get_port_player_preference(4), 2);
  assert.equal(state.family, 1); assert.equal(state.ports[2], 4);
  assert.equal(ctx.scr_windows_set_port_player(4, 0), true);
  assert.equal(ctx.scr_windows_get_port_player_preference(0), 1);
  assert.equal(ctx.scr_windows_get_port_player_preference(4), 0);
});

test('manual choice activates without Start when neutral and protects held controls', () => {
  const s = setup(); s.plug(4, 'A'); s.tick();
  s.state.preferences[1] = 4; s.state.live[1] = false; s.neutral[4] = false;
  s.state.quick = Array(9).fill(false); s.state.quick[1] = true;
  assert.equal(s.tick()[1], -1);
  s.neutral[4] = true; assert.equal(s.tick()[1], 4);
  s.active[1] = true; s.unplug(4); s.tick(); s.plug(4, 'A');
  assert.equal(s.tick()[1], -1, 'reconnection still requires deliberate reclaim');
  s.confirm[4] = true; s.tick(); s.confirm[4] = false;
  assert.equal(s.tick()[1], 4);
});

test('extra ports manually configured for a player are not allocated to other seats', () => {
  const s = setup(); s.plug(4, 'A'); s.plug(5, 'B');
  s.state.port_preferences = Array(12).fill(0);
  s.state.port_preferences[4] = s.state.port_preferences[5] = 1;
  s.state.ports[1] = 5; s.state.preferences[1] = 5; s.state.waiting[1] = true;
  s.state.quick = Array(9).fill(false); s.state.quick[1] = true;
  assert.deepEqual(s.tick().slice(1, 4), [5, -1, -1]);
});

test('returning to a family restores its other player choices without disturbing them', () => {
  const { ctx, state, connected } = manualRouter(); connected[0] = connected[4] = connected[5] = true;
  assert.equal(ctx.scr_windows_set_port_player(4, 1), true);
  assert.equal(ctx.scr_windows_set_port_player(5, 2), true);
  assert.equal(ctx.scr_windows_set_port_player(0, 3), true);
  assert.equal(ctx.scr_windows_set_port_player(4, 1), true);
  assert.equal(ctx.scr_windows_get_port_player_preference(5), 2);
  assert.equal(state.ports[1], 4); assert.equal(state.ports[2], 5);
  assert.equal(ctx.scr_windows_get_port_player_preference(0), 3);
});


test('automatic family switches restore inactive per-port choices safely', () => {
  const { ctx, state, globals, connected } = manualRouter();
  const constants = ['gp_start','gp_face1','gp_face2','gp_face3','gp_face4','gp_padu','gp_padd','gp_padl','gp_padr',
    'gp_select','gp_shoulderl','gp_shoulderr','gp_shoulderlb','gp_shoulderrb','gp_stickl','gp_stickr',
    'gp_axislh','gp_axislv','gp_axisrh','gp_axisrv'];
  constants.forEach((name, i) => { ctx[name] = i; });
  const held = Array.from({length: 12}, () => new Set());
  Object.assign(ctx, { scr_device_set_axis_deadzone: () => {}, scr_device_button_check: (p, b) => held[p].has(b),
    scr_device_axis_value: () => 0, abs: Math.abs, room: 0, rm_pause: 1,
    show_debug_message: () => {}, set_controller_sprites_to_use: () => {}, string: String });
  globals.pause = false;
  vm.runInNewContext(marked, ctx);
  const routing = 'function scr_windows_route_experimental_slots' + source.split('function scr_windows_route_experimental_slots')[1].split('function scr_windows_route_controller_slots')[0];
  vm.runInNewContext(routing, ctx);
  connected[0] = connected[4] = true;
  assert.equal(ctx.scr_windows_set_port_player(4, 2), true); ctx.scr_windows_route_experimental_slots();
  assert.equal(globals.player_slot[2], 4);
  assert.equal(ctx.scr_windows_set_port_player(0, 1), true); ctx.scr_windows_route_experimental_slots();
  assert.equal(globals.player_slot[1], 0); assert.equal(globals.player_slot[2], -1);
  assert.equal(ctx.scr_windows_set_port_player(0, 0), true);
  connected[0] = false; ctx.scr_windows_route_experimental_slots();
  assert.equal(state.family, 1); assert.equal(state.ports[2], 4);
  assert.equal(ctx.scr_windows_get_port_player_preference(4), 2);
  assert.equal(globals.player_slot[2], 4, 'continuously connected restored choice activates without Start');
});

test('fresh choice waits for a held Start to be released before activating', () => {
  const s = setup(); s.plug(4, 'A'); s.tick();
  s.state.preferences[1] = 4; s.state.live[1] = false;
  s.state.quick = Array(9).fill(false); s.state.quick[1] = true; s.confirm[4] = true;
  assert.equal(s.tick()[1], -1);
  s.confirm[4] = false; assert.equal(s.tick()[1], 4);
});


test('a remembered port observed disconnected still requires a reclaim after family restore', () => {
  const { ctx, state, connected } = manualRouter(); connected[4] = true;
  state.port_preferences = Array(12).fill(0); state.port_preferences[4] = 2;
  state.quick = Array(9).fill(false); state.connected[4] = false;
  ctx.scr_windows_restore_port_preferences(state, 1, -1, true);
  assert.equal(state.ports[2], 4); assert.equal(state.quick[2], false);
  assert.equal(state.live[2], false); assert.equal(state.waiting[2], false);
});


function fullRoutingFixture() {
  const f = manualRouter();
  const constants = ['gp_start','gp_face1','gp_face2','gp_face3','gp_face4','gp_padu','gp_padd','gp_padl','gp_padr',
    'gp_select','gp_shoulderl','gp_shoulderr','gp_shoulderlb','gp_shoulderrb','gp_stickl','gp_stickr',
    'gp_axislh','gp_axislv','gp_axisrh','gp_axisrv'];
  constants.forEach((name, i) => { f.ctx[name] = i; });
  f.held = Array.from({length: 12}, () => new Set()); f.focused = true;
  Object.assign(f.ctx, { window_has_focus: () => f.focused, scr_device_set_axis_deadzone: () => {},
    scr_device_button_check: (p, b) => f.held[p].has(b), scr_device_axis_value: () => 0, abs: Math.abs,
    room: 0, rm_pause: 1, show_debug_message: () => {}, set_controller_sprites_to_use: () => {}, string: String });
  f.globals.pause = false;
  vm.runInNewContext(marked, f.ctx);
  const routing = 'function scr_windows_route_experimental_slots' + source.split('function scr_windows_route_experimental_slots')[1].split('function scr_windows_route_controller_slots')[0];
  vm.runInNewContext(routing, f.ctx);
  f.tick = () => f.ctx.scr_windows_route_experimental_slots();
  return f;
}

test('disconnect while a family is inactive invalidates continuity even after replug', () => {
  const f = fullRoutingFixture(); f.connected[0] = f.connected[4] = true;
  f.ctx.scr_windows_set_port_player(4, 2); f.tick();
  f.ctx.scr_windows_set_port_player(0, 1); f.tick();
  f.connected[4] = false; f.tick(); f.connected[4] = true; f.tick();
  assert.equal(f.state.port_continuous[4], false);
  f.ctx.scr_windows_set_port_player(0, 0); f.connected[0] = false; f.tick();
  assert.equal(f.state.family, 1); assert.equal(f.state.ports[2], 4);
  assert.equal(f.globals.player_slot[2], -1, 'replug must not silently activate');
  f.held[4].add(f.ctx.gp_start); f.tick(); f.held[4].delete(f.ctx.gp_start); f.tick();
  assert.equal(f.globals.player_slot[2], 4);
});

test('focus loss invalidates remembered continuity and fresh neutral wait', () => {
  const f = fullRoutingFixture(); f.connected[0] = f.connected[4] = true;
  f.ctx.scr_windows_set_port_player(4, 2); f.tick();
  f.ctx.scr_windows_set_port_player(0, 1);
  assert.equal(f.state.quick[1], true);
  f.focused = false; f.tick(); f.focused = true; f.tick();
  assert.equal(f.state.port_continuous[4], false);
  assert.equal(f.globals.player_slot[1], -1, 'a pending choice cannot activate after unobserved focus loss');
  f.ctx.scr_windows_set_port_player(0, 0); f.connected[0] = false; f.tick();
  assert.equal(f.state.family, 1); assert.equal(f.globals.player_slot[2], -1);
  f.held[4].add(f.ctx.gp_start); f.tick(); f.held[4].delete(f.ctx.gp_start); f.tick();
  assert.equal(f.globals.player_slot[2], 4);
});

test('native facade fails closed and snapshots independent synthetic devices once per frame', () => {
  const facade = source.slice(source.indexOf('/* Prototype input facade.'));
  const names = ['gp_face1','gp_face2','gp_face3','gp_face4','gp_shoulderl','gp_shoulderr',
    'gp_shoulderlb','gp_shoulderrb','gp_select','gp_start','gp_stickl','gp_stickr',
    'gp_padu','gp_padd','gp_padl','gp_padr','gp_axislh','gp_axislv','gp_axisrh','gp_axisrv'];
  const g = {}, buttons = Array.from({length: 2}, () => Array(16).fill(0));
  const ids = ['a'.repeat(64), 'b'.repeat(64)]; let focus = true, axis = 0;
  const backend = { active: true, refresh: () => {}, device_count: () => 2,
    device_connected: () => true, device_id: p => ids[p], device_button: (p, b) => buttons[p][b],
    device_axis: () => axis, device_name: p => 'Pad ' + p, device_rumble: () => {} };
  const globals = {local_gamepad_backend: backend};
  const ctx = { global: globals, os_type: 1, os_windows: 1, min: Math.min, abs: Math.abs,
    clamp: (x,lo,hi) => Math.min(hi,Math.max(lo,x)), sign: Math.sign,
    is_struct: x => typeof x === 'object' && x !== null, is_undefined: x => x === undefined,
    window_has_focus: () => focus, variable_global_exists: x => Object.hasOwn(globals,x),
    variable_struct_exists: (o,x) => Object.hasOwn(o,x), array_length: a => a.length,
    array_create: (n,v) => Array(n).fill(v), array_push: (a,v) => a.push(v), string_length: s => s.length };
  names.forEach((name, i) => { ctx[name] = i + 100; });
  vm.runInNewContext(facade, ctx);
  ctx.scr_device_snapshot_update();
  assert.equal(ctx.scr_device_get_device_count(), 0, 'missing source proof exposes no devices');
  backend.is_source_unique = () => -1; ctx.scr_device_snapshot_update();
  assert.equal(ctx.scr_device_is_connected(0), false, 'unknown source status is not proof');
  backend.is_source_unique = () => true; // synthetic proof only
  ctx.scr_device_snapshot_update();
  assert.equal(ctx.scr_device_is_connected(0), true);
  assert.equal(ctx.scr_device_is_connected(1), true);
  const masks = [], sequence = [];
  backend.set_reserved_slots = mask => { masks.push(mask); sequence.push('reserve'); };
  backend.refresh = () => sequence.push('refresh');
  globals.local_player_router = { ports: [-1, 2, -1, 5, 5] };
  ctx.scr_device_snapshot_update();
  assert.equal(masks.at(-1), (1 << 2) | (1 << 5), 'all assigned seats protect their ports, without double counting');
  assert.deepEqual(sequence, ['reserve', 'refresh'], 'reservations reach the bridge before slot promotion');
  backend.device_label = () => 78; assert.equal(ctx.scr_device_shape_prompts(0), true);
  backend.device_label = () => 7; assert.equal(ctx.scr_device_shape_prompts(0), false);
  backend.device_label = () => 25; assert.equal(ctx.scr_device_shape_prompts(1), false, 'generic PowerA labels cannot prove Nintendo glyphs');
  ctx.scr_device_set_axis_deadzone(0, 0.2); axis = 0.5; ctx.scr_device_snapshot_update();
  assert.ok(Math.abs(ctx.scr_device_axis_value(0, ctx.gp_axislh) - 0.375) < 1e-10);
  ctx.scr_device_set_axis_deadzone(0, 0.5); axis = 0.4;
  focus = false; ctx.scr_device_snapshot_update(); focus = true; ctx.scr_device_snapshot_update();
  assert.equal(ctx.scr_device_snapshot(0).armed, true, 'deadzone drift does not prevent neutral arming');
  assert.equal(ctx.scr_device_axis_value(0, ctx.gp_axislh), 0);
  axis = 0; ctx.scr_device_snapshot_update();
  buttons[0][0] = buttons[1][0] = 1; ctx.scr_device_snapshot_update();
  assert.equal(ctx.scr_device_button_check_pressed(0, ctx.gp_face1), true);
  assert.equal(ctx.scr_device_button_check_pressed(1, ctx.gp_face1), true);
  ctx.scr_device_snapshot_update();
  assert.equal(ctx.scr_device_button_check_pressed(0, ctx.gp_face1), false);
  focus = false; ctx.scr_device_snapshot_update(); focus = true; ctx.scr_device_snapshot_update();
  assert.equal(ctx.scr_device_button_check(0, ctx.gp_face1), false, 'held input suppressed after focus returns');
  buttons[0][0] = buttons[1][0] = 0; ctx.scr_device_snapshot_update();
  buttons[0][0] = 1; ctx.scr_device_snapshot_update();
  assert.equal(ctx.scr_device_button_check_pressed(0, ctx.gp_face1), true);
  ids[1] = ids[0]; ctx.scr_device_snapshot_update();
  assert.equal(ctx.scr_device_is_connected(0), false, 'duplicate source identity fails closed');
  assert.equal(ctx.scr_device_is_connected(1), false);
});

test('native synthetic source identities permit manual mixed slots without displacing joined seats', () => {
  const { ctx, state, globals, connected, ids } = manualRouter();
  ctx.scr_device_native_enabled = () => true;
  globals.local_players_experiment = false; globals.max_players = 4;
  state.family = 2;
  connected[0] = connected[4] = true;
  ids[0] = 'a'.repeat(64); ids[4] = 'b'.repeat(64);
  state.ports[1] = 0; state.owners[1] = ids[0]; state.live[1] = true;
  globals.player_can_play[1] = true;
  assert.equal(ctx.scr_windows_set_player_port(1, 0), true);
  assert.equal(globals.local_player_router, state, 'four-seat native router remains active');
  const guid = Array(12).fill(''); guid[0] = ids[0]; guid[4] = ids[4];
  route(state, globals.player_can_play, connected, guid, Array(12).fill(false), Array(12).fill(true), 0, 12);
  assert.equal(state.output[1], 0);
  assert.equal(ctx.scr_windows_set_player_port(2, 4), true);
  assert.equal(globals.local_player_router, state, 'second choice preserves the same router');
  assert.equal(state.ports[1], 0);
  assert.equal(state.ports[2], 4);
  assert.equal(state.owners[2], ids[4]);
  assert.equal(ctx.scr_windows_set_player_port(2, 0), false);
  assert.equal(state.ports[1], 0);
  route(state, globals.player_can_play, connected, guid, Array(12).fill(false), Array(12).fill(true), 0, 12);
  assert.deepEqual(Array.from(state.output).slice(1, 3), [0, 4]);
});

test('four-seat native full routing retains manual assignments through later ticks and disconnect', () => {
  const f = fullRoutingFixture();
  f.ctx.scr_device_native_enabled = () => true;
  f.globals.max_players = 4; f.globals.local_players_experiment = false;
  f.connected[0] = f.connected[4] = true;
  f.ids[0] = 'a'.repeat(64); f.ids[4] = 'b'.repeat(64);
  f.tick();
  assert.equal(f.state.family, 2);
  f.globals.player_can_play[1] = f.globals.player_can_play[2] = true;
  assert.equal(f.ctx.scr_windows_set_port_player(0, 1), true);
  assert.equal(f.ctx.scr_windows_set_port_player(4, 2), true);
  f.tick();
  assert.deepEqual(Array.from(f.globals.player_slot).slice(1, 3), [0, 4]);
  assert.equal(f.state.port_preferences[0], 1); assert.equal(f.state.port_preferences[4], 2);
  f.connected[0] = false; f.tick();
  assert.deepEqual(Array.from(f.globals.player_slot).slice(1, 3), [-1, 4]);
  f.connected[0] = true; f.tick();
  assert.deepEqual(Array.from(f.globals.player_slot).slice(1, 3), [-1, 4]);
  f.held[0].add(f.ctx.gp_start); f.tick(); f.held[0].delete(f.ctx.gp_start); f.tick();
  assert.deepEqual(Array.from(f.globals.player_slot).slice(1, 3), [0, 4]);
});

test('native prototype chooses backend once at startup and keeps runner on initialization failure', () => {
  const facade = source.slice(source.indexOf('/* Prototype input facade.'));
  let init = 0, calls = 0;
  const globals = {};
  const ctx = { global: globals, os_type: 1, os_windows: 1, os_browser: 0, browser_not_a_browser: 0,
    variable_global_exists: x => Object.hasOwn(globals,x), variable_struct_exists: (o,x) => Object.hasOwn(o,x),
    is_struct: x => typeof x === 'object' && x !== null,
    sp_gameinput_init: () => { calls++; return init; } };
  vm.runInNewContext(facade, ctx);
  ctx.os_type = 2;
  assert.equal(ctx.scr_device_start_native_prototype(), false);
  assert.equal(calls, 0, 'non-Windows never loads the native backend');
  delete globals.local_gamepad_backend_startup_attempted;
  ctx.os_type = 1;
  globals.local_players_experiment = false;
  globals.gameinput_startup_requested = true;
  assert.equal(ctx.scr_device_start_native_prototype(), false);
  assert.equal(calls, 0, 'ordinary four-seat startup keeps the runner backend');
  delete globals.local_gamepad_backend_startup_attempted;
  globals.local_players_experiment = true;
  globals.gameinput_startup_requested = false;
  assert.equal(ctx.scr_device_start_native_prototype(), false);
  assert.equal(calls, 0, 'eight-seat startup defaults to the runner');
  globals.gameinput_startup_requested = true;
  assert.equal(ctx.scr_device_start_native_prototype(), false, 'a preference change cannot switch backends this session');
  assert.equal(calls, 0);
  delete globals.local_gamepad_backend_startup_attempted;
  assert.equal(ctx.scr_device_start_native_prototype(), false);
  assert.equal(ctx.scr_device_native_enabled(), false);
  assert.equal(globals.gameinput_initialization_failed, true);
  init = 1;
  assert.equal(ctx.scr_device_start_native_prototype(), false, 'backend does not change during the session');
  assert.equal(calls, 1);
  delete globals.local_gamepad_backend_startup_attempted;
  assert.equal(ctx.scr_device_start_native_prototype(), true, 'a fresh startup may use a working backend');
  assert.equal(ctx.scr_device_native_enabled(), true);
  assert.equal(calls, 2);
});

test('backend description distinguishes pending changes, active input and failure', () => {
  const facade = source.slice(source.indexOf('/* Prototype input facade.'));
  const globals = { gameinput_requested: false, gameinput_startup_requested: false,
    gameinput_initialization_failed: false, local_players_experiment: true };
  const ctx = { global: globals, os_type: 1, os_windows: 1, l10n_text: value => value,
    variable_global_exists: x => Object.hasOwn(globals,x), variable_struct_exists: (o,x) => Object.hasOwn(o,x),
    is_struct: x => typeof x === 'object' && x !== null };
  vm.runInNewContext(facade, ctx);
  assert.match(ctx.scr_device_backend_description(), /Active controller input: GameMaker/);
  globals.gameinput_requested = true;
  assert.match(ctx.scr_device_backend_description(), /Restart to apply/);
  globals.gameinput_startup_requested = true;
  globals.gameinput_initialization_failed = true;
  assert.match(ctx.scr_device_backend_description(), /could not start/);
  globals.gameinput_initialization_failed = false;
  globals.local_gamepad_backend = {active: true};
  assert.match(ctx.scr_device_backend_description(), /Active controller input: GameInput/);
  assert.doesNotMatch(ctx.scr_device_backend_description(), /Restart to apply/);
  globals.local_players_experiment = false;
  assert.match(ctx.scr_device_backend_description(), /requires Up to 8 Players/);
});
