///////////////////////////////////////////////////////////////
// Debug Toggle
///////////////////////////////////////////////////////////////

enum DEBUG_VISIBILITY_MODE
{
	OFF = 0,
	IN_OVERLAY = 1,
	ALWAYS = 2
}

enum CAPTURE_MODE_PRESET
{
	OFF = 0,
	PC = 1,
	SWITCH_HANDHELD = 2
}

enum CAPTURE_MODE_WINDOW_STAGE
{
	RESIZE = 0,
	POSITION = 1
}

/// @function scr_debug_should_show_public_debug_controls()
/* Returns whether public debug controls should be visible in normal PC-facing menus. */
function scr_debug_should_show_public_debug_controls()
{
	return global.enable_option_for_pc
		|| (GM_build_type == "run");
}

/// @function scr_debug_is_hidden_debug_tab_visible()
/* Returns whether the hidden Debug tab should be visible in Options for the current session. */
function scr_debug_is_hidden_debug_tab_visible()
{
	return global.debug_menu_unlocked;
}

///////////////////////////////////////////////////////////////
// Capture Mode
///////////////////////////////////////////////////////////////

/// @function scr_capture_mode_initialize()
/* Ensures session-only Capture Mode state exists before any menu, draw, or config helper uses it. */
function scr_capture_mode_initialize()
{
	if (!variable_global_exists("capture_mode"))
	{
		global.capture_mode = CAPTURE_MODE_PRESET.OFF;
	}

	if (!variable_global_exists("capture_mode_snapshot"))
	{
		global.capture_mode_snapshot = undefined;
	}

	if (!variable_global_exists("capture_mode_tutorial_signs_visible"))
	{
		/* Session-only pending/live preference. Each game session and each restored
		   Capture Mode session starts with the recommended Hidden value. */
		global.capture_mode_tutorial_signs_visible = false;
	}

	if (!variable_global_exists("capture_mode_audio_refresh_pending"))
	{
		global.capture_mode_audio_refresh_pending = false;
	}

	if (!variable_global_exists("capture_mode_audio_resume_pending"))
	{
		global.capture_mode_audio_resume_pending = false;
	}

	if (!variable_global_exists("capture_mode_window_transition"))
	{
		global.capture_mode_window_transition = undefined;
	}
}

/// @function scr_capture_mode_is_active()
/* Returns true while either Capture Mode preset is applying temporary overrides. */
function scr_capture_mode_is_active()
{
	scr_capture_mode_initialize();
	return global.capture_mode != CAPTURE_MODE_PRESET.OFF
		&& is_struct(global.capture_mode_snapshot);
}

/// @function scr_capture_mode_get_tutorial_signs_visible()
/* Returns the pending preference while Capture Mode is off and its live override while active. */
function scr_capture_mode_get_tutorial_signs_visible()
{
	scr_capture_mode_initialize();
	return global.capture_mode_tutorial_signs_visible;
}

/// @function scr_capture_mode_set_tutorial_signs_visible(tutorial_signs_visible)
/* Updates the session-only Capture preference. While inactive, this deliberately
   leaves the player's normal tutorial-sign setting untouched. The Capture page
   and ordinary Game Options both use this setter while Capture Mode is active.
   Future settings duplicated across those menus should follow the same pattern. */
function scr_capture_mode_set_tutorial_signs_visible(tutorial_signs_visible)
{
	scr_capture_mode_initialize();
	global.capture_mode_tutorial_signs_visible = (tutorial_signs_visible != 0);

	if (scr_capture_mode_is_active())
	{
		global.show_tutorial_signs = global.capture_mode_tutorial_signs_visible;
	}

	return global.capture_mode_tutorial_signs_visible;
}

/// @function scr_capture_mode_owns_window()
/* Keeps competing resolution/fullscreen controls locked through asynchronous restore. */
function scr_capture_mode_owns_window()
{
	scr_capture_mode_initialize();
	return scr_capture_mode_is_active()
		|| is_struct(global.capture_mode_window_transition);
}

/// @function scr_capture_mode_get_name(capture_mode)
/* Returns the user-facing name of a Capture Mode preset. */
function scr_capture_mode_get_name(capture_mode = -1)
{
	scr_capture_mode_initialize();

	if (capture_mode < 0)
	{
		capture_mode = global.capture_mode;
	}

	switch (capture_mode)
	{
		case CAPTURE_MODE_PRESET.PC:
			return l10n_text("Desktop (1080p)");

		case CAPTURE_MODE_PRESET.SWITCH_HANDHELD:
			return l10n_text("Handheld (720p)");
	}

	return l10n_text("Off");
}

/// @function scr_capture_mode_draw_settings_info_panel(line_specs, preferred_left, panel_top, panel_bottom_limit)
/* Draws a Capture Mode information panel entirely to the right of the normal
   settings controls. Text wraps and scales down when the output is 1280 x 720. */
function scr_capture_mode_draw_settings_info_panel(line_specs, preferred_left = 1020, panel_top = 32, panel_bottom_limit = -1)
{
	var gui_width = max(1, display_get_gui_width());
	var gui_height = max(1, display_get_gui_height());
	var panel_margin = 20;
	var panel_padding = 18;
	var minimum_panel_width = 220;
	var panel_right = gui_width - panel_margin;
	var panel_left = min(preferred_left, panel_right - minimum_panel_width);
	panel_left = max(390, panel_left);

	if (panel_left >= panel_right)
	{
		return undefined;
	}

	if (panel_bottom_limit < 0)
	{
		panel_bottom_limit = gui_height - panel_margin;
	}
	panel_bottom_limit = clamp(panel_bottom_limit, panel_top + 1, gui_height - panel_margin);

	var inner_width = max(1, panel_right - panel_left - (panel_padding * 2));
	var maximum_content_height = max(1, panel_bottom_limit - panel_top - (panel_padding * 2));
	var base_text_scale = global.default_text_size * 0.62;
	var minimum_text_scale = global.default_text_size * 0.38;
	var measured_lines = [];
	var measured_height = 0;

	/* Re-measure at a slightly smaller size until every wrapped line fits vertically. */
	for (var scale_attempt = 0; scale_attempt < 8; scale_attempt++)
	{
		measured_lines = [];
		measured_height = 0;

		for (var spec_index = 0; spec_index < array_length(line_specs); spec_index++)
		{
			var line_spec = line_specs[spec_index];
			var line_scale = base_text_scale * line_spec.relative_scale;
			var line_metrics = scr_get_wrapped_text_metrics(line_spec.text, inner_width, 0, line_scale);
			array_push(measured_lines, line_metrics);
			measured_height += line_metrics.text_height;

			if (spec_index < array_length(line_specs) - 1)
			{
				measured_height += max(3, round(line_spec.gap_after * base_text_scale));
			}
		}

		if (measured_height <= maximum_content_height
		|| base_text_scale <= minimum_text_scale)
		{
			break;
		}

		base_text_scale = max(minimum_text_scale, base_text_scale * 0.88);
	}

	var panel_bottom = min(panel_bottom_limit, panel_top + (panel_padding * 2) + measured_height);
	draw_set_alpha(0.72);
	draw_roundrect_color_ext(panel_left, panel_top, panel_right, panel_bottom, 16, 16, c_black, c_black, false);
	draw_set_alpha(1);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);

	var text_x = panel_left + panel_padding;
	var text_y = panel_top + panel_padding;

	for (var draw_spec_index = 0; draw_spec_index < array_length(line_specs); draw_spec_index++)
	{
		var draw_spec = line_specs[draw_spec_index];
		var draw_metrics = measured_lines[draw_spec_index];
		var draw_scale = base_text_scale * draw_spec.relative_scale;

		for (var wrapped_index = 0; wrapped_index < draw_metrics.line_count; wrapped_index++)
		{
			var wrapped_line = string(draw_metrics.lines[wrapped_index]);
			if (wrapped_line != "")
			{
				scr_draw_text_outlined(
					text_x,
					text_y + (wrapped_index * (draw_metrics.line_box_height + draw_metrics.line_gap)),
					wrapped_line,
					draw_scale,
					c_black,
					draw_spec.color,
					1
				);
			}
		}

		text_y += draw_metrics.text_height;
		if (draw_spec_index < array_length(line_specs) - 1)
		{
			text_y += max(3, round(draw_spec.gap_after * base_text_scale));
		}
	}

	return {
		left: panel_left,
		top: panel_top,
		right: panel_right,
		bottom: panel_bottom,
		text_scale: base_text_scale
	};
}

/// @function scr_capture_mode_apply_audio_overrides()
/* Applies the one trailer-safe audio mix. Music and musical jingles are silent;
   gameplay sound effects remain clearly audible at the game's safe default level. */
function scr_capture_mode_apply_audio_overrides()
{
	var capture_gameplay_volume = 0.7;
	global.volume_main = capture_gameplay_volume;
	global.volume_music = 0;
	global.volume_melody = 0;
	global.volume_sound = capture_gameplay_volume;
	global.volume_ambient = capture_gameplay_volume;
	global.volume_footstep = capture_gameplay_volume;
	global.volume_voice = capture_gameplay_volume;
}

/// @function scr_capture_mode_take_snapshot()
/* Captures every setting that Capture Mode changes, plus the exact desktop window state. */
function scr_capture_mode_take_snapshot()
{
	var chosen_controller_snapshot = array_create(global.max_players + 1, 0);

	for (var i = 1; i <= global.max_players; i++)
	{
		chosen_controller_snapshot[i] = global.chosen_controller_used[i];
	}

	var fullscreen_snapshot = window_get_fullscreen();
	var window_width_snapshot = window_get_width();
	var window_height_snapshot = window_get_height();
	var window_x_snapshot = global.enable_option_for_pc ? window_get_x() : 0;
	var window_y_snapshot = global.enable_option_for_pc ? window_get_y() : 0;

	global.capture_mode_snapshot =
	{
		automatically_pause_when_window_is_unfocused: global.automatically_pause_when_window_is_unfocused,
		show_timer: global.show_timer,
		show_defeats_counter: global.show_defeats_counter,
		show_tutorial_signs: global.show_tutorial_signs,
		show_new_items_notification: global.show_new_items_notification,
		hud_hide_time: global.hud_hide_time,
		assist_guiding_arrows: global.assist_guiding_arrows,
		assist_normal_arrows: global.assist_normal_arrows,
		debug_screen: global.debug_screen,
		show_collision_mask: global.show_collision_mask,
		volume_main: global.volume_main,
		volume_music: global.volume_music,
		volume_melody: global.volume_melody,
		volume_sound: global.volume_sound,
		volume_ambient: global.volume_ambient,
		volume_footstep: global.volume_footstep,
		volume_voice: global.volume_voice,
		resolution_setting: global.resolution_setting,
		gui_scale_modifier: global.gui_scale_modifier,
		show_prompt_when_changing_to_gamepad: global.show_prompt_when_changing_to_gamepad,
		show_prompt_when_changing_to_keyboard_and_mouse: global.show_prompt_when_changing_to_keyboard_and_mouse,
		always_show_gamepad_buttons: global.always_show_gamepad_buttons,
		chosen_controller_used: chosen_controller_snapshot,
		fullscreen_mode: fullscreen_snapshot,
		window_width: window_width_snapshot,
		window_height: window_height_snapshot,
		window_x: window_x_snapshot,
		window_y: window_y_snapshot,
		/* Fullscreen hides the user's windowed rectangle. Capture it after the
		   documented fullscreen-to-windowed settling period, before resizing. */
		window_rectangle_pending: global.enable_option_for_pc && fullscreen_snapshot
	};
}

/// @function scr_capture_mode_refresh_music_gain()
/* Refreshes known persistent music, melody, and ambience after applying or restoring the Capture Mode mix. */
function scr_capture_mode_refresh_music_gain()
{
	var capture_muted = scr_capture_mode_is_active();
	if (room == rm_pause)
	{
		/* Persistent gameplay instances cannot be reached until the pause room closes. */
		global.capture_mode_audio_refresh_pending = true;
	}

	var music_gain = capture_muted ? 0 : global.volume_music * global.volume_main;
	var melody_gain = capture_muted ? 0 : global.volume_melody * global.volume_main;
	var ambience_gain = global.volume_ambient * global.volume_main;
	var invincible_music_active = false;

	for (var player_index = 0; player_index < instance_number(obj_player); player_index++)
	{
		var player_instance = instance_find(obj_player, player_index);
		var player_invincible = !capture_muted
			&& player_instance.invincible_timer >= 2
			&& player_instance.music_invincible != noone;

		if (player_instance.music_invincible != noone)
		{
			audio_sound_gain(player_instance.music_invincible, player_invincible ? music_gain : 0, 0);
		}

		if (variable_instance_exists(player_instance, "player_lose_melody")
		&& player_instance.player_lose_melody != noone)
		{
			audio_sound_gain(player_instance.player_lose_melody, melody_gain, 0);
		}

		invincible_music_active = invincible_music_active || player_invincible;
	}

	var boss_music_active = !capture_muted
		&& variable_global_exists("music_boss")
		&& global.music_boss != noone;
	var underwater_music_active = !capture_muted
		&& !boss_music_active
		&& !invincible_music_active
		&& variable_global_exists("underwater_music_active")
		&& global.underwater_music_active
		&& variable_global_exists("music_underwater")
		&& global.music_underwater != noone;
	var normal_music_gain = (!capture_muted && !boss_music_active && !underwater_music_active && !invincible_music_active) ? music_gain : 0;

	if (variable_global_exists("music")
	&& global.music != noone)
	{
		audio_sound_gain(global.music, normal_music_gain, 0);
	}

	if (variable_global_exists("music_underwater")
	&& global.music_underwater != noone)
	{
		audio_sound_gain(global.music_underwater, underwater_music_active ? music_gain : 0, 0);
	}

	if (variable_global_exists("music_boss")
	&& global.music_boss != noone)
	{
		audio_sound_gain(global.music_boss, (boss_music_active && !invincible_music_active) ? music_gain : 0, 0);
	}

	if (variable_global_exists("loading_music")
	&& global.loading_music != noone)
	{
		audio_sound_gain(global.loading_music, music_gain, 0);
	}

	if (variable_global_exists("level_clear_melody")
	&& global.level_clear_melody != noone)
	{
		audio_sound_gain(global.level_clear_melody, melody_gain, 0);
	}

	var underwater_ambience_active = variable_global_exists("underwater_music_active")
		&& global.underwater_music_active;
	if (variable_global_exists("ambience")
	&& global.ambience != noone)
	{
		audio_sound_gain(global.ambience, underwater_ambience_active ? 0 : ambience_gain, 0);
	}
	if (variable_global_exists("ambience_underwater")
	&& global.ambience_underwater != noone)
	{
		audio_sound_gain(global.ambience_underwater, underwater_ambience_active ? ambience_gain : 0, 0);
	}

	var title_instance = instance_find(obj_title, 0);
	if (title_instance != noone)
	{
		if (variable_instance_exists(title_instance, "title_music")
		&& title_instance.title_music != noone)
		{
			audio_sound_gain(title_instance.title_music, music_gain, 0);
		}

		if (variable_instance_exists(title_instance, "trailer_sound")
		&& title_instance.trailer_sound != noone)
		{
			audio_sound_gain(title_instance.trailer_sound, music_gain, 0);
		}
	}

	var level_editor_instance = instance_find(obj_leveleditor, 0);
	if (level_editor_instance != noone
	&& variable_instance_exists(level_editor_instance, "level_editing_music")
	&& level_editor_instance.level_editing_music != noone)
	{
		audio_sound_gain(level_editor_instance.level_editing_music, music_gain, 0);
	}

	for (var lose_index = 0; lose_index < instance_number(obj_player_lose); lose_index++)
	{
		var lose_instance = instance_find(obj_player_lose, lose_index);
		if (variable_instance_exists(lose_instance, "player_lose_melody")
		&& lose_instance.player_lose_melody != noone)
		{
			audio_sound_gain(lose_instance.player_lose_melody, melody_gain, 0);
		}
	}
}

/// @function scr_capture_mode_queue_window_transition(output_width, output_height, center_after_resize, output_x, output_y, fullscreen_after, requires_capture_mode)
/* Queues one bounded desktop resize. GameMaker requires ten Steps between
   fullscreen changes, resizing, and positioning/centering the window. */
function scr_capture_mode_queue_window_transition(output_width, output_height, center_after_resize, output_x = 0, output_y = 0, fullscreen_after = false, requires_capture_mode = true)
{
	scr_capture_mode_initialize();

	if (!global.enable_option_for_pc)
	{
		return false;
	}

	/* A rapid preset switch must not discard time still owed to an earlier
	   fullscreen exit or resize operation. The newest target replaces the old one. */
	var resize_wait_steps = 0;
	var fullscreen_exit_requested = false;
	if (is_struct(global.capture_mode_window_transition))
	{
		resize_wait_steps = global.capture_mode_window_transition.steps_remaining;
		fullscreen_exit_requested = global.capture_mode_window_transition.fullscreen_exit_requested;
	}

	if (window_get_fullscreen()
	&& !fullscreen_exit_requested)
	{
		window_set_fullscreen(false);
		fullscreen_exit_requested = true;
		resize_wait_steps = max(resize_wait_steps, 10);
	}

	/* Replacing this struct also cancels any resize/center left by a superseded preset. */
	global.capture_mode_window_transition =
	{
		stage: CAPTURE_MODE_WINDOW_STAGE.RESIZE,
		steps_remaining: resize_wait_steps,
		width: output_width,
		height: output_height,
		center_after_resize: center_after_resize,
		x: output_x,
		y: output_y,
		fullscreen_after: fullscreen_after,
		fullscreen_exit_requested: fullscreen_exit_requested,
		resize_window: true,
		requires_capture_mode: requires_capture_mode
	};

	return true;
}

/// @function scr_capture_mode_update_window_transition()
/* Advances at most one stage per Step and never retries a rejected or clamped size. */
function scr_capture_mode_update_window_transition()
{
	scr_capture_mode_initialize();

	if (!is_struct(global.capture_mode_window_transition))
	{
		return false;
	}

	var transition = global.capture_mode_window_transition;
	if (transition.requires_capture_mode
	&& !scr_capture_mode_is_active())
	{
		global.capture_mode_window_transition = undefined;
		return false;
	}

	/* Wait until a minimized desktop window has valid dimensions again. */
	if (window_get_width() <= 0 || window_get_height() <= 0)
	{
		return false;
	}

	if (transition.steps_remaining > 0)
	{
		transition.steps_remaining--;
		return false;
	}

	if (transition.stage == CAPTURE_MODE_WINDOW_STAGE.RESIZE)
	{
		/* If fullscreen changed outside Capture Mode while this job was waiting,
		   restart the documented fullscreen-to-windowed settling period once. */
		if (window_get_fullscreen())
		{
			if (!transition.fullscreen_exit_requested)
			{
				window_set_fullscreen(false);
				transition.fullscreen_exit_requested = true;
				transition.steps_remaining = 10;
				return true;
			}

			/* The one requested fullscreen exit did not settle. Abandon this
			   transition instead of creating another retry loop. */
			global.capture_mode_window_transition = undefined;
			return false;
		}

		/* A fullscreen window only exposes its prior windowed rectangle after the
		   fullscreen transition has settled. Save it before the preset replaces it. */
		if (scr_capture_mode_is_active()
		&& variable_struct_exists(global.capture_mode_snapshot, "window_rectangle_pending")
		&& global.capture_mode_snapshot.window_rectangle_pending)
		{
			global.capture_mode_snapshot.window_width = window_get_width();
			global.capture_mode_snapshot.window_height = window_get_height();
			global.capture_mode_snapshot.window_x = window_get_x();
			global.capture_mode_snapshot.window_y = window_get_y();
			global.capture_mode_snapshot.window_rectangle_pending = false;
		}

		if (!transition.resize_window)
		{
			if (transition.fullscreen_after)
			{
				window_set_fullscreen(true);
			}

			global.capture_mode_window_transition = undefined;
			return true;
		}

		window_set_size(transition.width, transition.height);
		transition.stage = CAPTURE_MODE_WINDOW_STAGE.POSITION;
		transition.steps_remaining = 10;
		transition.fullscreen_exit_requested = false;
		return true;
	}

	if (transition.center_after_resize)
	{
		window_center();
	}
	else
	{
		window_set_position(transition.x, transition.y);
	}

	if (transition.fullscreen_after)
	{
		window_set_fullscreen(true);
	}

	global.capture_mode_window_transition = undefined;
	return true;
}

/// @function scr_capture_mode_set_output(resolution_setting, output_width, output_height, resize_output_window)
/* Applies Capture Mode's logical output settings. Only an explicit preset action
   may queue a window resize; recurring maintenance must never resize the window. */
function scr_capture_mode_set_output(resolution_setting, output_width, output_height, resize_output_window = false)
{
	global.resolution_setting = resolution_setting;

	if (global.enable_option_for_pc)
	{
		if (resize_output_window)
		{
			scr_capture_mode_queue_window_transition(output_width, output_height, true);
		}

		display_set_gui_size(output_width, output_height);
	}
}

/// @function scr_capture_mode_apply_overrides(capture_mode, resize_output_window)
/* Reapplies temporary values without replacing the original snapshot or saving the overrides. */
function scr_capture_mode_apply_overrides(capture_mode, resize_output_window = false)
{
	if (capture_mode != CAPTURE_MODE_PRESET.PC
	&& capture_mode != CAPTURE_MODE_PRESET.SWITCH_HANDHELD)
	|| (capture_mode == CAPTURE_MODE_PRESET.PC
	&& !global.enable_option_for_pc)
	{
		return false;
	}

	global.capture_mode = capture_mode;
	global.automatically_pause_when_window_is_unfocused = false;
	global.show_timer = false;
	global.show_defeats_counter = false;
	global.show_tutorial_signs = scr_capture_mode_get_tutorial_signs_visible();
	global.show_new_items_notification = false;
	global.hud_hide_time = 0;
	global.assist_guiding_arrows = false;
	global.assist_normal_arrows = false;
	global.debug_screen = false;
	global.show_collision_mask = false;
	scr_capture_mode_apply_audio_overrides();
	global.gui_scale_modifier = 0;
	global.show_prompt_when_changing_to_gamepad = false;
	global.show_prompt_when_changing_to_keyboard_and_mouse = false;

	var use_switch_prompts = capture_mode == CAPTURE_MODE_PRESET.SWITCH_HANDHELD;
	global.always_show_gamepad_buttons = use_switch_prompts;

	for (var i = 1; i <= global.max_players; i++)
	{
		global.chosen_controller_used[i] = use_switch_prompts ? 3 : 0;
	}

	set_controller_sprites_to_use();

	if (capture_mode == CAPTURE_MODE_PRESET.SWITCH_HANDHELD)
	{
		scr_capture_mode_set_output(3, 1280, 720, resize_output_window);
	}
	else
	{
		scr_capture_mode_set_output(1, 1920, 1080, resize_output_window);
	}

	scr_capture_mode_refresh_music_gain();
	return true;
}

/// @function scr_capture_mode_apply(capture_mode)
/* Snapshots once, protects that snapshot on disk, and applies or switches the temporary preset. */
function scr_capture_mode_apply(capture_mode)
{
	scr_capture_mode_initialize();

	/* Keep the original window snapshot atomic until a queued restore finishes. */
	if (!scr_capture_mode_is_active()
	&& is_struct(global.capture_mode_window_transition))
	{
		return false;
	}

	if (capture_mode != CAPTURE_MODE_PRESET.PC
	&& capture_mode != CAPTURE_MODE_PRESET.SWITCH_HANDHELD)
	|| (capture_mode == CAPTURE_MODE_PRESET.PC
	&& !global.enable_option_for_pc)
	{
		return false;
	}

	if (!scr_capture_mode_is_active())
	{
		scr_capture_mode_take_snapshot();
		global.capture_mode = capture_mode;
		/* Persist unsaved pre-capture option changes so a crash or restart still returns to them. */
		scr_config_save();
	}

	return scr_capture_mode_apply_overrides(capture_mode, true);
}

/// @function scr_capture_mode_maintain()
/* Repairs accidental changes to settings owned by the active preset without doing expensive work every frame. */
function scr_capture_mode_maintain()
{
	scr_capture_mode_initialize();

	/* The paused gameplay room is persistent but inaccessible until it becomes current again. */
	if (global.capture_mode_audio_refresh_pending
	&& room != rm_pause)
	{
		var resume_audio_after_refresh = global.capture_mode_audio_resume_pending;
		global.capture_mode_audio_refresh_pending = false;
		scr_capture_mode_refresh_music_gain();

		if (resume_audio_after_refresh)
		{
			audio_resume_all();
			global.capture_mode_audio_resume_pending = false;
		}
	}

	if (!scr_capture_mode_is_active())
	{
		return false;
	}

	/* Do not fight the operating system while the desktop window is minimized. */
	if (global.enable_option_for_pc
	&& (window_get_width() <= 0 || window_get_height() <= 0))
	{
		return false;
	}

	var use_switch_prompts = global.capture_mode == CAPTURE_MODE_PRESET.SWITCH_HANDHELD;
	var target_resolution = use_switch_prompts ? 3 : 1;
	var tutorial_signs_visible = scr_capture_mode_get_tutorial_signs_visible();
	var preset_changed = global.automatically_pause_when_window_is_unfocused
		|| global.show_timer
		|| global.show_defeats_counter
		|| global.show_tutorial_signs != tutorial_signs_visible
		|| global.show_new_items_notification
		|| global.hud_hide_time != 0
		|| global.assist_guiding_arrows
		|| global.assist_normal_arrows
		|| global.debug_screen
		|| global.show_collision_mask
		|| global.volume_main != 0.7
		|| global.volume_music != 0
		|| global.volume_melody != 0
		|| global.volume_sound != 0.7
		|| global.volume_ambient != 0.7
		|| global.volume_footstep != 0.7
		|| global.volume_voice != 0.7
		|| global.gui_scale_modifier != 0
		|| global.resolution_setting != target_resolution
		|| global.show_prompt_when_changing_to_gamepad
		|| global.show_prompt_when_changing_to_keyboard_and_mouse
		|| global.always_show_gamepad_buttons != use_switch_prompts;

	if (!preset_changed)
	{
		for (var i = 1; i <= global.max_players; i++)
		{
			if (global.chosen_controller_used[i] != (use_switch_prompts ? 3 : 0))
			{
				preset_changed = true;
				break;
			}
		}
	}

	if (preset_changed)
	{
		/* Repair logical values only. Window output is a bounded, explicit action;
		   comparing an OS-clamped size here would recreate the per-Step resize loop. */
		return scr_capture_mode_apply_overrides(global.capture_mode, false);
	}

	return false;
}

/// @function scr_capture_mode_reapply()
/* Keeps Capture Mode active when normal room startup code reloads config.ini. */
function scr_capture_mode_reapply()
{
	scr_capture_mode_initialize();

	if (scr_capture_mode_is_active())
	{
		return scr_capture_mode_apply_overrides(global.capture_mode, false);
	}

	return false;
}

/// @function scr_capture_mode_restore()
/* Restores the exact pre-capture snapshot and ends the temporary mode. */
function scr_capture_mode_restore()
{
	scr_capture_mode_initialize();

	if (!scr_capture_mode_is_active())
	{
		global.capture_mode = CAPTURE_MODE_PRESET.OFF;
		global.capture_mode_snapshot = undefined;
		global.capture_mode_tutorial_signs_visible = false;
		return false;
	}

	var snapshot = global.capture_mode_snapshot;
	var window_rectangle_pending = variable_struct_exists(snapshot, "window_rectangle_pending")
		&& snapshot.window_rectangle_pending;

	global.automatically_pause_when_window_is_unfocused = snapshot.automatically_pause_when_window_is_unfocused;
	global.show_timer = snapshot.show_timer;
	global.show_defeats_counter = snapshot.show_defeats_counter;
	global.show_tutorial_signs = snapshot.show_tutorial_signs;
	global.show_new_items_notification = snapshot.show_new_items_notification;
	global.hud_hide_time = snapshot.hud_hide_time;
	global.assist_guiding_arrows = snapshot.assist_guiding_arrows;
	global.assist_normal_arrows = snapshot.assist_normal_arrows;
	global.debug_screen = snapshot.debug_screen;
	global.show_collision_mask = snapshot.show_collision_mask;
	global.volume_main = snapshot.volume_main;
	global.volume_music = snapshot.volume_music;
	global.volume_melody = snapshot.volume_melody;
	global.volume_sound = snapshot.volume_sound;
	global.volume_ambient = snapshot.volume_ambient;
	global.volume_footstep = snapshot.volume_footstep;
	global.volume_voice = snapshot.volume_voice;
	global.resolution_setting = snapshot.resolution_setting;
	global.gui_scale_modifier = snapshot.gui_scale_modifier;
	global.show_prompt_when_changing_to_gamepad = snapshot.show_prompt_when_changing_to_gamepad;
	global.show_prompt_when_changing_to_keyboard_and_mouse = snapshot.show_prompt_when_changing_to_keyboard_and_mouse;
	global.always_show_gamepad_buttons = snapshot.always_show_gamepad_buttons;

	for (var i = 1; i <= global.max_players; i++)
	{
		if (i < array_length(snapshot.chosen_controller_used))
		{
			global.chosen_controller_used[i] = snapshot.chosen_controller_used[i];
		}
	}

	set_controller_sprites_to_use();

	if (global.enable_option_for_pc)
	{
		if (window_rectangle_pending)
		{
			/* Capture Mode was turned off before the original fullscreen exit had
			   settled. Cancel the preset resize and return to fullscreen after the
			   remaining wait; the untouched windowed rectangle stays preserved. */
			var restore_wait_steps = 10;
			if (is_struct(global.capture_mode_window_transition)
			&& global.capture_mode_window_transition.stage == CAPTURE_MODE_WINDOW_STAGE.RESIZE)
			{
				restore_wait_steps = max(0, global.capture_mode_window_transition.steps_remaining);
			}

			global.capture_mode_window_transition =
			{
				stage: CAPTURE_MODE_WINDOW_STAGE.RESIZE,
				steps_remaining: restore_wait_steps,
				width: 0,
				height: 0,
				center_after_resize: false,
				x: 0,
				y: 0,
				fullscreen_after: snapshot.fullscreen_mode,
				fullscreen_exit_requested: true,
				resize_window: false,
				requires_capture_mode: false
			};
		}
		else
		{
			/* Restore size once, then restore position/fullscreen ten Steps later. */
			scr_capture_mode_queue_window_transition(
				snapshot.window_width,
				snapshot.window_height,
				false,
				snapshot.window_x,
				snapshot.window_y,
				snapshot.fullscreen_mode,
				false
			);
		}
	}

	/* Save while the snapshot is still active so an asynchronous fullscreen
	   restore writes the original mode rather than the temporary windowed mode. */
	scr_config_save();
	global.capture_mode = CAPTURE_MODE_PRESET.OFF;
	global.capture_mode_tutorial_signs_visible = false;
	scr_capture_mode_refresh_music_gain();
	global.capture_mode_snapshot = undefined;
	return true;
}

/// @function scr_capture_mode_get_persistent_value(setting_name, runtime_value)
/* Prevents temporary capture overrides from leaking into config.ini. */
function scr_capture_mode_get_persistent_value(setting_name, runtime_value)
{
	scr_capture_mode_initialize();

	if (scr_capture_mode_is_active()
	&& variable_struct_exists(global.capture_mode_snapshot, setting_name))
	{
		return variable_struct_get(global.capture_mode_snapshot, setting_name);
	}

	return runtime_value;
}

/// @function scr_debug_toggle_screen()
/* Toggles the debug screen visibility based on keyboard/gamepad input */
function scr_debug_toggle_screen()
{
	if (scr_capture_mode_is_active())
	{
		global.debug_screen = false;
		return;
	}

	/* Use parentheses to group conditions for clarity */
	if (keyboard_check_pressed(vk_f3))
	|| (GM_build_type == "run"
	&& scr_device_button_check(global.player_slot[1], gp_stickl)
	&& scr_device_button_check_pressed(global.player_slot[1], gp_stickr))
	{
		global.debug_screen = !global.debug_screen;
		show_debug_message("[scr_debug_toggle_screen] 'debug screen' is set to: " + string(global.debug_screen));
	}

	//if (GM_build_type == "run"
	//&& keyboard_check_pressed(vk_f4))
	//{
	//    global.intentionally_crash = intentionally_crash; /* Will intentionally crash the game */
	//}
}

///////////////////////////////////////////////////////////////
// FPS Display
///////////////////////////////////////////////////////////////

/// @function scr_debug_draw_fps()
/* Draws the FPS and "real" FPS information on screen */
function scr_debug_draw_fps()
{
	if (scr_debug_should_draw_registry_item("fps")
	&& !scr_debug_should_use_compact_overlay())
	{
		scr_debug_draw_registry_item_lines("fps", 32, 64, fa_left, fa_middle);
	}
}


///////////////////////////////////////////////////////////////
// Instance Count Display
///////////////////////////////////////////////////////////////

/// @function scr_debug_draw_instance_count()
/* Draws a simple instance count on screen */
function scr_debug_draw_instance_count()
{
	if (scr_debug_should_draw_registry_item("instance_count")
	&& !scr_debug_should_use_compact_overlay())
	{
		scr_debug_draw_registry_item_lines("instance_count", 32, 96, fa_left, fa_middle);
	}
}

/// @function scr_debug_draw_all_instance_count()
/* Draws detailed instance counts for each object type. Iterates through a fixed range */
function scr_debug_draw_all_instance_count()
{
	if (scr_debug_should_draw_registry_item("all_instance_count")
	&& !scr_debug_should_use_compact_overlay())
	{
		scr_debug_draw_registry_item_lines("all_instance_count", 32, 128, fa_left, fa_top, global.default_text_size, 8);
	}
}


///////////////////////////////////////////////////////////////
// Controller Ports Handling
///////////////////////////////////////////////////////////////

/* Windows, four-player build. Keep the two input families exclusive because
   Steam Input can expose the same physical controller through both APIs.
   Prefer XInput until a joined player owns a controller. A keyboard-only
   player or a startup shortcut can still receive the first pad later. */
function scr_windows_plan_controller_slots(_current, _active, _seen, _connected, _locked)
{
	var _direct = _current[1] >= 4;
	if (!_locked)
	{
		_direct = false;
		for (var _slot = 4; _slot < 12; _slot++)
		{
			if (_connected[_slot]) _direct = true;
		}
		for (var _slot = 0; _slot < 4; _slot++)
		{
			if (_connected[_slot]) _direct = false;
		}
	}
	if (!_direct) return [0, 0, 1, 2, 3];

	var _next = array_create(5, -1);
	var _used = array_create(12, false);

	/* Never move a joined player, including after a disconnect. Keep other
	   connected controllers in place when a different pad is hot-plugged. */
	for (var _p = 1; _p <= 4; _p++)
	{
		var _port = _current[_p];
		if (_port < 4 || _port >= 12) continue;
		if (_active[_p] || (_seen[_port] && _connected[_port]))
		{
			_next[_p] = _port;
			_used[_port] = true;
		}
	}

	/* Use connected ports first. Park empty seats on unused DirectInput
	   ports so a later virtual Xbox device cannot join as a second player. */
	for (var _pass = 0; _pass < 2; _pass++)
	{
		for (var _slot = 4; _slot < 12; _slot++)
		{
			if (_used[_slot] || _connected[_slot] != (_pass == 0)) continue;
			for (var _p = 1; _p <= 4; _p++)
			{
				if (_next[_p] >= 0) continue;
				_next[_p] = _slot;
				_used[_slot] = true;
				break;
			}
		}
	}
	return _next;
}

/* Eight-seat Windows routing keeps input families exclusive because a physical
   controller may be exposed by both APIs. The simulator exercises these rules. */
// BEGIN LOCAL PLAYER ROUTER
function scr_windows_select_controller_family(_family, _ports, _active, _connected)
{
	/* A joined controller keeps its family, including while disconnected. */
	for (var _p = 1; _p < array_length(_active); _p++)
	{
		if (_active[_p] && _ports[_p] >= 0) return _family;
	}
	/* Do not change families while any previously selected device is connected. */
	var _first = _family == 0 ? 0 : 4;
	var _end = _family == 0 ? 4 : 12;
	if (_family >= 0)
	{
		for (var _s = _first; _s < _end; _s++)
		{
			if (_connected[_s]) return _family;
		}
	}
	/* Preserve the eight-port DirectInput route. Fall back to XInput when it
	   is the only family exposed by the runner. Never read both at once. */
	for (var _s = 4; _s < 12; _s++) if (_connected[_s]) return 1;
	for (var _s = 0; _s < 4; _s++) if (_connected[_s]) return 0;
	return _family;
}

function scr_windows_experimental_route(_state, _active, _connected, _guid, _confirm, _neutral, _first, _end)
{
	var _count = array_length(_active) - 1;
	var _ports = _state.ports;
	var _owners = _state.owners;
	var _live = _state.live;
	var _waiting = _state.waiting;
	var _armed = _state.armed;
	var _preferences = _state.preferences;
	if (!variable_struct_exists(_state, "quick")) _state.quick = array_create(_count + 1, false);
	var _quick = _state.quick;
	var _used = array_create(12, false);

	/* Drop unjoined seats on disconnect. Joined seats retain their ownership. */
	for (var _p = 1; _p <= _count; _p++)
	{
		var _port = _ports[_p];
		if (_port < _first || _port >= _end) continue;
		var _same = _connected[_port] && (_owners[_p] == "" || _guid[_port] == _owners[_p]);
		if (!_same)
		{
			if (_live[_p] || _waiting[_p])
			{
				_armed[_p] = -1;
				_quick[_p] = false;
			}
			_live[_p] = false;
			_waiting[_p] = false;
			if (!_active[_p] && _preferences[_p] < 0)
			{
				_ports[_p] = -1;
				_owners[_p] = "";
				continue;
			}
		}
		_used[_port] = true;
	}

	/* A disconnected owner confirms with Start. A moved port is accepted only
	   for a unique model among both connected devices and reserved owners. */
	for (var _p = 1; _p <= _count; _p++)
	{
		var _port = _ports[_p];
		if (_port < _first || _port >= _end || _live[_p]) continue;
		var _candidate = -1;
		if (_connected[_port] && (_owners[_p] == "" || _guid[_port] == _owners[_p]))
		{
			_candidate = _port;
		}
		else if (_owners[_p] != "" && _preferences[_p] < 0)
		{
			var _matches = 0;
			for (var _s = _first; _s < _end; _s++)
			{
				if (_connected[_s] && _guid[_s] == _owners[_p])
				{
					_candidate = _s;
					_matches++;
				}
			}
			var _owner_count = 0;
			for (var _q = 1; _q <= _count; _q++)
			{
				if (_owners[_q] == _owners[_p]) _owner_count++;
			}
			if (_matches != 1 || _owner_count != 1) _candidate = -1;
		}
		if (_candidate < _first || _candidate >= _end || (_candidate != _port && _used[_candidate]))
		{
			_armed[_p] = -1;
			continue;
		}
		/* A port explicitly chosen in the menu needs no confirmation press.
		   Wait for neutral controls so the selection cannot leak a held input. */
		if (_quick[_p] && _preferences[_p] == _candidate && _candidate == _port)
		{
			_used[_candidate] = true;
			_live[_p] = !_confirm[_candidate] && _neutral[_candidate];
			_waiting[_p] = !_live[_p];
			if (_live[_p]) _quick[_p] = false;
			_armed[_p] = -1;
			continue;
		}
		/* A button held during automatic reconnection is not a deliberate reclaim.
		   Observe Start released on this exact port before accepting a press. */
		if (!_confirm[_candidate])
		{
			_armed[_p] = _candidate;
			_used[_candidate] = true;
			continue;
		}
		if (_armed[_p] != _candidate)
		{
			_used[_candidate] = true;
			continue;
		}
		_used[_port] = false;
		_ports[_p] = _candidate;
		_used[_candidate] = true;
		_waiting[_p] = true;
		_armed[_p] = -1;
	}

	for (var _p = 1; _p <= _count; _p++)
	{
		if (_waiting[_p] && !_confirm[_ports[_p]] && _neutral[_ports[_p]])
		{
			_live[_p] = true;
			_waiting[_p] = false;
			_quick[_p] = false;
		}
	}

	/* Allocate only unclaimed ports in the selected family. */
	for (var _s = _first; _s < _end; _s++)
	{
		if (!_connected[_s] || _used[_s]) continue;
		/* A manually configured port cannot be assigned to a different seat,
		   even when another port is currently active for its chosen player. */
		if (variable_struct_exists(_state, "port_preferences") && _state.port_preferences[_s] > 0) continue;
		for (var _p = 1; _p <= _count; _p++)
		{
			if (_ports[_p] >= 0 || _preferences[_p] >= 0) continue;
			_ports[_p] = _s;
			_owners[_p] = _guid[_s];
			_live[_p] = true;
			_used[_s] = true;
			break;
		}
	}
	var _output = array_create(_count + 1, -1);
	for (var _p = 1; _p <= _count; _p++)
	{
		if (_live[_p]) _output[_p] = _ports[_p];
	}
	_state.ports = _ports;
	_state.owners = _owners;
	_state.live = _live;
	_state.waiting = _waiting;
	_state.armed = _armed;
	_state.output = _output;
}
// END LOCAL PLAYER ROUTER

/* Shared text dialogs accept actions from every configured local seat. */
function scr_any_player_gamepad_action_pressed(_action)
{
	for (var _p = 1; _p <= global.max_players; _p++)
	{
		var _port = global.player_slot[_p];
		if (_port < 0) continue;
		for (var _binding = 1; _binding <= 2; _binding++)
		{
			var _button = global.player_[inp.gp][_p][_binding][_action];
			if (_button != noone && scr_device_button_check_pressed(_port, _button)) return true;
		}
	}
	return false;
}

/* Port numbers are session-only. They identify runner slots, not a physical
   controller across reconnects or a future launch. */
function scr_windows_get_player_port_preference(_player)
{
	if (!variable_global_exists("local_player_router")) return -1;
	var _state = global.local_player_router;
	if (_player < 1 || _player >= array_length(_state.preferences)) return -1;
	return _state.preferences[_player];
}

function scr_windows_player_port_waiting(_player)
{
	if (!variable_global_exists("local_player_router")) return false;
	var _state = global.local_player_router;
	return _player >= 1 && _player < array_length(_state.preferences)
		&& _state.preferences[_player] >= 0 && !_state.live[_player];
}

/* True only while a fresh menu choice is waiting for held inputs to clear. */
function scr_windows_player_port_waiting_neutral(_player)
{
	if (!variable_global_exists("local_player_router")) return false;
	var _state = global.local_player_router;
	return variable_struct_exists(_state, "quick") && _player >= 1
		&& _player < array_length(_state.quick) && _state.quick[_player] && !_state.live[_player];
}

/* A remembered port that stayed connected may activate after neutral input.
   A port observed disconnecting still requires a deliberate reclaim. */
function scr_windows_restore_port_preferences(_state, _family, _skip_player, _quick_activation)
{
	if (!variable_struct_exists(_state, "port_preferences")) return;
	var _first = _family == 0 ? 0 : 4;
	var _end = _family == 0 ? 4 : 12;
	for (var _s = _first; _s < _end; _s++)
	{
		var _preferred_player = _state.port_preferences[_s];
		if (_preferred_player < 1 || _preferred_player > global.max_players
		|| _preferred_player == _skip_player || _state.preferences[_preferred_player] >= 0) continue;
		_state.preferences[_preferred_player] = _s;
		_state.ports[_preferred_player] = _s;
		if (scr_device_is_connected(_s))
		{
			var _restore_id = scr_device_get_guid(_s);
			if ((string_length(_restore_id) == 32 || (scr_device_native_enabled() && string_length(_restore_id) == 64)) && _restore_id != "00000000000000000000000000000000" && _restore_id != "0000000000000000000000000000000000000000000000000000000000000000") _state.owners[_preferred_player] = _restore_id;
			var _continuous = _quick_activation && variable_struct_exists(_state, "port_continuous")
				&& _state.port_continuous[_s];
			_state.waiting[_preferred_player] = _continuous;
			_state.quick[_preferred_player] = _continuous;
		}
	}
}

/* The established four-seat router stays unchanged until a manual choice. */
function scr_windows_prepare_manual_router()
{
	if (variable_global_exists("local_player_router")
	&& (scr_device_native_enabled() || global.local_players_experiment || (variable_global_exists("local_player_manual_router_enabled") && global.local_player_manual_router_enabled))) return;
	var _count = global.max_players + 1;
	var _state = {
		family: global.player_slot[1] < 4 ? 0 : 1,
		ports: array_create(_count, -1),
		preferences: array_create(_count, -1),
		port_preferences: array_create(12, 0),
		port_continuous: array_create(12, false),
		quick: array_create(_count, false),
		owners: array_create(_count, ""),
		live: array_create(_count, false),
		waiting: array_create(_count, false),
		armed: array_create(_count, -1),
		output: array_create(_count, -1),
		connected: array_create(12, false)
	};
	for (var _p = 1; _p < _count; _p++)
	{
		var _port = global.player_slot[_p];
		if (_port < 0 || _port >= 12) continue;
		var _connected = scr_device_is_connected(_port);
		var _reserved = variable_global_exists("local_player_legacy_reserved") && global.local_player_legacy_reserved[_p];
		if (!_connected && !_reserved) continue;
		_state.ports[_p] = _port;
		if (_reserved && variable_global_exists("local_player_legacy_owner_guid")) _state.owners[_p] = global.local_player_legacy_owner_guid[_p];
		_state.live[_p] = _connected;
		if (_connected)
		{
			var _id = scr_device_get_guid(_port);
			if ((string_length(_id) == 32 || (scr_device_native_enabled() && string_length(_id) == 64)) && _id != "00000000000000000000000000000000" && _id != "0000000000000000000000000000000000000000000000000000000000000000") _state.owners[_p] = _id;
			_state.output[_p] = _port;
		}
	}
	global.local_player_router = _state;
}

function scr_windows_get_player_port_error()
{
	if (!variable_global_exists("local_player_port_error")) return "";
	return global.local_player_port_error;
}

/* Changing input family is explicit and limited to a sole joined owner.
   Other joined players and their disconnected reservations must never move. */
function scr_windows_set_player_port(_player, _port)
{
	global.local_player_port_error = "";
	if (os_type != os_windows || !(global.max_players == 4 || global.local_players_experiment)
	|| _player < 1 || _player > global.max_players || _port < -1 || _port >= 12)
	{
		global.local_player_port_error = "Controller selection is unavailable.";
		return false;
	}
	if (_port == -1 && !variable_global_exists("local_player_router")) return true;
	if (!window_has_focus() && _port >= 0)
	{
		global.local_player_port_error = "Choose a connected controller.";
		return false;
	}
	scr_windows_prepare_manual_router();
	var _state = global.local_player_router;
	if (_port == -1)
	{
		_state.preferences[_player] = -1;
		/* An unjoined pending transfer can return to automatic allocation.
		   A joined player's reservation stays intact until explicitly reclaimed. */
		if (!global.player_can_play[_player] && !_state.live[_player])
		{
			_state.ports[_player] = -1;
			_state.owners[_player] = "";
			_state.waiting[_player] = false;
			if (variable_struct_exists(_state, "quick")) _state.quick[_player] = false;
			_state.armed[_player] = -1;
		}
		return true;
	}
	if (!window_has_focus() || !scr_device_is_connected(_port))
	{
		global.local_player_port_error = "Choose a connected controller.";
		return false;
	}
	var _family = scr_device_native_enabled() ? 2 : (_port < 4 ? 0 : 1);
	if (_family != _state.family && !scr_device_native_enabled())
	{
		for (var _p = 1; _p <= global.max_players; _p++)
		{
			if (_p != _player && global.player_can_play[_p] && _state.ports[_p] >= 0)
			{
				global.local_player_port_error = "Leave the other players before changing controller type.";
				return false;
			}
		}
	}
	else
	{
		for (var _p = 1; _p <= global.max_players; _p++)
		{
			if (_p != _player && global.player_can_play[_p] && _state.ports[_p] == _port)
			{
				global.local_player_port_error = "That controller is already used by another player.";
				return false;
			}
		}
	}
	if (_family != _state.family && !scr_device_native_enabled())
	{
		_state.family = _family;
		_state.ports = array_create(global.max_players + 1, -1);
		_state.preferences = array_create(global.max_players + 1, -1);
		_state.owners = array_create(global.max_players + 1, "");
		_state.live = array_create(global.max_players + 1, false);
		_state.waiting = array_create(global.max_players + 1, false);
		_state.armed = array_create(global.max_players + 1, -1);
		_state.quick = array_create(global.max_players + 1, false);
		scr_windows_restore_port_preferences(_state, _family, _player, true);
	}
	else
	{
		/* A port may have been automatically allocated to an unjoined seat. */
		for (var _p = 1; _p <= global.max_players; _p++)
		{
			if (_p != _player && _state.ports[_p] == _port)
			{
				_state.ports[_p] = -1;
				_state.preferences[_p] = -1;
				_state.owners[_p] = "";
				_state.live[_p] = false;
				_state.waiting[_p] = false;
				if (variable_struct_exists(_state, "quick")) _state.quick[_p] = false;
				_state.armed[_p] = -1;
			}
		}
	}
	var _id = scr_device_get_guid(_port);
	_state.ports[_player] = _port;
	_state.preferences[_player] = _port;
	_state.owners[_player] = ((string_length(_id) == 32 || (scr_device_native_enabled() && string_length(_id) == 64)) && _id != "00000000000000000000000000000000" && _id != "0000000000000000000000000000000000000000000000000000000000000000") ? _id : "";
	/* Activate on the next routing step once controls are neutral. */
	_state.live[_player] = false;
	_state.waiting[_player] = true;
	if (!variable_struct_exists(_state, "quick")) _state.quick = array_create(global.max_players + 1, false);
	_state.quick[_player] = true;
	_state.armed[_player] = -1;
	global.local_player_manual_router_enabled = true;
	return true;
}

/* Keep a choice for each runner port, including inactive input families.
   These session choices do not establish physical identity across APIs. */
function scr_windows_get_port_player_preference(_port)
{
	if (_port < 0 || _port >= 12 || !variable_global_exists("local_player_router")) return 0;
	var _state = global.local_player_router;
	if (!variable_struct_exists(_state, "port_preferences")) return 0;
	return _state.port_preferences[_port];
}

function scr_windows_set_port_player(_port, _player)
{
	if (_port < 0 || _port >= 12 || _player < 0 || _player > global.max_players) return false;
	if (_player == 0)
	{
		if (!variable_global_exists("local_player_router")) return true;
		var _state = global.local_player_router;
		if (!variable_struct_exists(_state, "port_preferences")) return true;
		var _old_player = _state.port_preferences[_port];
		_state.port_preferences[_port] = 0;
		if (variable_struct_exists(_state, "port_continuous")) _state.port_continuous[_port] = false;
		if (_old_player > 0 && _state.preferences[_old_player] == _port)
		{
			return scr_windows_set_player_port(_old_player, -1);
		}
		return true;
	}
	if (!scr_windows_set_player_port(_player, _port)) return false;
	var _state = global.local_player_router;
	if (!variable_struct_exists(_state, "port_preferences")) _state.port_preferences = array_create(12, 0);
	_state.port_preferences[_port] = _player;
	if (!variable_struct_exists(_state, "port_continuous")) _state.port_continuous = array_create(12, false);
	_state.port_continuous[_port] = true;
	return true;
}

function scr_windows_route_experimental_slots()
{
	if (!window_has_focus())
	{
		/* We cannot observe an unplug/replug while the window is unfocused. */
		if (variable_global_exists("local_player_router"))
		{
			var _unfocused_state = global.local_player_router;
			_unfocused_state.port_continuous = array_create(12, false);
			if (variable_struct_exists(_unfocused_state, "quick"))
			{
				for (var _p = 1; _p < array_length(_unfocused_state.quick); _p++)
				{
					if (!_unfocused_state.quick[_p]) continue;
					_unfocused_state.quick[_p] = false;
					_unfocused_state.waiting[_p] = false;
					_unfocused_state.armed[_p] = -1;
				}
			}
		}
		return;
	}
	if (!variable_global_exists("local_player_router"))
	{
		global.local_player_router = {
			family: -1,
			ports: array_create(global.max_players + 1, -1),
			preferences: array_create(global.max_players + 1, -1),
			port_preferences: array_create(12, 0),
			port_continuous: array_create(12, false),
			quick: array_create(global.max_players + 1, false),
			owners: array_create(global.max_players + 1, ""),
			live: array_create(global.max_players + 1, false),
			waiting: array_create(global.max_players + 1, false),
			armed: array_create(global.max_players + 1, -1),
			output: array_create(global.max_players + 1, -1),
			connected: array_create(12, false)
		};
	}
	var _state = global.local_player_router;
	var _connected = array_create(12, false);
	var _guid = array_create(12, "");
	var _confirm = array_create(12, false);
	var _neutral = array_create(12, true);
	for (var _s = 0; _s < 12; _s++)
	{
		_connected[_s] = scr_device_is_connected(_s);
		if (!_connected[_s] && variable_struct_exists(_state, "port_continuous")) _state.port_continuous[_s] = false;
		if (_connected[_s])
		{
			if (!_state.connected[_s]) scr_device_set_axis_deadzone(_s, 0.5);
			var _id = scr_device_get_guid(_s);
			if ((string_length(_id) == 32 || (scr_device_native_enabled() && string_length(_id) == 64)) && _id != "00000000000000000000000000000000" && _id != "0000000000000000000000000000000000000000000000000000000000000000") _guid[_s] = _id;
			_confirm[_s] = scr_device_button_check(_s, gp_start);
			var _buttons = [gp_face1, gp_face2, gp_face3, gp_face4, gp_padu, gp_padd, gp_padl, gp_padr,
				gp_select, gp_shoulderl, gp_shoulderr, gp_shoulderlb, gp_shoulderrb, gp_stickl, gp_stickr];
			for (var _b = 0; _b < array_length(_buttons); _b++)
			{
				if (scr_device_button_check(_s, _buttons[_b])) _neutral[_s] = false;
			}
			if (abs(scr_device_axis_value(_s, gp_axislh)) > 0.3 || abs(scr_device_axis_value(_s, gp_axislv)) > 0.3
			|| abs(scr_device_axis_value(_s, gp_axisrh)) > 0.3 || abs(scr_device_axis_value(_s, gp_axisrv)) > 0.3) _neutral[_s] = false;
		}
	}
	var _manual_family_reserved = false;
	for (var _p = 1; _p <= global.max_players; _p++)
	{
		if (_state.preferences[_p] >= 0) _manual_family_reserved = true;
	}
	var _family = scr_device_native_enabled() ? 2 : (_manual_family_reserved ? _state.family
		: scr_windows_select_controller_family(_state.family, _state.ports, global.player_can_play, _connected));
	if (_family != _state.family)
	{
		/* Selection changes only after every joined controller has let go of
		   its reservation. Clear unjoined seats before switching families. */
		_state.family = _family;
		_state.ports = array_create(global.max_players + 1, -1);
		_state.owners = array_create(global.max_players + 1, "");
		_state.live = array_create(global.max_players + 1, false);
		_state.waiting = array_create(global.max_players + 1, false);
		_state.armed = array_create(global.max_players + 1, -1);
		_state.quick = array_create(global.max_players + 1, false);
		_state.preferences = array_create(global.max_players + 1, -1);
		if (_family != 2) scr_windows_restore_port_preferences(_state, _family, -1, true);
	}
	var _first = _family == 1 ? 4 : 0;
	var _end = _family == 0 ? 4 : 12;
	scr_windows_experimental_route(_state, global.player_can_play, _connected, _guid, _confirm, _neutral, _first, _end);
	var _changed = false;
	var _pause_owner_lost = false;
	for (var _p = 1; _p <= global.max_players; _p++)
	{
		if (global.pause && room == rm_pause && global.pause_player == _p - 1
		&& global.player_slot[_p] >= 0 && _state.output[_p] < 0) _pause_owner_lost = true;
		if (global.player_slot[_p] != _state.output[_p])
		{
			global.player_slot[_p] = _state.output[_p];
			_changed = true;
			show_debug_message("[Local players] P" + string(_p) + " -> port " + string(_state.output[_p]));
		}
	}
	_state.connected = _connected;
	if (_pause_owner_lost)
	{
		for (var _p = 1; _p <= global.max_players; _p++)
		{
			if (global.player_can_play[_p] && global.player_slot[_p] >= 0)
			{
				global.pause_player = _p - 1;
				break;
			}
		}
		with (obj_pause)
		{
			input_key = false;
			can_remap_key = false;
			menu_delay = max(menu_delay, 3);
			menu_joystick_delay = max(menu_joystick_delay, 3);
			key_up = false;
			key_left = false;
			key_right = false;
			key_down = false;
			key_accept_pressed = false;
			key_accept_hold = false;
			key_accept_released = false;
			key_back_pressed = false;
		}
	}
	if (_changed) set_controller_sprites_to_use();
}

function scr_windows_route_controller_slots()
{
	/* A DirectInput pad can appear lost while the window is unfocused. */
	if (!window_has_focus()) return;

	static _seen = array_create(12, false);
	static _connected = array_create(12, false);
	static _reserved = array_create(5, false);
	static _owner_guid = array_create(5, "");
	static _was_paused = false;
	var _changed = _was_paused != global.pause;
	_was_paused = global.pause;
	var _locked = global.pause;
	for (var _p = 1; _p <= 4; _p++)
	{
		var _hold = global.player_can_play[_p] && (_reserved[_p] || _seen[global.player_slot[_p]]);
		if (_hold != _reserved[_p]) _changed = true;
		_reserved[_p] = _hold;
		if (_hold) _locked = true;
	}
	for (var _slot = 0; _slot < 12; _slot++)
	{
		_connected[_slot] = scr_device_is_connected(_slot);
		if (_connected[_slot] != _seen[_slot]) _changed = true;
	}
	global.local_player_legacy_reserved = _reserved;
	global.local_player_legacy_owner_guid = _owner_guid;
	if (!_changed) return;

	var _guid = array_create(12, "");
	for (var _slot = 4; _slot < 12; _slot++)
	{
		if (!_connected[_slot]) continue;
		if (!_seen[_slot]) scr_device_set_axis_deadzone(_slot, 0.5);
		var _id = scr_device_get_guid(_slot);
		if ((string_length(_id) == 32 || (scr_device_native_enabled() && string_length(_id) == 64)) && _id != "00000000000000000000000000000000" && _id != "0000000000000000000000000000000000000000000000000000000000000000") _guid[_slot] = _id;
	}

	var _ports = scr_windows_reconnect_slots(global.player_slot, _reserved, _owner_guid, _guid, _seen, _connected);
	var _next = scr_windows_plan_controller_slots(_ports, _reserved, _seen, _connected, _locked);
	for (var _p = 1; _p <= 4; _p++)
	{
		var _port = _next[_p];
		global.player_slot[_p] = _port;
		if (_connected[_port] || !_reserved[_p]) _owner_guid[_p] = _guid[_port];
	}
	array_copy(_seen, 0, _connected, 0, 12);
	global.local_player_legacy_owner_guid = _owner_guid;
	set_controller_sprites_to_use();
}

/* A GUID identifies a model. Only recover a moved DirectInput port when
   exactly one known owner and one newly connected pad match that model.
   Never take a port another joined player has reserved. */
function scr_windows_reconnect_slots(_current, _reserved, _owner, _guid, _seen, _connected)
{
	var _ports = [0, _current[1], _current[2], _current[3], _current[4]];
	for (var _p = 1; _p <= 4; _p++)
	{
		if (!_reserved[_p] || _connected[_current[_p]] || _owner[_p] == "") continue;
		var _match = -1;
		for (var _slot = 4; _slot < 12; _slot++)
		{
			if (_guid[_slot] == _owner[_p]) _match = (_match == -1) ? _slot : -2;
		}
		if (_match < 4) continue;
		if (_seen[_match]) continue;
		var _unique = true;
		for (var _q = 1; _q <= 4; _q++)
		{
			if (_q == _p) continue;
			if (_owner[_q] == _owner[_p] || (_reserved[_q] && _current[_q] == _match)) _unique = false;
		}
		if (_unique) _ports[_p] = _match;
	}
	return _ports;
}

/* Keep the original port calculation on every other target. */
function scr_controller_player_port(_player)
{
	if (os_type == os_windows && (global.max_players == 4 || global.local_players_experiment) && _player >= 1 && _player <= global.max_players)
	{
		return global.player_slot[_player];
	}
	return _player - 1;
}

/// @function scr_debug_handle_controller_ports()
/* Assigns gamepad indices to players based on platform and input */
function scr_debug_handle_controller_ports()
{
	/* Count how many players are active based on the "player_can_play" flags */
	global.playergame = 0;

	for (var i = 1; i <= global.max_players; i += 1)
	{
		if (global.player_can_play[i])
		{
			global.playergame += 1;
		}
	}

	/* Platform-specific handling for Switch */
	if (os_type == os_switch)
	{
		/* If gamepad 0 is "Handheld", then assign gamepad 0 as player 1 */
		if (scr_device_get_description(0) == "Handheld")
		{
			global.player_slot[0] = 1;

			/* Check which gamepad is active and assign it to player 1 */
			if (global.player_slot[1] != 0)
			{
				if (scr_device_button_check(0, gp_face1)
				|| scr_device_button_check(0, gp_face2)
				|| scr_device_button_check(0, gp_face3)
				|| scr_device_button_check(0, gp_face4)
				|| scr_device_button_check(0, gp_padd)
				|| scr_device_button_check(0, gp_padl)
				|| scr_device_button_check(0, gp_padr)
				|| scr_device_button_check(0, gp_padu)
				|| scr_device_button_check(0, gp_select)
				|| scr_device_button_check(0, gp_shoulderl)
				|| scr_device_button_check(0, gp_shoulderlb)
				|| scr_device_button_check(0, gp_shoulderr)
				|| scr_device_button_check(0, gp_shoulderrb)
				|| scr_device_button_check(0, gp_start)
				|| scr_device_button_check(0, gp_stickl)
				|| scr_device_button_check(0, gp_stickr)
				|| (scr_device_axis_value(0, gp_axislh) < -0.3)
				|| (scr_device_axis_value(0, gp_axislv) < -0.3)
				|| (scr_device_axis_value(0, gp_axisrh) < -0.3)
				|| (scr_device_axis_value(0, gp_axisrv) < -0.3)
				|| (scr_device_axis_value(0, gp_axislh) > 0.3)
				|| (scr_device_axis_value(0, gp_axislv) > 0.3)
				|| (scr_device_axis_value(0, gp_axisrh) > 0.3)
				|| (scr_device_axis_value(0, gp_axisrv) > 0.3))
				{
					global.player_slot[1] = 0;
				}
			}
			else
			if (global.player_slot[1] != 1)
			{
				if (scr_device_button_check(1, gp_face1)
				|| scr_device_button_check(1, gp_face2)
				|| scr_device_button_check(1, gp_face3)
				|| scr_device_button_check(1, gp_face4)
				|| scr_device_button_check(1, gp_padd)
				|| scr_device_button_check(1, gp_padl)
				|| scr_device_button_check(1, gp_padr)
				|| scr_device_button_check(1, gp_padu)
				|| scr_device_button_check(1, gp_select)
				|| scr_device_button_check(1, gp_shoulderl)
				|| scr_device_button_check(1, gp_shoulderlb)
				|| scr_device_button_check(1, gp_shoulderr)
				|| scr_device_button_check(1, gp_shoulderrb)
				|| scr_device_button_check(1, gp_start)
				|| scr_device_button_check(1, gp_stickl)
				|| scr_device_button_check(1, gp_stickr)
				|| (scr_device_axis_value(1, gp_axislh) < -0.3)
				|| (scr_device_axis_value(1, gp_axislv) < -0.3)
				|| (scr_device_axis_value(1, gp_axisrh) < -0.3)
				|| (scr_device_axis_value(1, gp_axisrv) < -0.3)
				|| (scr_device_axis_value(1, gp_axislh) > 0.3)
				|| (scr_device_axis_value(1, gp_axislv) > 0.3)
				|| (scr_device_axis_value(1, gp_axisrh) > 0.3)
				|| (scr_device_axis_value(1, gp_axisrv) > 0.3))
				{
					global.player_slot[1] = 1;
				}
			}
		}
	}
	else
	if (os_type != os_windows || (global.max_players != 4 && !global.local_players_experiment))
	{
		/* Windows four-player routing runs once in Begin Step. */
		for (var i = 1; i <= global.max_players; i += 1)
		{
			global.player_slot[i] = i - 1;
		}
	}
}


///////////////////////////////////////////////////////////////
// Controller Connection/Disconnection Detection
///////////////////////////////////////////////////////////////

/// @function scr_debug_detect_controller_disconnections()
/* Checks for changes in gamepad connection status and updates debug info accordingly */
/* Desktop player ports stay fixed when another pad connects or disconnects.
   Only Switch controller support uses the Handheld slot offset. */
function scr_debug_detect_controller_disconnections()
{
	var _windows_ports = os_type == os_windows && (global.max_players == 4 || global.local_players_experiment);
	if (_windows_ports && !window_has_focus()) return;
	var _port_count = _windows_ports ? 12 : scr_device_get_device_count();
	for (var i = 0; i < _port_count; i++)
	{
		var connected = scr_device_is_connected(i);

		/* If a gamepad that was not connected is now connected... */
		if (!global.initial_gamepad_status[i]
		&& connected)
		{
			show_debug_message("Gamepad " + string(i) + " connected!");
			global.initial_gamepad_status[i] = true;

			if (os_type == os_switch
			&& (!scr_device_is_connected(0)
			|| scr_device_get_description(0) == "Handheld"))
			{
				for (var j = 1; j <= global.max_players; j += 1)
				{
					global.player_slot[j] = j;
				}
			}
			else
			if (os_type == os_switch)
			{
				for (var j = 1; j <= global.max_players; j += 1)
				{
					global.player_slot[j] = j - 1;
				}
			}
		}
		/* If a gamepad that was connected is now disconnected... */
		else
		if (global.initial_gamepad_status[i]
		&& !connected)
		{
			/* Capture the lost owner's port before Switch updates its slot offset. */
			var paused_owner_lost = global.pause && room == rm_pause
				&& global.player_slot[clamp(global.pause_player + 1, 1, global.max_players)] == i;
			show_debug_message("Gamepad " + string(i) + " disconnected!");
			global.initial_gamepad_status[i] = false;

			if (os_type == os_switch)
			{
				switch_controller_support_show();
			}

			var time_source = time_source_create(time_source_game, 2, time_source_units_frames, function()
			{
				set_controller_sprites_to_use();
			}, [], 1);
			time_source_start(time_source);

			if (os_type == os_switch
			&& (!scr_device_is_connected(0)
			|| scr_device_get_description(0) == "Handheld"))
			{
				for (var j = 1; j <= global.max_players; j += 1)
				{
					global.player_slot[j] = j;
				}
			}
			else
			if (os_type == os_switch)
			{
				for (var j = 1; j <= global.max_players; j += 1)
				{
					global.player_slot[j] = j - 1;
				}
			}

			if (paused_owner_lost)
			{
				/* Keep the current owner for keyboard recovery if no active pad remains. */
				for (var next_player = 1; next_player <= global.max_players; next_player++)
				{
					if (global.player_can_play[next_player]
					&& scr_device_is_connected(global.player_slot[next_player]))
					{
						global.pause_player = next_player - 1;
						break;
					}
				}

				with (obj_pause)
				{
					/* Cancel only pending binding capture, preserving its target and saved values. */
					input_key = false;
					can_remap_key = false;
					menu_delay = max(menu_delay, 3);
					menu_joystick_delay = max(menu_joystick_delay, 3);
					key_up = false;
					key_left = false;
					key_right = false;
					key_down = false;
					key_accept_pressed = false;
					key_accept_hold = false;
					key_accept_released = false;
					key_back_pressed = false;
				}
			}
		}
	}
}


///////////////////////////////////////////////////////////////
// Debug Screen Logic & Additional Debug Info
///////////////////////////////////////////////////////////////

/// @function scr_debug_draw_debug_logic()
/* Handles additional debug screen logic such as debug logging, mode toggling, */
/* mouse-based toggles, player info, and drawing extra debug sections */
function scr_debug_draw_debug_logic()
{
	if (global.debug_screen)
	{
		/* Hide on-screen controls when debug info is displayed */
		if (variable_instance_exists(self, "player_show_controls_alpha"))
		{
			for (var i = 1; i <= global.max_players; i += 1)
			{
				player_show_controls_alpha[i] = -10;
			}
		}

		#region /* Save debug info when F2 is pressed */
		if (keyboard_check_pressed(vk_f2))
		{
			scr_debug_save_manual_debug_info_dump();
		}
		#endregion /* Save debug info when F2 is pressed END */

		/* Toggle detailed/simplified debug mode when F4 is pressed */
		if (keyboard_check_pressed(vk_f4))
		{
			global.debug_detailed_mode = !global.debug_detailed_mode;
			scr_save_ini_open(game_save_id + "save_file/config.ini");
			ini_write_real("config", "debug_detailed_mode", global.debug_detailed_mode);
			ini_close();
		}

		if (global.enable_option_for_pc
		&& keyboard_check_pressed(vk_f6))
		{
			scr_debug_unlock_debug_menu();
		}

		if (scr_debug_should_use_compact_overlay())
		{
			scr_debug_draw_compact_overlay();
			return;
		}

		var version_y = 32;
		var display_y = 32;
		var d3d11_y = 64;

		#region /* --- On-Screen Instructions (for PC) --- */
		if (global.enable_option_for_pc
		&& global.controls_used_for_navigation != "gamepad")
		{
			draw_set_halign(fa_left);
			draw_set_valign(fa_top);

			/* Determine the starting Y position for instructions */
			var instructions_y = 8;

			/* Draw the header for the Instructions section */
			instructions_y = scr_draw_debug_header("Instructions", display_get_gui_width() * 0.5 - 100, instructions_y);

				/* Only display the instructions if the section is expanded */
				var _inst_collapsed = variable_struct_exists(global.debug_collapsed_sections, "Instructions") ? variable_struct_get(global.debug_collapsed_sections, "Instructions") : false;
				if (!_inst_collapsed)
			{
				/* Set larger text size if you prefer, multiply your default size */
				var instr_text_size = global.default_text_size * 1.0; /* Adjust as needed */
				draw_set_halign(fa_center);

				scr_draw_text_outlined(display_get_gui_width() * 0.5, instructions_y,
					"Press the F2 key to save debug information",
					instr_text_size, c_black, c_white, 1);
				instructions_y += 25;

				scr_draw_text_outlined(display_get_gui_width() * 0.5, instructions_y,
					"Press the F3 key to toggle debug screen",
					instr_text_size, c_black, c_white, 1);
				instructions_y += 25;

				scr_draw_text_outlined(display_get_gui_width() * 0.5, instructions_y,
					"Press the F4 key to toggle debug detailed mode",
					instr_text_size, c_black, c_white, 1);
				instructions_y += 25;

				if (!global.debug_menu_unlocked)
				{
					scr_draw_text_outlined(display_get_gui_width() * 0.5, instructions_y,
						"Press the F6 key to unlock the hidden Debug tab in Options",
						instr_text_size, c_black, c_yellow, 1);
					instructions_y += 25;
				}
				else
				{
					scr_draw_text_outlined(display_get_gui_width() * 0.5, instructions_y,
						"Debug tab unlocked in Options for this session",
						instr_text_size, c_black, c_lime, 1);
					instructions_y += 25;
				}

				scr_draw_text_outlined(display_get_gui_width() * 0.5, instructions_y,
					"Click on the debug headers to collapse sections",
					instr_text_size, c_black, c_white, 1);
			}
		}

		draw_set_halign(fa_left);
		draw_set_valign(fa_middle);
		scr_debug_draw_registry_item_lines("game_version", 32, version_y, fa_left, fa_middle);
		#endregion /* --- On-Screen Instructions (for PC) --- END */

		/* --- Top-right Display Info --- */
		draw_set_halign(fa_right);
		draw_set_valign(fa_middle);
		scr_debug_draw_registry_item_lines("display_info", display_get_gui_width() - 32, display_y, fa_right, fa_middle, global.default_text_size, 25, max(280, floor(display_get_gui_width() * 0.42)));
		scr_debug_draw_registry_item_lines("video_adapter", display_get_gui_width() - 32, d3d11_y, fa_right, fa_middle, global.default_text_size, 25, max(280, floor(display_get_gui_width() * 0.42)));

		/* --- Current Room Info at Bottom --- */
		scr_debug_draw_registry_item_lines("room_info", display_get_gui_width() * 0.5, display_get_gui_height() - 32, fa_center, fa_middle, global.default_text_size, 25, display_get_gui_width() - 64);

		/* --- Optimized Debug Text Sections --- */
		scr_debug_draw_optimized_text();
	}
}

///////////////////////////////////////////////////////////////
// Optimized Debug Text Sections
///////////////////////////////////////////////////////////////

/// @function scr_get_debug_level_loading_mode()
/* Returns a readable label for the current level-loading mode. */
function scr_get_debug_level_loading_mode()
{
	if (variable_global_exists("create_level_from_template")
	&& global.create_level_from_template)
	{
		return "template_official";
	}

	if (scr_is_loading_official_level())
	{
		return "official";
	}

	return "custom";
}

/// @function scr_debug_reset_level_load_snapshot()
/* Reset the stored load-time snapshot so each level load starts from a clean state. */
function scr_debug_reset_level_load_snapshot()
{
	global.debug_level_load_snapshot =
	{
		capture_reason: "uninitialized",
		load_mode: "",
		select_level_index: "",
		level_name: "",
		selected_official_level_id: "",
		active_official_level_id: "",
		object_placement_path: "",
		object_placement_exists: false,
		json_entry_count: 0,
		loaded_placed_object_count: 0,
		loaded_player1_start_count: 0,
		loaded_level_end_count: 0,
		room_name: "",
		timestamp: ""
	};

	scr_debug_reset_level_load_monitor();

	return global.debug_level_load_snapshot;
}

/// @function scr_debug_should_monitor_level_load()
/* Returns true only for gameplay entries that should auto-validate level loading. */
function scr_debug_should_monitor_level_load()
{
	return room == rm_leveleditor
		&& ((variable_global_exists("character_select_in_this_menu")
		&& global.character_select_in_this_menu == "main_game")
		|| (variable_global_exists("actually_play_edited_level")
		&& global.actually_play_edited_level));
}

/// @function scr_debug_reset_level_load_monitor()
/* Reset per-load validation state while preserving the short-term duplicate suppression window. */
function scr_debug_reset_level_load_monitor()
{
	var previous_signature = "";
	var previous_time = -30000;

	if (variable_global_exists("debug_level_load_monitor")
	&& is_struct(global.debug_level_load_monitor))
	{
		if (variable_struct_exists(global.debug_level_load_monitor, "last_error_signature"))
		{
			previous_signature = string(global.debug_level_load_monitor.last_error_signature);
		}

		if (variable_struct_exists(global.debug_level_load_monitor, "last_error_time"))
		{
			previous_time = real(global.debug_level_load_monitor.last_error_time);
		}
	}

	var validation_active = scr_debug_should_monitor_level_load();

	global.debug_level_load_monitor =
	{
		session_id: scr_format_timestamp(date_current_datetime()) + "_" + string(current_time),
		validation_pending: validation_active,
		validated: false,
		auto_log_saved: false,
		runtime_spawn_calls: 0,
		runtime_instances_created_total: 0,
		last_error_signature: previous_signature,
		last_error_time: previous_time,
		validation_result: validation_active ? "PENDING" : "INACTIVE",
		validation_delay_frames: 10,
		failure_reason: "",
		failure_signature: "",
		warning_reason: ""
	};

	if (validation_active)
	{
		scr_log("INFO", "LEVEL.LOAD", "load_begin",
			"session_id=" + string(global.debug_level_load_monitor.session_id)
			+ ", mode=" + scr_get_debug_level_loading_mode()
			+ ", level_name=" + (variable_global_exists("level_name") ? string(global.level_name) : ""));
	}

	return global.debug_level_load_monitor;
}

/// @function scr_debug_get_level_load_monitor()
/* Return the current level-load validation monitor, creating it on demand. */
function scr_debug_get_level_load_monitor()
{
	if (!variable_global_exists("debug_level_load_monitor")
	|| !is_struct(global.debug_level_load_monitor))
	{
		return scr_debug_reset_level_load_monitor();
	}

	return global.debug_level_load_monitor;
}

/// @function scr_debug_record_runtime_spawn_pass(created_instance_count)
/* Record how many gameplay instances a single placeholder spawn pass created. */
function scr_debug_record_runtime_spawn_pass(created_instance_count)
{
	var monitor = scr_debug_get_level_load_monitor();

	if (!scr_debug_should_monitor_level_load())
	{
		return monitor;
	}

	monitor.runtime_spawn_calls += 1;
	monitor.runtime_instances_created_total += max(0, floor(real(created_instance_count)));
	global.debug_level_load_monitor = monitor;

	return monitor;
}

/// @function scr_debug_get_level_identifier(level_loading_debug)
/* Resolve the best available level identifier for debug output and log naming. */
function scr_debug_get_level_identifier(level_loading_debug)
{
	var level_identifier = string(level_loading_debug.active_official_level_id);

	if (level_identifier == "")
	{
		level_identifier = string(level_loading_debug.level_name);
	}

	if (level_identifier == "")
	{
		level_identifier = string(level_loading_debug.custom_folder_name);
	}

	if (level_identifier == "")
	{
		level_identifier = "unknown_level";
	}

	return level_identifier;
}

/// @function scr_debug_get_recent_level_load_history()
/* Return the newest-first in-memory level-load validation history. */
function scr_debug_get_recent_level_load_history()
{
	if (!variable_global_exists("debug_recent_level_load_history")
	|| !is_array(global.debug_recent_level_load_history))
	{
		global.debug_recent_level_load_history = [];
	}

	return global.debug_recent_level_load_history;
}

/// @function scr_debug_record_level_load_history_entry(level_loading_debug, monitor)
/* Record one finished validation result for later viewing in the debug menu. */
function scr_debug_record_level_load_history_entry(level_loading_debug, monitor)
{
	var previous_history = scr_debug_get_recent_level_load_history();
	var updated_history = [];
	var history_limit = 5;

	updated_history[0] =
	{
		timestamp: scr_format_timestamp(date_current_datetime()),
		load_mode: string(level_loading_debug.load_mode),
		level_identifier: scr_debug_get_level_identifier(level_loading_debug),
		validation_result: string(monitor.validation_result),
		validation_summary: scr_debug_format_validation_summary(monitor.validation_result),
		auto_log_saved: monitor.auto_log_saved,
		session_id: string(monitor.session_id)
	};

	var entries_to_copy = min(history_limit - 1, array_length(previous_history));

	for (var history_index = 0; history_index < entries_to_copy; history_index++)
	{
		updated_history[history_index + 1] = previous_history[history_index];
	}

	global.debug_recent_level_load_history = updated_history;

	return updated_history;
}

/// @function scr_debug_cache_latest_level_load_error_log(log_file_path, level_identifier, failure_reason, validation_result, session_id, timestamp)
/* Cache the newest automatic level-load error log so the menu can display it without repeated folder scans. */
function scr_debug_cache_latest_level_load_error_log(log_file_path, level_identifier = "", failure_reason = "", validation_result = "", session_id = "", timestamp = "")
{
	var cached_path = string(log_file_path);

	if (cached_path == "")
	{
		global.debug_latest_level_load_error_log = undefined;
		global.debug_level_load_error_log_scan_complete = true;
		return undefined;
	}

	var cached_level_identifier = string(level_identifier);
	if (cached_level_identifier == "")
	{
		cached_level_identifier = "unknown_level";
	}

	var cached_timestamp = string(timestamp);
	if (cached_timestamp == "")
	{
		cached_timestamp = scr_format_timestamp(date_current_datetime());
	}

	global.debug_latest_level_load_error_log =
	{
		path: cached_path,
		display_path: scr_censor_game_save_id_for_display(cached_path),
		level_identifier: cached_level_identifier,
		failure_reason: string(failure_reason),
		validation_result: string(validation_result),
		session_id: string(session_id),
		saved_at: cached_timestamp
	};

	global.debug_level_load_error_log_scan_complete = true;

	return global.debug_latest_level_load_error_log;
}

/// @function scr_debug_read_level_load_error_log_metadata(log_file_path)
/* Read the minimum metadata needed to summarize a saved automatic level-load error log in the debug menu. */
function scr_debug_read_level_load_error_log_metadata(log_file_path)
{
	var cached_path = string(log_file_path);

	if (cached_path == ""
	|| !file_exists(cached_path))
	{
		return undefined;
	}

	ini_open(cached_path);

	var cached_timestamp = ini_read_string("Log Metadata", "Timestamp", "");
	var level_identifier = ini_read_string("Level Loading", "active_official_level_id", "");
	if (level_identifier == "")
	{
		level_identifier = ini_read_string("Level Loading", "global.level_name", "");
	}
	if (level_identifier == "")
	{
		level_identifier = ini_read_string("Level Loading", "custom_folder_name", "");
	}
	if (level_identifier == "")
	{
		level_identifier = "unknown_level";
	}

	var failure_reason = ini_read_string("Auto Level Load Error", "failure_reason", "");
	var validation_result = ini_read_string("Auto Level Load Error", "validation_result", "");
	if (validation_result == "")
	{
		validation_result = ini_read_string("Level Loading", "validation_result", "");
	}

	var session_id = ini_read_string("Auto Level Load Error", "session_id", "");
	if (session_id == "")
	{
		session_id = ini_read_string("Level Loading", "monitor_session_id", "");
	}

	ini_close();

	return scr_debug_cache_latest_level_load_error_log(cached_path, level_identifier, failure_reason, validation_result, session_id, cached_timestamp);
}

/// @function scr_debug_get_latest_level_load_error_log(force_refresh)
/* Return cached automatic level-load error metadata, performing a single fallback folder scan when needed. */
function scr_debug_get_latest_level_load_error_log(force_refresh = false)
{
	if (force_refresh)
	{
		global.debug_latest_level_load_error_log = undefined;
		global.debug_level_load_error_log_scan_complete = false;
	}

	if (variable_global_exists("debug_latest_level_load_error_log")
	&& is_struct(global.debug_latest_level_load_error_log)
	&& string(global.debug_latest_level_load_error_log.path) != "")
	{
		return global.debug_latest_level_load_error_log;
	}

	if (variable_global_exists("debug_level_load_error_log_scan_complete")
	&& global.debug_level_load_error_log_scan_complete)
	{
		return undefined;
	}

	global.debug_level_load_error_log_scan_complete = true;

	var logs_folder = game_save_id + "debug_logs/level_load_error/";
	if (!directory_exists(logs_folder))
	{
		return undefined;
	}

	var latest_log_name = "";
	var latest_log_path = "";
	var found_file = file_find_first(logs_folder + "*.ini", 0);

	if (found_file != "")
	{
		while (found_file != "")
		{
			var candidate_name = string(found_file);
			var candidate_path = logs_folder + candidate_name;

			if (file_exists(candidate_path)
			&& (latest_log_name == ""
			|| candidate_name > latest_log_name))
			{
				latest_log_name = candidate_name;
				latest_log_path = candidate_path;
			}

			found_file = file_find_next();
		}

		file_find_close();
	}

	if (latest_log_path == "")
	{
		return undefined;
	}

	return scr_debug_read_level_load_error_log_metadata(latest_log_path);
}

/// @function scr_debug_save_manual_debug_info_dump()
/* Save a manual debug dump to the dedicated manual_debug_info folder. */
function scr_debug_get_manual_debug_info_folder(create_if_missing = false)
{
	var logs_root = game_save_id + "debug_logs/";
	var logs_folder = logs_root + "manual_debug_info/";

	if (create_if_missing
	&& !directory_exists(logs_root))
	{
		directory_create(logs_root);
	}

	if (create_if_missing
	&& !directory_exists(logs_folder))
	{
		directory_create(logs_folder);
	}

	return logs_folder;
}

/// @function scr_debug_open_manual_debug_info_folder()
/* Open the folder that stores manual debug dumps, creating it if needed first. */
function scr_debug_open_manual_debug_info_folder()
{
	var logs_folder = scr_debug_get_manual_debug_info_folder(true);
	scr_open_folder(logs_folder);

	return logs_folder;
}

/// @function scr_debug_save_manual_debug_info_dump()
/* Save a manual debug dump to the dedicated manual_debug_info folder. */
function scr_debug_save_manual_debug_info_dump()
{
    // Unrestricted player dumps are retired. The telemetry page owns reviewed
    // manual drafts; selecting this legacy debug action cannot create a dump.
    global.debug_latest_manual_debug_dump_path = "";
    global.debug_latest_manual_debug_dump_saved_at = "";
    return "";
}

/// @function scr_debug_join_string_array(string_array)
/* Join a flat array of strings with "; " for compact debug output. */
function scr_debug_join_string_array(string_array)
{
	var output = "";

	for (var i = 0; i < array_length(string_array); i++)
	{
		if (i > 0)
		{
			output += "; ";
		}

		output += string(string_array[i]);
	}

	return output;
}

/// @function scr_debug_build_level_load_failure_signature(level_loading_debug, failure_reason)
/* Build a stable signature so rapid retries suppress duplicate auto-log files. */
function scr_debug_build_level_load_failure_signature(level_loading_debug, failure_reason)
{
	var level_identifier = scr_debug_get_level_identifier(level_loading_debug);

	return string(level_loading_debug.load_mode)
		+ "|"
		+ level_identifier
		+ "|"
		+ string(level_loading_debug.selected_official_level_id)
		+ "|"
		+ string(level_loading_debug.active_official_level_id)
		+ "|"
		+ string(failure_reason);
}

/// @function scr_debug_save_level_load_error_log(failure_reason, failure_signature)
/* Save a one-shot automatic level-load error dump without affecting normal gameplay flow. */
function scr_debug_save_level_load_error_log(failure_reason, failure_signature)
{
    // No failure signature, level title, creator, path or raw message is used.
    tlm_capture_crash("level_load", scr_telemetry_game_context());
    return "";
}

/// @function scr_debug_validate_level_load_after_stabilization(validation_delay_frames)
/* Run a one-shot conservative validation pass after gameplay objects have had time to spawn. */
function scr_debug_validate_level_load_after_stabilization(validation_delay_frames = 10)
{
	var monitor = scr_debug_get_level_load_monitor();

	monitor.validation_delay_frames = max(0, floor(real(validation_delay_frames)));

	if (!scr_debug_should_monitor_level_load())
	{
		monitor.validation_pending = false;
		monitor.validation_result = "INACTIVE";
		global.debug_level_load_monitor = monitor;
		return false;
	}

	if (monitor.validated)
	{
		global.debug_level_load_monitor = monitor;
		return string_pos(string(monitor.validation_result), "FAILED") == 1;
	}

	monitor.validation_pending = false;
	monitor.validated = true;

	var level_loading_debug = scr_get_level_loading_debug_data();
	var failure_messages = [];
	var warning_messages = [];

	if (level_loading_debug.expect_level_files
	&& !level_loading_debug.level_information_exists)
	{
		failure_messages[array_length(failure_messages)] = "missing level_information.ini";
	}

	if (level_loading_debug.expect_level_files
	&& !level_loading_debug.object_placement_exists)
	{
		failure_messages[array_length(failure_messages)] = "missing object_placement_all.json";
	}

	if (level_loading_debug.expect_level_files
	&& !level_loading_debug.background_path_exists)
	{
		failure_messages[array_length(failure_messages)] = "missing background directory";
	}

	if (level_loading_debug.expect_level_files
	&& level_loading_debug.object_placement_exists
	&& level_loading_debug.loaded_placed_object_count <= 0)
	{
		failure_messages[array_length(failure_messages)] = "0 objects loaded from object_placement_all.json";
	}

	if (level_loading_debug.expect_level_files
	&& level_loading_debug.loaded_player1_start_count <= 0)
	{
		failure_messages[array_length(failure_messages)] = "missing player1 start placeholder at load time";
	}

	if (level_loading_debug.expect_level_files
	&& level_loading_debug.loaded_level_end_count <= 0)
	{
		failure_messages[array_length(failure_messages)] = "missing level end placeholder at load time";
	}

	if (instance_number(obj_player) <= 0)
	{
		failure_messages[array_length(failure_messages)] = "no player instance after stabilization";
	}

	if (level_loading_debug.loaded_placed_object_count >= 25
	&& monitor.runtime_instances_created_total <= 0)
	{
		failure_messages[array_length(failure_messages)] = "25+ placed objects loaded but runtime spawn count stayed at 0";
	}

	if (string(level_loading_debug.selected_official_level_id) != ""
	&& string(level_loading_debug.active_official_level_id) != ""
	&& string(level_loading_debug.selected_official_level_id) != string(level_loading_debug.active_official_level_id))
	{
		warning_messages[array_length(warning_messages)] = "selected official ID and active official ID differ after stabilization";
	}

	if (level_loading_debug.loaded_placed_object_count >= 1
	&& level_loading_debug.loaded_placed_object_count <= 24
	&& monitor.runtime_instances_created_total <= 0)
	{
		warning_messages[array_length(warning_messages)] = "1-24 placed objects loaded but runtime spawn count stayed at 0";
	}

	var failure_reason = scr_debug_join_string_array(failure_messages);
	var warning_reason = scr_debug_join_string_array(warning_messages);

	monitor.failure_reason = failure_reason;
	monitor.warning_reason = warning_reason;
	monitor.failure_signature = "";

	var log_prefix = "session_id=" + string(monitor.session_id)
		+ ", selected_official_level_id=" + string(level_loading_debug.selected_official_level_id)
		+ ", active_official_level_id=" + string(level_loading_debug.active_official_level_id)
		+ ", loaded_placed_object_count=" + string(level_loading_debug.loaded_placed_object_count)
		+ ", runtime_spawn_calls=" + string(monitor.runtime_spawn_calls)
		+ ", runtime_instances_created_total=" + string(monitor.runtime_instances_created_total);

	if (array_length(failure_messages) > 0)
	{
		var failure_signature = scr_debug_build_level_load_failure_signature(level_loading_debug, failure_reason);
		var duplicate_error = false;

		monitor.failure_signature = failure_signature;
		monitor.validation_result = "FAILED: " + failure_reason;

		scr_log("ERROR", "LEVEL.LOAD", "validation_failed",
			log_prefix + ", reason=" + failure_reason);

		if (string(monitor.last_error_signature) == failure_signature
		&& (current_time - real(monitor.last_error_time)) < 30000)
		{
			duplicate_error = true;
		}

		if (duplicate_error)
		{
			scr_log("WARN", "LEVEL.LOAD", "duplicate_error_suppressed",
				"session_id=" + string(monitor.session_id)
				+ ", failure_signature="
				+ failure_signature);
		}
		else
		if (!monitor.auto_log_saved)
		{
			scr_debug_save_level_load_error_log(failure_reason, failure_signature);
			monitor.auto_log_saved = true;
			monitor.last_error_signature = failure_signature;
			monitor.last_error_time = current_time;
		}
	}
	else
	if (array_length(warning_messages) > 0)
	{
		monitor.validation_result = "WARNING: " + warning_reason;

		scr_log("WARN", "LEVEL.LOAD", "validation_warning",
			log_prefix + ", reason=" + warning_reason);
	}
	else
	{
		monitor.validation_result = "OK";

		scr_log("INFO", "LEVEL.LOAD", "validation_ok",
			log_prefix + ", result=OK");
	}

	global.debug_level_load_monitor = monitor;
	scr_debug_record_level_load_history_entry(level_loading_debug, monitor);

	return array_length(failure_messages) > 0;
}

/// @function scr_debug_get_level_load_snapshot()
/* Return the current snapshot, lazily creating it when needed. */
function scr_debug_get_level_load_snapshot()
{
	if (!variable_global_exists("debug_level_load_snapshot")
	|| !is_struct(global.debug_level_load_snapshot))
	{
		return scr_debug_reset_level_load_snapshot();
	}

	return global.debug_level_load_snapshot;
}

/// @function scr_debug_refresh_level_load_snapshot()
/* Refresh marker counts after room instances finish creating, without losing the earlier JSON snapshot. */
function scr_debug_refresh_level_load_snapshot()
{
	var snapshot = scr_debug_get_level_load_snapshot();

	snapshot.load_mode = scr_get_debug_level_loading_mode();
	snapshot.select_level_index = variable_global_exists("select_level_index") ? string(global.select_level_index) : "";
	snapshot.level_name = variable_global_exists("level_name") ? string(global.level_name) : "";
	snapshot.selected_official_level_id = scr_get_selected_official_level_id();
	snapshot.active_official_level_id = scr_get_active_official_level_id();
	snapshot.loaded_player1_start_count = instance_number(obj_level_player1_start);
	snapshot.loaded_level_end_count = instance_number(obj_level_end);
	snapshot.room_name = room_get_name(room);
	snapshot.timestamp = scr_format_timestamp(date_current_datetime());

	global.debug_level_load_snapshot = snapshot;

	return snapshot;
}

/// @function scr_debug_capture_level_load_snapshot(capture_reason, object_placement_path, object_placement_exists, json_entry_count, loaded_placed_object_count)
/* Capture the load-time object counts before gameplay cleanup or deactivation changes what is live on screen. */
function scr_debug_capture_level_load_snapshot(capture_reason = "", object_placement_path = undefined, object_placement_exists = undefined, json_entry_count = undefined, loaded_placed_object_count = undefined)
{
	var snapshot = scr_debug_get_level_load_snapshot();
	var monitor = scr_debug_get_level_load_monitor();

	if (string(capture_reason) != "")
	{
		snapshot.capture_reason = string(capture_reason);
	}

	if (!is_undefined(object_placement_path))
	{
		snapshot.object_placement_path = string(object_placement_path);
	}

	if (!is_undefined(object_placement_exists))
	{
		snapshot.object_placement_exists = object_placement_exists;
	}

	if (!is_undefined(json_entry_count))
	{
		snapshot.json_entry_count = max(0, floor(real(json_entry_count)));
	}

	if (!is_undefined(loaded_placed_object_count))
	{
		snapshot.loaded_placed_object_count = max(0, floor(real(loaded_placed_object_count)));
	}

	global.debug_level_load_snapshot = snapshot;

	if (scr_debug_should_monitor_level_load())
	{
		var capture_details = "session_id=" + string(monitor.session_id)
			+ ", object_placement_exists=" + string(snapshot.object_placement_exists)
			+ ", json_entry_count=" + string(snapshot.json_entry_count)
			+ ", loaded_placed_object_count=" + string(snapshot.loaded_placed_object_count)
			+ ", object_placement_path="
			+ scr_censor_game_save_id_for_display(snapshot.object_placement_path);

		switch (string(snapshot.capture_reason))
		{
			case "json_loaded":
				scr_log("INFO", "LEVEL.LOAD", "json_loaded", capture_details);
				break;

			case "json_missing":
				scr_log("ERROR", "LEVEL.LOAD", "json_missing", capture_details);
				break;
		}
	}

	return scr_debug_refresh_level_load_snapshot();
}

/// @function scr_get_level_loading_debug_data()
/* Collects the current level-loading state and resolved file paths for the debug screen/logs. */
function scr_get_level_loading_debug_data()
{
	var is_official_level = scr_is_loading_official_level();
	var custom_folder_name = scr_get_custom_level_folder_name();
	var level_information_path = "";
	var object_placement_path = "";
	var background_path = "";
	var load_snapshot = scr_debug_get_level_load_snapshot();
	var load_monitor = scr_debug_get_level_load_monitor();
	var expect_level_files = instance_exists(obj_camera);

	if (is_official_level)
	{
		level_information_path = scr_get_official_level_file_path("", "data", "level_information.ini");
		object_placement_path = scr_get_official_level_file_path("", "data", "object_placement_all.json");
		background_path = scr_get_official_level_directory("", "background");
	}
	else
	{
		level_information_path = global.use_temp_or_working + "custom_levels/" + custom_folder_name + "/data/level_information.ini";
		object_placement_path = global.use_temp_or_working + "custom_levels/" + custom_folder_name + "/data/object_placement_all.json";
		background_path = global.use_temp_or_working + "custom_levels/" + custom_folder_name + "/background/";
	}

	var after_goal_value = "n/a";
	var level_information_exists = file_exists(level_information_path);
	var object_placement_exists = file_exists(object_placement_path);
	var background_path_exists = directory_exists(background_path);
	var load_snapshot_status = "OK";

	if (instance_exists(obj_camera)
	&& variable_instance_exists(obj_camera, "after_goal_go_to_this_level"))
	{
		after_goal_value = string(obj_camera.after_goal_go_to_this_level);
	}

	if (expect_level_files
	&& (!level_information_exists
	|| !object_placement_exists
	|| !background_path_exists))
	{
		load_snapshot_status = "FAILED: missing files";
	}
	else
	if (expect_level_files
	&& object_placement_exists
	&& load_snapshot.loaded_placed_object_count <= 0)
	{
		load_snapshot_status = "FAILED: 0 objects loaded";
	}

	return {
		load_mode: scr_get_debug_level_loading_mode(),
		character_select_menu: variable_global_exists("character_select_in_this_menu") ? string(global.character_select_in_this_menu) : "",
		create_level_from_template: variable_global_exists("create_level_from_template") ? string(global.create_level_from_template) : "",
		select_level_index: variable_global_exists("select_level_index") ? string(global.select_level_index) : "",
		level_name: variable_global_exists("level_name") ? string(global.level_name) : "",
		level_folder_name: variable_global_exists("level_folder_name") ? string(global.level_folder_name) : "",
		level_description: variable_global_exists("level_description") ? string(global.level_description) : "",
		selected_official_level_id: scr_get_selected_official_level_id(),
		active_official_level_id: scr_get_active_official_level_id(),
		custom_folder_name: custom_folder_name,
		level_information_path: level_information_path,
		level_information_exists: level_information_exists,
		object_placement_path: object_placement_path,
		object_placement_exists: object_placement_exists,
		background_path: background_path,
		background_path_exists: background_path_exists,
		path_to_use: variable_global_exists("path_to_use") ? string(global.path_to_use) : "",
		load_snapshot_reason: load_snapshot.capture_reason,
		load_snapshot_status: load_snapshot_status,
		load_snapshot_timestamp: load_snapshot.timestamp,
		load_snapshot_json_entry_count: load_snapshot.json_entry_count,
		monitor_session_id: load_monitor.session_id,
		monitor_active: scr_debug_should_monitor_level_load(),
		validation_pending: load_monitor.validation_pending,
		validation_result: load_monitor.validation_result,
		validation_delay_frames: load_monitor.validation_delay_frames,
		auto_log_saved: load_monitor.auto_log_saved,
		runtime_spawn_calls: load_monitor.runtime_spawn_calls,
		runtime_instances_created_total: load_monitor.runtime_instances_created_total,
		failure_reason: load_monitor.failure_reason,
		failure_signature: load_monitor.failure_signature,
		warning_reason: load_monitor.warning_reason,
		loaded_player1_start_count: load_snapshot.loaded_player1_start_count,
		current_live_player1_start_count: instance_number(obj_level_player1_start),
		loaded_level_end_count: load_snapshot.loaded_level_end_count,
		current_live_level_end_count: instance_number(obj_level_end),
		loaded_placed_object_count: load_snapshot.loaded_placed_object_count,
		current_live_placed_object_count: instance_number(obj_leveleditor_placed_object),
		player1_start_count: instance_number(obj_level_player1_start),
		level_end_count: instance_number(obj_level_end),
		placed_object_count: instance_number(obj_leveleditor_placed_object),
		after_goal_go_to_this_level: after_goal_value,
		expect_level_files: expect_level_files
	};
}

/// @function scr_debug_format_resolved_path_summary(resolved_path, path_exists)
/* Formats a resolved path as a concise "found/missing" summary for on-screen debug text. */
function scr_debug_format_resolved_path_summary(resolved_path, path_exists)
{
	var display_path = scr_censor_game_save_id_for_display(string(resolved_path));

	if (display_path == "")
	{
		return "n/a";
	}

	if (path_exists)
	{
		return "found - " + display_path;
	}

	return "missing - expected at " + display_path;
}

/// @function scr_debug_format_snapshot_summary(load_snapshot_status, load_snapshot_reason)
/* Combines the high-level snapshot status and capture reason into one readable line. */
function scr_debug_format_snapshot_summary(load_snapshot_status, load_snapshot_reason)
{
	var snapshot_status = string(load_snapshot_status);
	var snapshot_reason = string(load_snapshot_reason);

	if (snapshot_reason == "")
	{
		return snapshot_status;
	}

	return snapshot_status + " - " + snapshot_reason;
}

/// @function scr_debug_format_validation_summary(validation_result)
/* Convert internal validation states into direct, human-readable on-screen wording. */
function scr_debug_format_validation_summary(validation_result)
{
	var summary = string(validation_result);

	if (summary == "OK")
	{
		return "PASS";
	}

	if (summary == "PENDING")
	{
		return "WAITING FOR POST-LOAD CHECK";
	}

	if (summary == "INACTIVE")
	{
		return "NOT ACTIVE IN THIS MODE";
	}

	if (string_pos(summary, "FAILED: ") == 1)
	{
		return "FAIL: " + string_delete(summary, 1, string_length("FAILED: "));
	}

	return summary;
}

/// @function scr_debug_format_loaded_live_summary(loaded_count, live_count)
/* Shows the load-time snapshot and the current live count in one compact string. */
function scr_debug_format_loaded_live_summary(loaded_count, live_count)
{
	return "loaded " + string(loaded_count) + ", still present now " + string(live_count);
}

/// @function scr_debug_format_runtime_spawn_pass_summary(spawn_pass_count)
/* Describe how many placed-object placeholders finished their spawn pass. */
function scr_debug_format_runtime_spawn_pass_summary(spawn_pass_count)
{
	return string(spawn_pass_count) + " placed-object placeholders processed";
}

/// @function scr_debug_format_runtime_instances_created_summary(created_count)
/* Describe how many gameplay instances were created from placed-object placeholders. */
function scr_debug_format_runtime_instances_created_summary(created_count)
{
	return string(created_count) + " created from placed-object placeholders";
}

/// @function scr_debug_format_latest_level_load_error_summary(level_load_error_log)
/* Build the one-line summary shown for the newest saved automatic level-load error log. */
function scr_debug_format_latest_level_load_error_summary(level_load_error_log)
{
	if (!is_struct(level_load_error_log))
	{
		return "";
	}

	return string(level_load_error_log.saved_at)
		+ " - "
		+ string(level_load_error_log.level_identifier)
		+ " - "
		+ string(level_load_error_log.display_path);
}

/// @function scr_debug_format_recent_level_load_history_entry(history_entry)
/* Build the one-line summary shown for each recent validation result in the debug menu. */
function scr_debug_format_recent_level_load_history_entry(history_entry)
{
	if (!is_struct(history_entry))
	{
		return "";
	}

	return string(history_entry.timestamp)
		+ " | "
		+ string(history_entry.load_mode)
		+ " | "
		+ string(history_entry.level_identifier)
		+ " | "
		+ string(history_entry.validation_summary);
}

/// @function scr_debug_is_integer_string(value_to_check)
/* Returns true when the supplied string is a signed integer. */
function scr_debug_is_integer_string(value_to_check)
{
	var value_string = string(value_to_check);
	var string_length_value = string_length(value_string);

	if (string_length_value <= 0)
	{
		return false;
	}

	var first_index = 1;

	if (string_copy(value_string, 1, 1) == "-")
	{
		if (string_length_value == 1)
		{
			return false;
		}

		first_index = 2;
	}

	for (var i = first_index; i <= string_length_value; i++)
	{
		var character = string_copy(value_string, i, 1);

		if (character < "0"
		|| character > "9")
		{
			return false;
		}
	}

	return true;
}

/// @function scr_debug_format_level_folder_display(is_official_level, tracked_level_folder_name, custom_folder_name)
/* Formats the folder line so official loads do not look like missing custom-folder data. */
function scr_debug_format_level_folder_display(is_official_level, tracked_level_folder_name, custom_folder_name)
{
	var tracked_folder_name = string(tracked_level_folder_name);

	if (tracked_folder_name != "")
	{
		return tracked_folder_name;
	}

	if (!is_official_level)
	{
		var active_custom_folder_name = string(custom_folder_name);

		if (active_custom_folder_name != "")
		{
			return active_custom_folder_name;
		}
	}

	return "n/a";
}

/// @function scr_debug_format_after_goal_display(after_goal_value)
/* Converts sentinel after-goal values into readable text for screenshots and reports. */
function scr_debug_format_after_goal_display(after_goal_value)
{
	var display_value = string(after_goal_value);

	if (display_value == ""
	|| display_value == "n/a")
	{
		return "n/a";
	}

	if (!scr_debug_is_integer_string(display_value))
	{
		return display_value;
	}

	var numeric_value = real(display_value);

	if (numeric_value == noone)
	{
		return "none (" + display_value + ")";
	}

	if (numeric_value >= 0)
	{
		return "level index " + display_value;
	}

	return "sentinel (" + display_value + ")";
}

/// @function scr_debug_draw_optimized_text()
/* Draws a series of collapsible debug text sections. System, Player, Menu, Gamepad, and Switch info */
function scr_debug_draw_optimized_text()
{
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);

	var debug_text_y = 170;
	var section_spacing = 30;
	var system_items = ["current_datetime", "current_level_clear_rate", "doing_clear_check_character", "doing_clear_check_level"];
	var player_items = ["player_position", "player_speed", "player_image_index", "player_image_speed", "player_on_ground", "player_cutscene_time", "player_can_play", "player_slots", "controller_slot"];
	var menu_items = ["current_menu", "level_editor_menu", "in_character_select_menu", "in_settings_menu", "in_online_download_list_menu", "can_navigate_settings_sidebar", "controls_used_for_navigation", "scrolling_menu_with_mousewheel", "menu_navigation_speed", "menu_cursor_y_position", "menu_y_offset", "menu_y_offset_real", "menu_delay", "menu_joystick_delay"];
	var online_items = ["online_token_status", "thumbnail_sprite", "info_queue_index", "content_type", "online_content_data_level", "online_content_data_character", "selected_online_download_index", "automatically_play_downloaded_level"];

	#region /* Section 1: System Information */
	if (scr_debug_any_visible_registry_lines(system_items))
	{
		debug_text_y = scr_draw_debug_header("System Information", 32, debug_text_y);

		var _sys_collapsed = variable_struct_exists(global.debug_collapsed_sections, "System Information") ? variable_struct_get(global.debug_collapsed_sections, "System Information") : false;
		if (!_sys_collapsed)
		{
			for (var system_index = 0; system_index < array_length(system_items); system_index++)
			{
				debug_text_y = scr_debug_draw_registry_item_lines(system_items[system_index], 32, debug_text_y);
			}
		}

		debug_text_y += section_spacing;
	}
	#endregion /* Section 1: System Information END */

	#region /* Section 2: Level Loading */
	if (scr_debug_item_has_overlay_lines("level_loading_summary"))
	{
		debug_text_y = scr_draw_debug_header("Level Loading", 32, debug_text_y);

		var _level_loading_collapsed = variable_struct_exists(global.debug_collapsed_sections, "Level Loading") ? variable_struct_get(global.debug_collapsed_sections, "Level Loading") : false;
		if (!_level_loading_collapsed)
		{
			debug_text_y = scr_debug_draw_registry_item_lines("level_loading_summary", 32, debug_text_y);
		}

		debug_text_y += section_spacing;
	}
	#endregion /* Section 2: Level Loading END */

	#region /* Section 3: Player Information */
	if (instance_exists(obj_camera)
	&& scr_debug_any_visible_registry_lines(player_items))
	{
		debug_text_y = scr_draw_debug_header("Player Information", 32, debug_text_y);

		var _player_collapsed = variable_struct_exists(global.debug_collapsed_sections, "Player Information") ? variable_struct_get(global.debug_collapsed_sections, "Player Information") : false;
		if (!_player_collapsed)
		{
			for (var player_item_index = 0; player_item_index < array_length(player_items); player_item_index++)
			{
				debug_text_y = scr_debug_draw_registry_item_lines(player_items[player_item_index], 32, debug_text_y);
			}
		}

		debug_text_y += section_spacing;
	}
	#endregion /* Section 3: Player Information END */

	#region /* Section 4: Menu Information */
	if (scr_debug_any_visible_registry_lines(menu_items))
	{
		debug_text_y = scr_draw_debug_header("Menu Information", 32, debug_text_y);

		var _menu_collapsed = variable_struct_exists(global.debug_collapsed_sections, "Menu Information") ? variable_struct_get(global.debug_collapsed_sections, "Menu Information") : false;
		if (!_menu_collapsed)
		{
			for (var menu_item_index = 0; menu_item_index < array_length(menu_items); menu_item_index++)
			{
				debug_text_y = scr_debug_draw_registry_item_lines(menu_items[menu_item_index], 32, debug_text_y);
			}
		}

		debug_text_y += section_spacing;
	}
	#endregion /* Section 4: Menu Information END */

	#region /* Section 5: Gamepad Information */
	if (scr_debug_item_has_overlay_lines("gamepad_descriptions"))
	{
		debug_text_y = scr_draw_debug_header("Gamepad Information", 32, debug_text_y);

		var _gamepad_collapsed = variable_struct_exists(global.debug_collapsed_sections, "Gamepad Information") ? variable_struct_get(global.debug_collapsed_sections, "Gamepad Information") : false;
		if (!_gamepad_collapsed)
		{
			debug_text_y = scr_debug_draw_registry_item_lines("gamepad_descriptions", 32, debug_text_y);
		}

		debug_text_y += section_spacing;
	}
	#endregion /* Section 5: Gamepad Information END */

	#region /* Section 6: Switch Information (only for Switch) */
	if (os_type == os_switch
	&& scr_debug_item_has_overlay_lines("switch_account_status"))
	{
		debug_text_y = scr_draw_debug_header("Switch Information", 32, debug_text_y);

		var _switch_collapsed = variable_struct_exists(global.debug_collapsed_sections, "Switch Information") ? variable_struct_get(global.debug_collapsed_sections, "Switch Information") : false;
		if (!_switch_collapsed)
		{
			debug_text_y = scr_debug_draw_registry_item_lines("switch_account_status", 32, debug_text_y);
		}

		debug_text_y += section_spacing;
	}
	#endregion /* Section 6: Switch Information (only for Switch) END */

	#region /* Section 7: Online Download Info */
	if (scr_debug_any_visible_registry_lines(online_items))
	{
		debug_text_y = scr_draw_debug_header("Online Download Info", 32, debug_text_y);

		var _odl_collapsed = variable_struct_exists(global.debug_collapsed_sections, "Online Download Info") ? variable_struct_get(global.debug_collapsed_sections, "Online Download Info") : false;
		if (!_odl_collapsed)
		{
			for (var online_item_index = 0; online_item_index < array_length(online_items); online_item_index++)
			{
				debug_text_y = scr_debug_draw_registry_item_lines(online_items[online_item_index], 32, debug_text_y);
			}
		}
	}
	#endregion /* Section 7: Online Download Info END */
}

/// @function scr_draw_debug_header(section_name, xx, yy)
/* Draws a clickable header for a debug section that can be collapsed/expanded */
function scr_draw_debug_header(section_name, xx, yy)
{
	var line_spacing = 25;
	var debug_header_outline_color = c_black;
	var debug_header_text_color = c_yellow;

	if (global.controls_used_for_navigation == "mouse"
	&& point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), xx, yy, xx + 400, yy + line_spacing + 10))
	{
		/* Highlight the header when the mouse is over it */
		debug_header_outline_color = c_yellow;
		debug_header_text_color = c_black;

		if (mouse_check_button_released(mb_left))
		{
				/* Toggle collapse state for this section using struct accessors */
				var _prev = variable_struct_exists(global.debug_collapsed_sections, section_name) ? variable_struct_get(global.debug_collapsed_sections, section_name) : false;
				var _cur = !_prev;
				variable_struct_set(global.debug_collapsed_sections, section_name, _cur);

				scr_save_ini_open(game_save_id + "save_file/config.ini");
				ini_write_real("debug_collapsed_sections", string(section_name), _cur);
				ini_close();
			}
		}

		var _isCollapsed = variable_struct_exists(global.debug_collapsed_sections, string(section_name)) ? variable_struct_get(global.debug_collapsed_sections, string(section_name)) : false;
		var debug_header_icon = (!_isCollapsed) ? "[+]" : "[-]";
		scr_draw_text_outlined(xx, yy, section_name + " " + string(debug_header_icon), global.default_text_size, debug_header_outline_color, debug_header_text_color);
	return yy + line_spacing;
}

/// @function scr_get_player_positions()
/* Returns an array of player positions from obj_camera, if available */
function scr_get_player_positions()
{
	var positions = [];

	if (instance_exists(obj_camera)
	&& is_array(obj_camera.player))
	{
		for (var i = 1; i <= global.max_players; i++)
		{
			if (array_length(obj_camera.player) > i
			&& instance_exists(obj_camera.player[i])
			&& obj_camera.player[i] > 0)
			{
				array_push(positions,
				{
					player_pos_id: i,
					player_pos_x: obj_camera.player[i].x,
					player_pos_y: obj_camera.player[i].y,
					player_speed: obj_camera.player[i].speed,
					player_image_index: obj_camera.player[i].image_index,
					player_image_speed: obj_camera.player[i].image_speed,
					player_on_ground: obj_camera.player[i].on_ground,
					player_cutscene_time: obj_camera.player[i].cutscene_time
				});
			}
		}
	}

	return positions;
}

/* Prototype input facade. Native input remains opt-in and fail-closed until a
   backend can establish device-source independence. The ordinary runner is the
   default on every platform. */
function scr_device_native_enabled()
{
	return os_type == os_windows && variable_global_exists("local_gamepad_backend")
		&& is_struct(global.local_gamepad_backend)
		&& variable_struct_exists(global.local_gamepad_backend, "active")
		&& global.local_gamepad_backend.active;
}

/* Explain the current backend separately from the choice for the next launch. */
function scr_device_backend_description()
{
	var description = scr_device_native_enabled()
		? l10n_text("Active controller input: GameInput.")
		: l10n_text("Active controller input: GameMaker.");
	if (global.gameinput_requested != global.gameinput_startup_requested)
		description += " " + l10n_text("Restart to apply the controller input choice.");
	if (!global.local_players_experiment)
		description += " " + l10n_text("GameInput requires Up to 8 Players.");
	if (global.gameinput_initialization_failed)
		description += " " + l10n_text("GameInput could not start. GameMaker controller input is being used.");
	return description + " " + l10n_text("Use a keyboard or mouse to change this choice if a controller does not respond.");
}

/* Match the runner deadzone before checking axes or neutral input. */
function scr_device_normalize_axis(_port, _value)
{
	var value = clamp(_value, -1, 1);
	var deadzone = variable_global_exists("local_gamepad_deadzones") ? global.local_gamepad_deadzones[_port] : 0;
	if (abs(value) <= deadzone || deadzone >= 1) return 0;
	return sign(value) * (abs(value) - deadzone) / (1 - deadzone);
}

/* Call once in Begin Step before any game or menu reads an input. */
function scr_device_snapshot_update()
{
	if (!scr_device_native_enabled()) return;
	var backend = global.local_gamepad_backend;
	if (!variable_struct_exists(backend, "is_source_unique"))
	{
		global.local_gamepad_snapshot = [];
		return;
	}
	/* Protect assigned ports, including disconnected players, before the native
	   adapter reuses a vacant slot for a newly connected device. */
	if (variable_struct_exists(backend, "set_reserved_slots"))
	{
		var reserved = array_create(12, false);
		if (variable_global_exists("local_player_router"))
		{
			var router = global.local_player_router;
			for (var player = 1; player < array_length(router.ports); player++)
			{
				var port = router.ports[player];
				if (port >= 0 && port < 12) reserved[port] = true;
			}
		}
		var mask = 0;
		for (var port = 0; port < 12; port++) if (reserved[port]) mask += 1 << port;
		backend.set_reserved_slots(mask);
	}
	var focus = window_has_focus();
	backend.refresh(focus);
	var buttons = [gp_face1, gp_face2, gp_face3, gp_face4, gp_shoulderl, gp_shoulderr,
		gp_shoulderlb, gp_shoulderrb, gp_select, gp_start, gp_stickl, gp_stickr,
		gp_padu, gp_padd, gp_padl, gp_padr];
	var axes = [gp_axislh, gp_axislv, gp_axisrh, gp_axisrv];
	if (!variable_global_exists("local_gamepad_snapshot")) global.local_gamepad_snapshot = [];
	var old = global.local_gamepad_snapshot;
	var result = [];
	var limit = min(12, backend.device_count());
	var identities = array_create(limit, "");
	for (var port = 0; port < limit; port++)
	{
		if (focus && backend.device_connected(port) == true) identities[port] = backend.device_id(port);
	}
	for (var port = 0; port < limit; port++)
	{
		var previous = port < array_length(old) ? old[port] : undefined;
		var reported = focus && backend.device_connected(port) == true;
		var connected = reported && backend.is_source_unique(port) == true;
		var identity = connected ? identities[port] : "";
		if (string_length(identity) != 64 || identity == "0000000000000000000000000000000000000000000000000000000000000000") connected = false;
		for (var other_port = 0; other_port < limit; other_port++)
		{
			if (other_port != port && identity != "" && identity == identities[other_port]) connected = false;
		}
		var same = connected && !is_undefined(previous) && previous.connected && previous.identity == identity;
		var raw = array_create(array_length(buttons), false);
		var values = array_create(array_length(axes), 0);
		var neutral = true;
		if (connected)
		{
			for (var b = 0; b < array_length(buttons); b++)
			{
				raw[b] = backend.device_button(port, b) >= 0.5;
				if (raw[b]) neutral = false;
			}
			for (var a = 0; a < array_length(axes); a++)
			{
				values[a] = backend.device_axis(port, a);
				if (abs(scr_device_normalize_axis(port, values[a])) > 0.3) neutral = false;
			}
		}
		var armed = connected && ((same && previous.armed) || neutral);
		var now = array_create(array_length(buttons), false);
		var pressed = array_create(array_length(buttons), false);
		var released = array_create(array_length(buttons), false);
		if (armed)
		{
			for (var b = 0; b < array_length(buttons); b++)
			{
				now[b] = raw[b];
				var was = same && previous.armed && previous.now[b];
				pressed[b] = now[b] && !was;
				released[b] = !now[b] && was;
			}
		}
		else values = array_create(array_length(axes), 0);
		array_push(result, { reported: reported, connected: connected, identity: identity, armed: armed,
			now: now, pressed: pressed, released: released, axes: values });
	}
	global.local_gamepad_snapshot = result;
}

function scr_device_snapshot(_port)
{
	if (_port < 0 || !variable_global_exists("local_gamepad_snapshot")
	|| _port >= array_length(global.local_gamepad_snapshot)) return undefined;
	return global.local_gamepad_snapshot[_port];
}
function scr_device_button_index(_button)
{
	var buttons = [gp_face1, gp_face2, gp_face3, gp_face4, gp_shoulderl, gp_shoulderr,
		gp_shoulderlb, gp_shoulderrb, gp_select, gp_start, gp_stickl, gp_stickr,
		gp_padu, gp_padd, gp_padl, gp_padr];
	for (var i = 0; i < array_length(buttons); i++) if (_button == buttons[i]) return i;
	return -1;
}
function scr_device_button_check(_port, _button)
{
	if (!scr_device_native_enabled()) return gamepad_button_check(_port, _button);
	var snapshot = scr_device_snapshot(_port), index = scr_device_button_index(_button);
	return !is_undefined(snapshot) && index >= 0 && snapshot.now[index];
}
function scr_device_button_check_pressed(_port, _button)
{
	if (!scr_device_native_enabled()) return gamepad_button_check_pressed(_port, _button);
	var snapshot = scr_device_snapshot(_port), index = scr_device_button_index(_button);
	return !is_undefined(snapshot) && index >= 0 && snapshot.pressed[index];
}
function scr_device_button_check_released(_port, _button)
{
	if (!scr_device_native_enabled()) return gamepad_button_check_released(_port, _button);
	var snapshot = scr_device_snapshot(_port), index = scr_device_button_index(_button);
	return !is_undefined(snapshot) && index >= 0 && snapshot.released[index];
}
function scr_device_axis_value(_port, _axis)
{
	if (!scr_device_native_enabled()) return gamepad_axis_value(_port, _axis);
	var snapshot = scr_device_snapshot(_port);
	if (is_undefined(snapshot)) return 0;
	var axes = [gp_axislh, gp_axislv, gp_axisrh, gp_axisrv];
	for (var i = 0; i < array_length(axes); i++)
	{
		if (_axis != axes[i]) continue;
		return scr_device_normalize_axis(_port, snapshot.axes[i]);
	}
	return 0;
}
function scr_device_is_connected(_port)
{
	if (!scr_device_native_enabled()) return gamepad_is_connected(_port);
	var snapshot = scr_device_snapshot(_port);
	return !is_undefined(snapshot) && snapshot.connected;
}
/* Report rejected devices for troubleshooting without allowing them to join. */
function scr_device_is_reported(_port)
{
	if (!scr_device_native_enabled()) return gamepad_is_connected(_port);
	var snapshot = scr_device_snapshot(_port);
	return !is_undefined(snapshot) && snapshot.reported;
}
function scr_device_reported_name(_port)
{
	if (!scr_device_native_enabled()) return gamepad_get_description(_port);
	return scr_device_is_reported(_port) ? global.local_gamepad_backend.device_name(_port) : "";
}
function scr_device_reported_reason(_port)
{
	if (!scr_device_native_enabled() || !scr_device_is_reported(_port)) return "";
	var backend = global.local_gamepad_backend;
	if (!variable_struct_exists(backend, "device_reason")) return "";
	return backend.device_reason(_port);
}
function scr_device_get_device_count()
{
	if (!scr_device_native_enabled()) return gamepad_get_device_count();
	return variable_global_exists("local_gamepad_snapshot") ? array_length(global.local_gamepad_snapshot) : 0;
}
function scr_device_get_description(_port)
{
	if (!scr_device_native_enabled()) return gamepad_get_description(_port);
	return scr_device_is_connected(_port) ? global.local_gamepad_backend.device_name(_port) : "";
}
function scr_device_get_guid(_port)
{
	if (!scr_device_native_enabled()) return gamepad_get_guid(_port);
	var snapshot = scr_device_snapshot(_port);
	return is_undefined(snapshot) ? "" : snapshot.identity;
}
/* Generic shape labels can use the existing shape glyphs. They do not prove
   a particular controller brand or distinguish PS4 from PS5. */
function scr_device_shape_prompts(_port)
{
	if (!scr_device_native_enabled() || !scr_device_is_connected(_port)) return false;
	var backend = global.local_gamepad_backend;
	if (!variable_struct_exists(backend, "device_label")) return false;
	var label = backend.device_label(_port, 0);
	return label >= 78 && label <= 81;
}
function scr_device_set_vibration(_port, _left, _right)
{
	if (!scr_device_native_enabled()) { gamepad_set_vibration(_port, _left, _right); return; }
	if (scr_device_is_connected(_port)) global.local_gamepad_backend.device_rumble(_port, _left, _right);
}
function scr_device_set_axis_deadzone(_port, _deadzone)
{
	if (!scr_device_native_enabled()) { gamepad_set_axis_deadzone(_port, _deadzone); return; }
	if (_port < 0 || _port >= 12) return;
	if (!variable_global_exists("local_gamepad_deadzones")) global.local_gamepad_deadzones = array_create(12, 0);
	global.local_gamepad_deadzones[_port] = clamp(_deadzone, 0, 1);
}

/* Prototype only: choose one backend at startup, before seats are created.
   Never change the meaning of an assigned slot during an active session. */
function scr_device_start_native_prototype()
{
	/* Backend selection occurs once, before player seats exist. */
	if (variable_global_exists("local_gamepad_backend_startup_attempted")) return scr_device_native_enabled();
	global.local_gamepad_backend_startup_attempted = true;
	if (os_type != os_windows || os_browser != browser_not_a_browser) return false;
	/* Keep the unverified native bridge inside the eight-seat test route. */
	if (!variable_global_exists("local_players_experiment") || !global.local_players_experiment) return false;
	/* The runner supports the tested DirectInput controllers. GameInput is opt-in. */
	if (!variable_global_exists("gameinput_startup_requested") || !global.gameinput_startup_requested) return false;
	if (sp_gameinput_init() != 1)
	{
		global.gameinput_initialization_failed = true;
		return false;
	}
	global.local_gamepad_backend = {
		active: true,
		set_reserved_slots: function(_mask) { sp_gameinput_reserved_slots(_mask); },
		refresh: function(_focused) { sp_gameinput_refresh(_focused ? 1 : 0); },
		device_count: function() { return sp_gameinput_device_count(); },
		device_connected: function(_port) { return sp_gameinput_connected(_port) == 1; },
		device_id: function(_port) { return sp_gameinput_id(_port); },
		device_name: function(_port) { return sp_gameinput_name(_port); },
		device_button: function(_port, _button) { return sp_gameinput_button(_port, _button); },
		device_axis: function(_port, _axis) { return sp_gameinput_axis(_port, _axis); },
		device_label: function(_port, _button) { return sp_gameinput_label(_port, _button); },
		device_rumble: function(_port, _left, _right) { sp_gameinput_rumble(_port, _left, _right); },
		device_reason: function(_port) { return sp_gameinput_reason(_port); },
		is_source_unique: function(_port) { return sp_gameinput_source_unique(_port) == 1; }
	};
	return true;
}


/* A session-only display for reviewing local controller tests in recordings. */
function scr_playtest_observation_init()
{
	var count = global.max_players + 1;
	playtest_capacity = global.max_players;
	playtest_layout_width = -1;
	playtest_layout_max_lines = -1;
	playtest_heading_cache = "";
	playtest_position_cache = "";
	playtest_detail_cache = "";
	playtest_heading_lines = [];
	playtest_position_lines = [];
	playtest_detail_lines = [];
	playtest_port = array_create(count, -1);
	playtest_actor = array_create(count, noone);
	playtest_connected = array_create(count, false);
	playtest_joined = array_create(count, false);
	playtest_binding = array_create(count);
	playtest_actions = [action.left, action.right, action.up, action.down];
	playtest_input_seen = array_create(count, false);
	playtest_move_seen = array_create(count, false);
	playtest_input_now = array_create(count, false);
	playtest_move_now = array_create(count, false);
	playtest_sample_valid = array_create(count, false);
	playtest_previous_x = array_create(count, 0);
	playtest_previous_y = array_create(count, 0);
	playtest_eligible = array_create(count, false);
	for (var p = 1; p < count; p++) playtest_binding[p] = array_create(8, noone);
	playtest_room = -1;
	playtest_enabled_before = false;
	playtest_focused_before = false;
	playtest_timer = 0;
	playtest_alpha = 0;
	playtest_peak = 0;
	playtest_denominator = 0;
	playtest_inputs = 0;
	playtest_moves = 0;
	playtest_shared = false;
}

/* Results describe the current routing epoch, not physical device identity. */
function scr_playtest_observation_reset()
{
	for (var p = 1; p <= global.max_players; p++)
	{
		playtest_input_seen[p] = false;
		playtest_move_seen[p] = false;
		playtest_input_now[p] = false;
		playtest_move_now[p] = false;
		playtest_sample_valid[p] = false;
		playtest_eligible[p] = false;
	}
	playtest_peak = 0;
	playtest_denominator = 0;
	playtest_inputs = 0;
	playtest_moves = 0;
	playtest_shared = false;
	playtest_timer = 0;
}

/* The runner must never receive an axis token as a button identifier. */
function scr_playtest_observation_valid_button(value)
{
	switch (value)
	{
		case gp_face1: case gp_face2: case gp_face3: case gp_face4:
		case gp_shoulderl: case gp_shoulderr: case gp_shoulderlb: case gp_shoulderrb:
		case gp_select: case gp_start: case gp_stickl: case gp_stickr:
		case gp_padu: case gp_padd: case gp_padl: case gp_padr: return true;
	}
	return false;
}

function scr_playtest_observation_step()
{
	if (playtest_capacity != global.max_players) scr_playtest_observation_init();
	var enabled = global.multiplayer_playtest_overlay;
	var focused = !scr_window_focus_options_available() || window_has_focus();
	if (!enabled || !focused)
	{
		if (playtest_enabled_before || playtest_focused_before) scr_playtest_observation_reset();
		playtest_enabled_before = false;
		playtest_focused_before = false;
		playtest_alpha = lerp(playtest_alpha, 0, 0.18);
		return;
	}

	var changed = !playtest_enabled_before || !playtest_focused_before || room != playtest_room;
	playtest_room = room;
	playtest_enabled_before = true;
	playtest_focused_before = true;
	for (var p = 1; p <= global.max_players; p++)
	{
		var port = global.player_slot[p];
		var connected = port >= 0 && scr_device_is_connected(port);
		var joined = global.player_can_play[p];
		var actor = noone;
		for (var i = 0; i < instance_number(obj_player); i++)
		{
			var candidate = instance_find(obj_player, i);
			if (candidate.player == p) { actor = candidate; break; }
		}
		if (port != playtest_port[p] || connected != playtest_connected[p]
		|| joined != playtest_joined[p] || actor != playtest_actor[p]) changed = true;
		playtest_port[p] = port;
		playtest_connected[p] = connected;
		playtest_joined[p] = joined;
		playtest_actor[p] = actor;
		for (var a = 0; a < 4; a++)
		{
			for (var binding = 1; binding <= 2; binding++)
			{
				var binding_index = a * 2 + binding - 1;
				var value = global.player_[inp.gp][p][binding][playtest_actions[a]];
				if (playtest_binding[p][binding_index] != value) changed = true;
				playtest_binding[p][binding_index] = value;
			}
		}
	}
	if (changed)
	{
		scr_playtest_observation_reset();
		playtest_timer = max(1, game_get_speed(gamespeed_fps)) * 6;
	}

	playtest_denominator = 0;
	playtest_inputs = 0;
	playtest_moves = 0;
	playtest_shared = false;
	var simultaneous = 0;
	for (var p = 1; p <= global.max_players; p++)
	{
		var port = playtest_port[p];
		var unique = true;
		if (port >= 0)
		{
			for (var q = 1; q <= global.max_players; q++)
			{
				if (q != p && playtest_joined[q] && playtest_connected[q] && playtest_port[q] == port) unique = false;
			}
		}
		var eligible = playtest_joined[p] && playtest_connected[p] && playtest_actor[p] != noone && unique;
		playtest_eligible[p] = eligible;
		playtest_input_now[p] = false;
		playtest_move_now[p] = false;
		if (playtest_joined[p] && playtest_connected[p] && !unique) playtest_shared = true;
		if (!eligible) continue;
		playtest_denominator++;
		if (!global.pause && playtest_actor[p].can_move)
		{
			for (var binding_index = 0; binding_index < 8; binding_index++)
			{
				var value = playtest_binding[p][binding_index];
				if (value != noone && (_joystick_axis(value, port)
				|| (scr_playtest_observation_valid_button(value) && _gamepad_button(value, 0, port)))) playtest_input_now[p] = true;
			}
			var actor = playtest_actor[p];
			if (playtest_sample_valid[p])
				playtest_move_now[p] = abs(actor.x - playtest_previous_x[p]) >= 0.5 || abs(actor.y - playtest_previous_y[p]) >= 0.5;
			playtest_previous_x[p] = actor.x;
			playtest_previous_y[p] = actor.y;
			playtest_sample_valid[p] = true;
		}
		else playtest_sample_valid[p] = false;
		if (playtest_input_now[p]) { playtest_input_seen[p] = true; simultaneous++; }
		if (playtest_move_now[p]) playtest_move_seen[p] = true;
		if (playtest_input_seen[p]) playtest_inputs++;
		if (playtest_move_seen[p]) playtest_moves++;
	}
	playtest_peak = max(playtest_peak, simultaneous);
	if (simultaneous > 0) playtest_timer = max(1, game_get_speed(gamespeed_fps)) * 6;
	else if (playtest_timer > 0) playtest_timer--;
	playtest_alpha = lerp(playtest_alpha, playtest_timer > 0 ? 1 : 0, 0.18);
}

/* Rebuild the wrapped labels only when their text, width or height changes. */
function scr_playtest_observation_wrap(value, width, max_lines)
{
	var lines = [];
	var current = "";
	for (var index = 1; index <= string_length(value); index++)
	{
		var character = string_char_at(value, index);
		if (character == "\n" || (current != "" && string_width(current + character) > width))
		{
			var remainder = "";
			if (character != "\n")
			{
				var split = string_last_pos(" ", current);
				if (split > 1)
				{
					remainder = string_copy(current, split + 1, string_length(current));
					current = string_copy(current, 1, split - 1);
				}
			}
			array_push(lines, current);
			if (array_length(lines) >= max_lines)
			{
				var last = lines[array_length(lines) - 1];
				while (string_length(last) > 0 && string_width(last + "...") > width)
					last = string_copy(last, 1, string_length(last) - 1);
				lines[array_length(lines) - 1] = last + "...";
				return lines;
			}
			current = remainder;
			if (character == "\n") continue;
		}
		if (current == "" && character == " ") continue;
		current += character;
	}
	array_push(lines, current);
	return lines;
}

function scr_playtest_observation_draw()
{
	if (playtest_alpha < 0.01 || !global.multiplayer_playtest_overlay || (playtest_denominator == 0 && !playtest_shared)) return;
	var width = display_get_gui_width();
	var height = display_get_gui_height();
	var saved_color = draw_get_color();
	var saved_alpha = draw_get_alpha();
	var saved_font = draw_get_font();
	var saved_halign = draw_get_halign();
	var saved_valign = draw_get_valign();
	draw_set_font(-1);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
	var line = max(14, string_height("Ag") + 2);
	var heading = l10n_text("Inputs: {a} eligible players", string(playtest_inputs) + "/" + string(playtest_denominator));
	var position_heading = l10n_text("Position changed: {a}", string(playtest_moves) + "/" + string(playtest_denominator));
	var detail = playtest_shared ? l10n_text("Shared port") : l10n_text("I=input M=position Peak: {a}", string(playtest_peak));
	var seat_width = string_width("P" + string(global.max_players) + "@99 I M") + 6;
	var desired_width = max(192, max(string_width(heading), max(string_width(position_heading), max(string_width(detail), seat_width * 2))) + 16);
	var panel_width = min(width - 8, min(max(192, floor(width * 0.62)), desired_width));
	var wrap_width = max(1, panel_width - 12);
	/* Keep at least one player row and a page label available. */
	var max_lines = max(1, floor((floor((height - 18) / line) - 2) / 3));
	if (playtest_layout_width != wrap_width || playtest_layout_max_lines != max_lines
	|| playtest_heading_cache != heading || playtest_position_cache != position_heading || playtest_detail_cache != detail)
	{
		playtest_heading_lines = scr_playtest_observation_wrap(heading, wrap_width, max_lines);
		playtest_position_lines = scr_playtest_observation_wrap(position_heading, wrap_width, max_lines);
		playtest_detail_lines = scr_playtest_observation_wrap(detail, wrap_width, max_lines);
		playtest_layout_width = wrap_width;
		playtest_layout_max_lines = max_lines;
		playtest_heading_cache = heading;
		playtest_position_cache = position_heading;
		playtest_detail_cache = detail;
	}
	var header_rows = array_length(playtest_heading_lines) + array_length(playtest_position_lines) + array_length(playtest_detail_lines);
	var columns = panel_width >= seat_width * 2 + 12 ? 2 : 1;
	var rows = ceil(global.max_players / columns);
	var visible_rows = max(1, floor((height - 18) / line) - header_rows);
	var pages = 1;
	if (rows > visible_rows)
	{
		visible_rows = max(1, visible_rows - 1);
		pages = ceil(rows / visible_rows);
	}
	var page = floor(current_time / 3000) % pages;
	var start_row = page * visible_rows;
	var rows_on_page = min(visible_rows, rows - start_row);
	var panel_height = line * (header_rows + rows_on_page + (pages > 1 ? 1 : 0)) + 10;
	var left = width - panel_width - 4 + (1 - playtest_alpha) * (panel_width + 4);
	var top = 4;
	draw_set_alpha(playtest_alpha * 0.82);
	draw_set_color(c_black);
	draw_rectangle(left, top, left + panel_width, top + panel_height, false);
	draw_set_alpha(playtest_alpha);
	draw_set_color(c_white);
	var draw_y = top + 4;
	for (var i = 0; i < array_length(playtest_heading_lines); i++) { draw_text(left + 6, draw_y, playtest_heading_lines[i]); draw_y += line; }
	for (var i = 0; i < array_length(playtest_position_lines); i++) { draw_text(left + 6, draw_y, playtest_position_lines[i]); draw_y += line; }
	for (var i = 0; i < array_length(playtest_detail_lines); i++) { draw_text(left + 6, draw_y, playtest_detail_lines[i]); draw_y += line; }
	if (pages > 1)
	{
		draw_text(left + 6, draw_y, l10n_text("Page {a}", string(page + 1) + "/" + string(pages)));
		draw_y += line;
	}
	for (var p = 1; p <= global.max_players; p++)
	{
		if (!playtest_eligible[p]) continue;
		var column = (p - 1) % columns;
		var row = floor((p - 1) / columns);
		if (row < start_row || row >= start_row + rows_on_page) continue;
		var xx = left + 6 + column * (panel_width - 12) / columns;
		var yy = draw_y + line * (row - start_row);
		draw_set_color(merge_color(global.player_color[p], c_white, 0.3));
		draw_text(xx, yy, "P" + string(p) + "@" + string(playtest_port[p])
			+ (playtest_input_now[p] ? " I" : (playtest_input_seen[p] ? " i" : " -"))
			+ (playtest_move_now[p] ? " M" : (playtest_move_seen[p] ? " m" : " -")));
	}
	draw_set_color(saved_color);
	draw_set_alpha(saved_alpha);
	draw_set_font(saved_font);
	draw_set_halign(saved_halign);
	draw_set_valign(saved_valign);
}
