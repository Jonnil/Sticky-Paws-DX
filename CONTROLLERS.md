# Windows controller support

## If a controller works in Windows but not in Sticky Paws

1. Close the game and connect one controller. Press **Win + R**, run `joy.cpl` and check **Properties → Test**. If the buttons do not respond here, check the device connection first.
2. Open **Steam → Settings → Controller** and test the inputs. If the buttons are wrong, use **Setup Device Inputs**.
3. In the Steam Library, open **Sticky Paws → Properties → Controller**, choose **Enable Steam Input** and launch the game through Steam. Check that pressing a button joins exactly one player.

If a controller joins twice, check whether another remapping tool is also forwarding it. Try one input method at a time.

## How the four-player build assigns controllers

GameMaker can report the same physical controller through both XInput and DirectInput when Steam Input is active. To prevent duplicate joins, Sticky Paws uses one input family at a time. Earlier builds could miss wired controllers by checking only the first four ports.

| Devices available before joining | What Sticky Paws does |
| --- | --- |
| At least one XInput controller | Uses XInput ports 0–3 in player order |
| Only DirectInput controllers | Assigns connected ports 4–11 to available players, up to four |
| No controller | Keeps keyboard controls available and checks for newly connected pads |

For a mix of controller types, configure Steam Input so all pads appear as XInput devices. The game keeps the same input family while paused or while a player has a controller reserved. Leave the session before switching families.

If a controller disconnects, try reconnecting it to the same port. A DirectInput pad can reclaim its player slot on a different port when its model identifier (GUID) matches one owner and one new device. Identical models can share a GUID, so the game avoids guessing.

## Testing a Windows build

The routing functions are in [scr_debug.gml](./scripts/scr_debug/scr_debug.gml). Test with debug overlays off and the game window focused.

- Disconnect XInput devices and temporarily disable Steam Input for this game. With one DirectInput controller, try a port above 4 if available. Check menus, movement, pause, button prompts and the level editor.
- Join with two controllers. Unplug one, keep playing with the other, then reconnect the first. Verify both player assignments. Repeat while paused and after switching windows.
- Start with the keyboard and connect the first controller during play. Repeat with Steam Input enabled and check for duplicate joins. Restore your previous Steam Input setting after testing.
