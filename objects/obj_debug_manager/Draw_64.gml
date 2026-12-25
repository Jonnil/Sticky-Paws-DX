/// @description obj_debug_manager Draw GUI Event
global.texture_filtering.draw();

if (!scr_capture_mode_is_active())
{
	scr_debug_reset_visibility_draw_cache();

	/* Draw FPS info if enabled */
	scr_debug_draw_fps();

	/* Draw overall instance count info if enabled */
	scr_debug_draw_instance_count();

	/* Draw any extra curated ALWAYS-mode debug widgets when the main overlay is closed */
	scr_debug_draw_always_registry_widgets();

	/* Draw detailed (all) instance count info if enabled */
	scr_debug_draw_all_instance_count();

	/* Keep ALWAYS-mode settings debug text inside the compact overlay even when the main debug screen is off */
	if (!global.debug_screen
	&& scr_debug_should_use_compact_overlay())
	{
		scr_debug_draw_compact_overlay();
	}

	/* Process the rest of the debug screen. Like telemetry, mouse toggles, extra debug text, etc. */
	scr_debug_draw_debug_logic();
}

scr_fps_warning_draw();


if (global.local_players_experiment && local_player_overlay)
{
	var saved_halign = draw_get_halign();
	var saved_valign = draw_get_valign();
	var saved_color = draw_get_color();
	var saved_alpha = draw_get_alpha();
	var saved_font = draw_get_font();
	draw_set_font(-1);
	draw_set_alpha(0.85);
	draw_set_color(c_black);
	draw_rectangle(12, 12, min(display_get_gui_width() - 12, 720), 48 + 24 * global.max_players, false);
	draw_set_alpha(1);
	draw_set_color(c_white);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
	draw_text(24, 20, "Local players | DirectInput | F8 to close | Instances: " + string(instance_number(obj_player)));
	for (var p = 1; p <= global.max_players; p++)
	{
		var port = global.player_slot[p];
		var detail = "unassigned / waiting";
		if (port >= 4 && port < 12)
		{
			detail = "port " + string(port) + " | " + gamepad_get_description(port)
				+ " | " + local_player_last_button[port];
		}
		draw_text(24, 24 + 24 * p, "P" + string(p) + (global.player_can_play[p] ? " joined  " : " not joined  ") + detail);
	}
	draw_set_halign(saved_halign);
	draw_set_valign(saved_valign);
	draw_set_color(saved_color);
	draw_set_alpha(saved_alpha);
	draw_set_font(saved_font);
}
