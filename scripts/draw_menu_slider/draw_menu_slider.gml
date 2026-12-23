function draw_menu_slider(x_position, y_position, string_text, menu_index, variable_to_change, bar_color = c_white, is_locked = false)
{
	var length_variable = 320;
	var mouse_get_x = device_mouse_x_to_gui(0);
	var mouse_get_y = device_mouse_y_to_gui(0);

	var input_available = !is_locked && !input_key && !scr_block_menu_input_for_network_request();
	var authored_default = scr_menu_slider_default_value(menu_index);
	if (!is_undefined(authored_default)
	&& scr_menu_setting_reset(x_position + 368, y_position - 16, menu_index, variable_to_change, authored_default, input_available))
	{
		variable_to_change = scr_menu_slider_apply_value(menu_index, authored_default);
		scr_menu_setting_reset_did_apply();
		input_available = false;
	}

	if (point_in_rectangle(mouse_get_x, mouse_get_y, x_position, y_position- 16, x_position + 320, y_position + 16))
	&& (global.controls_used_for_navigation == "mouse")
	&& (menu_delay == 0 && menu_joystick_delay == 0)
	&& (!open_dropdown)
	&& (input_available)
	{
		menu = menu_index;
		can_navigate_settings_sidebar = false;
	}

	#region /* Draw Bar */
	if (menu == menu_index)
	{
		draw_rectangle_color(x_position- 2, y_position- 16 - 2, x_position + 320 + 2, y_position + 16 + 2, c_black, c_black, c_black, c_black, false);

		#region /* Click to change value */
		if (global.controls_used_for_navigation == "mouse")
		&& (mouse_check_button(mb_left))
		&& (!open_dropdown)
		&& (input_available)
		{
			if (point_in_rectangle(mouse_get_x, mouse_get_y, x_position- 32, y_position- 32, x_position + 352, y_position + 32)) /* Within the length of the slider */
			{
				var next_slider_value = clamp((mouse_get_x - x_position) / length_variable, 0, 1);
				if (menu_index == "background_brightness_gameplay"
				|| menu_index == "background_brightness_menu")
				{
					next_slider_value = next_slider_value * 2 - 1;
				}
				variable_to_change = scr_menu_slider_apply_value(menu_index, next_slider_value);
			}
		}
		#endregion /* Click to change value */

	}
	if (menu_index = "background_brightness_gameplay")
	|| (menu_index = "background_brightness_menu")
	{
		draw_rectangle_color(x_position, y_position- 16, x_position + 320, y_position + 16, c_black, c_white, c_white, c_black, false);
		if (menu_index = "background_brightness_gameplay")
		{
			if (variable_to_change <= 0)
			{
				draw_rectangle_color(x_position + (variable_to_change -(- 1)) /(1-(- 1))* 320 - 2, y_position- 16, x_position + (variable_to_change -(- 1)) /(1-(- 1))* 320 + 2, y_position + 16, c_white, c_white, c_white, c_white, false);
			}
			else
			{
				draw_rectangle_color(x_position + (variable_to_change -(- 1)) /(1-(- 1))* 320 - 2, y_position- 16, x_position + (variable_to_change -(- 1)) /(1-(- 1))* 320 + 2, y_position + 16, c_black, c_black, c_black, c_black, false);
			}
		}
		else
		if (menu_index = "background_brightness_menu")
		{
			if (variable_to_change <= 0)
			{
				draw_rectangle_color(x_position + (variable_to_change -(- 1)) /(1-(- 1))* 320 - 2, y_position- 16, x_position + (variable_to_change - (- 1)) /(1-(- 1))* 320 + 2, y_position + 16, c_white, c_white, c_white, c_white, false);
			}
			else
			{
				draw_rectangle_color(x_position + (variable_to_change -(- 1)) /(1-(- 1))* 320 - 2, y_position- 16, x_position + (variable_to_change -(- 1)) /(1-(- 1))* 320 + 2, y_position + 16, c_black, c_black, c_black, c_black, false);
			}
		}
	}
	else
	{
		draw_rectangle_color(x_position, y_position- 16, x_position + 320, y_position + 16, c_dkgray, c_dkgray, c_dkgray, c_dkgray, false);
		var slider_fill_color = is_locked ? c_gray : bar_color;
		draw_rectangle_color(x_position, y_position- 16, x_position + variable_to_change * 320, y_position + 16, slider_fill_color, slider_fill_color, slider_fill_color, slider_fill_color, false);
	}
	#endregion /* Draw Bar END */

	#region /* Show a menu cursor when the option is highlighted */
	if (menu == menu_index)
	{
		if (variable_instance_exists(self, "menu_cursor_y_position"))
		&& (variable_instance_exists(self, "menu_y_offset"))
		{
			menu_cursor_y_position = y_position - menu_y_offset;
		}
		draw_sprite_ext(spr_menu_cursor, scr_menu_cursor_frame(), x_position- 16, y_position, 1, 1, 0, c_white, 1);
	}
	#endregion /* Show a menu cursor when the option is highlighted END */

	#region /* Clicking the menu button */
	if (point_in_rectangle(mouse_get_x, mouse_get_y, x_position + 32, y_position + 2, x_position + 320, y_position + 41))
	&& (global.controls_used_for_navigation == "mouse")
	&& (mouse_check_button_released(mb_left))
	&& (!open_dropdown)
	&& (input_available)
	&& (menu != "assist_enable")
	&& (menu_delay == 0 && menu_joystick_delay == 0)
	|| (point_in_rectangle(mouse_get_x, mouse_get_y, x_position + 32, y_position + 2, x_position + 320, y_position + 41))
	&& (global.controls_used_for_navigation == "mouse")
	&& (mouse_check_button_released(mb_left))
	&& (!open_dropdown)
	&& (input_available)
	&& (global.assist_enable)
	&& (menu == "assist_enable")
	&& (menu_delay == 0 && menu_joystick_delay == 0)
	{
		menu = menu_index;
		can_navigate_settings_sidebar = false;
		open_dropdown = false;
		menu_delay = 3;
	}
	#endregion /* Clicking the menu button END */

	#region /* Text above the menu button */
	var display_number = variable_to_change * 100;

	if (display_number < round(display_number) + 0.01)
	&& (display_number > round(display_number) - 0.01)
	{
		/* The number is a whole number (no decimals) */
		display_number = round(display_number);
	}

	draw_set_halign(fa_left);
	draw_set_valign(fa_middle);
	var slider_label = string(string_text) + ": " + string(display_number) + "%";
	if (is_locked)
	{
		slider_label += " (" + l10n_text("Locked by Capture Mode") + ")";
	}
	if (!is_undefined(authored_default))
	{
		var default_fraction = authored_default;
		if (menu_index == "background_brightness_gameplay"
		|| menu_index == "background_brightness_menu")
		{
			default_fraction = (authored_default + 1) * 0.5;
		}
		var default_x = x_position + clamp(default_fraction, 0, 1) * length_variable;
		var label_scale = global.default_text_size * 0.75;
		var label_outline = global.draw_text_outline ? max(1, round(label_scale)) : 0;
		var label_half_height = string_height(slider_label) * label_scale * 0.5 + label_outline;
		/* Keep both pointers clear of this label and the next label in a 64-pixel row. */
		var marker_depth = max(1, min(20, 32 - label_half_height - 2));
		var marker_height = min(6, marker_depth * 0.75);
		var marker_half_width = max(2, marker_height);
		var marker_border = min(1, marker_height * 0.25);
		var marker_color = is_locked ? c_ltgray : c_white;
		for (var marker_side = -1; marker_side <= 1; marker_side += 2)
		{
			var marker_base_y = y_position + marker_side * marker_depth;
			var marker_tip_y = y_position + marker_side * (marker_depth - marker_height);
			draw_triangle_color(default_x - marker_half_width, marker_base_y,
				default_x + marker_half_width, marker_base_y, default_x, marker_tip_y,
				c_black, c_black, c_black, false);
			draw_triangle_color(default_x - marker_half_width + marker_border * 2, marker_base_y - marker_side * marker_border,
				default_x + marker_half_width - marker_border * 2, marker_base_y - marker_side * marker_border,
				default_x, marker_tip_y + marker_side * marker_border, marker_color, marker_color, marker_color, false);
		}
	}
	scr_draw_text_outlined(x_position, y_position- 32, slider_label, global.default_text_size * 0.75, c_menu_outline, is_locked ? c_ltgray : c_menu_fill, 1);
	#endregion /* Text above the menu button END */

}

/* Only sliders backed by verified authored preferences expose individual reset. */
function scr_menu_slider_default_value(menu_id)
{
	switch (menu_id)
	{
		case "volume_main":
		case "volume_music":
		case "volume_melody":
		case "volume_sound":
		case "volume_ambient":
		case "volume_footstep":
		case "volume_voices":
		case "vibration_strength": return 0.7;
		case "verbosity_slider": return 1;
		case "unfocused_screen_dimming": return 0.5;
		case "background_brightness_gameplay":
		case "background_brightness_menu": return 0;
	}
	return undefined;
}

/* Callers ignore the renderer return, so update the actual preference owner. */
function scr_menu_slider_apply_value(menu_id, new_value)
{
	var preview_gain = undefined;
	switch (menu_id)
	{
		case "volume_main":
			global.volume_main = new_value;
			preview_gain = global.volume_main;
		break;
		case "volume_music":
			global.volume_music = new_value;
			preview_gain = global.volume_music * global.volume_main;
		break;
		case "volume_melody":
			global.volume_melody = new_value;
			preview_gain = global.volume_melody * global.volume_main;
		break;
		case "volume_sound":
			global.volume_sound = new_value;
			preview_gain = global.volume_sound * global.volume_main;
		break;
		case "volume_ambient":
			global.volume_ambient = new_value;
			preview_gain = global.volume_ambient * global.volume_main;
		break;
		case "volume_footstep":
			global.volume_footstep = new_value;
			preview_gain = global.volume_footstep * global.volume_main;
		break;
		case "volume_voices":
			global.volume_voice = new_value;
			preview_gain = global.volume_voice * global.volume_main;
		break;
		case "verbosity_slider": global.verbosity_slider = new_value; break;
		case "unfocused_screen_dimming": global.unfocused_screen_dimming = clamp(new_value, 0, 1); break;
		case "background_brightness_gameplay": global.background_brightness_gameplay = new_value; break;
		case "background_brightness_menu": global.background_brightness_menu = new_value; break;
		case "vibration_strength": global.vibration_strength[remapping_player + 1] = new_value; break;
	}
	if (!is_undefined(preview_gain) && !audio_is_playing(snd_basic_collectible))
	{
		audio_play_sound(snd_basic_collectible, 0, 0, preview_gain);
	}
	return new_value;
}
