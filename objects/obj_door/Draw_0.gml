if (sprite_index == spr_warp_box)
|| (sprite_index == spr_warp_box_one_use)
|| (sprite_index == spr_warp_box_locked)
|| (sprite_index == spr_warp_box_one_use_locked)
{
	draw_self();
}
else
{
	draw_sprite_ext(sprite_index, image_index, x, y, 1, 1, 0, c_black, 1); /* Black behind the door */
	draw_sprite_ext(sprite_index, image_index, x + door_x, y, door_xscale, 1, 0, image_blend, 1); /* The door itself */
}

#region /* Show Player Up Key */
if (!scr_capture_mode_is_active()
&& need_to_press_up_to_enter)
&& (!locked_door)
{
	if (instance_exists(obj_player) && door_xscale > 0)
	{
		var nearest_player = instance_nearest(x, y, obj_player).player;
		if (nearest_player < 1 || nearest_player > global.max_players) exit;
		player_gamepad_button_up = global.player_[inp.gp][nearest_player][1][action.up];
		player_gamepad_button2_up = global.player_[inp.gp][nearest_player][2][action.up];
		player_key_up = global.player_[inp.key][nearest_player][1][action.up];
		player_key2_up = global.player_[inp.key][nearest_player][2][action.up];
		var nearest_port = scr_controller_player_port(nearest_player);
		var show_gamepad = global.always_show_gamepad_buttons
			|| (nearest_port >= 0 && scr_device_is_connected(nearest_port) && global.controls_used_for_navigation == "gamepad");
		if (show_gamepad && player_gamepad_button_up > noone)
		{
			scr_draw_gamepad_buttons(player_gamepad_button_up, x + door_x, y, 0.4, c_white, 0.5, door_xscale, 1, nearest_player);
		}
		else
		if (show_gamepad && player_gamepad_button2_up > noone)
		{
			scr_draw_gamepad_buttons(player_gamepad_button2_up, x + door_x, y, 0.4, c_white, 0.5, door_xscale, 1, nearest_player);
		}
		else
		if (player_key_up > noone)
		{
			draw_sprite_ext(spr_keyboard_keys, player_key_up, x + door_x, y, 0.4 * door_xscale, 0.4, 0, c_white, 0.5);
		}
		else
		if (player_key2_up > noone)
		{
			draw_sprite_ext(spr_keyboard_keys, player_key2_up, x + door_x, y, 0.4 * door_xscale, 0.4, 0, c_white, 0.5);
		}
	}
}
#endregion /* Show Player Down Key END */
