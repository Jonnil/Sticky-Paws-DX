function scr_character_select_menu_draw()
{
	var max_custom_characters_reached = false;
	
	if (ds_list_size(global.all_loaded_characters) >= global.max_custom_characters)
	{
		max_custom_characters_reached = true;
	}
	
	var player_join_text_size = 1;
	
	if (string_width(l10n_text("Player 1 Join")) > 300)
	{
		player_join_text_size = 0.75;
	}

	scr_character_select_layout();
	var get_window_height = display_get_gui_height();
	var get_window_width = display_get_gui_width();
	var window_width_half = get_window_width * 0.5;
	var window_height_half = get_window_height * 0.5;
	var mouse_get_x = device_mouse_x_to_gui(0);
	var mouse_get_y = device_mouse_y_to_gui(0);

	if (menu == "select_character")
	|| (menu == "back_from_character_select")
	|| (menu == "manage_character")
	|| (menu == "online_character_list")
	|| (menu == "input_name_ok")
	|| (menu == "input_name_cancel")
	{
		for(var i = 1; i <= global.max_players; i += 1)
		{
			if (!character_select_visible[i]) continue;
			/* Give feedback that you have selected a character, run this before the character portrait code */
			if (player_accept_selection[i] == 1)
			{
				draw_sprite_ext(spr_select_character_background, image_index, get_window_width * 0.5 + player_display_x[i], player_display_y[i] + (character_select_compact ? character_select_row_height * 0.27 : 0), player_scale[i], player_scale[i], 0, global.player_color[i], 1);
			}
			scr_character_portrait_for_player_draw(i); /* Display Selected Characters, run this before the "play the game" text code */
		}

		#region /* Play the game text */

		#region /* Draw Play the game text */
		if (play_the_game_text_y_lerp > -70) /* Only draw if it's within view */
		&& (play_the_game_text_y_lerp < display_get_gui_height() + 70)
		{
			draw_set_halign(fa_center);
			draw_set_valign(fa_middle);
			if (point_in_rectangle(mouse_get_x, mouse_get_y, 0, play_the_game_text_y_lerp - character_select_play_halfheight, get_window_width, play_the_game_text_y_lerp + character_select_play_halfheight))
			&& (global.controls_used_for_navigation == "mouse")
			{
				draw_rectangle_color(0, play_the_game_text_y_lerp - character_select_play_halfheight - 4, get_window_width, play_the_game_text_y_lerp + character_select_play_halfheight + 4, c_red, c_yellow, c_yellow, c_red, false);
			}
			draw_rectangle_color(0, play_the_game_text_y_lerp - character_select_play_halfheight, get_window_width, play_the_game_text_y_lerp + character_select_play_halfheight, c_black, c_black, c_black, c_black, false);
			var play_label = l10n_text("Play the game!");
			var play_scale = character_select_compact ? min(global.default_text_size, max(0, get_window_width - 100) / max(1, string_width(play_label)), max(0, character_select_play_halfheight * 2 - 4) / max(1, string_height(play_label))) : global.default_text_size * 2;
			var play_glyph_scale = character_select_compact ? min(0.5, (character_select_play_halfheight - 2) / max(1, player_prompt_glyph_extent)) : 0.5;
			var play_label_x = get_window_width * 0.5 - 40 * (character_select_compact ? play_glyph_scale * 2 : 1);
			var play_glyph_x = character_select_compact ? min(get_window_width - 20, play_label_x + string_width(play_label) * play_scale * 0.5 + player_prompt_glyph_extent * play_glyph_scale + 4) : get_window_width * 0.5 + string_width(play_label) * 0.5 + 64;
			scr_draw_text_outlined(play_label_x, play_the_game_text_y_lerp, play_label, play_scale, c_black, c_white, 1);

			var what_player = 1;
			
			for (var p = 1; p <= global.max_players; p++)
			{
				if (player_accept_selection[p] == 1)
				{
					what_player = p;
					break;
				}
			}

			if (!character_select_compact && character_select_play_show_owner)
			{
			var player_starts_the_game_text = l10n_text("Player " + string(what_player) + " starts the game");
			draw_set_alpha(0.75);
			draw_roundrect_color_ext(get_window_width * 0.5 - (string_width(player_starts_the_game_text) * 0.5), play_the_game_text_y_lerp + character_select_play_halfheight, get_window_width * 0.5 + (string_width(player_starts_the_game_text) * 0.5), play_the_game_text_y_lerp + 64, 50, 50, c_black, c_black, false);
			draw_set_alpha(1);
			scr_draw_text_outlined(get_window_width * 0.5, play_the_game_text_y_lerp + 45, string(player_starts_the_game_text), global.default_text_size, c_black, global.player_color[what_player], 1);

			}

			#region /* Show Key A on screen */
			var play_gamepad_accept = global.player_[inp.gp][what_player][1][action.accept];
			if (play_gamepad_accept == noone) play_gamepad_accept = global.player_[inp.gp][what_player][2][action.accept];
			scr_character_select_draw_prompt(what_player, play_gamepad_accept, global.player_[inp.key][what_player][1][action.accept], global.player_[inp.key][what_player][2][action.accept], play_glyph_x, play_the_game_text_y_lerp, play_glyph_scale);
			#endregion /* Show Key A on screen END */

		}
		#endregion /* Draw Play the game text END */

		#endregion /* Play the game text END */

		#region /* All code before menu navigation code */

		#region /* Select your character text */
		draw_set_halign(fa_center);
		draw_set_valign(fa_middle);
		if (character_select_compact)
		{
			/* The compact toolbar leaves the remaining height for the players. */
		}
		else if (get_window_width <= 1350)
		{
			scr_draw_text_outlined(get_window_width * 0.5 + 128, 70, l10n_text("Select your character!"), global.default_text_size * 2, c_black, c_white, 1);
		}
		else
		{
			scr_draw_text_outlined(get_window_width * 0.5, 70, l10n_text("Select your character!"), global.default_text_size * 2, c_black, c_white, 1);
		}
		#endregion /* Select your character text END */

		/* Count joined seats separately from players who have accepted their choice. */
		if (!character_select_compact && character_select_visible_count > 4 && no_players_are_inputting_names)
		{
			var joined_text = l10n_text("{a} players joined", string(scr_character_select_joined_count()) + "/" + string(global.max_players));
			/* Also replace the placeholder when translations have not loaded yet. */
			joined_text = string_replace_all(joined_text, "{a}", string(scr_character_select_joined_count()) + "/" + string(global.max_players));
			var joined_scale = global.default_text_size;
			var joined_x = get_window_width * 0.5 + (get_window_width <= 1350 ? 128 : 0);
			var joined_halfwidth = string_width(joined_text) * joined_scale * 0.5;
			var joined_halfheight = string_height(joined_text) * joined_scale * 0.5;
			var joined_y = 70 + string_height(l10n_text("Select your character!")) * global.default_text_size + joined_halfheight + 8;
			var joined_bottom_limit = get_window_height;
			for (var p = 1; p <= global.max_players; p++)
			{
				if (!character_select_visible[p]) continue;
				var portrait = global.sprite_select_player[p];
				var portrait_halfheight = 0;
				if (portrait > 0 && sprite_exists(portrait))
				{
					var portrait_scale = get_window_width >= 1670 ? 1 : (get_window_width >= 1276 ? 0.9 : (get_window_width >= 882 ? 0.8 : (get_window_width >= 488 ? 0.7 : 0.6)));
					portrait_scale = min(portrait_scale, max(0, (character_select_column_width - 8) / 392));
					portrait_halfheight = sprite_get_height(portrait) * 196 * portrait_scale / max(1, sprite_get_width(portrait));
				}
				joined_bottom_limit = min(joined_bottom_limit, player_display_y[p] - max(portrait_halfheight, character_select_play_halfheight));
			}
			if (joined_x - joined_halfwidth >= 378 && joined_x + joined_halfwidth <= get_window_width - 8
			&& joined_y + joined_halfheight + 8 <= joined_bottom_limit)
			{
				scr_draw_text_outlined(joined_x, joined_y, joined_text, joined_scale, c_black, c_white, 1);
			}
		}


		/* Background buttons must not take focus from any player's name dialog */
		if (!no_players_are_inputting_names)
		{
			return;
		}

		var back_y = 0;
		var manage_characters_y = character_select_compact ? 0 : 42;
		var draw_online_character_list_y = character_select_compact ? 0 : 42 * 2;
		var toolbar_width = character_select_compact ? get_window_width / 3 : 370;
		var manage_characters_x = character_select_compact ? toolbar_width : 0;
		var online_characters_x = character_select_compact ? toolbar_width * 2 : 0;
		var select_menu_owner = room == rm_pause ? clamp(global.pause_player + 1, 1, global.max_players) : 1;
		var select_menu_accept = scr_character_select_shared_accept_pressed(select_menu_owner);

		#region /* Show Back key when you can go back to main menu */
		var header_menu_before_hover = menu;
		draw_menu_button(0, back_y, l10n_text("Back"), "back_from_character_select", "", c_lime, 1, toolbar_width, noone, 42, character_select_compact);
		if (scr_character_select_has_separate_header() && !mouse_check_button_released(mb_left)) menu = header_menu_before_hover;
		if (!character_select_compact) draw_sprite_ext(spr_icon_back, 0, + 20, + 21, 1, 1, 0, c_white, 1);
		#endregion /* Show Back key when you can go back to main menu END */

		#region /* Manage Characters */
		header_menu_before_hover = menu;
		draw_menu_button(manage_characters_x, manage_characters_y, l10n_text("Manage Characters"), "manage_character", "manage_character", c_lime, 1, toolbar_width, noone, 42, character_select_compact);
		if (scr_character_select_has_separate_header() && !mouse_check_button_released(mb_left)) menu = header_menu_before_hover;

		if (menu == "manage_character")
		&& (mouse_check_button_released(mb_left))
		&& (point_in_rectangle(mouse_get_x, mouse_get_y, manage_characters_x, manage_characters_y + 2, manage_characters_x + toolbar_width, manage_characters_y + 41))
		&& (menu_delay == 0 && menu_joystick_delay == 0)
		|| (select_menu_accept)
		&& (menu == "manage_character")
		&& (menu_delay == 0 && menu_joystick_delay == 0)
		{
			menu_delay = 3;
			var fixed_player = 1;
			if (global.sprite_select_player[fixed_player] < 0)
			|| (global.sprite_select_player[fixed_player] == spr_noone)
			{
				scr_delete_sprite_properly(global.sprite_select_player[fixed_player]);
				global.sprite_select_player[fixed_player] = spr_noone;
				scr_set_character_folder(fixed_player, global.skin_for_player[fixed_player]);
				ini_open(string(character_folder) + "/data/sprite_origin_point.ini");
				global.sprite_select_player[fixed_player] = scr_initialize_character_sprite("idle", global.sprite_select_player[fixed_player]);
				global.sprite_select_player[fixed_player] = scr_initialize_character_sprite("stand", global.sprite_select_player[fixed_player]);
				global.sprite_select_player[fixed_player] = scr_initialize_character_sprite("character_select_portrait", global.sprite_select_player[fixed_player]);
				ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
			}
			menu = "click_copy_character";
		}
		#endregion /* Manage Characters END */

		#region /* Online Character List Button */
		if (global.free_communication_available)
		&& (room == rm_title) /* Can only access online in title screen */
		&& (!global.demo_enable)
		{
			header_menu_before_hover = menu;
			draw_menu_button(online_characters_x, draw_online_character_list_y, l10n_text("Online Character List"), "online_character_list", "online_character_list", c_lime, 1, toolbar_width, noone, 42, character_select_compact);
			if (scr_character_select_has_separate_header() && !mouse_check_button_released(mb_left)) menu = header_menu_before_hover;
			
			if (characters_added_today_text != "" && !character_select_compact)
			{
				draw_set_halign(fa_left);
				scr_draw_text_outlined(370 + 25, draw_online_character_list_y + 21, string(characters_added_today_text), global.default_text_size + scr_wave(0, 0.1, 1), c_black, c_lime, 1);
				draw_set_halign(fa_center);
			}

			if (max_custom_characters_reached)
			{
				draw_sprite_ext(spr_menu_button, global.menu_button_subimg, online_characters_x, draw_online_character_list_y + 21, toolbar_width / sprite_get_width(spr_menu_button), 1, 0, c_dkgray, 0.5);
				draw_sprite_ext(spr_lock_icon, 0, online_characters_x + 16, draw_online_character_list_y + 21, 1, 1, 0, c_white, 1);
			}

			if (no_players_are_inputting_names)
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			{
				if (point_in_rectangle(mouse_get_x, mouse_get_y, online_characters_x, draw_online_character_list_y + 2, online_characters_x + toolbar_width, draw_online_character_list_y + 41))
				&& (global.controls_used_for_navigation == "mouse")
				&& (mouse_check_button_released(mb_left))
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				&& (!max_custom_characters_reached)
				|| (menu == "online_character_list")
				&& (select_menu_accept)
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				&& (!max_custom_characters_reached)
				{
					if (scr_begin_user_online_flow("online_download_list_load", "online_character_list", "character", "scr_character_select_menu_draw"))
					{
						if (global.switch_logged_in)
						{
							if (global.switch_account_network_service_available) /* Need to make sure that network service is available before going online */
							{
								if (scr_online_token_is_valid() == true)
								{
									/* Go to online level list, so you can browse all uploaded levels, instead of just searching for specific levels */
									select_custom_level_menu_open = false;
									
									if (content_type != "character")
									{
										global.force_online_list_refresh = true;
										content_type = "character"; /* Need to set the "content type" to "level", so Async - HTTP Event is running correctly */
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
								menu = "caution_online_network_error";
							}
						}
						else
						{
							menu_delay = 3;
							menu = "online_character_list";
						}
					}
					else
					{
						menu_delay = 3;
					}
				}
			}
		}
		#endregion /* Online Character List Button END */

		#endregion /* All code before menu navigation code END */

		#region /* If players haven't joined the game */
		if (no_players_are_inputting_names)
		{

			#region /* Player Join Text */
			for(var i = 1; i <= global.max_players; i += 1)
			{
				if (character_select_visible[i] && player_accept_selection[i] <= -1 && !player_automatically_join[i])
				{
					var player_join_x = window_width_half + player_display_x[i];
					var player_join_y = player_display_y[i] + (character_select_compact ? character_select_row_height * 0.27 : 0);
					var player_join_halfwidth = max(0, min(150, character_select_column_width * 0.5 - 4));
					var player_join_label = l10n_text("Player " + string(i) + " Join");
					/* Text is right-aligned at +60; the input glyph is centered at +90. */
					var player_join_extent = max(1, string_width(player_join_label) * global.default_text_size * player_join_text_size - 60, 90 + player_prompt_glyph_extent * 0.5);
					var player_join_scale = min(1, player_join_halfwidth / player_join_extent);
					var player_join_halfheight = character_select_compact ? min(32, character_select_row_height * 0.45) : 32;
					if (character_select_compact) player_join_scale = min(player_join_scale, player_join_halfheight / max(1, player_prompt_glyph_extent * 0.5), max(0, player_join_halfheight * 2 - 4) / max(1, string_height(player_join_label) * global.default_text_size * player_join_text_size));
					
					if (!character_select_compact && i % 2 == 0)
					{
						player_join_y = window_height_half + 32;
					}
					
					draw_set_halign(fa_right);
					
					var player_join_outline_color = c_black;
					
					if (point_in_rectangle(mouse_get_x, mouse_get_y, player_join_x - player_join_halfwidth, player_join_y - player_join_halfheight, player_join_x + player_join_halfwidth, player_join_y + player_join_halfheight) && global.controls_used_for_navigation == "mouse")
					{
						player_menu[i] = "select_character";
						if (!scr_character_select_separate_header_focused()) menu = "select_character";
						draw_set_alpha(0.5);
						draw_roundrect_color_ext(player_join_x - player_join_halfwidth, player_join_y - player_join_halfheight, player_join_x + player_join_halfwidth, player_join_y + player_join_halfheight, 50, 50, c_white, c_white, false);
						draw_set_alpha(1);
						player_join_outline_color = c_white;

						#region /* Join game when clicking the join text */
						if (mouse_check_button_released(mb_left))
						{
							player_automatically_join[i] = false;
							player_menu[i] = "select_character";
							if (i == 1 && !scr_character_select_separate_header_focused())
							{
								menu = "select_character";
							}
							menu_delay = 3;
							player_accept_selection[i] = 0;
							global.character_index[i - 1] = clamp(global.character_index[i - 1], 0, ds_list_size(global.all_loaded_characters) - 1);
							scr_change_character_portrait();
						}
						#endregion /* Join game when clicking the join text END */

					}
					
					scr_draw_text_outlined(player_join_x + 60 * player_join_scale, player_join_y, player_join_label, global.default_text_size * player_join_text_size * player_join_scale, player_join_outline_color, global.player_color[i], 1);

					#region /* Key A */
					var join_gamepad_accept = global.player_[inp.gp][i][1][action.accept];
					if (join_gamepad_accept == noone) join_gamepad_accept = global.player_[inp.gp][i][2][action.accept];
					scr_character_select_draw_prompt(i, join_gamepad_accept, global.player_[inp.key][i][1][action.accept], global.player_[inp.key][i][2][action.accept], player_join_x + 90 * player_join_scale, player_join_y, 0.5 * player_join_scale);
					#endregion /* Key A END */

				}
			}
			#endregion /* Player Join Text END */

		}
		#endregion /* If players haven't joined the game END */

		if (ds_list_size(global.all_loaded_characters) >= global.max_custom_characters) /* If there are more than a certain amount of characters stored, warn player about there being too many characters */
		{
			draw_set_halign(fa_center);
			draw_set_valign(fa_middle);
			scr_draw_text_outlined(display_get_gui_width() * 0.5, 16, l10n_text("There are too many characters stored! Delete some characters in Manage Characters"), global.default_text_size * 0.75, c_menu_outline, c_menu_fill, 1);
			scr_draw_text_outlined(display_get_gui_width() * 0.5, 16, l10n_text("There are too many characters stored! Delete some characters in Manage Characters"), global.default_text_size * 0.75, c_menu_outline, c_red, scr_wave(0, 1, 1, 0));
		}

	}
	else

	if (variable_instance_exists(self, "in_edit_character_menu"))
	&& (in_edit_character_menu)
	{
		scr_character_edit_menu_draw();
	}

	else

	#region /* Draw Manage Characters Menu */
	{
		scr_character_manage_menu_draw();
	}
	#endregion /* Draw Manage Characters Menu END */

}

/* A joined player may still be choosing a character. */
function scr_character_select_joined_count()
{
	var _joined = 0;
	for (var _player = 1; _player <= global.max_players; _player++)
	{
		if (player_accept_selection[_player] >= 0) _joined++;
	}
	return _joined;
}
