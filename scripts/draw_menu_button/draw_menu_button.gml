function scr_menu_cursor_frame()
{
	/* Menu cursors share a clock so new menus do not need a Step timer. */
	return floor(current_time * 0.018) mod sprite_get_number(spr_menu_cursor);
}

function draw_menu_button(x_position, y_position, string_text, menu_index, menu_takes_you_to = "", highlight_color = c_lime, alpha = 1, button_width = 370, icon_sprite = noone, button_height = 42, cursor_inside = false)
{
	var mouse_get_x = device_mouse_x_to_gui(0);
	var mouse_get_y = device_mouse_y_to_gui(0);
	var actual_highlight_color, outline_color, fill_color;
	button_width = max(64, button_width);
	button_height = max(42, button_height);
	var button_center_y = y_position + button_height * 0.5;

	var point_in_button = mouse_get_x >= x_position && mouse_get_x < x_position + button_width
		&& mouse_get_y >= y_position && mouse_get_y < y_position + button_height;
	var using_mouse = (global.controls_used_for_navigation == "mouse");
	var is_same_menu = (menu == menu_index);
	var input_blocked = scr_block_menu_input_for_network_request();
	var not_open_dropdown = !open_dropdown && !input_blocked;
	var mouse_accepted = using_mouse && point_in_button
		&& (mouse_check_button_released(mb_left)
		|| (!mouse_check_button_pressed(mb_left)
		&& ((variable_instance_exists(self, "key_accept_pressed") && key_accept_pressed)
		|| (instance_exists(obj_leveleditor) && obj_leveleditor.key_accept_pressed))));

	if ((point_in_button
	&& using_mouse
	&& not_open_dropdown)
	|| (is_same_menu
	&& !using_mouse
	&& not_open_dropdown))
	{
		if (menu_delay == 0 && menu_joystick_delay == 0) /* Only change menu when "menu delay" is 0, otherwise there could be weird menu bugs that happen when you hover over a button when game needs to load code */
		{
			menu = menu_index;
		}

		if (mouse_accepted
		&& menu_takes_you_to != false
		&& menu_takes_you_to != noone
		&& menu_takes_you_to != ""
		&& menu_takes_you_to != menu_index
		&& menu_delay == 0
		&& menu_joystick_delay == 0)
		{
			menu_delay = 3;
			menu = menu_takes_you_to;
		}

		actual_highlight_color = highlight_color;
		outline_color = c_black;
		fill_color = c_white;
		var cursor_scale = cursor_inside ? 0.4 : 1;
		draw_sprite_ext(spr_menu_cursor, scr_menu_cursor_frame(), x_position + (cursor_inside ? 8 : -24), button_center_y - 1, cursor_scale, cursor_scale, 0, c_white, alpha);
		draw_sprite_ext(spr_menu_cursor, scr_menu_cursor_frame(), x_position + button_width + (cursor_inside ? -8 : 24), button_center_y - 1, cursor_scale, cursor_scale, 180, c_white, alpha);
	}
	else
	{
		actual_highlight_color = c_white;
		outline_color = c_white;
		fill_color = c_black;
	}

	var has_icon = sprite_exists(icon_sprite);
	var icon_slot_size = 32;
	var button_text_left = x_position + (cursor_inside ? 20 : 12) + (has_icon ? icon_slot_size + 8 : 0);
	var button_text_right = x_position + button_width - (cursor_inside ? 20 : 12);
	var button_text_width = max(1, button_text_right - button_text_left);
	var unscaled_text_width = max(1, string_width(string(string_text)) * global.default_text_size);
	var text_scale = min(1, button_text_width / unscaled_text_width);
	var button_xscale = button_width / sprite_get_width(spr_menu_button);

	draw_sprite_ext(spr_menu_button, global.menu_button_subimg, x_position, button_center_y, button_xscale, button_height / 42, 0, actual_highlight_color, alpha);
	if (highlight_color != c_lime
	&& actual_highlight_color == c_white)
	{
		draw_sprite_ext(spr_menu_button, global.menu_button_subimg, x_position, button_center_y, button_xscale, button_height / 42, 0, highlight_color, 0.1 * alpha);
	}
	if (has_icon)
	{
		var icon_width = sprite_get_width(icon_sprite);
		var icon_height = sprite_get_height(icon_sprite);
		var icon_scale = min(1, icon_slot_size / max(1, icon_width), icon_slot_size / max(1, icon_height));
		var icon_x = x_position + 12 + icon_slot_size * 0.5 + (sprite_get_xoffset(icon_sprite) - icon_width * 0.5) * icon_scale;
		var icon_y = button_center_y + (sprite_get_yoffset(icon_sprite) - icon_height * 0.5) * icon_scale;
		draw_sprite_ext(icon_sprite, 0, icon_x, icon_y, icon_scale, icon_scale, 0, c_white, alpha);
	}

	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	scr_draw_text_outlined((button_text_left + button_text_right) * 0.5, button_center_y, string(string_text), global.default_text_size * text_scale, outline_color, fill_color, alpha);

	var mouse_activated = mouse_accepted
		&& menu_delay == 0
		&& menu_joystick_delay == 0;

	var level_editor_activated = !using_mouse
		&& instance_exists(obj_leveleditor)
		&& menu == menu_index
		&& obj_leveleditor.key_accept_pressed
		&& menu_delay == 0
		&& menu_joystick_delay == 0;

	var key_activated = !using_mouse
		&& variable_instance_exists(self, "key_accept_pressed")
		&& menu == menu_index
		&& key_accept_pressed
		&& menu_delay == 0
		&& menu_joystick_delay == 0;

	if (not_open_dropdown
	&& (mouse_activated || level_editor_activated || key_activated))
	{
		return true;
	}
}

function draw_menu_info_row(x_position, y_position, string_text, value_text, menu_index, option_description = "", row_width = -1, can_move_cursor_position = true)
{
	var mouse_get_x = device_mouse_x_to_gui(0);
	var mouse_get_y = device_mouse_y_to_gui(0);
	var row_height = 40;

	if (row_width <= 0)
	{
		row_width = max(380, display_get_gui_width() - x_position - 64);
	}

	var row_left = x_position;
	var row_top = y_position;
	var row_right = row_left + row_width;
	var row_bottom = row_top + row_height;
	var using_mouse = (global.controls_used_for_navigation == "mouse");
	var row_hovered = mouse_get_x >= row_left && mouse_get_x < row_right
		&& mouse_get_y >= row_top && mouse_get_y < row_bottom;
	var row_selected = (menu == menu_index);
	var row_focused = false;
	var row_fill_color = make_color_rgb(20, 20, 20);
	var row_outline_color = make_color_rgb(60, 60, 60);
	var row_text_color = c_white;

	if ((row_hovered
	&& using_mouse
	&& !open_dropdown)
	|| (row_selected
	&& !using_mouse
	&& !open_dropdown))
	{
		if (menu_delay == 0 && menu_joystick_delay == 0)
		{
			menu = menu_index;
		}

		row_focused = true;
		row_fill_color = make_color_rgb(24, 88, 94);
		row_outline_color = c_white;
		can_navigate_settings_sidebar = false;
	}

	if (row_focused)
	{
		draw_set_alpha(using_mouse ? 0.9 : scr_wave(0.15, 0.45, 1));
		draw_roundrect_color_ext(row_left - 2, row_top - 2, row_right + 2, row_bottom + 2, 18, 18, c_white, c_white, false);
		draw_set_alpha(1);
	}

	draw_roundrect_color_ext(row_left, row_top, row_right, row_bottom, 16, 16, row_fill_color, row_fill_color, false);

	var display_text = string(string_text) + ": " + string(value_text);
	var text_scale = global.default_text_size * 0.78;
	var clipped_text = scr_debug_ellipsize_text(display_text, row_width - 32, text_scale);

	draw_set_halign(fa_left);
	draw_set_valign(fa_middle);
	scr_draw_text_outlined(row_left + 14, row_top + (row_height * 0.5), clipped_text, text_scale, c_black, row_text_color, 1);

	if (row_focused)
	{
		if (can_move_cursor_position)
		&& (variable_instance_exists(self, "menu_cursor_y_position"))
		&& (variable_instance_exists(self, "menu_y_offset"))
		{
			menu_cursor_y_position = y_position - menu_y_offset;
		}

		draw_sprite_ext(spr_menu_cursor, scr_menu_cursor_frame(), row_left - 20, row_top + (row_height * 0.5), 1, 1, 0, c_white, 1);
		draw_sprite_ext(spr_menu_cursor, scr_menu_cursor_frame(), row_right + 20, row_top + (row_height * 0.5), 1, 1, 180, c_white, 1);
		global.option_default = -1;

		if (option_description != "")
		{
			global.option_description = option_description;
		}
		else
		{
			global.option_description = display_text;
		}
	}
}

function scr_draw_settings_overlay_title(x_position, y_position, title_text, max_width = -1)
{
	var title_scale = global.default_text_size * 1.1;
	var padding_x = 26;
	var padding_y = 14;
	var title_width = (string_width(string(title_text)) * title_scale) + (padding_x * 2);
	var title_max_width = (max_width > 0)
		? max_width
		: min(display_get_gui_width() - 440, 620);
	var panel_width = clamp(title_width, 320, max(320, title_max_width));
	var text_height = max(18, string_height("W") * title_scale);
	var panel_height = text_height + (padding_y * 2);
	var panel_left = x_position - (panel_width * 0.5);
	var panel_right = x_position + (panel_width * 0.5);
	var panel_top = y_position - (panel_height * 0.5);
	var panel_bottom = y_position + (panel_height * 0.5);

	draw_roundrect_glossy_color_ext(panel_left, panel_top, panel_right, panel_bottom, 18, 18, c_black, c_black, false, 1);

	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	scr_draw_text_outlined(x_position, y_position, string(title_text), title_scale, c_menu_outline, c_menu_fill, 1);
}


/// Temporary menu icons have a text-only fallback in published builds.
function optional_menu_icon(icon_sprite)
{
	return icon_sprite;
}
