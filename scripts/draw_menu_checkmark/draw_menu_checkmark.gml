function draw_menu_checkmark(x_position, y_position, string_text, menu_index, variable_to_check, option_default = -1, option_description = "", can_move_cursor_position = true, button_width = -1, button_height = 32, reset_x = undefined)
{
	var mouse_get_x = device_mouse_x_to_gui(0);
	var mouse_get_y = device_mouse_y_to_gui(0);
	var input_blocked = scr_block_menu_input_for_network_request();

	#region /* Checkmark */

	#region /* Initialize variables */
	var widen_button_offset = 6;
	var label_scale = global.default_text_size;
	var label_outline = global.draw_text_outline ? max(1, round(label_scale)) : 0;
	var label_right = 82 + (string_width(string(string_text)) * label_scale) + label_outline;
	var width_of_button = button_width > 0 ? button_width : ceil(max(74, label_right) + 12);
	button_height = max(32, button_height);
	var checkmark_y = y_position + (button_height - 32) * 0.5;
	var using_mouse = (global.controls_used_for_navigation == "mouse");
	/* The glow is decorative. Adjacent rows must not share a hit target. */
	var point_in_button = mouse_get_x >= x_position && mouse_get_x < x_position + width_of_button
		&& mouse_get_y >= y_position && mouse_get_y < y_position + button_height;
	var input_available = !input_key && !open_dropdown && !input_blocked;
	var row_focused = input_available && (using_mouse ? point_in_button : menu == menu_index);
	#endregion /* Initialize variables END */

	if (row_focused)
	{
		draw_set_alpha(scr_wave(0.1, 0.5, 1));
		draw_roundrect_color_ext(x_position, y_position - widen_button_offset, x_position + width_of_button, y_position + button_height + widen_button_offset, 50, 50, c_white, c_white, false);
		draw_set_alpha(1);
	}

	if (row_focused && using_mouse)
	{
		menu = menu_index;
		can_navigate_settings_sidebar = false;
	}
	draw_sprite_ext(spr_menu_checkmark, variable_to_check ? 1 : 0, x_position + 42, checkmark_y, 1, 1, 0, row_focused && using_mouse ? c_lime : c_white, 1);
	draw_menu_checkmark_default_marker(x_position + 42, checkmark_y, variable_to_check, option_default);

	#region /* Show a menu cursor when the option is highlighted */
	if (row_focused)
	{
		if (can_move_cursor_position)
		&& (variable_instance_exists(self, "menu_cursor_y_position"))
		&& (variable_instance_exists(self, "menu_y_offset"))
		{
			menu_cursor_y_position = y_position - menu_y_offset;
		}
		draw_sprite_ext(spr_menu_cursor, scr_menu_cursor_frame(), x_position + 16, y_position + button_height * 0.5, 1, 1, 0, c_white, 1);
		global.option_default = option_default;
		if (option_description != "")
		{
			global.option_description = option_description;
		}
		else
		{
			global.option_description = string_text;
		}
	}
	#endregion /* Show a menu cursor when the option is highlighted END */

	var authored_boolean = (is_bool(option_default) || is_numeric(option_default))
		&& (option_default == 0 || option_default == 1);
	if (authored_boolean && scr_menu_setting_reset(is_undefined(reset_x) ? x_position + width_of_button + 12 : reset_x,
		y_position + (button_height - 32) * 0.5, menu_index, variable_to_check, option_default))
	{
		variable_to_check = option_default == 1;
		scr_menu_checkmark_reset_apply(menu_index, variable_to_check);
		scr_menu_setting_reset_did_apply();
	}

	#region /* Clicking the menu button */
	var accept_pressed = key_accept_pressed && (!using_mouse || !mouse_check_button_pressed(mb_left));
	if (row_focused)
	&& ((using_mouse && mouse_check_button_released(mb_left))
	|| accept_pressed)
	&& (menu_delay == 0 && menu_joystick_delay == 0)
	{
		if (variable_to_check)
		{
			variable_to_check = false;
		}
		else
		{
			variable_to_check = true;
		}
		menu = menu_index;
		can_navigate_settings_sidebar = false;
	}
	#endregion /* Clicking the menu button END */

	#region /* Text inside the menu button */
	draw_set_halign(fa_left);
	draw_set_valign(fa_middle);
	scr_draw_text_outlined(x_position + 82, y_position + button_height * 0.5, string(string_text), label_scale, c_menu_outline, c_menu_fill, 1);
	#endregion /* Text inside the menu button END */

	#endregion /* Checkmark END */

	return(variable_to_check);
}

function scr_menu_checkmark_style_validate(value)
{
	if (!is_numeric(value) || is_bool(value)) return 0;
	return value == 0 || value == 1 || value == 2 || value == 3 ? value : 0;
}

function draw_menu_checkmark_default_marker(checkmark_x, checkmark_y, current_value, authored_default, style_override = -1)
{
	/* Content selections without an authored default keep the ordinary checkbox. */
	if (!(is_bool(authored_default) || is_numeric(authored_default))
	|| !(authored_default == 0 || authored_default == 1)) return;
	var marker_style = style_override;
	if (marker_style == -1)
		marker_style = variable_global_exists("checkbox_default_marker") ? global.checkbox_default_marker : 0;
	marker_style = scr_menu_checkmark_style_validate(marker_style);
	if (marker_style == 3) return;

	/* Temporary native marks. Preserve the current-state sprite for the artist. */
	var previous_alpha = draw_get_alpha();
	draw_set_alpha(1);
	switch (marker_style)
	{
		case 0:
			if (current_value != authored_default)
				draw_triangle_color(checkmark_x + 2, checkmark_y + 2, checkmark_x + 12, checkmark_y + 2,
					checkmark_x + 2, checkmark_y + 12, c_black, c_black, c_black, false);
			break;
		case 1:
			draw_rectangle_color(checkmark_x + 21, checkmark_y + 21, checkmark_x + 32, checkmark_y + 32, c_black, c_black, c_black, c_black, false);
			draw_rectangle_color(checkmark_x + 22, checkmark_y + 22, checkmark_x + 31, checkmark_y + 31, c_white, c_white, c_white, c_white, false);
			if (authored_default == 1)
			{
				draw_line_width_color(checkmark_x + 23, checkmark_y + 26, checkmark_x + 26, checkmark_y + 29, 2, c_black, c_black);
				draw_line_width_color(checkmark_x + 26, checkmark_y + 29, checkmark_x + 30, checkmark_y + 24, 2, c_black, c_black);
			}
			break;
		case 2:
			draw_circle_color(checkmark_x + 28, checkmark_y + 28, 5, c_white, c_white, false);
			draw_circle_color(checkmark_x + 28, checkmark_y + 28, 4, c_black, c_black, false);
			if (authored_default == 0)
				draw_circle_color(checkmark_x + 28, checkmark_y + 28, 2, c_white, c_white, false);
			break;
	}
	draw_set_alpha(previous_alpha);
}
