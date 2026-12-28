function scr_character_portrait_for_player_draw(what_player = 1)
{
	var skin_y = character_select_compact ? character_select_row_height * 0.32 : 192;
	var voicepack_y = character_select_compact ? character_select_row_height * 0.47 : 234;
	var name_input_y = player_display_y[what_player] + (character_select_compact ? character_select_row_height * 0.65 : name_y);

	if (keyboard_virtual_status()
	&& keyboard_virtual_height() != 0
	&& keyboard_virtual_height() != undefined)
	{
		name_input_y = display_get_gui_height() - keyboard_virtual_height() - 160;
	}
	
	var get_window_height = player_display_y[what_player] * 2;
	var get_window_width = display_get_gui_width();
	var mouse_get_x = device_mouse_x_to_gui(0);
	var mouse_get_y = device_mouse_y_to_gui(0);

	#region /* Make character portraits smaller if screen size is too small to fit them */
	var scale_offset = 0.6;
	
	if (get_window_width >= 1670)
	{
		scale_offset = 1;
	}
	else
	if (get_window_width >= 1276)
	{
		scale_offset = 0.9;
	}
	else
	if (get_window_width >= 882)
	{
		scale_offset = 0.8;
	}
	else
	if (get_window_width >= 488)
	{
		scale_offset = 0.7;
	}
	scale_offset = min(scale_offset, max(0, (character_select_column_width - 8) / 392));
	#endregion /* Make character portraits smaller if screen size is too small to fit them END */

	#region /* Set correct variables for players */
	var character_select_text_size = character_select_compact ? min(global.default_text_size, max(0, character_select_row_height * 0.12 - 2) / max(1, string_height("Ag"))) : global.default_text_size;
	var player_name = global.player_name[what_player];
	var player_color = global.player_color[what_player];

	#region /* If player is player, set all the variables to Player variables */
	var sprite_select_player = global.sprite_select_player[what_player];
	var player_key_left = global.player_[inp.key][what_player][1][action.left];
	var player_key_right = global.player_[inp.key][what_player][1][action.right];
	var player_key2_left = global.player_[inp.key][what_player][2][action.left];
	var player_key2_right = global.player_[inp.key][what_player][2][action.right];
	var player_key_up = global.player_[inp.key][what_player][1][action.up];
	var player_key_down = global.player_[inp.key][what_player][1][action.down];
	var player_key2_up = global.player_[inp.key][what_player][2][action.up];
	var player_key2_down = global.player_[inp.key][what_player][2][action.down];
	var player_key_back = global.player_[inp.key][what_player][1][action.back];
	var player_key2_back = global.player_[inp.key][what_player][2][action.back];
	var player_key_accept = global.player_[inp.key][what_player][1][action.accept];
	var player_key2_accept = global.player_[inp.key][what_player][2][action.accept];
	var player_gamepad_button_back = global.player_[inp.gp][what_player][1][action.back];
	var player_gamepad_button2_back = global.player_[inp.gp][what_player][2][action.back];
	var player_gamepad_button_accept = global.player_[inp.gp][what_player][1][action.accept];
	var player_gamepad_button2_accept = global.player_[inp.gp][what_player][2][action.accept];
	if (player_gamepad_button_accept == noone) player_gamepad_button_accept = player_gamepad_button2_accept;
	if (player_gamepad_button_back == noone) player_gamepad_button_back = player_gamepad_button2_back;
	var prompt_port = global.player_slot[what_player];
	var show_gamepad_prompts = (prompt_port >= 0 && scr_device_is_connected(prompt_port)
		&& global.controls_used_for_navigation == "gamepad") || global.always_show_gamepad_buttons;
	var show_accept_prompt = show_gamepad_prompts ? player_gamepad_button_accept != noone : (player_key_accept > noone || player_key2_accept > noone);
	var show_back_prompt = show_gamepad_prompts ? player_gamepad_button_back != noone : (player_key_back > noone || player_key2_back > noone);
	#endregion /* If player is player, set all the variables to Player variables END */

	#endregion /* Set correct variables for players END */

	#region /* Draw character portrait for player */
	if (sprite_select_player > 0
	&& player_accept_selection[what_player] >= 0
	&& sprite_exists(sprite_select_player))
	{
		var can_select = true;
		for(var i = 1; i <= global.max_players; i += 1)
		{
			if (i != what_player && can_input_player_name[i] != 0)
			{
				can_select = false;
				break;
			}
		}
		if (can_select)
		{
			if (character_select_compact) scale_offset = min(scale_offset, character_select_row_height * 0.22 * sprite_get_width(sprite_select_player) / max(1, 392 * sprite_get_height(sprite_select_player)));
			draw_sprite_ext(sprite_select_player, 0, get_window_width * 0.5 + player_display_x[what_player] , get_window_height * 0.5, (392 / sprite_get_width(sprite_select_player)) * scale_offset, (392 / sprite_get_width(sprite_select_player)) * scale_offset, 0, c_white, 1);
			draw_set_halign(fa_center);
			draw_set_valign(fa_middle);
			var character_name = string(ds_list_find_value(global.all_loaded_characters, global.character_index[what_player - 1]));

			#region /* Display Character Name */
			if (player_menu[what_player] != "select_name")
			&& (no_players_are_inputting_names)
			|| (global.controls_used_for_navigation == "mouse")
			{
				scr_draw_text_outlined(get_window_width * 0.5 + player_display_x[what_player], get_window_height * 0.5 + (character_select_compact ? -character_select_row_height * 0.16 : 324), string(character_name), min(character_select_text_size, max(0, 2 * player_action_halfwidth - 8) / max(1, string_width(character_name))), c_menu_outline, c_menu_fill, 1);
			}
			#endregion /* Display Character Name END */

		}
	}
	#endregion /* Draw character portrait for player END */

	#region /* Display Selected Skin if skins are available */
	if (no_players_are_inputting_names)
	{

		#region /* Player Select Skin */
		if (character_portrait_for_player_dir_exists_1[what_player])
		{
			if (player_accept_selection[what_player] == 0)
			{
				draw_set_halign(fa_center);
				draw_set_valign(fa_middle);
				scr_draw_text_outlined(get_window_width * 0.5 + player_display_x[what_player], get_window_height * 0.5 + skin_y, l10n_text("Skin") + ": " + string(global.skin_for_player[what_player] + 1), min(character_select_text_size, max(0, 2 * (arrow_offset - arrow_hit_radius - 4)) / max(1, string_width(l10n_text("Skin") + ": " + string(global.skin_for_player[what_player] + 1)))), c_black, c_white, 1);
			}

			if (player_menu[what_player] == "select_skin")
			|| (global.controls_used_for_navigation == "mouse")
			{
				if (player_accept_selection[what_player] == 0)
				{

					#region /* Show left key for character skin select */
					if (global.skin_for_player[what_player] > 0)
					{
						if (scr_device_is_connected(global.player_slot[what_player]))
						&& (global.controls_used_for_navigation == "gamepad")
						|| (global.always_show_gamepad_buttons)
						{
							scr_draw_gamepad_buttons(gp_padl, get_window_width * 0.5 + player_display_x[what_player] - arrow_offset, get_window_height * 0.5 + skin_y, arrow_glyph_scale, c_white, 1, 1, 1, what_player);
						}
						else
						if (player_key_left > noone)
						{
							draw_sprite_ext(spr_keyboard_keys, player_key_left, get_window_width * 0.5 + player_display_x[what_player] - arrow_offset, get_window_height * 0.5 + skin_y, arrow_glyph_scale, arrow_glyph_scale, 0, c_white, 1);
						}
						else
						if (player_key2_left > noone)
						{
							draw_sprite_ext(spr_keyboard_keys, player_key2_left, get_window_width * 0.5 + player_display_x[what_player] - arrow_offset, get_window_height * 0.5 + skin_y, arrow_glyph_scale, arrow_glyph_scale, 0, c_white, 1);
						}
						else if (global.controls_used_for_navigation == "mouse")
						{
							draw_set_halign(fa_center);
							draw_set_valign(fa_middle);
							scr_draw_text_outlined(get_window_width * 0.5 + player_display_x[what_player] - arrow_offset, get_window_height * 0.5 + skin_y, "<", arrow_glyph_scale, c_black, c_white, 1);
						}
						if (scr_character_select_arrow_hovered(what_player, skin_y, -1))
						&& (global.controls_used_for_navigation == "mouse")
						{
							draw_set_alpha(0.5);
							draw_roundrect_color_ext(get_window_width * 0.5 + player_display_x[what_player] - arrow_offset - arrow_hit_radius, get_window_height * 0.5 + skin_y - arrow_hit_radius, get_window_width * 0.5 + player_display_x[what_player] - arrow_offset + arrow_hit_radius, get_window_height * 0.5 + skin_y + arrow_hit_radius, 50, 50, c_white, c_white, false);
							draw_set_alpha(1);
						}
					}
					#endregion /* Show left key for character skin select END */

					#region /* Show right key for character skin select */
					if (character_portrait_for_player_dir_exists_2[what_player])
					{
						if (scr_device_is_connected(global.player_slot[what_player]))
						&& (global.controls_used_for_navigation == "gamepad")
						|| (global.always_show_gamepad_buttons)
						{
							scr_draw_gamepad_buttons(gp_padr, get_window_width * 0.5 + player_display_x[what_player] + arrow_offset, get_window_height * 0.5 + skin_y, arrow_glyph_scale, c_white, 1, 1, 1, what_player);
						}
						else
						if (player_key_right > noone)
						{
							draw_sprite_ext(spr_keyboard_keys, player_key_right, get_window_width * 0.5 + player_display_x[what_player] + arrow_offset, get_window_height * 0.5 + skin_y, arrow_glyph_scale, arrow_glyph_scale, 0, c_white, 1);
						}
						else
						if (player_key2_right > noone)
						{
							draw_sprite_ext(spr_keyboard_keys, player_key2_right, get_window_width * 0.5 + player_display_x[what_player] + arrow_offset, get_window_height * 0.5 + skin_y, arrow_glyph_scale, arrow_glyph_scale, 0, c_white, 1);
						}
						else if (global.controls_used_for_navigation == "mouse")
						{
							draw_set_halign(fa_center);
							draw_set_valign(fa_middle);
							scr_draw_text_outlined(get_window_width * 0.5 + player_display_x[what_player] + arrow_offset, get_window_height * 0.5 + skin_y, ">", arrow_glyph_scale, c_black, c_white, 1);
						}
						if (scr_character_select_arrow_hovered(what_player, skin_y, 1))
						&& (global.controls_used_for_navigation == "mouse")
						{
							draw_set_alpha(0.5);
							draw_roundrect_color_ext(get_window_width * 0.5 + player_display_x[what_player] + arrow_offset - arrow_hit_radius, get_window_height * 0.5 + skin_y - arrow_hit_radius, get_window_width * 0.5 + player_display_x[what_player] + arrow_offset + arrow_hit_radius, get_window_height * 0.5 + skin_y + arrow_hit_radius, 50, 50, c_white, c_white, false);
							draw_set_alpha(1);
						}
					}
					#endregion /* Show right key for character skin select END */

				}
			}
		}
		#endregion /* Player Select Skin END */

	}
	#endregion /* Display Selected Skin if skins are available END */

	#region /* Display Selected Voice Pack if voice packs are available */
	if (no_players_are_inputting_names)
	{

		#region /* Player Select Voice Pack */
		if (character_portrait_for_player_dir_exists_3[what_player])
		{
			if (player_accept_selection[what_player] == 0)
			{
				draw_set_halign(fa_center);
				draw_set_valign(fa_middle);
				scr_draw_text_outlined(get_window_width * 0.5 + player_display_x[what_player], get_window_height * 0.5 + voicepack_y, l10n_text("Voice Pack") + ": " + string(global.voicepack_for_player[what_player] + 1), min(character_select_text_size, max(0, 2 * (arrow_offset - arrow_hit_radius - 4)) / max(1, string_width(l10n_text("Voice Pack") + ": " + string(global.voicepack_for_player[what_player] + 1)))), c_black, c_white, 1);
			}

			if (player_menu[what_player] == "select_voicepack")
			|| (global.controls_used_for_navigation == "mouse")
			{
				if (player_accept_selection[what_player] == 0)
				{

					#region /* Show left key for character voicepack select */
					if (global.voicepack_for_player[what_player] > 0)
					{
						if (scr_device_is_connected(global.player_slot[what_player]))
						&& (global.controls_used_for_navigation == "gamepad")
						|| (global.always_show_gamepad_buttons)
						{
							scr_draw_gamepad_buttons(gp_padl, get_window_width * 0.5 + player_display_x[what_player] - arrow_offset, get_window_height * 0.5 + voicepack_y, arrow_glyph_scale, c_white, 1, 1, 1, what_player);
						}
						else
						if (player_key_left > noone)
						{
							draw_sprite_ext(spr_keyboard_keys, player_key_left, get_window_width * 0.5 + player_display_x[what_player] - arrow_offset, get_window_height * 0.5 + voicepack_y, arrow_glyph_scale, arrow_glyph_scale, 0, c_white, 1);
						}
						else
						if (player_key2_left > noone)
						{
							draw_sprite_ext(spr_keyboard_keys, player_key2_left, get_window_width * 0.5 + player_display_x[what_player] - arrow_offset, get_window_height * 0.5 + voicepack_y, arrow_glyph_scale, arrow_glyph_scale, 0, c_white, 1);
						}
						else if (global.controls_used_for_navigation == "mouse")
						{
							draw_set_halign(fa_center);
							draw_set_valign(fa_middle);
							scr_draw_text_outlined(get_window_width * 0.5 + player_display_x[what_player] - arrow_offset, get_window_height * 0.5 + voicepack_y, "<", arrow_glyph_scale, c_black, c_white, 1);
						}
						if (scr_character_select_arrow_hovered(what_player, voicepack_y, -1))
						&& (global.controls_used_for_navigation == "mouse")
						{
							draw_set_alpha(0.5);
							draw_roundrect_color_ext(get_window_width * 0.5 + player_display_x[what_player] - arrow_offset - arrow_hit_radius, get_window_height * 0.5 + voicepack_y - arrow_hit_radius, get_window_width * 0.5 + player_display_x[what_player] - arrow_offset + arrow_hit_radius, get_window_height * 0.5 + voicepack_y + arrow_hit_radius, 50, 50, c_white, c_white, false);
							draw_set_alpha(1);
						}
					}
					#endregion /* Show left key for character voicepack select END */

					#region /* Show right key for character voicepack select */
					if (character_portrait_for_player_dir_exists_4[what_player])
					{
						if (scr_device_is_connected(global.player_slot[what_player]))
						&& (global.controls_used_for_navigation == "gamepad")
						|| (global.always_show_gamepad_buttons)
						{
							scr_draw_gamepad_buttons(gp_padr, get_window_width * 0.5 + player_display_x[what_player] + arrow_offset, get_window_height * 0.5 + voicepack_y, arrow_glyph_scale, c_white, 1, 1, 1, what_player);
						}
						else
						if (player_key_right > noone)
						{
							draw_sprite_ext(spr_keyboard_keys, player_key_right, get_window_width * 0.5 + player_display_x[what_player] + arrow_offset, get_window_height * 0.5 + voicepack_y, arrow_glyph_scale, arrow_glyph_scale, 0, c_white, 1);
						}
						else
						if (player_key2_right > noone)
						{
							draw_sprite_ext(spr_keyboard_keys, player_key2_right, get_window_width * 0.5 + player_display_x[what_player] + arrow_offset, get_window_height * 0.5 + voicepack_y, arrow_glyph_scale, arrow_glyph_scale, 0, c_white, 1);
						}
						else if (global.controls_used_for_navigation == "mouse")
						{
							draw_set_halign(fa_center);
							draw_set_valign(fa_middle);
							scr_draw_text_outlined(get_window_width * 0.5 + player_display_x[what_player] + arrow_offset, get_window_height * 0.5 + voicepack_y, ">", arrow_glyph_scale, c_black, c_white, 1);
						}
						if (scr_character_select_arrow_hovered(what_player, voicepack_y, 1))
						&& (global.controls_used_for_navigation == "mouse")
						{
							draw_set_alpha(0.5);
							draw_roundrect_color_ext(get_window_width * 0.5 + player_display_x[what_player] + arrow_offset - arrow_hit_radius, get_window_height * 0.5 + voicepack_y - arrow_hit_radius, get_window_width * 0.5 + player_display_x[what_player] + arrow_offset + arrow_hit_radius, get_window_height * 0.5 + voicepack_y + arrow_hit_radius, 50, 50, c_white, c_white, false);
							draw_set_alpha(1);
						}
					}
					#endregion /* Show right key for character voicepack select END */

				}
			}
		}
		#endregion /* Player Select Voice Pack END */

	}
	#endregion /* Display Selected Voice Pack if voice packs are available END */

	#region /* Show left and right arrows when selecting character */
	if (no_players_are_inputting_names)
	{

		#region /* Player Show left and right arrows when selecting character */
		if (player_menu[what_player] == "select_character")
		|| (global.controls_used_for_navigation == "mouse")
		{
			if (player_accept_selection[what_player] == 0)
			&& (ds_list_size(global.all_loaded_characters) >= 2) /* If there are more than 1 character */
			{

				#region /* Key Left */
				if (scr_device_is_connected(global.player_slot[what_player]))
				&& (global.controls_used_for_navigation == "gamepad")
				|| (global.always_show_gamepad_buttons)
				{
					scr_draw_gamepad_buttons(gp_padl, get_window_width * 0.5 + player_display_x[what_player] - arrow_offset, get_window_height * 0.5, arrow_glyph_scale, c_white, 1, 1, 1, what_player);
				}
				else
				if (player_key_left > noone)
				{
					draw_sprite_ext(spr_keyboard_keys, player_key_left, get_window_width * 0.5 + player_display_x[what_player] - arrow_offset, get_window_height * 0.5, arrow_glyph_scale, arrow_glyph_scale, 0, c_white, 1);
				}
				else
				if (player_key2_left > noone)
				{
					draw_sprite_ext(spr_keyboard_keys, player_key2_left, get_window_width * 0.5 + player_display_x[what_player] - arrow_offset, get_window_height * 0.5, arrow_glyph_scale, arrow_glyph_scale, 0, c_white, 1);
				}
				else if (global.controls_used_for_navigation == "mouse")
				{
					draw_set_halign(fa_center);
					draw_set_valign(fa_middle);
					scr_draw_text_outlined(get_window_width * 0.5 + player_display_x[what_player] - arrow_offset, get_window_height * 0.5, "<", arrow_glyph_scale, c_black, c_white, 1);
				}
				if (scr_character_select_arrow_hovered(what_player, 0, -1))
				&& (global.controls_used_for_navigation == "mouse")
				{
					draw_set_alpha(0.5);
					draw_roundrect_color_ext(get_window_width * 0.5 + player_display_x[what_player] - arrow_offset - arrow_hit_radius, get_window_height * 0.5 - arrow_hit_radius, get_window_width * 0.5 + player_display_x[what_player] - arrow_offset + arrow_hit_radius, get_window_height * 0.5 + arrow_hit_radius, 50, 50, c_white, c_white, false);
					draw_set_alpha(1);
				}
				#endregion /* Key Left END */

				#region /* Key Right */
				if (scr_device_is_connected(global.player_slot[what_player]))
				&& (global.controls_used_for_navigation == "gamepad")
				|| (global.always_show_gamepad_buttons)
				{
					scr_draw_gamepad_buttons(gp_padr, get_window_width * 0.5 + player_display_x[what_player] + arrow_offset, get_window_height * 0.5, arrow_glyph_scale, c_white, 1, 1, 1, what_player);
				}
				else
				if (player_key_right > noone)
				{
					draw_sprite_ext(spr_keyboard_keys, player_key_right, get_window_width * 0.5 + player_display_x[what_player] + arrow_offset, get_window_height * 0.5, arrow_glyph_scale, arrow_glyph_scale, 0, c_white, 1);
				}
				else
				if (player_key2_right > noone)
				{
					draw_sprite_ext(spr_keyboard_keys, player_key2_right, get_window_width * 0.5 + player_display_x[what_player] + arrow_offset, get_window_height * 0.5, arrow_glyph_scale, arrow_glyph_scale, 0, c_white, 1);
				}
				else if (global.controls_used_for_navigation == "mouse")
				{
					draw_set_halign(fa_center);
					draw_set_valign(fa_middle);
					scr_draw_text_outlined(get_window_width * 0.5 + player_display_x[what_player] + arrow_offset, get_window_height * 0.5, ">", arrow_glyph_scale, c_black, c_white, 1);
				}
				if (scr_character_select_arrow_hovered(what_player, 0, 1))
				&& (global.controls_used_for_navigation == "mouse")
				{
					draw_set_alpha(0.5);
					draw_roundrect_color_ext(get_window_width * 0.5 + player_display_x[what_player] + arrow_offset - arrow_hit_radius, get_window_height * 0.5 - arrow_hit_radius, get_window_width * 0.5 + player_display_x[what_player] + arrow_offset + arrow_hit_radius, get_window_height * 0.5 + arrow_hit_radius, 50, 50, c_white, c_white, false);
					draw_set_alpha(1);
				}
				#endregion /* Key Right END */

			}
		}
		#endregion /* Player Show left and right arrows when selecting character END */

	}
	#endregion /* Show left and right arrows when selecting character END */

	#region /* Tell the player the inputed name */
	if (player_accept_selection[what_player] >= 0)
	{
		var can_select = true;
		for(var i = 1; i <= global.max_players; i += 1)
		{
			if (can_input_player_name[i] != 0)
			{
				can_select = false;
				break;
			}
		}
		if (can_select)
		{
			if (player_name = "")
			{
				scr_draw_name_box(l10n_text("Player " + string(what_player)), player_color, 0.5, get_window_width * 0.5 + player_display_x[what_player], name_input_y, "not_box_menu", player_name_halfwidth, character_select_name_halfheight);
			}
			else
			{
				scr_draw_name_box(player_name, player_color, 0.5, get_window_width * 0.5 + player_display_x[what_player], name_input_y, "not_box_menu", player_name_halfwidth, character_select_name_halfheight);
			}
		}
	}
	#endregion /* Tell the player the inputed name END */

	#region /* Tell the players what buttons to push */

	#region /* Tell the player what button to push to select or cancel a selection */
	if (player_menu[what_player] != "select_name")
	&& (player_menu[what_player] != "back_from_character_select")
	&& (player_menu[what_player] != "open_custom_characters_folder")
	&& (player_menu[what_player] != "manage_character")
	&& (player_menu[what_player] != "online_character_list")
	&& (no_players_are_inputting_names)
	|| (global.controls_used_for_navigation == "mouse")
	&& (no_players_are_inputting_names)
	{
		if (player_accept_selection[what_player] == 0)
		{
			if (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 + player_display_x[what_player] - player_action_halfwidth, get_window_height * 0.5 + character_select_action_y - character_select_action_halfheight, get_window_width * 0.5 + player_display_x[what_player] + player_action_halfwidth, get_window_height * 0.5 + character_select_action_y + character_select_action_halfheight))
			&& (global.controls_used_for_navigation == "mouse")
			{
				draw_set_alpha(0.75);
				draw_roundrect_color_ext(get_window_width * 0.5 + player_display_x[what_player] - player_action_halfwidth, get_window_height * 0.5 + character_select_action_y - character_select_action_halfheight, get_window_width * 0.5 + player_display_x[what_player] + player_action_halfwidth, get_window_height * 0.5 + character_select_action_y + character_select_action_halfheight, 50, 50, c_white, c_white, false);
				draw_set_alpha(1);
			}
			else
			{
				/* Make the Accept button blink to make it more noticable for the player */
				draw_set_alpha(scr_wave(0, 0.75, 1, 0));
				draw_roundrect_color_ext(get_window_width * 0.5 + player_display_x[what_player] - player_action_halfwidth, get_window_height * 0.5 + character_select_action_y - character_select_action_halfheight, get_window_width * 0.5 + player_display_x[what_player] + player_action_halfwidth, get_window_height * 0.5 + character_select_action_y + character_select_action_halfheight, 50, 50, player_color, player_color, false);
				draw_set_alpha(1);
			}

			var action_label = l10n_text("Accept") + (show_accept_prompt ? ": " : "");
			var action_scale = min(1, player_action_halfwidth / max(82 + player_prompt_glyph_extent * 0.5, string_width(action_label) * global.default_text_size - 60 + 4));
			if (character_select_compact) action_scale = min(action_scale, character_select_text_size / max(0.001, global.default_text_size), character_select_action_halfheight * 2 / max(1, player_prompt_glyph_extent));
			#region /* Accept Text */
			draw_set_halign(show_accept_prompt ? fa_right : fa_center);
			scr_draw_text_outlined(get_window_width * 0.5 + player_display_x[what_player] + (show_accept_prompt ? 60 * action_scale : 0), get_window_height * 0.5 + character_select_action_y, action_label, global.default_text_size * action_scale, c_black, c_white, 1);
			#endregion /* Accept Text END */

			#region /* Key A */
			if (scr_device_is_connected(global.player_slot[what_player]))
			&& (global.controls_used_for_navigation == "gamepad")
			|| (global.always_show_gamepad_buttons)
			{
				if (player_gamepad_button_accept != noone) scr_draw_gamepad_buttons(player_gamepad_button_accept, get_window_width * 0.5 + player_display_x[what_player] + 80 * action_scale, get_window_height * 0.5 + character_select_action_y, 0.5 * action_scale, c_white, 1, 1, 1, what_player);
			}
			else
			{
				if (player_key_accept > noone)
				{
					draw_sprite_ext(spr_keyboard_keys, player_key_accept, get_window_width * 0.5 + player_display_x[what_player] + 80 * action_scale, get_window_height * 0.5 + character_select_action_y, 0.5 * action_scale, 0.5 * action_scale, 0, c_white, 1);
				}
				else
				if (player_key2_accept > noone)
				{
					draw_sprite_ext(spr_keyboard_keys, player_key2_accept, get_window_width * 0.5 + player_display_x[what_player] + 80 * action_scale, get_window_height * 0.5 + character_select_action_y, 0.5 * action_scale, 0.5 * action_scale, 0, c_white, 1);
				}
			}
			#endregion /* Key A END */

		}
		else
		if (player_accept_selection[what_player] == 1)
		{
			if (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 + player_display_x[what_player] - player_action_halfwidth, get_window_height * 0.5 + character_select_action_y - character_select_action_halfheight, get_window_width * 0.5 + player_display_x[what_player] + player_action_halfwidth, get_window_height * 0.5 + character_select_action_y + character_select_action_halfheight))
			&& (global.controls_used_for_navigation == "mouse")
			{
				draw_set_alpha(0.75);
				draw_roundrect_color_ext(get_window_width * 0.5 + player_display_x[what_player] - player_action_halfwidth, get_window_height * 0.5 + character_select_action_y - character_select_action_halfheight, get_window_width * 0.5 + player_display_x[what_player] + player_action_halfwidth, get_window_height * 0.5 + character_select_action_y + character_select_action_halfheight, 50, 50, c_white, c_white, false);
				draw_set_alpha(0.5);
				draw_roundrect_color_ext(get_window_width * 0.5 + player_display_x[what_player] - player_action_halfwidth, get_window_height * 0.5 + character_select_action_y - character_select_action_halfheight, get_window_width * 0.5 + player_display_x[what_player] + player_action_halfwidth, get_window_height * 0.5 + character_select_action_y + character_select_action_halfheight, 50, 50, c_red, c_red, false);
				draw_set_alpha(1);
			}

			var action_label = l10n_text("Cancel") + (show_back_prompt ? ": " : "");
			var action_scale = min(1, player_action_halfwidth / max(82 + player_prompt_glyph_extent * 0.5, string_width(action_label) * global.default_text_size - 60 + 4));
			if (character_select_compact) action_scale = min(action_scale, character_select_text_size / max(0.001, global.default_text_size), character_select_action_halfheight * 2 / max(1, player_prompt_glyph_extent));
			#region /* Cancel Text */
			draw_set_halign(show_back_prompt ? fa_right : fa_center);
			scr_draw_text_outlined(get_window_width * 0.5 + player_display_x[what_player] + (show_back_prompt ? 60 * action_scale : 0), get_window_height * 0.5 + character_select_action_y, action_label, global.default_text_size * action_scale, c_black, c_white, 1);
			#endregion /* Cancel Text END */

			#region /* Key B */
			if (scr_device_is_connected(global.player_slot[what_player]))
			&& (global.controls_used_for_navigation == "gamepad")
			|| (global.always_show_gamepad_buttons)
			{
				if (player_gamepad_button_back != noone) scr_draw_gamepad_buttons(player_gamepad_button_back, get_window_width * 0.5 + player_display_x[what_player] + 80 * action_scale, get_window_height * 0.5 + character_select_action_y, 0.5 * action_scale, c_white, 1, 1, 1, what_player);
			}
			else
			{
				if (player_key_back > noone)
				{
					draw_sprite_ext(spr_keyboard_keys, player_key_back, get_window_width * 0.5 + player_display_x[what_player] + 80 * action_scale, get_window_height * 0.5 + character_select_action_y, 0.5 * action_scale, 0.5 * action_scale, 0, c_white, 1);
				}
				else
				if (player_key2_back > noone)
				{
					draw_sprite_ext(spr_keyboard_keys, player_key2_back, get_window_width * 0.5 + player_display_x[what_player] + 80 * action_scale, get_window_height * 0.5 + character_select_action_y, 0.5 * action_scale, 0.5 * action_scale, 0, c_white, 1);
				}
			}
			#endregion /* Key B END */

		}
	}
	#endregion /* Tell the player what button to push to select or cancel a selection END */

	#region /* Tell player what button to push to enter a name */
	draw_set_halign(fa_right);
	draw_set_valign(fa_middle);

	if (player_menu[what_player] == "select_name")
	&& (no_players_are_inputting_names)
	&& (global.controls_used_for_navigation != "mouse")
	&& (show_accept_prompt)
	{
		var name_action_label = l10n_text("Enter name") + ": ";
		var name_action_scale = min(1, player_action_halfwidth / max(72 + player_prompt_glyph_extent * 0.5, string_width(name_action_label) * global.default_text_size - 60 + 4));
		if (character_select_compact) name_action_scale = min(name_action_scale, character_select_text_size / max(0.001, global.default_text_size));
		scr_draw_text_outlined(get_window_width * 0.5 + player_display_x[what_player] + 60 * name_action_scale, (character_select_compact ? player_display_y[what_player] + character_select_action_y : name_input_y + 35), name_action_label, global.default_text_size * name_action_scale, c_black, c_white, 1); /* Accept Text */

		#region /* Key A */
		if (scr_device_is_connected(global.player_slot[what_player]))
		&& (global.controls_used_for_navigation == "gamepad")
		|| (global.always_show_gamepad_buttons)
		{
			if (player_gamepad_button_accept != noone) scr_draw_gamepad_buttons(player_gamepad_button_accept, get_window_width * 0.5 + player_display_x[what_player] + 70 * name_action_scale, (character_select_compact ? player_display_y[what_player] + character_select_action_y : name_input_y + 35), 0.5 * name_action_scale, c_white, 1, 1, 1, what_player);
		}
		else
		{
			if (player_key_accept > noone)
			{
				draw_sprite_ext(spr_keyboard_keys, player_key_accept, get_window_width * 0.5 + player_display_x[what_player] + 70 * name_action_scale, (character_select_compact ? player_display_y[what_player] + character_select_action_y : name_input_y + 35), 0.5 * name_action_scale, 0.5 * name_action_scale, 0, c_white, 1);
			}
			else
			if (player_key2_accept > noone)
			{
				draw_sprite_ext(spr_keyboard_keys, player_key2_accept, get_window_width * 0.5 + player_display_x[what_player] + 70 * name_action_scale, (character_select_compact ? player_display_y[what_player] + character_select_action_y : name_input_y + 35), 0.5 * name_action_scale, 0.5 * name_action_scale, 0, c_white, 1);
			}
		}
		#endregion /* Key A END */

	}
	#endregion /* Tell player what button to push to enter a name END */

	#endregion /* Tell the players what buttons to push END */

	if (player_accept_selection[what_player] >= 0)
	&& (can_input_player_name[what_player] == 1)
	{
		global.player_name[what_player] = scr_draw_name_input_screen(player_name, 32, player_color, 0.5, true, get_window_width * 0.5 + player_display_x[what_player], name_input_y, "input_name_ok", "input_name_cancel", false, true, false);
	}
}
