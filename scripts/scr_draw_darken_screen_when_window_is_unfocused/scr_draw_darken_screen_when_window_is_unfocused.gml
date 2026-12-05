/* Only targets with a supported desktop window-focus API expose these options. */
function scr_window_focus_options_available()
{
	return os_type == os_windows || os_type == os_macosx;
}

/* A refocusing click belongs to the window, not a setting underneath it. */
function scr_window_focus_update_input()
{
	if (!scr_window_focus_options_available()) return;
	var focused = window_has_focus();
	var was_focused = variable_global_exists("settings_window_was_focused") ? global.settings_window_was_focused : focused;
	var focus_click = mouse_check_button(mb_left) || mouse_check_button_pressed(mb_left) || mouse_check_button_released(mb_left);
	if (focused && !was_focused && focus_click) global.focus_restore_input_blocked = true;
	if (global.focus_restore_input_blocked)
	{
		if (focus_click)
		{
			/* Keep the release blocked too. Clearing a held mouse state alone loses that edge. */
			with (all)
			{
				if (variable_instance_exists(self, "menu_delay")) menu_delay = max(3, menu_delay);
				if (variable_instance_exists(self, "menu_joystick_delay")) menu_joystick_delay = max(3, menu_joystick_delay);
			}
		}
		else global.focus_restore_input_blocked = false;
	}
	global.settings_window_was_focused = focused;
}

function scr_draw_darken_screen_when_window_is_unfocused()
{
	if (!scr_window_focus_options_available() || window_has_focus() || scr_capture_mode_is_active()) return;
	if (debug_target == obj_pause && hide_menu_for_clean_screenshots) return;
	var gui_width = display_get_gui_width();
	var gui_height = display_get_gui_height();
	var previous_alpha = draw_get_alpha();
	var previous_halign = draw_get_halign();
	var previous_valign = draw_get_valign();
	draw_set_alpha(clamp(global.unfocused_screen_dimming, 0, 1));
	draw_rectangle_color(0, 0, gui_width, gui_height, c_black, c_black, c_black, c_black, false);
	if (global.show_focus_prompt)
	{
		var prompt_alpha = scr_wave(0.5, 1, 1);
		var focus_text = l10n_text("Click to Focus");
		var text_scale = global.default_text_size;
		var half_width = gui_width * 0.5;
		var half_height = gui_height * 0.5;
		var padding_x = 18;
		var padding_y = 12;
		var half_text_width = string_width(focus_text) * text_scale * 0.5 + 2;
		var half_text_height = string_height(focus_text) * text_scale * 0.5 + 2;
		draw_roundrect_glossy_color_ext(half_width - half_text_width - padding_x, half_height - half_text_height - padding_y,
			half_width + half_text_width + padding_x, half_height + half_text_height + padding_y,
			12, 12, c_black, c_black, false, prompt_alpha);
		draw_set_halign(fa_center);
		draw_set_valign(fa_middle);
		scr_draw_text_outlined(half_width, half_height, focus_text, text_scale, c_black, c_white, prompt_alpha);
	}
	draw_set_alpha(previous_alpha);
	draw_set_halign(previous_halign);
	draw_set_valign(previous_valign);
}
