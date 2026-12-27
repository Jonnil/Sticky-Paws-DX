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
  const ctx = { global: globals, os_windows: 1, os_type: 1,
    variable_global_exists: name => Object.hasOwn(globals, name),
    variable_struct_exists: (obj, key) => Object.hasOwn(obj, key),
    array_length: a => a.length, array_create: (n, v) => Array(n).fill(v),
    window_has_focus: () => true, gamepad_is_connected: p => connected[p],
    gamepad_get_guid: p => ids[p], string_length: s => s.length };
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
  Object.assign(ctx, { gamepad_set_axis_deadzone: () => {}, gamepad_button_check: (p, b) => held[p].has(b),
    gamepad_axis_value: () => 0, abs: Math.abs, room: 0, rm_pause: 1,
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
  Object.assign(f.ctx, { window_has_focus: () => f.focused, gamepad_set_axis_deadzone: () => {},
    gamepad_button_check: (p, b) => f.held[p].has(b), gamepad_axis_value: () => 0, abs: Math.abs,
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
