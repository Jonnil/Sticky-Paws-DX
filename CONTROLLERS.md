# Connecting controllers and phones

Sticky Paws DX supports four local players. On Windows, the game can read Xbox-compatible controllers through XInput and other USB controllers through DirectInput. A controller can work in a browser even when it appears on a port the game previously skipped.

## Start with one controller

1. Close the game and connect just the controller you want to test. On Windows, press **Win + R**, run `joy.cpl`, select the controller and open **Properties → Test**. Check both sticks and the buttons. A PowerA wired Switch controller may appear as **Core** or **Core Plus**.
2. In **Steam → Settings → Controller**, select the controller and run **Test Device Inputs → Begin Test**. Look under **Details** if needed. If Steam lists the wrong buttons, use **Setup Device Inputs**. Under **Show Advanced Settings**, enable Steam Input for the matching controller type, such as **Generic** or **Switch Pro**.
3. In your Steam Library, right-click **Sticky Paws → Properties → Controller** and choose **Enable Steam Input**. Launch the game through Steam. Confirm that one press joins one player on the character selection screen.

If Windows shows an extra **Xbox 360 Controller**, unplug the original controller and check which entries disappear. An extra entry can be a second physical controller or the output of a remapping tool. Avoid sending the same pad through two tools.

## Using Jonnil Pad

Jonnil Pad is an optional companion app. The game runs without it.

- **Steam Input.** If your version has **Fix Sticky Paws**, close the game and fully exit Steam using **Steam → Exit**. Select **Jonnil Pad → Steam Input → Fix Sticky Paws**. Wait for the saved confirmation, reopen Steam and check the game's Controller setting. This changes only the Steam Input override for Sticky Paws (app 1129090). Exit Steam again before using **Undo** to restore the previous value. Use the manual Steam steps above if the app cannot identify your settings.
- **Unusual button layouts.** Start in **Test only**. Use **Map buttons** to match the controls in the diagram. With Xbox-style positions the bottom Switch button, B, corresponds to Xbox A. A saved Jonnil Pad profile applies to its own outputs.
- **Phones.** Put the computer and phones on a trusted home network. Choose the computer's network address in **Phone controllers**, then choose **Show QR code**. Each player scans the code and keeps the controller page visible. Select **Virtual gamepad** for each phone before launching the game. Keep the host running. End the session after playing.
- **Separate players.** Virtual gamepads require a compatible driver on Windows or access to `/dev/uinput` on Linux. Windows uses the retired ViGEmBus driver. The Windows **Sticky Paws keys** preset shares Player 1's keyboard controls. Focus the game and press **F8** to arm it. Switch to a different window to stop forwarding keys. Use this preset only if the game ignores the original pad.

The app can display more devices than the game accepts. Windows has four classic XInput slots shared by physical and virtual controllers. The game determines the player order.

## How the Windows build picks ports

The four-player Windows build reads one controller family at a time. This prevents a pad forwarded by Steam Input from also joining through its raw DirectInput port.

| What the game sees before players join | Which ports the game uses |
| --- | --- |
| Any XInput controller | XInput ports 0–3 in their existing player order |
| Only DirectInput controllers | Connected ports 4–11 assigned to available players, up to four |
| No controller | Keyboard controls remain available. A pad can connect later. |

For a mix of Xbox controllers, Switch controllers and phones, present them all as Xbox-compatible devices before launching. To test native DirectInput, close virtual outputs, disconnect Xbox-compatible controllers and disable Steam Input for this game. Focus the window and relaunch a build containing this change. Steam releases only include changes after a new build is published.

While a joined player owns a controller, the game keeps the same controller family. Return to the title screen and leave the session before changing families. Reconnect a lost pad to the same port when possible. A DirectInput pad can reclaim its seat on a new runner port when its model GUID matches one owner and one newly connected device. Identical models can share a GUID, so the game avoids guessing between them. To start over, reconnect the controllers and relaunch.

## Testing a build

Use a Windows build with debug overlays off. The persistent input manager runs before gameplay and menu input. The debug screen can optionally show controller descriptions and player slots.

1. With only a DirectInput pad, check menu navigation, character selection, movement, pause, button prompts and the level editor. Try a port above 4 if available.
2. Join with two pads. Unplug one, test the other, then reconnect. Confirm the other player keeps control. Repeat while paused and after switching windows.
3. Start with the keyboard, then connect a controller. Check that the first pad works. Repeat with Steam Input enabled and verify that a single press only joins one player.
4. Test phones with separate virtual outputs. Confirm that each device controls a different player and that disconnecting one releases its inputs.

See [GameMaker gamepad input](https://manual.gamemaker.io/lts/en/GameMaker_Language/GML_Reference/Game_Input/GamePad_Input/Gamepad_Input.htm), [Steam Input devices](https://partner.steamgames.com/doc/features/steam_controller/device) and [Microsoft's XInput controller limit](https://learn.microsoft.com/en-us/windows/win32/xinput/getting-started-with-xinput).
