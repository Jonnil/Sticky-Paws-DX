/// Local settings only. Detection state belongs to the calling instance.
function scr_fps_warning_settings()
{
	if (!variable_global_exists("fps_warning_settings"))
		global.fps_warning_settings = {enabled:false, metric:0, game_target:1, processing_target:3, delay:2};
	return global.fps_warning_settings;
}

function scr_fps_warning_targets()
{
	return [30, 60, 100, 120, 144, 240, 600];
}

function scr_fps_warning_delays()
{
	return [0, 0.1, 0.25, 0.5, 1];
}

function scr_fps_warning_read_open_ini()
{
	var settings = scr_fps_warning_settings();
	settings.enabled = scr_menu_read_setting_enum("fps_warning_enabled", 1, 0) == 1;
	settings.metric = scr_menu_read_setting_enum("fps_warning_metric", 2, 0);
	var old_target = scr_menu_read_setting_enum("fps_warning_target", 6, 1);
	settings.game_target = scr_menu_read_setting_enum("fps_warning_game_target", 6, settings.metric == 0 ? old_target : 1);
	settings.processing_target = scr_menu_read_setting_enum("fps_warning_processing_target", 6, settings.metric == 1 ? old_target : 3);
	settings.delay = scr_menu_read_setting_enum("fps_warning_delay", 4, 2);
}

function scr_fps_warning_write_open_ini()
{
	var settings = scr_fps_warning_settings();
	ini_write_real("config", "fps_warning_enabled", settings.enabled);
	ini_write_real("config", "fps_warning_metric", settings.metric);
	ini_write_real("config", "fps_warning_game_target", settings.game_target);
	ini_write_real("config", "fps_warning_processing_target", settings.processing_target);
	// Older builds fall back to Game FPS when they encounter Both.
	ini_write_real("config", "fps_warning_target", settings.metric == 1 ? settings.processing_target : settings.game_target);
	ini_write_real("config", "fps_warning_delay", settings.delay);
}

/// Keep this struct between calls. Ordinary var locals cannot remember earlier frames.
function scr_fps_watch_create()
{
	return {active:false, elapsed:0, minimum:0, triggered:false, recovered:false};
}

/// Call once per Step with elapsed seconds. No files, globals or network calls.
function scr_fps_watch_update(state, sample, target, seconds, duration)
{
	state.triggered = false;
	state.recovered = false;
	if (!is_numeric(sample) || is_bool(sample) || is_nan(sample) || is_infinity(sample)
	|| sample <= 0 || !is_numeric(seconds) || is_bool(seconds) || is_nan(seconds) || is_infinity(seconds) || seconds < 0
	|| !is_numeric(target) || is_bool(target) || is_nan(target) || is_infinity(target) || target <= 0
	|| !is_numeric(duration) || is_bool(duration) || is_nan(duration) || is_infinity(duration) || duration < 0)
	{
		state.active = false; state.elapsed = 0; state.minimum = 0;
		return state;
	}
	if (sample < target)
	{
		state.minimum = state.elapsed == 0 ? sample : min(state.minimum, sample);
		state.elapsed += seconds;
		if (!state.active && state.elapsed >= max(0, duration))
		{
			state.active = true;
			state.triggered = true;
		}
	}
	else
	{
		state.recovered = state.active;
		state.active = false; state.elapsed = 0; state.minimum = 0;
	}
	return state;
}

function scr_fps_warning_step()
{
	var settings = scr_fps_warning_settings();
	var settings_key = string(settings.enabled) + ":" + string(settings.metric) + ":" + string(settings.game_target) + ":" + string(settings.processing_target) + ":" + string(settings.delay);
	if (!variable_instance_exists(self, "fps_warning_state") || fps_warning_settings_key != settings_key)
	{
		fps_warning_state = {game:scr_fps_watch_create(), processing:scr_fps_watch_create()};
		fps_warning_settings_key = settings_key;
	}
	if (!settings.enabled) return;
	var targets = scr_fps_warning_targets();
	var delays = scr_fps_warning_delays();
	var seconds = delta_time * 0.000001;
	scr_fps_watch_update(fps_warning_state.game, fps, targets[settings.game_target], seconds, delays[settings.delay]);
	scr_fps_watch_update(fps_warning_state.processing, fps_real, targets[settings.processing_target], seconds, delays[settings.delay]);
}

/// Fixed cells keep proportional digits and the decimal point from moving the UI.
function scr_fps_warning_number(xx, yy, text, cells, cell_width, scale, color)
{
	var count = string_length(text);
	for (var index = 1; index <= count; index++)
	{
		var character = string_char_at(text, index);
		var cell = cells - count + index - 1;
		scr_draw_text_outlined(xx + (cell + 0.5) * cell_width * scale, yy, character, scale, c_black, color, 1);
	}
}

function scr_fps_warning_value(sample)
{
	if (!is_numeric(sample) || is_bool(sample) || is_nan(sample) || is_infinity(sample) || sample <= 0) return "--";
	if (sample >= 99999.95) return "99999+";
	return string_format(sample, 0, 1);
}

/// Draw separately from F3, including in Capture Mode when deliberately enabled.
function scr_fps_warning_draw(canvas_width = display_get_gui_width(), canvas_height = display_get_gui_height(), avoid_menu_footer = true)
{
	var settings = scr_fps_warning_settings();
	if (!settings.enabled || !variable_instance_exists(self, "fps_warning_state")) return;
	var targets = scr_fps_warning_targets();
	var game_low = fps_warning_state.game.active && fps > 0 && fps < targets[settings.game_target];
	var processing_low = fps_warning_state.processing.active && fps_real > 0 && fps_real < targets[settings.processing_target];
	if (!(settings.metric != 1 && game_low) && !(settings.metric != 0 && processing_low)) return;
	var old_font = draw_get_font();
	var old_halign = draw_get_halign();
	var old_valign = draw_get_valign();
	var old_color = draw_get_color();
	var old_alpha = draw_get_alpha();
	scr_set_font();
	draw_set_halign(fa_left); draw_set_valign(fa_top);
	var font = draw_get_font();
	// Live sample values never enter this key or any layout measurement.
	var layout_key = string(font) + ":" + string(canvas_width) + ":" + string(settings.metric);
	if (!variable_instance_exists(self, "fps_warning_layout") || fps_warning_layout.key != layout_key)
	{
		var cell_width = 0;
		var characters = "0123456789.+-";
		for (var index = 1; index <= string_length(characters); index++)
			cell_width = max(cell_width, string_width(string_char_at(characters, index)));
		var value_x = string_width("Processing FPS") + 24;
		var slash_x = value_x + 7 * cell_width + 12;
		var target_x = slash_x + string_width(" / ") + 12;
		var status_x = target_x + 3 * cell_width + 24;
		var width = status_x + string_width("LOW");
		var scale = min(0.75, max(0.01, (canvas_width - 48) / max(1, width)));
		fps_warning_layout = {key:layout_key, cell:cell_width, value_x:value_x, slash_x:slash_x,
			target_x:target_x, status_x:status_x, width:width * scale, scale:scale,
			row_height:string_height("Processing FPS") + 8};
	}
	var layout = fps_warning_layout;
	var scale = layout.scale;
	var width = layout.width;
	var row_count = settings.metric == 2 ? 2 : 1;
	var height = (row_count * layout.row_height - 8) * scale;
	var xx = canvas_width - width - 24;
	var bottom = canvas_height - 24;
	var menu_owner = scr_debug_get_settings_overlay_target();
	if (avoid_menu_footer && instance_exists(menu_owner) && variable_instance_exists(menu_owner, "debug_warning_bottom"))
		bottom = min(bottom, menu_owner.debug_warning_bottom - 8);
	var yy = max(8, bottom - height);
	draw_set_alpha(0.9); draw_set_color(c_black);
	draw_rectangle(xx - 8, yy - 6, xx + width + 8, yy + height + 6, false);
	draw_set_alpha(1);
	for (var row = 0; row < row_count; row++)
	{
		var processing = settings.metric == 1 || (settings.metric == 2 && row == 1);
		var low = processing ? processing_low : game_low;
		var color = low ? c_yellow : c_white;
		var row_y = yy + row * layout.row_height * scale;
		var label = processing ? "Processing FPS" : "Game FPS";
		var sample = processing ? fps_real : fps;
		var target = targets[processing ? settings.processing_target : settings.game_target];
		draw_set_halign(fa_left);
		scr_draw_text_outlined(xx, row_y, label, scale, c_black, color, 1);
		scr_draw_text_outlined(xx + layout.slash_x * scale, row_y, " / ", scale, c_black, color, 1);
		if (low) scr_draw_text_outlined(xx + layout.status_x * scale, row_y, "LOW", scale, c_black, color, 1);
		draw_set_halign(fa_center);
		scr_fps_warning_number(xx + layout.value_x * scale, row_y, scr_fps_warning_value(sample), 7, layout.cell, scale, color);
		scr_fps_warning_number(xx + layout.target_x * scale, row_y, string(target), 3, layout.cell, scale, color);
	}
	draw_set_font(old_font); draw_set_halign(old_halign); draw_set_valign(old_valign);
	draw_set_color(old_color); draw_set_alpha(old_alpha);
}

function scr_option_fps_warning()
{
	var settings = scr_fps_warning_settings();
	draw_set_halign(fa_left); draw_set_valign(fa_middle);
	var rows = ["fps_warning_back", "fps_warning_enabled", "fps_warning_metric"];
	if (settings.metric != 1) array_push(rows, "fps_warning_game_target");
	if (settings.metric != 0) array_push(rows, "fps_warning_processing_target");
	array_push(rows, "fps_warning_delay");
	var input_available = !can_navigate_settings_sidebar && can_navigate && !input_key && !scr_block_menu_input_for_network_request();
	if (input_available && open_dropdown && menu_delay == 0 && menu_joystick_delay == 0 && (key_up || key_down))
	{
		var field = string_replace(menu, "fps_warning_", "");
		if (field == "metric" || field == "game_target" || field == "processing_target" || field == "delay")
		{
			var current = variable_struct_get(settings, field);
			var maximum = field == "metric" ? 2 : (field == "delay" ? 4 : 6);
			menu_dropdown_variable_to_change(current, clamp(current + (key_down ? 1 : -1), 0, maximum));
			menu_delay = 3;
		}
	}
	if (input_available && !open_dropdown && menu_delay == 0 && menu_joystick_delay == 0 && (key_up || key_down))
	{
		for (var index = 0; index < array_length(rows); index++)
			if (menu == rows[index])
			{
				menu = rows[(index + (key_down ? 1 : -1) + array_length(rows)) mod array_length(rows)];
				menu_delay = 3;
				break;
			}
	}
	if (draw_menu_button(420, 64, "Back", "fps_warning_back", ""))
	{
		menu = "fps_warning_menu"; menu_y_offset = 0; menu_y_offset_real = 0; menu_delay = 3;
		return;
	}
	settings.enabled = draw_menu_checkmark(380, 112, "Low FPS Warning", "fps_warning_enabled", settings.enabled, false,
		"Shows a warning only below the target. Included in screenshots and Capture Mode.");
	draw_menu_dropdown(380, 192, "Display", "fps_warning_metric", settings.metric, "Game FPS", "Processing FPS", "Both", "", "", "", "", "", "", "", "", false, 0);
	var target_y = 272;
	if (settings.metric != 1)
	{
		draw_menu_dropdown(380, target_y, "Game FPS Target", "fps_warning_game_target", settings.game_target, "30", "60", "100", "120", "144", "240", "600", "", "", "", "", false, 1);
		target_y += 80;
	}
	if (settings.metric != 0)
	{
		draw_menu_dropdown(380, target_y, "Processing FPS Target", "fps_warning_processing_target", settings.processing_target, "30", "60", "100", "120", "144", "240", "600", "", "", "", "", false, 3);
		target_y += 80;
	}
	draw_menu_dropdown(380, target_y, "Delay", "fps_warning_delay", settings.delay, "Immediate", "0.1 seconds", "0.25 seconds", "0.5 seconds", "1 second", "", "", "", "", "", "", false, 2);
	if (menu == "fps_warning_metric") global.option_description = "Both shows both readings when either stays low. Works independently of Debug Screen.";
	if (menu == "fps_warning_game_target") global.option_description = "Game FPS follows the game speed. A target above the game speed will usually keep the warning visible.";
	if (menu == "fps_warning_processing_target") global.option_description = "Processing FPS measures processing capacity. A target of 120 does not change the game's speed.";
	if (menu == "fps_warning_delay") global.option_description = "The reported FPS must stay below the target for this long. The warning clears when it recovers.";
}
