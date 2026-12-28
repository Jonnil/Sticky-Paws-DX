function scr_player_move_pause()
{
	/* The first player requesting pause owns the transition this Step. */
	if (global.pause)
	{
		return;
	}

	var player_controller_is_connected = scr_device_is_connected(global.player_slot[player]);
	var pause_from_controller = controller_connected && player_controller_is_connected
		&& scr_device_button_check_pressed(global.player_slot[player], gp_start);
	var pause_from_controller_loss = controller_connected && !player_controller_is_connected;
	var pause_from_unfocus = scr_window_focus_options_available() && global.automatically_pause_when_window_is_unfocused && !window_has_focus();
	var pause_condition =
		pause_from_controller || pause_from_controller_loss ||
		pause_from_unfocus ||
		(keyboard_check_pressed(vk_escape)) ||
		(keyboard_check(vk_tab) && keyboard_check(vk_lshift)) ||
		(global.controls_used_for_navigation == "mouse" && mouse_check_button_released(mb_left) && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), display_get_gui_width() - 185, 0, display_get_gui_width(), 42)); /* Pause button appears in top right corner of screen when using mouse */

	if (pause_condition)
	{
		/* Show HUD elements */
		obj_camera.hud_show_lives_timer = global.hud_hide_time * 60;
		obj_camera.hud_show_defeats_timer = global.hud_hide_time * 60;
		obj_camera.hud_show_basic_collectibles_timer = global.hud_hide_time * 60;
		obj_camera.hud_show_big_collectibles_timer = global.hud_hide_time * 60;
		obj_camera.hud_show_key_fragment_timer = global.hud_hide_time * 60;
		obj_camera.hud_show_score_timer = global.hud_hide_time * 60;

		controller_connected = false;

		if (global.character_select_in_this_menu == "level_editor"
		&& !global.actually_play_edited_level
		&& global.play_edited_level)
		{
			/* Handle level editor pause logic */
			obj_camera.pause_playtest = true;
			obj_camera.black_screen_gui_alpha = 1;
			global.actually_play_edited_level = false;
			global.play_edited_level = false;
			global.level_score = 0;

			#region /* Save Level Information when in level editor */
			if (global.level_name != ""
			&& !global.actually_play_edited_level)
			{
				ini_open(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini");
				ini_write_real("info", "view_xview", camera_get_view_x(view_get_camera(view_current)));
				ini_write_real("info", "view_yview", camera_get_view_y(view_get_camera(view_current)));
				ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
			}
			#endregion /* Save Level Information when in level editor END */

			room_restart();
		}
		else
		{
			/* Keep the first snapshot while a deferred seat is still waiting. */
			scr_pause_capture_join_state();

			/* Handle normal pause logic */
			global.pause = true;

			#region /* What player should control the pause menu */
			if (pause_from_controller)
			{
				global.pause_player = player - 1;
			}
			else
			{
				for(var i = 1; i <= global.max_players; i += 1)
				{
					if (global.player_can_play[i])
					{
						global.pause_player = i - 1;
						break; /* exit the loop if a player can play */
					}
				}

				/* A disconnected pad must not leave the menu owned by an unusable pad. */
				if (pause_from_controller_loss)
				{
					for(var i = 1; i <= global.max_players; i += 1)
					{
						if (global.player_can_play[i]
						&& scr_device_is_connected(global.player_slot[i]))
						{
							global.pause_player = i - 1;
							break;
						}
					}
				}
			}
			#endregion /* What player should control the pause menu END */

			scr_delete_sprite_properly(global.pause_screenshot);
			global.pause_screenshot = noone;

			if (!pause_from_unfocus && surface_exists(application_surface))
			{
				var pause_width = surface_get_width(application_surface);
				var pause_height = surface_get_height(application_surface);

				if (pause_width > 0 && pause_height > 0)
				{
					global.pause_screenshot = sprite_create_from_surface(application_surface, 0, 0, pause_width, pause_height, 0, 0, 0, 0);
				}
			}

			room_persistent = true; /* Turn ON Room Persistency */
			global.pause_room = room;
			audio_pause_all();
			room_goto(rm_pause);
		}
	}
	else
	{
		room_persistent = false; /* Turn OFF Room Persistency */
	}
}

/* Capture the pausing player and seats until pending changes are resolved. */
function scr_pause_capture_join_state()
{
	if (obj_camera.pause_join_pending) return;
	obj_camera.pause_join_pending = true;
	obj_camera.pause_join_x = x;
	obj_camera.pause_join_y = y;
	obj_camera.pause_join_left = bbox_left - x;
	obj_camera.pause_join_top = bbox_top - y;
	obj_camera.pause_join_right = bbox_right - x;
	obj_camera.pause_join_bottom = bbox_bottom - y;
	for (var seat = 1; seat <= global.max_players; seat++)
	{
		obj_camera.pause_join_previous[seat] = global.player_can_play[seat];
	}
}

/* Keep a departed scene actor as an anchor until a selected replacement exists. */
function scr_player_finish_scene_departure()
{
	if (!scene_departure_pending || intro_animation != "") return false;
	if (scr_player_join_blocked_by_scene())
	{
		if (!scene_departure_scene_lock) scene_departure_restore_move = can_move;
		scene_departure_scene_lock = true;
		can_move = false;
		return true;
	}
	if (scene_departure_scene_lock)
	{
		scene_departure_scene_lock = false;
		if (!global.goal_active) can_move = scene_departure_restore_move;
	}
	if (global.player_can_play[player])
	{
		scene_departure_pending = false;
		return false;
	}
	if (instance_exists(obj_camera))
	{
		for (var seat = 1; seat <= global.max_players; seat++)
		{
			if (seat != player && global.player_can_play[seat] && instance_exists(obj_camera.player[seat]))
			{
				instance_destroy();
				return true;
			}
		}
	}
	return false;
}

/* Called by the persistent level camera after returning from pause. */
function scr_pause_reconcile_players()
{
	if (!pause_join_pending || global.pause || scr_ability_notice_blocks_players()
	|| scr_player_join_blocked_by_scene()) return;
	if (global.goal_active)
	{
		pause_join_pending = false;
		return;
	}
	if (global.player_lives < 1) return;

	var retry = false;
	for (var seat = 1; seat <= global.max_players; seat++)
	{
		if (pause_join_previous[seat] || !global.player_can_play[seat]
		|| instance_exists(player[seat])) continue;
		if (!can_spawn_player[seat])
		{
			retry = true;
			continue;
		}

		var has_player = instance_exists(obj_player);
		var start_x = pause_join_x;
		var start_y = pause_join_y;
		if (has_player)
		{
			var anchor = instance_nearest(start_x, start_y, obj_player);
			start_x = anchor.x;
			start_y = anchor.y;
		}
		var joined_player = instance_create_depth(start_x, start_y, 0, obj_player);
		player[seat] = joined_player;
		joined_player.custom_character = global.character_for_player[seat];
		joined_player.selected_voicepack = global.voicepack_for_player[seat];
		joined_player.selected_skin = global.skin_for_player[seat];
		joined_player.player = seat;
		joined_player.find_join_spawn = has_player;
		if (!has_player)
		{
			joined_player.pause_replacement_recovery = true;
			joined_player.pause_previous_left = pause_join_left;
			joined_player.pause_previous_top = pause_join_top;
			joined_player.pause_previous_right = pause_join_right;
			joined_player.pause_previous_bottom = pause_join_bottom;
		}
	}
	pause_join_pending = retry;
}
