const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_remapping_gamepad/scr_remapping_gamepad.gml'), 'utf8');
const start = source.indexOf('\tvar force_back = false;');
const end = source.indexOf('\n\tif (mouse_check_button_pressed', start);
assert.ok(start >= 0 && end > start, 'remapping cancellation loop exists');
const cancellationLoop = source.slice(start, end);

function cancels(selected, pressed, connected = new Set([4, 5, 6, 7, 8, 9, 10, 11])) {
  const seats = Array.from({ length: 9 }, (_, i) => i + 3);
  const bindings = Array.from({ length: 9 }, (_, i) => [null, { back: i + 20 }]);
  const context = {
    global: { max_players: 8, player_slot: seats, player_: { gp: bindings } },
    inp: { gp: 'gp' }, action: { back: 'back' }, remapping_player: selected - 1,
    scr_device_is_connected: port => connected.has(port),
    scr_device_button_check: (port, button) => pressed.has(`${port}:${button}`)
  };
  vm.runInNewContext(cancellationLoop, context);
  return context.force_back;
}

test('a selected player can bind their own Back button', () => {
  for (let seat = 1; seat <= 8; seat++) {
    assert.equal(cancels(seat, new Set([`${seat + 3}:${seat + 20}`])), false);
  }
});

test('another connected player can cancel a binding capture', () => {
  assert.equal(cancels(8, new Set(['4:21'])), true);
  assert.equal(cancels(1, new Set(['11:28'])), true);
});

test('a disconnected player cannot cancel capture with stale input', () => {
  assert.equal(cancels(8, new Set(['4:21']), new Set([11])), false);
});
