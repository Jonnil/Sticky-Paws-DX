function scr_character_select_player_navigation(what_player = 1)
{
	var get_window_height = display_get_gui_height();
	var get_window_width = display_get_gui_width();
	var mouse_get_x = device_mouse_x_to_gui(0);
	var mouse_get_y = device_mouse_y_to_gui(0);

	var player_key_left = global.player_[inp.key][what_player][1][action.left];
	var player_key_right = global.player_[inp.key][what_player][1][action.right];
	var player_key2_left = global.player_[inp.key][what_player][2][action.left];
	var player_key2_right = global.player_[inp.key][what_player][2][action.right];
	var player_key_up = global.player_[inp.key][what_player][1][action.up];
	var player_key_down = global.player_[inp.key][what_player][1][action.down];
	var player_key2_up = global.player_[inp.key][what_player][2][action.up];
	var player_key2_down = global.player_[inp.key][what_player][2][action.down];

	#region /* Player Menu Navigation */
	if (player_menu[what_player] == "select_character")
	{
		if (what_player == 1)
		&& (menu_delay == 0)
		&& (!scr_character_select_separate_header_focused())
		{
			menu = "select_character";
		}
		/* Navigate Character Selection */

		#region /* Player */
		if (menu_specific_joystick_delay[what_player] <= 0)
		&& (!input_key)
		&& (can_navigate)
		&& (!player_accept_selection[what_player])
		&& (ds_list_size(global.all_loaded_characters) >= 2) /* If there are more than 1 character */
		{

			#region /* Player change portrait when clicking left or right */

			#region /* Player Key Left (change portrait sprites) */
			if (keyboard_check_pressed(player_key_left))
			|| (keyboard_check_pressed(player_key2_left))
			|| (!scr_character_select_gamepad_action_reserved(what_player, gp_padl) && scr_device_button_check_pressed(global.player_slot[what_player], gp_padl))
			|| (!scr_character_select_gamepad_action_reserved(what_player, JOYSTICK_VALUE.JOYLEFT_LEFT) && scr_device_axis_value(global.player_slot[what_player], gp_axislh) < -0.3)
			|| (scr_character_select_arrow_hovered(what_player, 0, -1))
			&& (mouse_check_button_released(mb_left))
			{

				if (menu_delay == 0 && menu_joystick_delay == 0)
				{
					menu_delay = 3;
					if (scr_device_axis_value(global.player_slot[what_player], gp_axislh) < -0.3)
					{
						menu_specific_joystick_delay[what_player] = 30;
					}
					if (global.character_index[what_player - 1] > 0)
					{
						global.character_index[what_player - 1]--;
					}
					else
					{
						global.character_index[what_player - 1] = ds_list_size(global.all_loaded_characters) - 1;
					}

					global.character_for_player[what_player] = ds_list_find_value(global.all_loaded_characters, global.character_index[what_player - 1])
					xx_delay[what_player] = -1;

					global.skin_for_player[what_player] = global.actual_skin_for_player[what_player]; /* Update "skin for player" to what it should actually be when selecting a new character before setting a sprite */

					scr_change_character_portrait(what_player);
				}
			}
			#endregion /* Player Key Left (change portrait sprites) END */

			#region /* Player Key Right (change portrait sprites) */
			if (keyboard_check_pressed(player_key_right))
			|| (keyboard_check_pressed(player_key2_right))
			|| (!scr_character_select_gamepad_action_reserved(what_player, gp_padr) && scr_device_button_check_pressed(global.player_slot[what_player], gp_padr))
			|| (!scr_character_select_gamepad_action_reserved(what_player, JOYSTICK_VALUE.JOYLEFT_RIGHT) && scr_device_axis_value(global.player_slot[what_player], gp_axislh) > +0.3)
			|| (scr_character_select_arrow_hovered(what_player, 0, 1))
			&& (mouse_check_button_released(mb_left))
			{

				if (menu_delay == 0 && menu_joystick_delay == 0)
				{
					menu_delay = 3;
					if (scr_device_axis_value(global.player_slot[what_player], gp_axislh) > +0.3)
					{
						menu_specific_joystick_delay[what_player] = 30;
					}
					if (global.character_index[what_player - 1] < ds_list_size(global.all_loaded_characters) - 1)
					{
						global.character_index[what_player - 1] = clamp(global.character_index[what_player - 1] + 1, 0, ds_list_size(global.all_loaded_characters) - 1);
					}
					else
					{
						global.character_index[what_player - 1] = 0;
					}

					global.character_for_player[what_player] = ds_list_find_value(global.all_loaded_characters, global.character_index[what_player - 1])
					xx_delay[what_player] = +1;

					global.skin_for_player[what_player] = global.actual_skin_for_player[what_player]; /* Update "skin for player" to what it should actually be when selecting a new character before setting a sprite */

					scr_change_character_portrait(what_player);
				}
			}
			#endregion /* Player Key Right (change portrait sprites) END */

			#endregion /* Player change portrait when clicking left or right END */

		}
		#endregion /* Player END */

	}
	else
	if (player_menu[what_player] == "select_name")
	{
		if (what_player == 1)
		&& (menu_delay == 0)
		&& (!scr_character_select_separate_header_focused())
		{
			menu = "select_character";
		}

		#region /* Player key up */
		if (keyboard_check_pressed(player_key_up))
		|| (keyboard_check_pressed(player_key2_up))
		|| (!scr_character_select_gamepad_action_reserved(what_player, gp_padu) && scr_device_button_check_pressed(global.player_slot[what_player], gp_padu))
		|| (!scr_character_select_gamepad_action_reserved(what_player, JOYSTICK_VALUE.JOYLEFT_UP) && scr_device_axis_value(global.player_slot[what_player], gp_axislv) < -0.3)
		&& (menu_specific_joystick_delay[what_player] <= 0)
		{
			if (menu_delay == 0 && menu_joystick_delay == 0)
			{
				menu_delay = 3;
				if (scr_device_axis_value(global.player_slot[what_player], gp_axislv) < -0.3)
				{
					menu_specific_joystick_delay[what_player] = 30;
				}
				if (character_portrait_for_player_dir_exists_3[what_player])
				{
					player_menu[what_player] = "select_voicepack";
				}
				else
				if (character_portrait_for_player_dir_exists_1[what_player])
				{
					player_menu[what_player] = "select_skin";
				}
				else
				{
					player_menu[what_player] = "select_character";
				}
			}
		}
		#endregion /* Player key up END */

		#region /* Click on name to input name */
		if (player_start_game /* Make sure that the "start game" button isn't overlapping the "name input" buttons */
		&& !point_in_rectangle(mouse_get_x, mouse_get_y, 0, play_the_game_text_y_lerp - character_select_play_halfheight, get_window_width, play_the_game_text_y_lerp + character_select_play_halfheight)
		&& global.controls_used_for_navigation == "mouse"
		|| !player_start_game)
		&& (menu_delay == 0 && menu_joystick_delay == 0
		&& can_input_player_name[what_player] == 0
		&& player_accept_selection[what_player] >= 0
		&& !global.clicking_ok_input_screen && !global.clicking_cancel_input_screen)
		{
			if (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 + player_display_x[what_player] - player_name_halfwidth, player_display_y[what_player] + (character_select_compact ? character_select_row_height * 0.65 : name_y) - character_select_name_halfheight, get_window_width * 0.5 + player_display_x[what_player] + player_name_halfwidth, player_display_y[what_player] + (character_select_compact ? character_select_row_height * 0.65 : name_y) + character_select_name_halfheight))
			&& (mouse_check_button_released(mb_left))
			|| (player_menu[what_player] == "select_name")
			&& (player_key_a_pressed[what_player])
			{
				menu_delay = 60;
				keyboard_string = global.player_name[what_player];
				for(var i = 1; i <= global.max_players; i += 1)
				{
					can_input_player_name[i] = 2;
				}
				can_input_player_name[what_player] = 1;
				menu = "input_name_ok";
			}
		}
		#endregion /* Click on name to input name END */

	}
	#endregion /* Player Menu Navigation END */

	/* Reset "menu specific joystick delay" to 0 if you aren't moving joystick at all */
	if (scr_device_axis_value(global.player_slot[what_player], gp_axislh) > -0.3)
	&& (scr_device_axis_value(global.player_slot[what_player], gp_axislh) < +0.3)
	&& (scr_device_axis_value(global.player_slot[what_player], gp_axislv) > -0.3)
	&& (scr_device_axis_value(global.player_slot[what_player], gp_axislv) < +0.3)
	{
		menu_specific_joystick_delay[what_player] = 0;
	}

}
