function scr_draw_name_box(what_string, box_color, white_rectangle_alpha, xx, yy, box_menu = "not_box_menu", box_half_width = 150, box_half_height = 16)
{
	var mouse_get_x = device_mouse_x_to_gui(0);
	var mouse_get_y = device_mouse_y_to_gui(0);

	#region /* Box where name is written on */
	draw_rectangle_color(xx - box_half_width, yy - box_half_height, xx + box_half_width, yy + box_half_height, box_color, box_color, box_color, box_color, false); /* Rectangle where text is written on */
	draw_set_alpha(white_rectangle_alpha);
	draw_rectangle_color(xx - box_half_width, yy - box_half_height, xx + box_half_width, yy + box_half_height, c_white, c_white, c_white, c_white, false); /* White transparent rectangle where text is written on */
	if (point_in_rectangle(mouse_get_x, mouse_get_y, xx - box_half_width, yy - box_half_height, xx + box_half_width, yy + box_half_height) && global.controls_used_for_navigation == "mouse"
	|| menu == box_menu)
	{
		draw_set_alpha(0.5);
		draw_rectangle_color(xx - box_half_width, yy - box_half_height, xx + box_half_width, yy + box_half_height, c_white, c_white, c_white, c_white, false); /* White transparent rectangle highlight when hovering mouse over box */
		var cursor_scale = min(1, box_half_height / 16);
		draw_sprite_ext(spr_menu_cursor, scr_menu_cursor_frame(), xx - box_half_width - 16 * cursor_scale, yy, cursor_scale, cursor_scale, 0, c_white, 1);
		draw_sprite_ext(spr_menu_cursor, scr_menu_cursor_frame(), xx + box_half_width + 16 * cursor_scale, yy, cursor_scale, cursor_scale, 180, c_white, 1);
		if (box_menu != "not_box_menu")
		{
			menu = box_menu;
		}
	}
	draw_set_alpha(1);
	draw_rectangle_color(xx - box_half_width, yy - box_half_height, xx + box_half_width, yy + box_half_height, c_black, c_black, c_black, c_black, true); /* Black outline */
	#endregion /* Box where name is written on END */

	#region /* Draw the inputed text */
	draw_set_halign(fa_middle);
	draw_set_valign(fa_middle);
	scr_draw_text_outlined(xx, yy, string(what_string), min(global.default_text_size, max(0, 2 * box_half_width - 8) / max(1, string_width(string(what_string))), box_half_height < 16 ? max(0, 2 * box_half_height - 2) / max(1, string_height(string(what_string))) : global.default_text_size), c_white, c_black, 1);
	#endregion /* Draw the inputed text END */

}
