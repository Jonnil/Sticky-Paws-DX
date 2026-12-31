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
scr_playtest_observation_draw();


if (global.local_players_experiment && local_player_overlay)
{
	var saved_halign = draw_get_halign();
	var saved_valign = draw_get_valign();
	var saved_color = draw_get_color();
	var saved_alpha = draw_get_alpha();
	var saved_font = draw_get_font();
	var gui_width = display_get_gui_width();
	var gui_height = display_get_gui_height();
	var line_height = min(24, (gui_height - 24) / (global.max_players + 4));
	var router = variable_global_exists("local_player_router") ? global.local_player_router : undefined;
	/* Keep diagnostic text inside narrow GUI layouts without wrapping over seats. */
	var fit_width = max(0, min(gui_width - 48, 852));
	var fit_line = function(_line, width)
	{
		if (string_width(_line) <= width) return _line;
		if (string_width("...") > width) return "";
		while (string_length(_line) > 0 && string_width(_line + "...") > width)
		{
			_line = string_copy(_line, 1, string_length(_line) - 1);
		}
		return _line + "...";
	};
	var family = is_undefined(router) ? -1 : router.family;
	var ignored = "";
	var unassigned = "";
	var rejected = "";
	for (var port = 0; port < 12; port++)
	{
		if (!scr_device_is_connected(port))
		{
			if (scr_device_native_enabled() && scr_device_is_reported(port))
			{
				var reason = scr_device_reported_reason(port);
				rejected += (rejected == "" ? "" : "; ") + string(port) + (reason == "" ? "" : ": " + reason);
			}
			continue;
		}
		var in_family = family == 2 || (family == 0 && port < 4) || (family == 1 && port >= 4);
		if (!in_family)
		{
			ignored += (ignored == "" ? "" : ", ") + string(port);
			continue;
		}
		var assigned = false;
		for (var p = 1; p <= global.max_players; p++)
		{
			if (router.ports[p] == port) assigned = true;
		}
		if (!assigned) unassigned += (unassigned == "" ? "" : ", ") + string(port);
	}

	draw_set_font(-1);
	draw_set_alpha(0.85);
	draw_set_color(c_black);
	draw_rectangle(12, 12, min(gui_width - 12, 900), min(gui_height - 12, 20 + line_height * (global.max_players + 4)), false);
	draw_set_alpha(1);
	draw_set_color(c_white);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
	draw_text(24, 16, fit_line("Local players | F8 to close | Instances: " + string(instance_number(obj_player)), fit_width));
	draw_text(24, 16 + line_height, fit_line("Selected: " + (family == 0 ? "XInput" : (family == 1 ? "DirectInput" : (family == 2 ? "GameInput" : "none"))) + " | Ignored other ports: " + (ignored == "" ? "none" : ignored), fit_width));
	for (var p = 1; p <= global.max_players; p++)
	{
		var port = is_undefined(router) ? -1 : router.ports[p];
		var detail = "no controller assigned";
		if (port >= 0 && port < 12)
		{
			if (!scr_device_is_connected(port)) detail = "port " + string(port) + " reserved, disconnected";
			else if (router.waiting[p]) detail = "port " + string(port) + " reserved, release Start";
			else if (!router.live[p]) detail = "port " + string(port) + " reserved, release and tap Start";
			else detail = "port " + string(port) + " | " + string_copy(scr_device_get_description(port), 1, 36)
				+ " | last: " + local_player_last_button[port];
		}
		draw_text(24, 16 + line_height * (p + 1), fit_line("P" + string(p) + (global.player_can_play[p] ? " joined  " : " not joined  ") + detail, fit_width));
	}
	draw_text(24, 16 + line_height * (global.max_players + 2), fit_line("Unassigned selected-family ports: " + (unassigned == "" ? "none" : unassigned), fit_width));
	var footer = window_has_focus() ? "Ports are not physical device identities." : "Window unfocused: controller state may be stale.";
	if (rejected != "") footer = "Unavailable ports: " + rejected;
	draw_text(24, 16 + line_height * (global.max_players + 3), fit_line(footer, fit_width));
	draw_set_halign(saved_halign);
	draw_set_valign(saved_valign);
	draw_set_color(saved_color);
	draw_set_alpha(saved_alpha);
	draw_set_font(saved_font);
}
