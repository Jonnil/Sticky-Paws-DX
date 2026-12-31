function scr_character_select_menu_step()
{
	/* Draw can open the selector later in this same frame. Give every seat a
	   neutral sample before checking which menu was active at Step time. */
	if (!variable_instance_exists(self, "player_key_gamepad_accept_pressed")
	|| !is_array(player_key_gamepad_accept_pressed) || array_length(player_key_gamepad_accept_pressed) <= global.max_players)
		player_key_gamepad_accept_pressed = array_create(global.max_players + 1, false);
	if (!variable_instance_exists(self, "player_key_gamepad_back_pressed")
	|| !is_array(player_key_gamepad_back_pressed) || array_length(player_key_gamepad_back_pressed) <= global.max_players)
		player_key_gamepad_back_pressed = array_create(global.max_players + 1, false);
	for (var sample_player = 1; sample_player <= global.max_players; sample_player++)
	{
		player_key_gamepad_accept_pressed[sample_player] = false;
		player_key_gamepad_back_pressed[sample_player] = false;
	}
	scr_character_select_sync_header_focus();
	no_players_are_inputting_names = true;
	name_y = 292; /* Where name input box for players are placed on screen */
	var select_axis_time = get_timer();
	var select_axis_continuous = variable_instance_exists(self, "character_select_axis_last_time")
		&& variable_instance_exists(self, "character_select_axis_was_active")
		&& character_select_axis_was_active && select_axis_time >= character_select_axis_last_time
		&& select_axis_time - character_select_axis_last_time <= 250000;
	character_select_axis_last_time = select_axis_time;
	character_select_axis_was_active = false;

	if (menu == "select_character")
	|| (menu == "back_from_character_select")
	|| (menu == "manage_character")
	|| (menu == "online_character_list")
	|| (menu == "input_name_ok")
	|| (menu == "input_name_cancel")
	{
		var fixed_player = 1;

		for(var i = 1; i <= global.max_players; i += 1)
		{
			no_players_are_inputting_names = no_players_are_inputting_names && !can_input_player_name[i];
		}
		/* Name entry temporarily owns the shared menu; restore the header after it closes. */
		if (scr_character_select_separate_header_focused() && no_players_are_inputting_names
		&& (menu == "input_name_ok" || menu == "input_name_cancel")) menu = character_select_header_focus;
		var select_axis_eligible = in_character_select_menu && !in_settings && no_players_are_inputting_names
			&& (menu == "select_character" || menu == "back_from_character_select"
				|| menu == "manage_character" || menu == "online_character_list")
			&& (!scr_window_focus_options_available() || window_has_focus())
			&& !scr_block_menu_input_for_network_request();
		character_select_axis_was_active = select_axis_eligible;

		if (variable_instance_exists(self, "have_downloaded_from_server"))
		&& (have_downloaded_from_server)
		{
			/* If you are downloading a new character, the game needs to reload all custom characters when going back to back to character select, so you can select the new downloaded character */
			search_for_id_still = false;
			search_id = ""; /* Always set this to empty string when going back to previous menu */
			player_menu[fixed_player] = "load_downloaded_character";
			select_custom_level_menu_open = false;
			scr_load_character_initializing();
			player_automatically_join[fixed_player] = true;
			menu = "load_characters";
			menu_delay = 3;
			menu_specific_joystick_delay[fixed_player] = 30;
			have_downloaded_from_server = false;
		}

		var get_window_height = display_get_gui_height();
		var get_window_width = display_get_gui_width();
		var mouse_get_x = device_mouse_x_to_gui(0);
		var mouse_get_y = device_mouse_y_to_gui(0);

		/* Resolve all seat bounds before processing pointer input. */
		scr_character_select_layout();
		/* Clicking the owner's own panel intentionally returns focus to it. */
		if (no_players_are_inputting_names && scr_character_select_pointer_enters_owner_panel())
		{
			scr_character_select_change_header("select_character");
		}

		for(var i = 1; i <= global.max_players; i += 1)
		{
			/* Joystick bindings must cross the threshold after a neutral frame.
			   Keep separate state for each seat, action and binding. */
			var select_port = global.player_slot[i];
			var select_connected = select_axis_eligible && select_port >= 0 && scr_device_is_connected(select_port);
			var accept_axis_1 = scr_character_select_axis_pressed(i, 0, 1, select_port, select_connected, select_axis_continuous);
			var accept_axis_2 = scr_character_select_axis_pressed(i, 0, 2, select_port, select_connected, select_axis_continuous);
			var back_axis_1 = scr_character_select_axis_pressed(i, 1, 1, select_port, select_connected, select_axis_continuous);
			var back_axis_2 = scr_character_select_axis_pressed(i, 1, 2, select_port, select_connected, select_axis_continuous);
			var accept_axis = accept_axis_1 || accept_axis_2;
			var back_axis = back_axis_1 || back_axis_2;
			player_key_gamepad_accept_pressed[i] = accept_axis
				|| scr_character_select_gamepad_button(select_port, global.player_[inp.gp][i][1][action.accept], true)
				|| scr_character_select_gamepad_button(select_port, global.player_[inp.gp][i][2][action.accept], true);
			player_key_gamepad_back_pressed[i] = back_axis
				|| scr_character_select_gamepad_button(select_port, global.player_[inp.gp][i][1][action.back], true)
				|| scr_character_select_gamepad_button(select_port, global.player_[inp.gp][i][2][action.back], true);
			/* Player Key Accept Pressed */ player_key_a_pressed[i] = player_key_gamepad_accept_pressed[i]
			|| (keyboard_check_pressed(global.player_[inp.key][i][1][action.accept]))
			|| (keyboard_check_pressed(global.player_[inp.key][i][2][action.accept]));
			/* Player Key Back Pressed */ player_key_b_pressed[i] = player_key_gamepad_back_pressed[i]
			|| (keyboard_check_pressed(global.player_[inp.key][i][1][action.back]))
			|| (keyboard_check_pressed(global.player_[inp.key][i][2][action.back]))
			|| (keyboard_check_pressed(vk_escape));

			if (can_input_player_name[i] == 2)
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			{
				can_input_player_name[i] = false;
			}

			#region /* If any "character index" is set to -1, reset it to 0 */
			if (global.character_index[i - 1] <= -1)
			{
				global.character_index[i - 1] = 0;
				scr_delete_sprite_properly(global.sprite_select_player[i]);
				global.sprite_select_player[i] = spr_noone;
				scr_set_character_folder(i, global.skin_for_player[i]);
				ini_open(string(character_folder) + "/data/sprite_origin_point.ini");
				global.sprite_select_player[i] = scr_initialize_character_sprite("idle", global.sprite_select_player[i]);
				global.sprite_select_player[i] = scr_initialize_character_sprite("stand", global.sprite_select_player[i]);
				global.sprite_select_player[i] = scr_initialize_character_sprite("character_select_portrait", global.sprite_select_player[i]);
				ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
			}
			#endregion /* If any "character index" is set to -1, reset it to 0 END */

		}

		#region /* When you are ready to start game, and you're using mouse, and you aren't hovering mouse over the other buttons, then take you to "select character" menu */
		if (player_start_game)
		&& (no_players_are_inputting_names)
		&& (global.controls_used_for_navigation == "mouse")
		&& (!point_in_rectangle(mouse_get_x, mouse_get_y, 0, 0, character_select_compact ? get_window_width : 370, character_select_compact ? 42 : 42 * 3))
		&& (menu_delay == 0)
		&& (!scr_character_select_separate_header_focused())
		{
			player_menu[fixed_player] = "select_character";
			menu = "select_character";
		}
		#endregion /* When you are ready to start game, and you're using mouse, and you aren't hovering mouse over the other buttons, then take you to "select character" menu END */

		#region /* Lerp Play the game text */
		var play_the_game_text_y = display_get_gui_height() + 100;
		character_select_play_show_owner = true;
		
		if (player_start_game)
		&& (no_players_are_inputting_names)
		{
			play_the_game_text_y = display_get_gui_height() - (character_select_compact ? 18 : 125); /* Text should appear at bottom of screen, for easier access with mouse */
			if (!character_select_compact)
			{
				/* Keep the start button and its caption clear of the editable names. */
				var names_top = get_window_height * 0.5 + name_y - character_select_name_halfheight;
				var names_bottom = get_window_height * 0.5 + name_y + character_select_name_halfheight;
				if (play_the_game_text_y - character_select_play_halfheight < names_bottom
				&& play_the_game_text_y + character_select_play_halfheight > names_top)
				{
					var below_names = names_bottom + character_select_play_halfheight + 4;
					if (below_names + character_select_play_halfheight <= get_window_height)
					{
						play_the_game_text_y = below_names;
					}
					else
					{
						play_the_game_text_y = names_top - character_select_play_halfheight - 4;
					}
				}
				if (play_the_game_text_y + 64 > get_window_height
				|| (play_the_game_text_y + character_select_play_halfheight < names_bottom
				&& play_the_game_text_y + 64 > names_top))
				{
					character_select_play_show_owner = false;
				}
			}
		}
		else
		{
			if (play_the_game_text_y_lerp < -70)
			{
				play_the_game_text_y_lerp = display_get_gui_height() + 100;
			}
		}
		play_the_game_text_y_lerp = lerp(play_the_game_text_y_lerp, play_the_game_text_y, 0.2);
		#endregion /* Lerp Play the game text END */

		/* Update portrait positions after resolving the visible seats. */
		for(var i = 1; i <= global.max_players; i += 1)
		{
			if (character_select_visible[i]) xx[i] = player_display_x[i];
		}

		#region /* Start Game (run this code further up so that it takes priority) */
		/* Preserve the original ordering rule across every configured seat. */
		var start_from_player = false;
		for (var start_player = 1; start_player <= global.max_players; start_player++)
		{
			if (player_accept_selection[start_player] != 1) continue;
			if (player_menu[start_player] == "back_from_character_select"
			|| player_menu[start_player] == "manage_character"
			|| player_menu[start_player] == "online_character_list") continue;
			if (!player_key_a_pressed[start_player] && !(start_player == 1 && keyboard_check_pressed(vk_space))) continue;
			var can_start = true;
			for (var other_player = 1; other_player <= global.max_players; other_player++)
			{
				if ((other_player < start_player && player_accept_selection[other_player] != -1)
				|| (other_player > start_player && player_accept_selection[other_player] == 0)) can_start = false;
			}
			if (can_start) start_from_player = true;
		}

		if (start_from_player)
		|| (player_start_game)
		&& (point_in_rectangle(mouse_get_x, mouse_get_y, 0, play_the_game_text_y_lerp - character_select_play_halfheight, get_window_width, play_the_game_text_y_lerp + character_select_play_halfheight))
		&& (mouse_check_button_released(mb_left))
		{
			if (menu == "select_character")
			{
				if (no_players_are_inputting_names)
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				{
					scr_save_ini_open("save_file/config.ini"); /* Must save character_for_player in config.ini manually here, because scr_config_save doesn't run every frame in step event, only when you exit the options menu, to prevent config.ini to get deleted and replaced every frame */
					for(var i = 1; i <= global.max_players; i += 1)
					{
						if (player_accept_selection[i] != 1)
						{
							global.player_can_play[i] = false; /* If players haven't joined, force the "player can play" variable to be false */
							continue;
						}
						ini_write_real("config", "character_index_player" + string(i), global.character_index[i - 1]);
						if (global.character_index[i - 1] >= 0 && global.character_index[i - 1] < ds_list_size(global.all_loaded_characters))
						{
							ini_write_string("config", "character_name_player" + string(i), ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1]));
						}
						ini_write_real("config", "skin_for_player" + string(i), global.skin_for_player[i]);
						ini_write_string("config", "player" + string(i) + "_name", global.player_name[i]);
						global.character_choice_saved[i] = true;
						global.skin_choice_saved[i] = true;
					}
					ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
					if (room == rm_title)
					{
						if (global.character_select_in_this_menu == "main_game")
						{
							can_navigate = false;
							menu_delay = 9999;
						}
						else
						if (global.character_select_in_this_menu == "level_editor")
						{
							global.select_level_index = 0;
							scr_load_custom_level_initializing();

							for(var i = 1; i <= global.max_players; i += 1)
							{
								can_input_player_name[i] = 2;
							}

							can_navigate = true;
							menu_delay = 3;
							open_sub_menu = false;
							menu = "load_custom_level";
							in_character_select_menu = false;
						}
						else
						if (global.character_select_in_this_menu == "online_level_list_title")
						{
							var can_open_online_level_list = scr_begin_user_online_flow("online_download_list_load", "online_level_list_title", "level", "scr_character_select_menu_step");

							if (can_open_online_level_list)
							{
								if (global.switch_logged_in)
								{
									if (global.switch_account_network_service_available) /* Need to make sure that network service is available before going online */
									{
										show_debug_message("GOING TO ONLINE DOWNLOAD LIST LOAD MENU");
										menu_delay = 3;
										/* Go to online level list, so you can browse all uploaded levels, instead of just searching for specific levels */
										select_custom_level_menu_open = false;
										
										if (content_type != "level")
										{
											global.force_online_list_refresh = true;
											content_type = "level"; /* Need to set the "content type" to "level", so Async - HTTP Event is running correctly */
										}
										
										global.selected_online_download_index = 0;
										global.download_current_page = 0;
										menu = "online_download_list_load";
									}
									else
									{
										menu_delay = 3;
										menu = "caution_online_network_error";
									}
								}
								else
								{
									menu_delay = 3;
									menu = "online_level_list_title";
								}
							}
							else
							{
								menu_delay = 3;
							}

							if (menu != "select_character")
							&& (menu != "online_character_list")
							&& (menu != "online_level_list_title")
							{
								in_character_select_menu = false;
							}
						}
					}
					else
					{
						can_navigate = true;
						menu_delay = 3;
						var no_players_can_play = true;
						for(var i = 1; i <= global.max_players; i += 1)
						{
							if (global.player_can_play[i])
							{
								no_players_can_play = false;
								break; /* exit the loop if any player can play */
							}
						}
						if (no_players_can_play)
						|| (global.playergame <= 0) /* At least one player needs to be playing the game */
						{
							global.player_can_play[fixed_player] = true;
						}
						for(var i = 1; i <= global.max_players; i += 1)
						{
							if (player_accept_selection[i] == 1)
							{
								player_accept_selection[i] = 0;
							}
						}

						#region /* Return to game */
						audio_resume_all();
						if (global.music != noone)
						{
							audio_sound_gain(global.music, global.volume_music * global.volume_main, 0);
						}
						if (global.music_underwater != noone)
						{
							audio_sound_gain(global.music_underwater, 0, 0);
						}
						if (global.ambience != noone)
						{
							audio_sound_gain(global.ambience, global.volume_ambient * global.volume_main, 0);
						}
						if (global.ambience_underwater != noone)
						{
							audio_sound_gain(global.ambience_underwater, 0, 0);
						}
						global.pause = false;
						#endregion /* Return to game END */

					}
				}
			}
		}
		#endregion /* Start Game (run this code further up so that it takes priority) END */

		#region /* This is running step functions of character portrait for player */
		for(var i = 1; i <= global.max_players; i += 1)
		{
			if (character_select_visible[i] && !scr_character_select_header_owns_player(i)) scr_character_portrait_for_player_step(i);
		}
		#endregion /* This is running step functions of character portrait for player END */

		image_alpha = 0;

		#region /* All code before menu navigation code */
		#region /* Press enter when done typing on name input screen */
		for(var i = 1; i <= global.max_players; i += 1)
		{
			if (global.clicking_ok_input_screen || global.clicking_cancel_input_screen)
			&& (can_input_player_name[i] == 1 && menu_delay == 0 && menu_joystick_delay == 0)
			{
				menu_delay = 3;
				for(var j = 1; j <= global.max_players; j += 1)
				{
					can_input_player_name[j] = 2;
				}
			}
		}
		#endregion /* Press enter when done typing on name input screen END */

		#endregion /* All code before menu navigation code END */

		#region /* Menu Navigation */
		if (no_players_are_inputting_names)
		{

			for(var i = 1; i <= global.max_players; i += 1)
			{
				if (character_select_visible[i] && !scr_character_select_header_owns_player(i)) scr_character_select_player_navigation(i);
				/* Name entry takes ownership immediately, not one Step later. */
				if (scr_character_select_has_separate_header() && (menu == "input_name_ok" || menu == "input_name_cancel"))
				{
					no_players_are_inputting_names = false;
					break;
				}
			}

			if (no_players_are_inputting_names)
			{
			#region /* The buttons in the top left corner of character select screen */
			/* Keep reserved Accept/Back stick directions out of shared navigation,
			   while still allowing keyboard and other controller bindings. */
			var select_menu_owner = room == rm_pause ? clamp(global.pause_player + 1, 1, global.max_players) : 1;
			var select_menu_up = scr_character_select_shared_direction(select_menu_owner, action.up);
			var select_menu_down = scr_character_select_shared_direction(select_menu_owner, action.down);
			var select_menu_left = scr_character_select_shared_direction(select_menu_owner, action.left);
			var select_menu_right = scr_character_select_shared_direction(select_menu_owner, action.right);

			#region /* Key Up */
			if (select_menu_up || (character_select_compact && select_menu_left))
			&& (!select_menu_down && !(character_select_compact && select_menu_right))
			&& (menu_specific_joystick_delay[scr_character_select_has_separate_header() ? select_menu_owner : fixed_player] <= 0)
			{
				if (menu_delay == 0 && menu_joystick_delay == 0)
				{
					if (menu == "manage_character") /* Manage Character */
					{
						menu_delay = 3;
						can_navigate = true;
						scr_character_select_change_header("back_from_character_select");
					}
					else
					if (menu == "online_character_list") /* Online Character List */
					{
						menu_delay = 3;
						scr_character_select_change_header("manage_character");
					}
				}
			}
			#endregion /* Key Up END */

			else

			#region /* Key Down */
			if (select_menu_down || (character_select_compact && select_menu_right))
			&& (!select_menu_up && !(character_select_compact && select_menu_left))
			&& (menu_specific_joystick_delay[scr_character_select_has_separate_header() ? select_menu_owner : fixed_player] <= 0)
			{
				if (menu_delay == 0 && menu_joystick_delay == 0)
				{
					if (menu == "back_from_character_select")
					{
						menu_delay = 3;
						scr_character_select_change_header("manage_character");
					}
					else
					if (menu == "manage_character") /* Manage Characters */
					{
						menu_delay = 3;
						can_navigate = true;
						if (global.free_communication_available)
						&& (room == rm_title) /* Can only access online in title screen */
						&& (!global.demo_enable)
						{
							scr_character_select_change_header("online_character_list");
						}
						else
						{
							scr_character_select_change_header("select_character");
						}
					}
					else
					if (menu == "online_character_list") /* Online Character List */
					{
						menu_delay = 3;
						can_navigate = true;
						scr_character_select_change_header("select_character");
					}
				}
			}
			#endregion /* Key Down END */

			#endregion /* The buttons in the top left corner of character select screen END */
			}

		}
		#endregion /* Menu Navigation END */

		/* The shared header owns its controller's Accept before personal seats
		   process the same edge. Other players can still choose or join. */
		var select_header_owner = room == rm_pause ? clamp(global.pause_player + 1, 1, global.max_players) : 1;
		var select_header_accept = no_players_are_inputting_names && menu_delay == 0 && menu_joystick_delay == 0
			&& (menu == "back_from_character_select" || menu == "manage_character" || menu == "online_character_list")
			&& scr_character_select_shared_accept_pressed(select_header_owner);

		#region /* Accept and Back */
		if (no_players_are_inputting_names)
		{

			#region /* Accept */

			#region /* Select the character */
			var selection_input_ready = menu_delay == 0 && menu_joystick_delay == 0;
			for(var i = 1; i <= global.max_players; i += 1)
			{
				if (select_header_accept && i == select_header_owner) continue;
				if (player_key_a_pressed[i] || i == 1 && keyboard_check_pressed(vk_space))
				&& (player_menu[i] == "select_character")
				|| (player_key_a_pressed[i] || i == 1 && keyboard_check_pressed(vk_space))
				&& (player_menu[i] == "select_skin")
				|| (player_key_a_pressed[i] || i == 1 && keyboard_check_pressed(vk_space))
				&& (player_menu[i] == "select_voicepack")
				|| (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 + player_display_x[i] - player_action_halfwidth, player_display_y[i] + character_select_action_y - character_select_action_halfheight, get_window_width * 0.5 + player_display_x[i] + player_action_halfwidth, player_display_y[i] + character_select_action_y + character_select_action_halfheight))
				&& (mouse_check_button_released(mb_left))
				{
					if (player_accept_selection[i] == 0)
					&& (selection_input_ready)
					{
						player_menu[i] = "select_character";
						if (!select_header_accept)
						{
							if (!scr_character_select_separate_header_focused()) menu = "select_character";
							menu_delay = 3;
						}
						player_accept_selection[i] = 1;
						player_automatically_join[i] = false;
						global.player_can_play[i] = true;

						#region /* When selecting character, make the character say their own name */
						audio_stop_sound(voice_select_character);
						if (global.narrator >= 0) /* Only play voice if narrator is turned on */
						{
							if (file_exists("characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name_3.ogg"))
							&& (floor(random(3 - 1)) == 0)
							{
								voice_select_character = audio_create_stream("characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name_3.ogg");
							}
							else
							if (file_exists("characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name_2.ogg"))
							&& (floor(random(3 - 1)) == 0)
							{
								voice_select_character = audio_create_stream("characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name_2.ogg");
							}
							else
							if (file_exists("characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name_1.ogg"))
							{
								voice_select_character = audio_create_stream("characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name_1.ogg");
							}
							else
							if (file_exists("characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name.ogg"))
							{
								voice_select_character = audio_create_stream("characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name.ogg");
							}
							else
							if (file_exists(game_save_id + "custom_characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name_3.ogg"))
							&& (floor(random(3 - 1)) == 0)
							{
								voice_select_character = audio_create_stream(game_save_id + "custom_characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name_3.ogg");
							}
							else
							if (file_exists(game_save_id + "custom_characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name_2.ogg"))
							&& (floor(random(3 - 1)) == 0)
							{
								voice_select_character = audio_create_stream(game_save_id + "custom_characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name_2.ogg");
							}
							else
							if (file_exists(game_save_id + "custom_characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name_1.ogg"))
							{
								voice_select_character = audio_create_stream(game_save_id + "custom_characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name_1.ogg");
							}
							else
							if (file_exists(game_save_id + "custom_characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name.ogg"))
							{
								voice_select_character = audio_create_stream(game_save_id + "custom_characters/" + string(ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1])) + "/sound/voicepack" + string(global.voicepack_for_player[i]) + "/name.ogg");
							}
							else
							{
								voice_select_character = noone;
							}
							scr_audio_play(voice_select_character, volume_source.voice);
						}
						#endregion /* When selecting character, make the character say their own name END */

					}
				}
			}
			#endregion /* Select the character END */

			#region /* If all players has selected a character, be able to start game */
			var all_players_selected = true;

			for(var i = 1; i <= global.max_players; i += 1)
			{
				if (player_accept_selection[i] == 0)
				{
					all_players_selected = false;
					break;  /* Exit the loop early if any player is selected */
				}
			}

			player_start_game = false;
			for(var i = 1; i <= global.max_players; i += 1)
			{
				if (all_players_selected && player_accept_selection[i] == 1)
				{
					for(var j = 1; j <= global.max_players; j += 1)
					{
						global.character_for_player[j] = ds_list_find_value(global.all_loaded_characters, global.character_index[j - 1]);
					}
					player_start_game = true;
					break;  /* Exit the loop early since a player is selected */
				}
			}
			#endregion /* If all players has selected a character, be able to start game END */

			#endregion /* Accept END */

			#region /* Back / Cancel Selection */

			#region /* Player Back / Cancel Selection */
			for(var i = 1; i <= global.max_players; i += 1)
			{
				if (player_key_b_pressed[i])
				|| (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 + player_display_x[i] - player_action_halfwidth, player_display_y[i] + character_select_action_y - character_select_action_halfheight, get_window_width * 0.5 + player_display_x[i] + player_action_halfwidth, player_display_y[i] + character_select_action_y + character_select_action_halfheight))
				&& (mouse_check_button_released(mb_left))
				{
					if (player_accept_selection[i] == 1)
					&& (menu_delay == 0 && menu_joystick_delay == 0)
					{
						menu_delay = 3;
						player_accept_selection[i] = 0;
						global.player_can_play[i] = false;
						can_navigate = true;
					}
				}
			}
			#endregion /* Player Back / Cancel Selection END */
			
			if (player_key_b_pressed[select_header_owner])
			&& (player_accept_selection[select_header_owner] <= -1)
			|| (select_header_accept && menu == "back_from_character_select")
			|| (point_in_rectangle(mouse_get_x, mouse_get_y, 0, 0, character_select_compact ? get_window_width / 3 : 370, 42))
			&& (mouse_check_button_released(mb_left))
			{
				if (menu_delay == 0
				&& menu_joystick_delay == 0)
				{
					menu_delay = 3;
					image_alpha = 1;
					player_start_game = false;
					for(var i = 1; i <= global.max_players; i += 1)
					{
						can_input_player_name[i] = 2;
						player_accept_selection[i] = -1;
						global.player_can_play[i] = false;
						player_menu[i] = "select_character";
						xx[i] = player_display_x[i];
					}

					if (room == rm_title)
					{
						if (global.character_select_in_this_menu == "main_game")
						{
							menu = "main_game";
						}
						else
						if (global.character_select_in_this_menu == "level_editor")
						{
							menu = "level_editor";
						}
						else
						if (global.character_select_in_this_menu == "online_level_list_title")
						{
							menu = "online_level_list_title";
						}
					}
					else
					{
						var no_players_can_play = true;
						for(var i = 1; i <= global.max_players; i += 1)
						{
							if (global.player_can_play[i])
							{
								no_players_can_play = false;
								break; /* exit the loop if any player can play */
							}
						}
						if (no_players_can_play)
						|| (global.playergame <= 0) /* At least one player needs to be playing the game */
						{
							global.player_can_play[fixed_player] = true;
						}
						for(var i = 1; i <= global.max_players; i += 1)
						{
							if (player_accept_selection[i] == 1)
							{
								player_accept_selection[i] = 0;
							}
						}
						menu = "change_character";
					}
					can_navigate = true;
					global.level_editor_level = 1;
					in_character_select_menu = false;
				}
			}
			#endregion /* Back / Cancel Selection END */

		}
		#endregion /* Accept and Back END */

		menu_delay = clamp(menu_delay - 1, 0, +infinity);

		#region /* Menu navigation with joystick */
		for(var i = 1; i <= global.max_players; i += 1)
		{
			if (scr_device_axis_value(global.player_slot[i], gp_axislv) < -0.3)
			|| (scr_device_axis_value(global.player_slot[i], gp_axislv) > +0.3)
			|| (scr_device_axis_value(global.player_slot[i], gp_axislh) < -0.3)
			|| (scr_device_axis_value(global.player_slot[i], gp_axislh) > +0.3)
			{
				if (menu_specific_joystick_delay[i] == 0)
				{
					menu_specific_joystick_delay[i] = 30;
				}
			}
			if (scr_device_axis_value(global.player_slot[i], gp_axislv) == 0)
			&& (scr_device_axis_value(global.player_slot[i], gp_axislh) == 0)
			{
				menu_specific_joystick_delay[i] = 0;
			}
			if (menu_specific_joystick_delay[i] > 0)
			{
				menu_specific_joystick_delay[i]--;
			}
		}
		#endregion /* Menu navigation with joystick END */

		#region /* If players haven't joined the game */
		if (no_players_are_inputting_names)
		{

			#region /* Player Join */
			/* All join presses sampled on this frame share the same menu delay. */
			var join_input_ready = menu_delay == 0 && menu_joystick_delay == 0;
			var joined_this_frame = false;
			for(var i = 1; i <= global.max_players; i += 1)
			{
				if (select_header_accept && i == select_header_owner) continue;
				if (player_accept_selection[i] <= -1)
				{
					if (player_key_a_pressed[i] || i == 1 && keyboard_check_pressed(vk_space))
					|| (player_automatically_join[i])
					{
						if (join_input_ready)
						{
							player_automatically_join[i] = false;
							player_menu[i] = "select_character";
							if (i == 1 && !select_header_accept && !scr_character_select_separate_header_focused())
							{
								menu = "select_character";
							}
							if (!select_header_accept) menu_delay = 3;
							player_accept_selection[i] = 0;
							global.character_index[i - 1] = clamp(global.character_index[i - 1], 0, ds_list_size(global.all_loaded_characters) - 1);
							joined_this_frame = true;
						}
					}
				}
			}
			if (joined_this_frame) scr_change_character_portrait();
			#endregion /* Player Join END */

		}
		#endregion /* If players haven't joined the game END */

	}
	else

	#region /* Step Manage Characters Menu */
	{
		play_the_game_text_y_lerp = display_get_gui_height() + 100;
		scr_character_manage_menu_step();
	}
	#endregion /* Step Manage Characters Menu END */

}

/* A separate neutral-armed state for every player, action and binding. */
function scr_character_select_axis_pressed(_player, _action_index, _binding_index, _port, _connected, _continuous)
{
	if (!variable_instance_exists(self, "character_select_axis_states")) character_select_axis_states = [];
	if (array_length(character_select_axis_states) <= _player)
	{
		character_select_axis_states[_player] = [
			[{port: -1, binding: noone, armed: false}, {port: -1, binding: noone, armed: false}],
			[{port: -1, binding: noone, armed: false}, {port: -1, binding: noone, armed: false}]
		];
	}
	var _actions = character_select_axis_states[_player];
	var _bindings = _actions[_action_index];
	var _state = _bindings[_binding_index - 1];
	var _action = _action_index == 0 ? action.accept : action.back;
	var _binding = global.player_[inp.gp][_player][_binding_index][_action];
	var _held = _connected && _joystick_axis(_binding, _port);
	var _pressed = _continuous && _connected && _state.port == _port
		&& _state.binding == _binding && _state.armed && _held;
	_state.port = _connected ? _port : -1;
	_state.binding = _binding;
	_state.armed = _connected && !_held;
	_bindings[_binding_index - 1] = _state;
	_actions[_action_index] = _bindings;
	character_select_axis_states[_player] = _actions;
	return _pressed;
}

/* A control remapped to Accept or Back must not also navigate a row. */
function scr_character_select_gamepad_action_reserved(_player, _direction)
{
	return global.player_[inp.gp][_player][1][action.accept] == _direction
		|| global.player_[inp.gp][_player][2][action.accept] == _direction
		|| global.player_[inp.gp][_player][1][action.back] == _direction
		|| global.player_[inp.gp][_player][2][action.back] == _direction;
}

/* Axis tokens and unassigned values are not GameMaker button identifiers. */
function scr_character_select_gamepad_button(_port, _binding, _pressed)
{
	if (_port < 0 || _binding == noone) return false;
	switch (_binding)
	{
		case JOYSTICK_VALUE.JOYLEFT_LEFT:
		case JOYSTICK_VALUE.JOYLEFT_RIGHT:
		case JOYSTICK_VALUE.JOYLEFT_UP:
		case JOYSTICK_VALUE.JOYLEFT_DOWN:
		case JOYSTICK_VALUE.JOYRIGHT_LEFT:
		case JOYSTICK_VALUE.JOYRIGHT_RIGHT:
		case JOYSTICK_VALUE.JOYRIGHT_UP:
		case JOYSTICK_VALUE.JOYRIGHT_DOWN: return false;
	}
	return _pressed ? scr_device_button_check_pressed(_port, _binding) : scr_device_button_check(_port, _binding);
}

/* The shared header uses its menu owner, but keeps keyboard and D-pad input
   available when a stick direction is assigned to Accept or Back. */
function scr_character_select_shared_direction(_player, _action)
{
	var _other_input = scr_key_initialize(false, 0, _player, _action, false);
	if (scr_block_menu_input_for_network_request() || scr_texture_filtering_blocks_modal()) return false;
	if (_player == 1 && scr_debug_should_capture_navigation_input()) return false;
	if (scr_window_focus_options_available() && !window_has_focus()) return _other_input;
	var _port = global.player_slot[_player];
	if (_port < 0 || !scr_device_is_connected(_port)) return _other_input;
	var _first = global.player_[inp.gp][_player][1][_action];
	var _second = global.player_[inp.gp][_player][2][_action];
	return _other_input
		|| (!scr_character_select_gamepad_action_reserved(_player, _first)
			&& (scr_character_select_gamepad_button(_port, _first, false) || _joystick_axis(_first, _port)))
		|| (!scr_character_select_gamepad_action_reserved(_player, _second)
			&& (scr_character_select_gamepad_button(_port, _second, false) || _joystick_axis(_second, _port)));
}

/* Reuse the sampled gamepad edge, while preserving keyboard and mouse binds. */
function scr_character_select_shared_accept_pressed(_player)
{
	if (scr_block_menu_input_for_network_request() || scr_texture_filtering_blocks_modal()) return false;
	if (_player == 1 && scr_debug_should_capture_navigation_input()) return false;
	if (scr_window_focus_options_available() && !window_has_focus()) return false;
	var _sampled = false;
	if (variable_instance_exists(self, "player_key_gamepad_accept_pressed")
	&& is_array(player_key_gamepad_accept_pressed) && _player >= 1 && _player < array_length(player_key_gamepad_accept_pressed))
		_sampled = player_key_gamepad_accept_pressed[_player];
	return _sampled
		|| scr_key_initialize(false, 1, _player, action.accept, false)
		|| keyboard_check_pressed(vk_space);
}

/* In a pause menu owned by another player, P1 keeps their own panel focus. */
function scr_character_select_has_separate_header()
{
	return room == rm_pause && global.pause_player > 0 && global.pause_player < global.max_players;
}

function scr_character_select_separate_header_focused()
{
	return scr_character_select_has_separate_header()
		&& variable_instance_exists(self, "character_select_header_focus") && character_select_header_focus != "";
}

function scr_character_select_header_owns_player(_player)
{
	return scr_character_select_separate_header_focused() && _player == global.pause_player + 1;
}

function scr_character_select_sync_header_focus()
{
	var _owner = scr_character_select_has_separate_header() ? global.pause_player + 1 : 1;
	if (!variable_instance_exists(self, "character_select_header_owner"))
	{
		character_select_header_owner = _owner;
		character_select_header_focus = "";
	}
	if (character_select_header_owner != _owner)
	{
		character_select_header_owner = _owner;
		character_select_header_focus = "";
		if (menu == "back_from_character_select" || menu == "manage_character" || menu == "online_character_list") menu = "select_character";
		if (player_menu[1] == "back_from_character_select" || player_menu[1] == "manage_character" || player_menu[1] == "online_character_list") player_menu[1] = "select_character";
	}
	if (!scr_character_select_has_separate_header()) return;
	if (menu != "select_character" && menu != "back_from_character_select" && menu != "manage_character"
	&& menu != "online_character_list" && menu != "input_name_ok" && menu != "input_name_cancel") character_select_header_focus = "";
}

function scr_character_select_change_header(_menu)
{
	menu = _menu;
	if (scr_character_select_has_separate_header())
	{
		character_select_header_focus = _menu == "select_character" ? "" : _menu;
	}
	else
	{
		player_menu[1] = _menu;
	}
}

function scr_character_select_pointer_enters_owner_panel()
{
	if (!scr_character_select_separate_header_focused() || !mouse_check_button_released(mb_left)) return false;
	var _player = global.pause_player + 1;
	if (!character_select_visible[_player]) return false;
	var _x = device_mouse_x_to_gui(0), _y = device_mouse_y_to_gui(0);
	var _center_x = display_get_gui_width() * 0.5 + player_display_x[_player];
	var _left = _center_x - character_select_column_width * 0.5;
	var _right = _center_x + character_select_column_width * 0.5;
	var _top = character_select_compact ? player_display_y[_player] - character_select_row_height * 0.23 : 126;
	var _bottom = character_select_compact ? _top + character_select_row_height : display_get_gui_height();
	if (player_start_game && _y >= play_the_game_text_y_lerp - character_select_play_halfheight
	&& _y <= play_the_game_text_y_lerp + character_select_play_halfheight) return false;
	return point_in_rectangle(_x, _y, _left, _top, _right, _bottom);
}
