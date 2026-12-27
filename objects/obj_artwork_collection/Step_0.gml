#region /* Menu cursor image speed */
menu_cursor_index += 0.3;
if (menu_cursor_index > 4)
{
	menu_cursor_index = 0;
}
#endregion /* Menu cursor image speed END */

if (global.controls_used_for_navigation == "keyboard")
|| (global.controls_used_for_navigation == "gamepad")
{
	menu = "";
}

var get_window_height = display_get_gui_height();
var get_window_width = display_get_gui_width();
var mouse_get_x = device_mouse_x_to_gui(0);
var mouse_get_y = device_mouse_y_to_gui(0);

var back_pressed = keyboard_check_pressed(vk_escape);
for (var player_number = 1; player_number <= global.max_players; player_number++)
{
	var player_port = scr_controller_player_port(player_number);
	for (var binding = 1; binding <= 2; binding++)
	{
		var back_key = global.player_[inp.key][player_number][binding][action.back];
		var back_button = global.player_[inp.gp][player_number][binding][action.back];
		if (back_key > 0 && keyboard_check_pressed(back_key)) back_pressed = true;
		if (player_port >= 0 && scr_device_is_connected(player_port) && back_button != noone
		&& scr_device_button_check_pressed(player_port, back_button)) back_pressed = true;
	}
}

if (back_pressed)
|| (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width - 370, get_window_height - 42, get_window_width, get_window_height))
&& (mouse_check_button_released(mb_left))
{
	if (instance_exists(obj_player))
	{
		obj_player.can_move = true;
	}
	can_navigate = false;
}
