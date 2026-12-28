function draw_menu_left_right_buttons(lrb_x, lrb_y, lrb_right_arrow_x, lrb_text, lrb_variable, lrb_menu, scale_increment = 1, lrb_can_go_below_0 = false, variable_offset = 0, max_value = 65535 /* 16-bit: maximum representable value = 65,535 */, authored_default = undefined, reset_available = true, reset_unavailable_description = "", lrb_display_override = undefined, lrb_text_fill_override = undefined, lrb_text_outline_override = undefined, lrb_allow_fast_increment = true, lrb_show_cursor = true, lrb_input_enabled = true)
{
	/* LRB is short for "Left Right Buttons" */
	var size_of_button_offset = 29;
	var mouse_get_x = device_mouse_x_to_gui(0);
	var mouse_get_y = device_mouse_y_to_gui(0);
	var lrb_menu_outline = c_black;
	var lrb_menu_fill = c_white;

	if (variable_instance_exists(self, "c_menu_outline"))
	{
		lrb_menu_outline = c_menu_outline;
	}

	if (variable_instance_exists(self, "c_menu_fill"))
	{
		lrb_menu_fill = c_menu_fill;
	}
	if (!is_undefined(lrb_text_fill_override)) lrb_menu_fill = lrb_text_fill_override;
	if (!is_undefined(lrb_text_outline_override)) lrb_menu_outline = lrb_text_outline_override;

	var text_input_active = variable_instance_exists(self, "input_key") && input_key;
	var input_available = lrb_input_enabled && !text_input_active && !scr_block_menu_input_for_network_request();
	/* Content and transient selectors keep their old behavior unless a default is supplied. */
	if (!is_undefined(authored_default)
	&& scr_menu_setting_reset(lrb_x + lrb_right_arrow_x + 28, lrb_y + 4, string(lrb_menu), lrb_variable, authored_default, reset_available))
	{
		lrb_variable = authored_default;
		scr_menu_setting_reset_did_apply();
		input_available = false;
	}

	#region /* Left Right Buttons */

	#region /* Draw Left Key */
	if (lrb_variable > -max_value)
	{
		if (lrb_can_go_below_0)
		&& (!open_dropdown)
		|| (!lrb_can_go_below_0)
		&& (lrb_variable > 0)
		&& (!open_dropdown)
		{
			draw_sprite_ext(spr_keyboard_keys, vk_left, lrb_x - 32, 20 + (lrb_y), 0.5, 0.5, 0, c_white, 1);

			if (point_in_rectangle(mouse_get_x, mouse_get_y, lrb_x - 32 - 16, 20 + (lrb_y) - 16, lrb_x - 32 + 16 + size_of_button_offset, 20 + (lrb_y) + 16))
			&& (global.controls_used_for_navigation == "mouse")
			&& (input_available)
			{
				menu = string(lrb_menu);
				menu_cursor_y_position = lrb_y;
				can_navigate_settings_sidebar = false;
				draw_set_alpha(0.5);
				draw_rectangle_color(lrb_x - 32 - 16, 20 + (lrb_y) - 16, lrb_x - 32 + 16, 20 + (lrb_y) + 16, c_white, c_white, c_white, c_white, false);
				draw_set_alpha(1);
			}
		}
	}
	#endregion /* Draw Left Key END */

	#region /* Draw Right Key */
	if (lrb_variable < max_value)
	{
		draw_sprite_ext(spr_keyboard_keys, vk_right, lrb_x + lrb_right_arrow_x, 20 + (lrb_y), 0.5, 0.5, 0, c_white, 1);

		if (point_in_rectangle(mouse_get_x, mouse_get_y, lrb_x + lrb_right_arrow_x - 16 - size_of_button_offset, 20 + (lrb_y) - 16, lrb_x + lrb_right_arrow_x + 16, 20 + (lrb_y) + 16))
		&& (global.controls_used_for_navigation == "mouse")
		&& (input_available)
		&& (!open_dropdown)
		{
			menu = string(lrb_menu);
			menu_cursor_y_position = lrb_y;
			can_navigate_settings_sidebar = false;
			draw_set_alpha(0.5);
			draw_rectangle_color(lrb_x + lrb_right_arrow_x - 16, 20 + (lrb_y) - 16, lrb_x + lrb_right_arrow_x + 16, 20 + (lrb_y) + 16, c_white, c_white, c_white, c_white, false);
			draw_set_alpha(1);
		}
	}
	#endregion /* Draw Right Key END */

	if (!is_undefined(authored_default))
	{
		if (lrb_variable == authored_default)
		{
			draw_set_halign(fa_center);
			draw_set_valign(fa_middle);
			draw_menu_default_badge(lrb_x + lrb_right_arrow_x + 28, lrb_y + 12);
		}
		if (menu == string(lrb_menu))
		{
			scr_set_default_option_description(string(lrb_menu), string(authored_default + variable_offset));
			if (!reset_available && lrb_variable != authored_default && reset_unavailable_description != "")
			{
				global.option_default = -1;
				global.option_description = reset_unavailable_description;
			}
		}
	}

	#region /* Draw Text */
	draw_set_halign(fa_left);
	draw_set_valign(fa_middle);
	var lrb_display = is_undefined(lrb_display_override) ? string(lrb_text) + ": " + string(lrb_variable + variable_offset) : string(lrb_display_override);
	scr_draw_text_outlined(lrb_x, 20 + (lrb_y), lrb_display, global.default_text_size * 1.1, lrb_menu_outline, lrb_menu_fill, 1);
	#endregion /* Draw Text END */

	if (point_in_rectangle(mouse_get_x, mouse_get_y, lrb_x - 32 - 16, 20 + (lrb_y) - 16, lrb_x + lrb_right_arrow_x + 16, 20 + (lrb_y) + 16))
	&& (global.controls_used_for_navigation == "mouse")
	&& (input_available)
	&& (!open_dropdown)
	{
		menu = string(lrb_menu);
		menu_cursor_y_position = lrb_y;
	}
	if (menu == string(lrb_menu) && lrb_show_cursor)
	{
		menu_cursor_y_position = lrb_y;
		draw_sprite(spr_menu_cursor, scr_menu_cursor_frame(), lrb_x - 32 - 32, 20 + (lrb_y));
	}
	if (input_available && menu_delay == 0 && menu_joystick_delay == 0)
	{
		if (key_left)
		&& (menu == string(lrb_menu))
		|| (mouse_check_button_released(mb_left))
		&& (point_in_rectangle(mouse_get_x, mouse_get_y, lrb_x - 32 - 16, 20 + (lrb_y) - 16, lrb_x - 32 + 16 + size_of_button_offset, 20 + (lrb_y) + 16))
		{
			menu = string(lrb_menu);

			if (lrb_variable > -max_value)
			{
				if (lrb_can_go_below_0)
				&& (!open_dropdown)
				|| (!lrb_can_go_below_0)
				&& (lrb_variable > 0)
				&& (!open_dropdown)
				{
					if (lrb_allow_fast_increment && !can_navigate_settings_sidebar
					&& (keyboard_check(vk_control) || scr_device_button_check(global.player_slot[1], gp_face3)))
					{
						menu_delay = 3;
						lrb_variable -= (scale_increment * 10);
					}
					else
					if (!can_navigate_settings_sidebar)
					{
						menu_delay = 3;
						lrb_variable -= scale_increment;
					}
				}
			}
		}
		else
		if (key_right)
		&& (menu == string(lrb_menu))
		&& (!open_dropdown)
		|| (mouse_check_button_released(mb_left))
		&& (point_in_rectangle(mouse_get_x, mouse_get_y, lrb_x + lrb_right_arrow_x - 16 - size_of_button_offset, 20 + (lrb_y) - 16, lrb_x + lrb_right_arrow_x + 16, 20 + (lrb_y) + 16))
		&& (!open_dropdown)
		{
			menu = string(lrb_menu);

			if (lrb_variable < max_value)
			{
				if (lrb_allow_fast_increment && !can_navigate_settings_sidebar
				&& (keyboard_check(vk_control) || scr_device_button_check(global.player_slot[1], gp_face3)))
				{
					menu_delay = 3;
					lrb_variable += (scale_increment * 10);
				}
				else
				if (!can_navigate_settings_sidebar)
				{
					menu_delay = 3;
					lrb_variable += scale_increment;
				}
			}
		}
	}
	#endregion /* Left Right Buttons END */

	return(lrb_variable);
}
