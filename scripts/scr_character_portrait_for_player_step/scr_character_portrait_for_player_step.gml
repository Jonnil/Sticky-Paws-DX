function scr_character_portrait_for_player_step(what_player = 1)
{
	/* The name dialog owns input for every player until it closes */
	if (!no_players_are_inputting_names)
	{
		return;
	}

	var skin_y = 192;
	var voicepack_y = 234;
	var name_input_y = display_get_gui_height() * 0.5 + name_y;

	if (keyboard_virtual_status()
	&& keyboard_virtual_height() != 0
	&& keyboard_virtual_height() != undefined)
	{
		name_input_y = display_get_gui_height() - keyboard_virtual_height() - 160;
	}
	
	var get_window_height = display_get_gui_height();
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
	#endregion /* Make character portraits smaller if screen size is too small to fit them END */

	#region /* Set all the player variables */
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
	#endregion /* Set all the player variables END */

	/* Mouse focus belongs to Step, before the selected row handles this click */
	if (global.controls_used_for_navigation == "mouse")
	&& (player_accept_selection[what_player] == 0)
	{
		if (ds_list_size(global.all_loaded_characters) >= 2)
		&& (scr_character_select_arrow_hovered(what_player, 0, -1)
		|| scr_character_select_arrow_hovered(what_player, 0, 1))
		{
			player_menu[what_player] = "select_character";
		}
		else
		if (character_portrait_for_player_dir_exists_1[what_player])
		&& ((global.skin_for_player[what_player] > 0 && scr_character_select_arrow_hovered(what_player, skin_y, -1))
		|| (character_portrait_for_player_dir_exists_2[what_player] && scr_character_select_arrow_hovered(what_player, skin_y, 1)))
		{
			player_menu[what_player] = "select_skin";
		}
		else
		if (character_portrait_for_player_dir_exists_3[what_player])
		&& ((global.voicepack_for_player[what_player] > 0 && scr_character_select_arrow_hovered(what_player, voicepack_y, -1))
		|| (character_portrait_for_player_dir_exists_4[what_player] && scr_character_select_arrow_hovered(what_player, voicepack_y, 1)))
		{
			player_menu[what_player] = "select_voicepack";
		}
	}

	#region /* Display Selected Skin if skins are available */
	if (no_players_are_inputting_names)
	&& (character_portrait_for_player_dir_exists_1[what_player])
	{
		if (player_menu[what_player] == "select_skin")
		{
			if (what_player == 1)
			&& (menu_delay == 0)
			{
				menu = "select_character";
			}
			if (player_accept_selection[what_player] == 0)
			{

				#region /* Player key left Skin */
				if (keyboard_check_pressed(player_key_left))
				|| (keyboard_check_pressed(player_key2_left))
				|| (gamepad_button_check_pressed(global.player_slot[what_player], gp_padl))
				|| (gamepad_axis_value(global.player_slot[what_player], gp_axislh) < -0.3)
				|| (scr_character_select_arrow_hovered(what_player, skin_y, -1))
				&& (mouse_check_button_released(mb_left))
				&& (global.controls_used_for_navigation == "mouse")
				{
					if (menu_delay == 0 && menu_joystick_delay == 0)
					&& (global.skin_for_player[what_player] > 0)
					{
						menu_delay = 3;

						#region /* Player character select portrait sprite */
						global.skin_for_player[what_player]--;
						global.actual_skin_for_player[what_player] = global.skin_for_player[what_player]; /* When changing skins, update "actual skin for player" to match "skin for player". Update "skin for player" first */
						scr_save_ini_open(game_save_id + "save_file/config.ini");
						ini_write_real("config", "skin_for_player" + string(what_player), global.actual_skin_for_player[what_player]);
						ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
						menu_specific_joystick_delay[what_player] = 30;
						xx_delay[what_player] = -1;
						#endregion /* Player character select portrait sprite END */

						scr_change_character_portrait();
					}
				}
				#endregion /* Player key left Skin END */

				else

				#region /* Player key right Skin */
				if (keyboard_check_pressed(player_key_right))
				|| (keyboard_check_pressed(player_key2_right))
				|| (gamepad_button_check_pressed(global.player_slot[what_player], gp_padr))
				|| (gamepad_axis_value(global.player_slot[what_player], gp_axislh) > +0.3)
				|| (scr_character_select_arrow_hovered(what_player, skin_y, 1))
				&& (mouse_check_button_released(mb_left))
				&& (global.controls_used_for_navigation == "mouse")
				{
					if (menu_delay == 0 && menu_joystick_delay == 0)
					&& (character_portrait_for_player_dir_exists_2[what_player])
					{
						menu_delay = 3;

						#region /* Player character select portrait sprite */
						global.skin_for_player[what_player]++;
						global.actual_skin_for_player[what_player] = global.skin_for_player[what_player]; /* When changing skins, update "actual skin for player" to match "skin for player". Update "skin for player" first */
						scr_save_ini_open(game_save_id + "save_file/config.ini");
						ini_write_real("config", "skin_for_player" + string(what_player), global.actual_skin_for_player[what_player]);
						ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
						menu_specific_joystick_delay[what_player] = 30;
						xx_delay[what_player] = +1;
						#endregion /* Player character select portrait sprite END */

						scr_change_character_portrait();
					}
				}
				#endregion /* Player key right Skin END */



			}
		}
	}
	#endregion /* Display Selected Skin if skins are available END */

	#region /* Display Selected Voice Pack if voice packs are available */
	if (no_players_are_inputting_names)
	&& (character_portrait_for_player_dir_exists_3[what_player])
	{
		if (player_menu[what_player] == "select_voicepack")
		{
			if (what_player == 1)
			&& (menu_delay == 0)
			{
				menu = "select_character";
			}
			if (player_accept_selection[what_player] == 0)
			{

				#region /* Player key left Voice Pack */
				if (keyboard_check_pressed(player_key_left))
				|| (keyboard_check_pressed(player_key2_left))
				|| (gamepad_button_check_pressed(global.player_slot[what_player], gp_padl))
				|| (gamepad_axis_value(global.player_slot[what_player], gp_axislh) < -0.3)
				|| (scr_character_select_arrow_hovered(what_player, voicepack_y, -1))
				&& (mouse_check_button_released(mb_left))
				&& (global.controls_used_for_navigation == "mouse")
				{
					if (menu_delay == 0 && menu_joystick_delay == 0)
					&& (global.voicepack_for_player[what_player] > 0)
					{
						menu_delay = 3;
						global.voicepack_for_player[what_player]--;
						menu_specific_joystick_delay[what_player] = 30;
						xx[what_player] = player_display_x[what_player] -32;
						scr_change_character_portrait();

						/* Lastly, save the voicepack in config */
						scr_save_ini_open(game_save_id + "save_file/config.ini");
						ini_write_real("config", "voicepack_for_player" + string(what_player), global.voicepack_for_player[what_player]);
						ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
					}
				}
				#endregion /* Player key left Voice Pack END */

				else

				#region /* Player key right Voice Pack */
				if (keyboard_check_pressed(player_key_right))
				|| (keyboard_check_pressed(player_key2_right))
				|| (gamepad_button_check_pressed(global.player_slot[what_player], gp_padr))
				|| (gamepad_axis_value(global.player_slot[what_player], gp_axislh) > +0.3)
				|| (scr_character_select_arrow_hovered(what_player, voicepack_y, 1))
				&& (mouse_check_button_released(mb_left))
				&& (global.controls_used_for_navigation == "mouse")
				{
					if (menu_delay == 0 && menu_joystick_delay == 0)
					{
						if (character_portrait_for_player_dir_exists_4[what_player])
						{
							menu_delay = 3;
							global.voicepack_for_player[what_player]++;
							menu_specific_joystick_delay[what_player] = 30;
							xx[what_player] = player_display_x[what_player] +32;
							scr_change_character_portrait();

							/* Lastly, save the voicepack in config */
							scr_save_ini_open(game_save_id + "save_file/config.ini");
							ini_write_real("config", "voicepack_for_player" + string(what_player), global.voicepack_for_player[what_player]);
							ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
						}
					}
				}
				#endregion /* Player key right Voice Pack END */



			}
		}
	}
	#endregion /* Display Selected Voice Pack if voice packs are available END */

	#region /* Show left and right arrows when selecting character */
	if (no_players_are_inputting_names)
	{
		if (what_player == 1)
		{
			if (player_accept_selection[what_player] == 0)
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			{
				if (gamepad_button_check_pressed(global.player_slot[what_player], player_gamepad_button_back))
				|| (keyboard_check_pressed(ord("X")))
				|| (mouse_check_button_released(mb_right))
				|| (mouse_check_button_released(mb_side1))
				|| (keyboard_check_pressed(vk_escape))
				|| (keyboard_check_pressed(global.player_[inp.key][what_player][1][action.back]))
				|| (keyboard_check_pressed(global.player_[inp.key][what_player][2][action.back]))
				{
					menu_delay = 3;
					player_accept_selection[what_player] = -1;
					player_menu[what_player] = "select_character";
				}
			}
		}
		else
		if (player_accept_selection[what_player] == 0)
		&& (menu_delay == 0 && menu_joystick_delay == 0)
		{
			if (gamepad_button_check_pressed(global.player_slot[what_player], player_gamepad_button_back))
			|| (keyboard_check_pressed(global.player_[inp.key][what_player][1][action.back]))
			|| (keyboard_check_pressed(global.player_[inp.key][what_player][2][action.back]))
			{
				menu_delay = 3;
				player_accept_selection[what_player] = -1;
				player_menu[what_player] = "select_character";
			}
		}


	}
	#endregion /* Show left and right arrows when selecting character END */

	#region /* Tell the player the inputed name */
	if (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 + player_display_x[what_player] - player_name_halfwidth, name_input_y - 16, get_window_width * 0.5 + player_display_x[what_player] + player_name_halfwidth, name_input_y + 16))
	&& (global.controls_used_for_navigation == "mouse")
	&& (player_accept_selection[what_player] >= 0)
	&& (menu_delay == 0 && menu_joystick_delay == 0)
	{
		player_menu[what_player] = "select_name";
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
			if (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 + player_display_x[what_player] - player_action_halfwidth, get_window_height * 0.5 + 150 - 20, get_window_width * 0.5 + player_display_x[what_player] + player_action_halfwidth, get_window_height * 0.5 + 150 + 20))
			&& (global.controls_used_for_navigation == "mouse")
			{
				player_menu[what_player] = "select_character";
			}
		}
		else
		if (player_accept_selection[what_player])
		{
			if (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 + player_display_x[what_player] - player_action_halfwidth, get_window_height * 0.5 + 150 - 20, get_window_width * 0.5 + player_display_x[what_player] + player_action_halfwidth, get_window_height * 0.5 + 150 + 20))
			&& (global.controls_used_for_navigation == "mouse")
			{
				player_menu[what_player] = "select_character";
			}
		}
	}
	#endregion /* Tell the player what button to push to select or cancel a selection END */

	#endregion /* Tell the players what buttons to push END */

	if (player_menu[what_player] == "select_character")
	|| (player_menu[what_player] == "select_skin")
	|| (player_menu[what_player] == "select_voicepack")
	{
		if (what_player == 1)
		&& (menu_delay == 0)
		{
			menu = "select_character";
		}

		#region /* Player key up Skin or Voicepack */
		if (keyboard_check_pressed(player_key_up))
		|| (keyboard_check_pressed(player_key2_up))
		|| (gamepad_button_check_pressed(global.player_slot[what_player], gp_padu))
		|| (gamepad_axis_value(global.player_slot[what_player], gp_axislv) < -0.3)
		{
			if (menu_delay == 0 && menu_joystick_delay == 0 && menu_specific_joystick_delay[what_player] == 0)
			{
				menu_specific_joystick_delay[what_player] = 30;

				if (player_menu[what_player] == "select_character")
				&& (what_player == 1)
				{
					if (global.free_communication_available)
					&& (room == rm_title) /* Can only access online in title screen */
					&& (!global.demo_enable)
					{
						menu_delay = 3;
						player_menu[what_player] = "online_character_list";
						menu = "online_character_list";
					}
					else
					{
						menu_delay = 3;
						player_menu[what_player] = "manage_character";
						menu = "manage_character";
					}
				}
				else
				if (player_menu[what_player] = "select_skin")
				{
					player_menu[what_player] = "select_character";
				}
				else
				if (player_menu[what_player] = "select_voicepack")
				{
					if (character_portrait_for_player_dir_exists_1[what_player])
					{
						/* Go from selecting voicepack to selecting skin */
						menu_specific_joystick_delay[what_player] = 30;
						player_menu[what_player] = "select_skin";
					}
					else
					{
						/* Go from selecting voicepack to selecting character */
						menu_specific_joystick_delay[what_player] = 30;
						player_menu[what_player] = "select_character";
					}
				}
			}
		}
		#endregion /* Player key up Skin or Voicepack END */

		else

		#region /* Player key down Skin or Voicepack */
		if (keyboard_check_pressed(player_key_down))
		|| (keyboard_check_pressed(player_key2_down))
		|| (gamepad_button_check_pressed(global.player_slot[what_player], gp_padd))
		|| (gamepad_axis_value(global.player_slot[what_player], gp_axislv) > +0.3)
		{
			if (menu_delay == 0 && menu_joystick_delay == 0 && menu_specific_joystick_delay[what_player] == 0)
			&& (player_accept_selection[what_player] == 0)
			{
				menu_specific_joystick_delay[what_player] = 30;

				if (player_menu[what_player] == "select_character")
				{
					if (character_portrait_for_player_dir_exists_1[what_player])
					{
						player_menu[what_player] = "select_skin";
					}
					else
					if (character_portrait_for_player_dir_exists_3[what_player])
					{
						player_menu[what_player] = "select_voicepack";
					}
					else
					{
						player_menu[what_player] = "select_name";
					}
				}
				else
				if (player_menu[what_player] = "select_skin")
				{
					if (character_portrait_for_player_dir_exists_3[what_player])
					{
						menu_specific_joystick_delay[what_player] = 30;
						player_menu[what_player] = "select_voicepack";
					}
					else
					{
						player_menu[what_player] = "select_name";
					}
				}
				else
				if (player_menu[what_player] = "select_voicepack")
				{
					player_menu[what_player] = "select_name";
				}
			}
		}
		#endregion /* Player key down Skin or Voicepack END */

	}
}

/* Keep the arrow glyphs and their mouse targets inside each player column. */
function scr_character_select_layout()
{
	/* Keep joined players visible even if their input device disconnects. */
	character_select_visible = array_create(global.max_players + 1, false);
	character_select_visible_count = 0;
	for (var p = 1; p <= global.max_players; p++)
	{
		var key1 = global.player_[inp.key][p][1][action.accept];
		var key2 = global.player_[inp.key][p][2][action.accept];
		var has_keyboard_join = global.enable_keyboard_and_mouse_settings && ((key1 > 0 && key1 <= 255) || (key2 > 0 && key2 <= 255));
		character_select_visible[p] = global.character_select_show_all_slots || p == 1
			|| player_accept_selection[p] >= 0 || player_automatically_join[p]
			|| (global.player_slot[p] >= 0 && gamepad_is_connected(global.player_slot[p])) || has_keyboard_join;
		if (character_select_visible[p]) character_select_visible_count++;
	}
	var column_width = display_get_gui_width() / max(1, character_select_visible_count);
	var visible_index = 0;
	for (var p = 1; p <= global.max_players; p++)
	{
		if (!character_select_visible[p]) continue;
		player_display_x[p] = (visible_index + 0.5) * column_width - display_get_gui_width() * 0.5;
		player_scale[p] = min(0.85, max(0, (column_width - 8) / sprite_get_width(spr_select_character_background)));
		visible_index++;
	}
	player_action_halfwidth = max(0, min(100, column_width * 0.5 - 4));
	player_name_halfwidth = max(0, min(150, column_width * 0.5 - 20));
	var glyph_extent = 32;
	for (var p = 1; p <= global.max_players; p++)
	{
		var glyph = global.what_controller_sprites_to_use[p];
		if (sprite_exists(glyph))
		{
			glyph_extent = max(glyph_extent, sprite_get_xoffset(glyph), sprite_get_width(glyph) - sprite_get_xoffset(glyph), sprite_get_yoffset(glyph), sprite_get_height(glyph) - sprite_get_yoffset(glyph));
		}
	}
	player_prompt_glyph_extent = max(glyph_extent, sprite_get_xoffset(spr_keyboard_keys), sprite_get_width(spr_keyboard_keys) - sprite_get_xoffset(spr_keyboard_keys), sprite_get_xoffset(spr_keyboard_keys_none), sprite_get_width(spr_keyboard_keys_none) - sprite_get_xoffset(spr_keyboard_keys_none));
	arrow_glyph_scale = min(0.5, max(0, (column_width - 8) / (4 * player_prompt_glyph_extent)));
	arrow_hit_radius = player_prompt_glyph_extent * arrow_glyph_scale;
	arrow_offset = min(125, max(arrow_hit_radius, column_width * 0.5 - arrow_hit_radius - 4));
}

/* Use the displayed arrow bounds for focus, activation and hover feedback */
function scr_character_select_arrow_hovered(what_player, row_y, direction)
{
	if (!character_select_visible[what_player]) return false;
	var arrow_x = display_get_gui_width() * 0.5 + player_display_x[what_player] + direction * arrow_offset;
	var arrow_y = display_get_gui_height() * 0.5 + row_y;
	return point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), arrow_x - arrow_hit_radius, arrow_y - arrow_hit_radius, arrow_x + arrow_hit_radius, arrow_y + arrow_hit_radius);
}
