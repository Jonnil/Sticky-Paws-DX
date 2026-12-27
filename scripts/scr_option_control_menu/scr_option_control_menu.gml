function scr_option_control_menu()
{
	var mouse_get_x = device_mouse_x_to_gui(0);
	var what_player = remapping_player + 1;
	var show_filter_binding = global.settings_sidebar_menu == "keyboard_and_mouse_settings"
		&& global.enable_option_for_pc && global.enable_keyboard_and_mouse_settings;
	if (!show_filter_binding && menu == "filter_binding")
	{
		menu = "remap_reset";
		open_dropdown = false;
	}

	/* Keep this player's routed controller visible next to their controls. */
	var controller_info = "";
	var controller_info_height = 0;
	var controller_info_width = max(1, display_get_gui_width() - 410 - 12);
	var controller_info_scale = global.default_text_size * 0.8;
	if (global.settings_sidebar_menu == "controller_settings")
	{
		controller_info = scr_multiplayer_wrap_details(scr_control_player_device_text(what_player),
			controller_info_width / controller_info_scale);
		controller_info_height = max(48, ceil(string_height(controller_info) * controller_info_scale) + 16);
	}

	#region /* Buttons positions */
	var menu_y_remap_key_dive = -999;
	var menu_y_remap_key_jump = 8 + 64 * 3 + controller_info_height;
	
	if (allow_player_dive[what_player])
	{
		menu_y_remap_key_dive = 8 + 64 * 3 + controller_info_height;
		menu_y_remap_key_jump = 8 + 64 * 4 + controller_info_height;
	}
	
	var menu_y_remap_key_crouch = menu_y_remap_key_jump + 64;
	var menu_y_remap_key_crouch_toggle = menu_y_remap_key_crouch + 64;
	var menu_y_remap_key_run = menu_y_remap_key_crouch + 64 * 2;
	var menu_y_remap_key_run_toggle = menu_y_remap_key_crouch + 64 * 3;
	var menu_y_remap_key_left = menu_y_remap_key_crouch + 64 * 4;
	var menu_y_remap_key_right = menu_y_remap_key_crouch + 64 * 5;
	var menu_y_remap_key_down = menu_y_remap_key_crouch + 64 * 6;
	var menu_y_remap_key_up = menu_y_remap_key_crouch + 64 * 7;
	
	var menu_y_remap_key_tongue = -999;
	var menu_y_remap_key_zoom_in = menu_y_remap_key_crouch + 64 * 8;
	var menu_y_remap_key_zoom_out = menu_y_remap_key_crouch + 64 * 9;
	var menu_y_remap_key_accept = menu_y_remap_key_crouch + 64 * 10;
	var menu_y_remap_key_back = menu_y_remap_key_crouch + 64 * 11;
	
	if (allow_player_tongue[what_player])
	{
		menu_y_remap_key_tongue = menu_y_remap_key_crouch + 64 * 8;
		menu_y_remap_key_zoom_in = menu_y_remap_key_crouch + 64 * 9;
		menu_y_remap_key_zoom_out = menu_y_remap_key_crouch + 64 * 10;
		menu_y_remap_key_accept = menu_y_remap_key_crouch + 64 * 11;
		menu_y_remap_key_back = menu_y_remap_key_crouch + 64 * 12;
	}
	
	var filter_binding_row_height = show_filter_binding ? 64 : 0;
	var menu_y_filter_binding = show_filter_binding ? menu_y_remap_key_back + 64 : -999;
	var menu_y_remap_reset = menu_y_remap_key_back + 64 + filter_binding_row_height - 16;
	var menu_y_up_is_also_jump = menu_y_remap_key_back + 64 * 2 + filter_binding_row_height;
	var menu_y_double_jump_uses_jump_key = -999;
	var menu_y_remap_key_double_jump = -999;
	var menu_y_down_is_also_crouch = menu_y_up_is_also_jump + 64;
	
	if (allow_player_double_jump[what_player] >= 2)
	|| (allow_player_double_jump[what_player] == -1)
	{
		menu_y_double_jump_uses_jump_key = menu_y_up_is_also_jump + 64;
		menu_y_remap_key_double_jump = -999;
		menu_y_down_is_also_crouch = menu_y_up_is_also_jump + 64 * 2;
		
		if (!global.player_double_jump_uses_jump_key[what_player])
		{
			menu_y_remap_key_double_jump = menu_y_double_jump_uses_jump_key + 74;
			menu_y_down_is_also_crouch = menu_y_up_is_also_jump + 64 * 3;
		}
	}
	
	var menu_y_double_tap_direction_to_run = menu_y_down_is_also_crouch + 64;
	var menu_y_always_run = menu_y_down_is_also_crouch + 64 * 2;
	var menu_y_double_tap_direction_to_dive = -999;
	var menu_y_cancel_dive_by_jump_or_dive = -999;
	var menu_y_cancel_dive_by_opposite_direction = -999;
	var menu_y_down_and_jump_to_groundpound = menu_y_down_is_also_crouch + 64 * 3;
	
	if (allow_player_dive[what_player])
	{
		menu_y_double_tap_direction_to_dive = menu_y_down_is_also_crouch + 64 * 3;
		menu_y_cancel_dive_by_jump_or_dive = menu_y_down_is_also_crouch + 64 * 4;
		menu_y_cancel_dive_by_opposite_direction = menu_y_down_is_also_crouch + 64 * 5;
		menu_y_down_and_jump_to_groundpound = menu_y_down_is_also_crouch + 64 * 6;
	}
	
	var menu_y_wall_jump_setting = menu_y_down_and_jump_to_groundpound + 64;
	var menu_y_drop_down_from_rope = menu_y_down_and_jump_to_groundpound + 64 * 2 + 16;
	var menu_y_show_controls = menu_y_down_and_jump_to_groundpound + 64 * 3 + 32;
	var menu_y_show_prompt_when_changing_controller = -999;

	if (global.enable_option_for_pc)
	{
		menu_y_show_prompt_when_changing_controller = menu_y_down_and_jump_to_groundpound + 64 * 4                + 48;
	}
	
	var menu_y_always_show_gamepad_buttons = -999;
	var menu_y_chosen_controller_used = -999;
	var menu_y_vibration_strength = menu_y_show_controls + 94;
	
	if (global.enable_option_for_pc)
	&& (global.settings_sidebar_menu == "controller_settings")
	{
		menu_y_always_show_gamepad_buttons = menu_y_down_and_jump_to_groundpound + 64 * 5 + 48;
		menu_y_chosen_controller_used = -999;
		menu_y_vibration_strength = menu_y_down_and_jump_to_groundpound + 64 * 6 + 78;
		
		if (global.debug_screen)
		{
			menu_y_chosen_controller_used = menu_y_down_and_jump_to_groundpound + 64 * 6 + 48;
			menu_y_vibration_strength = menu_y_down_and_jump_to_groundpound + 64 * 7 + 78 + 48;
		}
	}
	#endregion /* Buttons positions END */

	#region /* Controls Options */
	if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
	|| (global.settings_sidebar_menu == "controller_settings")
	{

		#region /* Show sprite of the character you have currently selected for current player you are remapping */
		if (global.sprite_select_player[what_player] > noone)
		{
			draw_sprite_ext(global.sprite_select_player[what_player], 0, display_get_gui_width() - 100, 100, 100 / sprite_get_width(global.sprite_select_player[what_player]), 100 / sprite_get_width(global.sprite_select_player[what_player]), 0, c_white, 1);
		}
		#endregion /* Show sprite of the character you have currently selected for current player you are remapping END */

		draw_set_halign(fa_left);
		draw_set_valign(fa_middle);

		#region /* Remap Keyboard and Mouse or Gamepad */

		#region /* Show what key is used */

			image_speed = 0;
			key1_x = 800;
			key2_x = 1000;

			#region /* Show the keys for every player */
			var selected_remapping_player = 1;
			var other1_remapping_player = 2;
			var other2_remapping_player = 3;
			var other3_remapping_player = 4;
			
			#region /* Remapping Player 1 Key Variables */
			for(var i = 1; i <= global.max_players; i += 1)
			{
				if (remapping_player == i -    1)
				{
					selected_remapping_player = i;
				}
			}

			if (remapping_player == 1)
			{
				selected_remapping_player = 2;
				other1_remapping_player = 1;
				other2_remapping_player = 3;
				other3_remapping_player = 4;
			}
			else
			if (remapping_player == 2)
			{
				selected_remapping_player = 3;
				other1_remapping_player = 1;
				other2_remapping_player = 2;
				other3_remapping_player = 4;
			}
			else
			if (remapping_player == 3)
			{
				selected_remapping_player = 4;
				other1_remapping_player = 1;
				other2_remapping_player = 2;
				other3_remapping_player = 3;
			}

			var keyboard_or_gamepad = inp.gp;
			
			if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
			{
				keyboard_or_gamepad = inp.key;
			}

			/* global.player_[keyboard/gamepad][player][key1/key2][action] */
			var remapping_player_key_dive = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.dive];
			var remapping_player_key_jump = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.jump];
			var remapping_player_key_double_jump = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.double_jump];
			var remapping_player_key_crouch = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.crouch];
			var remapping_player_key_crouch_toggle = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.crouch_toggle];
			var remapping_player_key_run = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.run];
			var remapping_player_key_run_toggle = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.run_toggle];
			var remapping_player_key_left = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.left];
			var remapping_player_key_right = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.right];
			var remapping_player_key_down = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.down];
			var remapping_player_key_up = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.up];
			var remapping_player_key_tongue = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.tongue];
			var remapping_player_key_zoom_in = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.zoom_in];
			var remapping_player_key_zoom_out = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.zoom_out];
			var remapping_player_key_accept = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.accept];
			var remapping_player_key_back = global.player_[keyboard_or_gamepad][selected_remapping_player][1][action.back];

			var remapping_player_key2_dive = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.dive];
			var remapping_player_key2_jump = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.jump];
			var remapping_player_key2_double_jump = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.double_jump];
			var remapping_player_key2_crouch = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.crouch];
			var remapping_player_key2_crouch_toggle = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.crouch_toggle];
			var remapping_player_key2_run = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.run];
			var remapping_player_key2_run_toggle = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.run_toggle];
			var remapping_player_key2_left = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.left];
			var remapping_player_key2_right = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.right];
			var remapping_player_key2_down = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.down];
			var remapping_player_key2_up = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.up];
			var remapping_player_key2_tongue = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.tongue];
			var remapping_player_key2_zoom_in = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.zoom_in];
			var remapping_player_key2_zoom_out = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.zoom_out];
			var remapping_player_key2_accept = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.accept];
			var remapping_player_key2_back = global.player_[keyboard_or_gamepad][selected_remapping_player][2][action.back];

			#region /* Other player's keys */
			var remapping_other1_player_key_dive = global.player_[keyboard_or_gamepad][other1_remapping_player][1][action.dive];
			var remapping_other1_player_key_jump = global.player_[keyboard_or_gamepad][other1_remapping_player][1][action.jump];
			var remapping_other1_player_key_double_jump = global.player_[keyboard_or_gamepad][other1_remapping_player][1][action.double_jump];
			var remapping_other1_player_key_crouch = global.player_[keyboard_or_gamepad][other1_remapping_player][1][action.crouch];
			var remapping_other1_player_key_crouch_toggle = global.player_[keyboard_or_gamepad][other1_remapping_player][1][action.crouch_toggle];
			var remapping_other1_player_key_run = global.player_[keyboard_or_gamepad][other1_remapping_player][1][action.run];
			var remapping_other1_player_key_run_toggle = global.player_[keyboard_or_gamepad][other1_remapping_player][1][action.run_toggle];
			var remapping_other1_player_key_left = global.player_[keyboard_or_gamepad][other1_remapping_player][1][action.left];
			var remapping_other1_player_key_right = global.player_[keyboard_or_gamepad][other1_remapping_player][1][action.right];
			var remapping_other1_player_key_down = global.player_[keyboard_or_gamepad][other1_remapping_player][1][action.down];
			var remapping_other1_player_key_up = global.player_[keyboard_or_gamepad][other1_remapping_player][1][action.up];
			var remapping_other1_player_key_tongue = global.player_[keyboard_or_gamepad][other1_remapping_player][1][action.tongue];
			var remapping_other1_player_key_zoom_in = global.player_[keyboard_or_gamepad][other1_remapping_player][1][action.zoom_in];
			var remapping_other1_player_key_zoom_out = global.player_[keyboard_or_gamepad][other1_remapping_player][1][action.zoom_out];

			var remapping_other1_player_key2_dive = global.player_[keyboard_or_gamepad][other1_remapping_player][2][action.dive];
			var remapping_other1_player_key2_jump = global.player_[keyboard_or_gamepad][other1_remapping_player][2][action.jump];
			var remapping_other1_player_key2_double_jump = global.player_[keyboard_or_gamepad][other1_remapping_player][2][action.double_jump];
			var remapping_other1_player_key2_crouch = global.player_[keyboard_or_gamepad][other1_remapping_player][2][action.crouch];
			var remapping_other1_player_key2_crouch_toggle = global.player_[keyboard_or_gamepad][other1_remapping_player][2][action.crouch_toggle];
			var remapping_other1_player_key2_run = global.player_[keyboard_or_gamepad][other1_remapping_player][2][action.run];
			var remapping_other1_player_key2_run_toggle = global.player_[keyboard_or_gamepad][other1_remapping_player][2][action.run_toggle];
			var remapping_other1_player_key2_left = global.player_[keyboard_or_gamepad][other1_remapping_player][2][action.left];
			var remapping_other1_player_key2_right = global.player_[keyboard_or_gamepad][other1_remapping_player][2][action.right];
			var remapping_other1_player_key2_down = global.player_[keyboard_or_gamepad][other1_remapping_player][2][action.down];
			var remapping_other1_player_key2_up = global.player_[keyboard_or_gamepad][other1_remapping_player][2][action.up];
			var remapping_other1_player_key2_tongue = global.player_[keyboard_or_gamepad][other1_remapping_player][2][action.tongue];
			var remapping_other1_player_key2_zoom_in = global.player_[keyboard_or_gamepad][other1_remapping_player][2][action.zoom_in];
			var remapping_other1_player_key2_zoom_out = global.player_[keyboard_or_gamepad][other1_remapping_player][2][action.zoom_out];

			var remapping_other2_player_key_dive = global.player_[keyboard_or_gamepad][other2_remapping_player][1][action.dive];
			var remapping_other2_player_key_jump = global.player_[keyboard_or_gamepad][other2_remapping_player][1][action.jump];
			var remapping_other2_player_key_double_jump = global.player_[keyboard_or_gamepad][other2_remapping_player][1][action.double_jump];
			var remapping_other2_player_key_crouch = global.player_[keyboard_or_gamepad][other2_remapping_player][1][action.crouch];
			var remapping_other2_player_key_crouch_toggle = global.player_[keyboard_or_gamepad][other2_remapping_player][1][action.crouch_toggle];
			var remapping_other2_player_key_run = global.player_[keyboard_or_gamepad][other2_remapping_player][1][action.run];
			var remapping_other2_player_key_run_toggle = global.player_[keyboard_or_gamepad][other2_remapping_player][1][action.run_toggle];
			var remapping_other2_player_key_left = global.player_[keyboard_or_gamepad][other2_remapping_player][1][action.left];
			var remapping_other2_player_key_right = global.player_[keyboard_or_gamepad][other2_remapping_player][1][action.right];
			var remapping_other2_player_key_down = global.player_[keyboard_or_gamepad][other2_remapping_player][1][action.down];
			var remapping_other2_player_key_up = global.player_[keyboard_or_gamepad][other2_remapping_player][1][action.up];
			var remapping_other2_player_key_tongue = global.player_[keyboard_or_gamepad][other2_remapping_player][1][action.tongue];
			var remapping_other2_player_key_zoom_in = global.player_[keyboard_or_gamepad][other2_remapping_player][1][action.zoom_in];
			var remapping_other2_player_key_zoom_out = global.player_[keyboard_or_gamepad][other2_remapping_player][1][action.zoom_out];

			var remapping_other2_player_key2_dive = global.player_[keyboard_or_gamepad][other2_remapping_player][2][action.dive];
			var remapping_other2_player_key2_jump = global.player_[keyboard_or_gamepad][other2_remapping_player][2][action.jump];
			var remapping_other2_player_key2_double_jump = global.player_[keyboard_or_gamepad][other2_remapping_player][2][action.double_jump];
			var remapping_other2_player_key2_crouch = global.player_[keyboard_or_gamepad][other2_remapping_player][2][action.crouch];
			var remapping_other2_player_key2_crouch_toggle = global.player_[keyboard_or_gamepad][other2_remapping_player][2][action.crouch_toggle];
			var remapping_other2_player_key2_run = global.player_[keyboard_or_gamepad][other2_remapping_player][2][action.run];
			var remapping_other2_player_key2_run_toggle = global.player_[keyboard_or_gamepad][other2_remapping_player][2][action.run_toggle];
			var remapping_other2_player_key2_left = global.player_[keyboard_or_gamepad][other2_remapping_player][2][action.left];
			var remapping_other2_player_key2_right = global.player_[keyboard_or_gamepad][other2_remapping_player][2][action.right];
			var remapping_other2_player_key2_down = global.player_[keyboard_or_gamepad][other2_remapping_player][2][action.down];
			var remapping_other2_player_key2_up = global.player_[keyboard_or_gamepad][other2_remapping_player][2][action.up];
			var remapping_other2_player_key2_tongue = global.player_[keyboard_or_gamepad][other2_remapping_player][2][action.tongue];
			var remapping_other2_player_key2_zoom_in = global.player_[keyboard_or_gamepad][other2_remapping_player][2][action.zoom_in];
			var remapping_other2_player_key2_zoom_out = global.player_[keyboard_or_gamepad][other2_remapping_player][2][action.zoom_out];

			var remapping_other3_player_key_dive = global.player_[keyboard_or_gamepad][other3_remapping_player][1][action.dive];
			var remapping_other3_player_key_jump = global.player_[keyboard_or_gamepad][other3_remapping_player][1][action.jump];
			var remapping_other3_player_key_double_jump = global.player_[keyboard_or_gamepad][other3_remapping_player][1][action.double_jump];
			var remapping_other3_player_key_crouch = global.player_[keyboard_or_gamepad][other3_remapping_player][1][action.crouch];
			var remapping_other3_player_key_crouch_toggle = global.player_[keyboard_or_gamepad][other3_remapping_player][1][action.crouch_toggle];
			var remapping_other3_player_key_run = global.player_[keyboard_or_gamepad][other3_remapping_player][1][action.run];
			var remapping_other3_player_key_run_toggle = global.player_[keyboard_or_gamepad][other3_remapping_player][1][action.run_toggle];
			var remapping_other3_player_key_left = global.player_[keyboard_or_gamepad][other3_remapping_player][1][action.left];
			var remapping_other3_player_key_right = global.player_[keyboard_or_gamepad][other3_remapping_player][1][action.right];
			var remapping_other3_player_key_down = global.player_[keyboard_or_gamepad][other3_remapping_player][1][action.down];
			var remapping_other3_player_key_up = global.player_[keyboard_or_gamepad][other3_remapping_player][1][action.up];
			var remapping_other3_player_key_tongue = global.player_[keyboard_or_gamepad][other3_remapping_player][1][action.tongue];
			var remapping_other3_player_key_zoom_in = global.player_[keyboard_or_gamepad][other3_remapping_player][1][action.zoom_in];
			var remapping_other3_player_key_zoom_out = global.player_[keyboard_or_gamepad][other3_remapping_player][1][action.zoom_out];

			var remapping_other3_player_key2_dive = global.player_[keyboard_or_gamepad][other3_remapping_player][2][action.dive];
			var remapping_other3_player_key2_jump = global.player_[keyboard_or_gamepad][other3_remapping_player][2][action.jump];
			var remapping_other3_player_key2_double_jump = global.player_[keyboard_or_gamepad][other3_remapping_player][2][action.double_jump];
			var remapping_other3_player_key2_crouch = global.player_[keyboard_or_gamepad][other3_remapping_player][2][action.crouch];
			var remapping_other3_player_key2_crouch_toggle = global.player_[keyboard_or_gamepad][other3_remapping_player][2][action.crouch_toggle];
			var remapping_other3_player_key2_run = global.player_[keyboard_or_gamepad][other3_remapping_player][2][action.run];
			var remapping_other3_player_key2_run_toggle = global.player_[keyboard_or_gamepad][other3_remapping_player][2][action.run_toggle];
			var remapping_other3_player_key2_left = global.player_[keyboard_or_gamepad][other3_remapping_player][2][action.left];
			var remapping_other3_player_key2_right = global.player_[keyboard_or_gamepad][other3_remapping_player][2][action.right];
			var remapping_other3_player_key2_down = global.player_[keyboard_or_gamepad][other3_remapping_player][2][action.down];
			var remapping_other3_player_key2_up = global.player_[keyboard_or_gamepad][other3_remapping_player][2][action.up];
			var remapping_other3_player_key2_tongue = global.player_[keyboard_or_gamepad][other3_remapping_player][2][action.tongue];
			var remapping_other3_player_key2_zoom_in = global.player_[keyboard_or_gamepad][other3_remapping_player][2][action.zoom_in];
			var remapping_other3_player_key2_zoom_out = global.player_[keyboard_or_gamepad][other3_remapping_player][2][action.zoom_out];
			#endregion /* Other player's keys END */

			#endregion /* Remapping Player Key Variables END */

			#region /* Make keys red if in conflict with other keys */

			#region /* Key 1 Conflicts */

			#region /* Dive Conflict */
			if (remapping_player_key_dive = remapping_player_key_jump)
			|| (remapping_player_key_dive = remapping_player_key_crouch)
			|| (remapping_player_key_dive = remapping_player_key_crouch_toggle)
			|| (remapping_player_key_dive = remapping_player_key_run)
			|| (remapping_player_key_dive = remapping_player_key_run_toggle)
			|| (remapping_player_key_dive = remapping_player_key_left)
			|| (remapping_player_key_dive = remapping_player_key_right)
			|| (remapping_player_key_dive = remapping_player_key_down)
			|| (remapping_player_key_dive = remapping_player_key_up)
			|| (remapping_player_key_dive = remapping_player_key_tongue)
			|| (remapping_player_key_dive = remapping_player_key_zoom_in)
			|| (remapping_player_key_dive = remapping_player_key_zoom_out)

			|| (remapping_player_key_dive = remapping_player_key2_dive)
			|| (remapping_player_key_dive = remapping_player_key2_jump)
			|| (remapping_player_key_dive = remapping_player_key2_crouch)
			|| (remapping_player_key_dive = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key_dive = remapping_player_key2_run)
			|| (remapping_player_key_dive = remapping_player_key2_run_toggle)
			|| (remapping_player_key_dive = remapping_player_key2_left)
			|| (remapping_player_key_dive = remapping_player_key2_right)
			|| (remapping_player_key_dive = remapping_player_key2_down)
			|| (remapping_player_key_dive = remapping_player_key2_up)
			|| (remapping_player_key_dive = remapping_player_key2_tongue)
			|| (remapping_player_key_dive = remapping_player_key2_zoom_in)
			|| (remapping_player_key_dive = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key_dive > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_dive + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_dive + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key_dive = remapping_other1_player_key_dive)
			|| (remapping_player_key_dive = remapping_other1_player_key_jump)
			|| (remapping_player_key_dive = remapping_other1_player_key_crouch)
			|| (remapping_player_key_dive = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key_dive = remapping_other1_player_key_run)
			|| (remapping_player_key_dive = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key_dive = remapping_other1_player_key_left)
			|| (remapping_player_key_dive = remapping_other1_player_key_right)
			|| (remapping_player_key_dive = remapping_other1_player_key_down)
			|| (remapping_player_key_dive = remapping_other1_player_key_up)
			|| (remapping_player_key_dive = remapping_other1_player_key_tongue)
			|| (remapping_player_key_dive = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key_dive = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key_dive = remapping_other1_player_key2_dive)
			|| (remapping_player_key_dive = remapping_other1_player_key2_jump)
			|| (remapping_player_key_dive = remapping_other1_player_key2_crouch)
			|| (remapping_player_key_dive = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key_dive = remapping_other1_player_key2_run)
			|| (remapping_player_key_dive = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key_dive = remapping_other1_player_key2_left)
			|| (remapping_player_key_dive = remapping_other1_player_key2_right)
			|| (remapping_player_key_dive = remapping_other1_player_key2_down)
			|| (remapping_player_key_dive = remapping_other1_player_key2_up)
			|| (remapping_player_key_dive = remapping_other1_player_key2_tongue)
			|| (remapping_player_key_dive = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key_dive = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key_dive = remapping_other2_player_key_dive)
			|| (remapping_player_key_dive = remapping_other2_player_key_jump)
			|| (remapping_player_key_dive = remapping_other2_player_key_crouch)
			|| (remapping_player_key_dive = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key_dive = remapping_other2_player_key_run)
			|| (remapping_player_key_dive = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key_dive = remapping_other2_player_key_left)
			|| (remapping_player_key_dive = remapping_other2_player_key_right)
			|| (remapping_player_key_dive = remapping_other2_player_key_down)
			|| (remapping_player_key_dive = remapping_other2_player_key_up)
			|| (remapping_player_key_dive = remapping_other2_player_key_tongue)
			|| (remapping_player_key_dive = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key_dive = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key_dive = remapping_other2_player_key2_dive)
			|| (remapping_player_key_dive = remapping_other2_player_key2_jump)
			|| (remapping_player_key_dive = remapping_other2_player_key2_crouch)
			|| (remapping_player_key_dive = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key_dive = remapping_other2_player_key2_run)
			|| (remapping_player_key_dive = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key_dive = remapping_other2_player_key2_left)
			|| (remapping_player_key_dive = remapping_other2_player_key2_right)
			|| (remapping_player_key_dive = remapping_other2_player_key2_down)
			|| (remapping_player_key_dive = remapping_other2_player_key2_up)
			|| (remapping_player_key_dive = remapping_other2_player_key2_tongue)
			|| (remapping_player_key_dive = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key_dive = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key_dive = remapping_other3_player_key_dive)
			|| (remapping_player_key_dive = remapping_other3_player_key_jump)
			|| (remapping_player_key_dive = remapping_other3_player_key_crouch)
			|| (remapping_player_key_dive = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key_dive = remapping_other3_player_key_run)
			|| (remapping_player_key_dive = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key_dive = remapping_other3_player_key_left)
			|| (remapping_player_key_dive = remapping_other3_player_key_right)
			|| (remapping_player_key_dive = remapping_other3_player_key_down)
			|| (remapping_player_key_dive = remapping_other3_player_key_up)
			|| (remapping_player_key_dive = remapping_other3_player_key_tongue)
			|| (remapping_player_key_dive = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key_dive = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key_dive = remapping_other3_player_key2_dive)
			|| (remapping_player_key_dive = remapping_other3_player_key2_jump)
			|| (remapping_player_key_dive = remapping_other3_player_key2_crouch)
			|| (remapping_player_key_dive = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key_dive = remapping_other3_player_key2_run)
			|| (remapping_player_key_dive = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key_dive = remapping_other3_player_key2_left)
			|| (remapping_player_key_dive = remapping_other3_player_key2_right)
			|| (remapping_player_key_dive = remapping_other3_player_key2_down)
			|| (remapping_player_key_dive = remapping_other3_player_key2_up)
			|| (remapping_player_key_dive = remapping_other3_player_key2_tongue)
			|| (remapping_player_key_dive = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key_dive = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key_dive > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_dive + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_dive + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Dive Conflict END */

			#region /* Jump Conflict */
			if (remapping_player_key_jump = remapping_player_key_dive)
			|| (remapping_player_key_jump = remapping_player_key_crouch)
			|| (remapping_player_key_jump = remapping_player_key_crouch_toggle)
			|| (remapping_player_key_jump = remapping_player_key_run)
			|| (remapping_player_key_jump = remapping_player_key_run_toggle)
			|| (remapping_player_key_jump = remapping_player_key_left)
			|| (remapping_player_key_jump = remapping_player_key_right)
			|| (remapping_player_key_jump = remapping_player_key_down)
			|| (remapping_player_key_jump = remapping_player_key_up)
			|| (remapping_player_key_jump = remapping_player_key_tongue)
			|| (remapping_player_key_jump = remapping_player_key_zoom_in)
			|| (remapping_player_key_jump = remapping_player_key_zoom_out)

			|| (remapping_player_key_jump = remapping_player_key2_dive)
			|| (remapping_player_key_jump = remapping_player_key2_jump)
			|| (remapping_player_key_jump = remapping_player_key2_crouch)
			|| (remapping_player_key_jump = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key_jump = remapping_player_key2_run)
			|| (remapping_player_key_jump = remapping_player_key2_run_toggle)
			|| (remapping_player_key_jump = remapping_player_key2_left)
			|| (remapping_player_key_jump = remapping_player_key2_right)
			|| (remapping_player_key_jump = remapping_player_key2_down)
			|| (remapping_player_key_jump = remapping_player_key2_up)
			|| (remapping_player_key_jump = remapping_player_key2_tongue)
			|| (remapping_player_key_jump = remapping_player_key2_zoom_in)
			|| (remapping_player_key_jump = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key_jump > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_jump + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_jump + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key_jump = remapping_other1_player_key_dive)
			|| (remapping_player_key_jump = remapping_other1_player_key_jump)
			|| (remapping_player_key_jump = remapping_other1_player_key_crouch)
			|| (remapping_player_key_jump = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key_jump = remapping_other1_player_key_run)
			|| (remapping_player_key_jump = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key_jump = remapping_other1_player_key_left)
			|| (remapping_player_key_jump = remapping_other1_player_key_right)
			|| (remapping_player_key_jump = remapping_other1_player_key_down)
			|| (remapping_player_key_jump = remapping_other1_player_key_up)
			|| (remapping_player_key_jump = remapping_other1_player_key_tongue)
			|| (remapping_player_key_jump = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key_jump = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key_jump = remapping_other1_player_key2_dive)
			|| (remapping_player_key_jump = remapping_other1_player_key2_jump)
			|| (remapping_player_key_jump = remapping_other1_player_key2_crouch)
			|| (remapping_player_key_jump = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key_jump = remapping_other1_player_key2_run)
			|| (remapping_player_key_jump = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key_jump = remapping_other1_player_key2_left)
			|| (remapping_player_key_jump = remapping_other1_player_key2_right)
			|| (remapping_player_key_jump = remapping_other1_player_key2_down)
			|| (remapping_player_key_jump = remapping_other1_player_key2_up)
			|| (remapping_player_key_jump = remapping_other1_player_key2_tongue)
			|| (remapping_player_key_jump = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key_jump = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key_jump = remapping_other2_player_key_dive)
			|| (remapping_player_key_jump = remapping_other2_player_key_jump)
			|| (remapping_player_key_jump = remapping_other2_player_key_crouch)
			|| (remapping_player_key_jump = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key_jump = remapping_other2_player_key_run)
			|| (remapping_player_key_jump = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key_jump = remapping_other2_player_key_left)
			|| (remapping_player_key_jump = remapping_other2_player_key_right)
			|| (remapping_player_key_jump = remapping_other2_player_key_down)
			|| (remapping_player_key_jump = remapping_other2_player_key_up)
			|| (remapping_player_key_jump = remapping_other2_player_key_tongue)
			|| (remapping_player_key_jump = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key_jump = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key_jump = remapping_other2_player_key2_dive)
			|| (remapping_player_key_jump = remapping_other2_player_key2_jump)
			|| (remapping_player_key_jump = remapping_other2_player_key2_crouch)
			|| (remapping_player_key_jump = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key_jump = remapping_other2_player_key2_run)
			|| (remapping_player_key_jump = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key_jump = remapping_other2_player_key2_left)
			|| (remapping_player_key_jump = remapping_other2_player_key2_right)
			|| (remapping_player_key_jump = remapping_other2_player_key2_down)
			|| (remapping_player_key_jump = remapping_other2_player_key2_up)
			|| (remapping_player_key_jump = remapping_other2_player_key2_tongue)
			|| (remapping_player_key_jump = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key_jump = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key_jump = remapping_other3_player_key_dive)
			|| (remapping_player_key_jump = remapping_other3_player_key_jump)
			|| (remapping_player_key_jump = remapping_other3_player_key_crouch)
			|| (remapping_player_key_jump = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key_jump = remapping_other3_player_key_run)
			|| (remapping_player_key_jump = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key_jump = remapping_other3_player_key_left)
			|| (remapping_player_key_jump = remapping_other3_player_key_right)
			|| (remapping_player_key_jump = remapping_other3_player_key_down)
			|| (remapping_player_key_jump = remapping_other3_player_key_up)
			|| (remapping_player_key_jump = remapping_other3_player_key_tongue)
			|| (remapping_player_key_jump = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key_jump = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key_jump = remapping_other3_player_key2_dive)
			|| (remapping_player_key_jump = remapping_other3_player_key2_jump)
			|| (remapping_player_key_jump = remapping_other3_player_key2_crouch)
			|| (remapping_player_key_jump = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key_jump = remapping_other3_player_key2_run)
			|| (remapping_player_key_jump = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key_jump = remapping_other3_player_key2_left)
			|| (remapping_player_key_jump = remapping_other3_player_key2_right)
			|| (remapping_player_key_jump = remapping_other3_player_key2_down)
			|| (remapping_player_key_jump = remapping_other3_player_key2_up)
			|| (remapping_player_key_jump = remapping_other3_player_key2_tongue)
			|| (remapping_player_key_jump = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key_jump = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key_jump > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_jump + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_jump + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Jump Conflict END */

			#region /* Crouch Conflict */
			if (remapping_player_key_crouch = remapping_player_key_dive)
			|| (remapping_player_key_crouch = remapping_player_key_jump)
			|| (remapping_player_key_crouch = remapping_player_key_crouch_toggle)
			|| (remapping_player_key_crouch = remapping_player_key_run)
			|| (remapping_player_key_crouch = remapping_player_key_run_toggle)
			|| (remapping_player_key_crouch = remapping_player_key_left)
			|| (remapping_player_key_crouch = remapping_player_key_right)
			|| (remapping_player_key_crouch = remapping_player_key_down)
			|| (remapping_player_key_crouch = remapping_player_key_up)
			|| (remapping_player_key_crouch = remapping_player_key_tongue)
			|| (remapping_player_key_crouch = remapping_player_key_zoom_in)
			|| (remapping_player_key_crouch = remapping_player_key_zoom_out)

			|| (remapping_player_key_crouch = remapping_player_key2_dive)
			|| (remapping_player_key_crouch = remapping_player_key2_jump)
			|| (remapping_player_key_crouch = remapping_player_key2_crouch)
			|| (remapping_player_key_crouch = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key_crouch = remapping_player_key2_run)
			|| (remapping_player_key_crouch = remapping_player_key2_run_toggle)
			|| (remapping_player_key_crouch = remapping_player_key2_left)
			|| (remapping_player_key_crouch = remapping_player_key2_right)
			|| (remapping_player_key_crouch = remapping_player_key2_down)
			|| (remapping_player_key_crouch = remapping_player_key2_up)
			|| (remapping_player_key_crouch = remapping_player_key2_tongue)
			|| (remapping_player_key_crouch = remapping_player_key2_zoom_in)
			|| (remapping_player_key_crouch = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key_crouch > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_crouch + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_crouch + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key_crouch = remapping_other1_player_key_dive)
			|| (remapping_player_key_crouch = remapping_other1_player_key_jump)
			|| (remapping_player_key_crouch = remapping_other1_player_key_crouch)
			|| (remapping_player_key_crouch = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key_crouch = remapping_other1_player_key_run)
			|| (remapping_player_key_crouch = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key_crouch = remapping_other1_player_key_left)
			|| (remapping_player_key_crouch = remapping_other1_player_key_right)
			|| (remapping_player_key_crouch = remapping_other1_player_key_down)
			|| (remapping_player_key_crouch = remapping_other1_player_key_up)
			|| (remapping_player_key_crouch = remapping_other1_player_key_tongue)
			|| (remapping_player_key_crouch = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key_crouch = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key_crouch = remapping_other1_player_key2_dive)
			|| (remapping_player_key_crouch = remapping_other1_player_key2_jump)
			|| (remapping_player_key_crouch = remapping_other1_player_key2_crouch)
			|| (remapping_player_key_crouch = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key_crouch = remapping_other1_player_key2_run)
			|| (remapping_player_key_crouch = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key_crouch = remapping_other1_player_key2_left)
			|| (remapping_player_key_crouch = remapping_other1_player_key2_right)
			|| (remapping_player_key_crouch = remapping_other1_player_key2_down)
			|| (remapping_player_key_crouch = remapping_other1_player_key2_up)
			|| (remapping_player_key_crouch = remapping_other1_player_key2_tongue)
			|| (remapping_player_key_crouch = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key_crouch = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key_crouch = remapping_other2_player_key_dive)
			|| (remapping_player_key_crouch = remapping_other2_player_key_jump)
			|| (remapping_player_key_crouch = remapping_other2_player_key_crouch)
			|| (remapping_player_key_crouch = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key_crouch = remapping_other2_player_key_run)
			|| (remapping_player_key_crouch = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key_crouch = remapping_other2_player_key_left)
			|| (remapping_player_key_crouch = remapping_other2_player_key_right)
			|| (remapping_player_key_crouch = remapping_other2_player_key_down)
			|| (remapping_player_key_crouch = remapping_other2_player_key_up)
			|| (remapping_player_key_crouch = remapping_other2_player_key_tongue)
			|| (remapping_player_key_crouch = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key_crouch = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key_crouch = remapping_other2_player_key2_dive)
			|| (remapping_player_key_crouch = remapping_other2_player_key2_jump)
			|| (remapping_player_key_crouch = remapping_other2_player_key2_crouch)
			|| (remapping_player_key_crouch = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key_crouch = remapping_other2_player_key2_run)
			|| (remapping_player_key_crouch = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key_crouch = remapping_other2_player_key2_left)
			|| (remapping_player_key_crouch = remapping_other2_player_key2_right)
			|| (remapping_player_key_crouch = remapping_other2_player_key2_down)
			|| (remapping_player_key_crouch = remapping_other2_player_key2_up)
			|| (remapping_player_key_crouch = remapping_other2_player_key2_tongue)
			|| (remapping_player_key_crouch = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key_crouch = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key_crouch = remapping_other3_player_key_dive)
			|| (remapping_player_key_crouch = remapping_other3_player_key_jump)
			|| (remapping_player_key_crouch = remapping_other3_player_key_crouch)
			|| (remapping_player_key_crouch = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key_crouch = remapping_other3_player_key_run)
			|| (remapping_player_key_crouch = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key_crouch = remapping_other3_player_key_left)
			|| (remapping_player_key_crouch = remapping_other3_player_key_right)
			|| (remapping_player_key_crouch = remapping_other3_player_key_down)
			|| (remapping_player_key_crouch = remapping_other3_player_key_up)
			|| (remapping_player_key_crouch = remapping_other3_player_key_tongue)
			|| (remapping_player_key_crouch = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key_crouch = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key_crouch = remapping_other3_player_key2_dive)
			|| (remapping_player_key_crouch = remapping_other3_player_key2_jump)
			|| (remapping_player_key_crouch = remapping_other3_player_key2_crouch)
			|| (remapping_player_key_crouch = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key_crouch = remapping_other3_player_key2_run)
			|| (remapping_player_key_crouch = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key_crouch = remapping_other3_player_key2_left)
			|| (remapping_player_key_crouch = remapping_other3_player_key2_right)
			|| (remapping_player_key_crouch = remapping_other3_player_key2_down)
			|| (remapping_player_key_crouch = remapping_other3_player_key2_up)
			|| (remapping_player_key_crouch = remapping_other3_player_key2_tongue)
			|| (remapping_player_key_crouch = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key_crouch = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key_crouch > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_crouch + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_crouch + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Crouch Conflict END */

			#region /* Crouch Toggle Conflict */
			if (remapping_player_key_crouch_toggle = remapping_player_key_dive)
			|| (remapping_player_key_crouch_toggle = remapping_player_key_jump)
			|| (remapping_player_key_crouch_toggle = remapping_player_key_crouch)
			|| (remapping_player_key_crouch_toggle = remapping_player_key_run)
			|| (remapping_player_key_crouch_toggle = remapping_player_key_run_toggle)
			|| (remapping_player_key_crouch_toggle = remapping_player_key_left)
			|| (remapping_player_key_crouch_toggle = remapping_player_key_right)
			|| (remapping_player_key_crouch_toggle = remapping_player_key_down)
			|| (remapping_player_key_crouch_toggle = remapping_player_key_up)
			|| (remapping_player_key_crouch_toggle = remapping_player_key_tongue)
			|| (remapping_player_key_crouch_toggle = remapping_player_key_zoom_in)
			|| (remapping_player_key_crouch_toggle = remapping_player_key_zoom_out)

			|| (remapping_player_key_crouch_toggle = remapping_player_key2_dive)
			|| (remapping_player_key_crouch_toggle = remapping_player_key2_jump)
			|| (remapping_player_key_crouch_toggle = remapping_player_key2_crouch)
			|| (remapping_player_key_crouch_toggle = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key_crouch_toggle = remapping_player_key2_run)
			|| (remapping_player_key_crouch_toggle = remapping_player_key2_run_toggle)
			|| (remapping_player_key_crouch_toggle = remapping_player_key2_left)
			|| (remapping_player_key_crouch_toggle = remapping_player_key2_right)
			|| (remapping_player_key_crouch_toggle = remapping_player_key2_down)
			|| (remapping_player_key_crouch_toggle = remapping_player_key2_up)
			|| (remapping_player_key_crouch_toggle = remapping_player_key2_tongue)
			|| (remapping_player_key_crouch_toggle = remapping_player_key2_zoom_in)
			|| (remapping_player_key_crouch_toggle = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key_crouch_toggle > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_crouch_toggle + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_crouch_toggle + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key_crouch_toggle = remapping_other1_player_key_dive)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key_jump)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key_crouch)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key_run)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key_left)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key_right)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key_down)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key_up)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key_tongue)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key2_dive)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key2_jump)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key2_crouch)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key2_run)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key2_left)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key2_right)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key2_down)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key2_up)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key2_tongue)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key_crouch_toggle = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key_dive)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key_jump)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key_crouch)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key_run)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key_left)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key_right)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key_down)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key_up)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key_tongue)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key2_dive)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key2_jump)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key2_crouch)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key2_run)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key2_left)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key2_right)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key2_down)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key2_up)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key2_tongue)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key_crouch_toggle = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key_dive)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key_jump)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key_crouch)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key_run)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key_left)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key_right)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key_down)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key_up)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key_tongue)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key2_dive)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key2_jump)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key2_crouch)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key2_run)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key2_left)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key2_right)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key2_down)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key2_up)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key2_tongue)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key_crouch_toggle = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key_crouch_toggle > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_crouch_toggle + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_crouch_toggle + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Crouch Toggle Conflict END */

			#region /* Run Conflict */
			if (remapping_player_key_run = remapping_player_key_dive)
			|| (remapping_player_key_run = remapping_player_key_jump)
			|| (remapping_player_key_run = remapping_player_key_crouch)
			|| (remapping_player_key_run = remapping_player_key_crouch_toggle)
			|| (remapping_player_key_run = remapping_player_key_run_toggle)
			|| (remapping_player_key_run = remapping_player_key_left)
			|| (remapping_player_key_run = remapping_player_key_right)
			|| (remapping_player_key_run = remapping_player_key_down)
			|| (remapping_player_key_run = remapping_player_key_up)
			|| (remapping_player_key_run = remapping_player_key_tongue)
			|| (remapping_player_key_run = remapping_player_key_zoom_in)
			|| (remapping_player_key_run = remapping_player_key_zoom_out)

			|| (remapping_player_key_run = remapping_player_key2_dive)
			|| (remapping_player_key_run = remapping_player_key2_jump)
			|| (remapping_player_key_run = remapping_player_key2_crouch)
			|| (remapping_player_key_run = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key_run = remapping_player_key2_run)
			|| (remapping_player_key_run = remapping_player_key2_run_toggle)
			|| (remapping_player_key_run = remapping_player_key2_left)
			|| (remapping_player_key_run = remapping_player_key2_right)
			|| (remapping_player_key_run = remapping_player_key2_down)
			|| (remapping_player_key_run = remapping_player_key2_up)
			|| (remapping_player_key_run = remapping_player_key2_tongue)
			|| (remapping_player_key_run = remapping_player_key2_zoom_in)
			|| (remapping_player_key_run = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key_run > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_run + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_run + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key_run = remapping_other1_player_key_dive)
			|| (remapping_player_key_run = remapping_other1_player_key_jump)
			|| (remapping_player_key_run = remapping_other1_player_key_crouch)
			|| (remapping_player_key_run = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key_run = remapping_other1_player_key_run)
			|| (remapping_player_key_run = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key_run = remapping_other1_player_key_left)
			|| (remapping_player_key_run = remapping_other1_player_key_right)
			|| (remapping_player_key_run = remapping_other1_player_key_down)
			|| (remapping_player_key_run = remapping_other1_player_key_up)
			|| (remapping_player_key_run = remapping_other1_player_key_tongue)
			|| (remapping_player_key_run = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key_run = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key_run = remapping_other1_player_key2_dive)
			|| (remapping_player_key_run = remapping_other1_player_key2_jump)
			|| (remapping_player_key_run = remapping_other1_player_key2_crouch)
			|| (remapping_player_key_run = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key_run = remapping_other1_player_key2_run)
			|| (remapping_player_key_run = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key_run = remapping_other1_player_key2_left)
			|| (remapping_player_key_run = remapping_other1_player_key2_right)
			|| (remapping_player_key_run = remapping_other1_player_key2_down)
			|| (remapping_player_key_run = remapping_other1_player_key2_up)
			|| (remapping_player_key_run = remapping_other1_player_key2_tongue)
			|| (remapping_player_key_run = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key_run = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key_run = remapping_other2_player_key_dive)
			|| (remapping_player_key_run = remapping_other2_player_key_jump)
			|| (remapping_player_key_run = remapping_other2_player_key_crouch)
			|| (remapping_player_key_run = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key_run = remapping_other2_player_key_run)
			|| (remapping_player_key_run = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key_run = remapping_other2_player_key_left)
			|| (remapping_player_key_run = remapping_other2_player_key_right)
			|| (remapping_player_key_run = remapping_other2_player_key_down)
			|| (remapping_player_key_run = remapping_other2_player_key_up)
			|| (remapping_player_key_run = remapping_other2_player_key_tongue)
			|| (remapping_player_key_run = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key_run = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key_run = remapping_other2_player_key2_dive)
			|| (remapping_player_key_run = remapping_other2_player_key2_jump)
			|| (remapping_player_key_run = remapping_other2_player_key2_crouch)
			|| (remapping_player_key_run = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key_run = remapping_other2_player_key2_run)
			|| (remapping_player_key_run = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key_run = remapping_other2_player_key2_left)
			|| (remapping_player_key_run = remapping_other2_player_key2_right)
			|| (remapping_player_key_run = remapping_other2_player_key2_down)
			|| (remapping_player_key_run = remapping_other2_player_key2_up)
			|| (remapping_player_key_run = remapping_other2_player_key2_tongue)
			|| (remapping_player_key_run = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key_run = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key_run = remapping_other3_player_key_dive)
			|| (remapping_player_key_run = remapping_other3_player_key_jump)
			|| (remapping_player_key_run = remapping_other3_player_key_crouch)
			|| (remapping_player_key_run = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key_run = remapping_other3_player_key_run)
			|| (remapping_player_key_run = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key_run = remapping_other3_player_key_left)
			|| (remapping_player_key_run = remapping_other3_player_key_right)
			|| (remapping_player_key_run = remapping_other3_player_key_down)
			|| (remapping_player_key_run = remapping_other3_player_key_up)
			|| (remapping_player_key_run = remapping_other3_player_key_tongue)
			|| (remapping_player_key_run = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key_run = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key_run = remapping_other3_player_key2_dive)
			|| (remapping_player_key_run = remapping_other3_player_key2_jump)
			|| (remapping_player_key_run = remapping_other3_player_key2_crouch)
			|| (remapping_player_key_run = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key_run = remapping_other3_player_key2_run)
			|| (remapping_player_key_run = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key_run = remapping_other3_player_key2_left)
			|| (remapping_player_key_run = remapping_other3_player_key2_right)
			|| (remapping_player_key_run = remapping_other3_player_key2_down)
			|| (remapping_player_key_run = remapping_other3_player_key2_up)
			|| (remapping_player_key_run = remapping_other3_player_key2_tongue)
			|| (remapping_player_key_run = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key_run = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key_run > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_run + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_run + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Run Conflict END */

			#region /* Run Toggle Conflict */
			if (remapping_player_key_run_toggle = remapping_player_key_dive)
			|| (remapping_player_key_run_toggle = remapping_player_key_jump)
			|| (remapping_player_key_run_toggle = remapping_player_key_crouch)
			|| (remapping_player_key_run_toggle = remapping_player_key_crouch_toggle)
			|| (remapping_player_key_run_toggle = remapping_player_key_run)
			|| (remapping_player_key_run_toggle = remapping_player_key_left)
			|| (remapping_player_key_run_toggle = remapping_player_key_right)
			|| (remapping_player_key_run_toggle = remapping_player_key_down)
			|| (remapping_player_key_run_toggle = remapping_player_key_up)
			|| (remapping_player_key_run_toggle = remapping_player_key_tongue)
			|| (remapping_player_key_run_toggle = remapping_player_key_zoom_in)
			|| (remapping_player_key_run_toggle = remapping_player_key_zoom_out)

			|| (remapping_player_key_run_toggle = remapping_player_key2_dive)
			|| (remapping_player_key_run_toggle = remapping_player_key2_jump)
			|| (remapping_player_key_run_toggle = remapping_player_key2_crouch)
			|| (remapping_player_key_run_toggle = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key_run_toggle = remapping_player_key2_run)
			|| (remapping_player_key_run_toggle = remapping_player_key2_run_toggle)
			|| (remapping_player_key_run_toggle = remapping_player_key2_left)
			|| (remapping_player_key_run_toggle = remapping_player_key2_right)
			|| (remapping_player_key_run_toggle = remapping_player_key2_down)
			|| (remapping_player_key_run_toggle = remapping_player_key2_up)
			|| (remapping_player_key_run_toggle = remapping_player_key2_tongue)
			|| (remapping_player_key_run_toggle = remapping_player_key2_zoom_in)
			|| (remapping_player_key_run_toggle = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key_run_toggle > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_run_toggle + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_run + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key_run_toggle = remapping_other1_player_key_dive)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key_jump)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key_crouch)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key_run)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key_left)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key_right)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key_down)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key_up)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key_tongue)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key_run_toggle = remapping_other1_player_key2_dive)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key2_jump)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key2_crouch)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key2_run)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key2_left)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key2_right)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key2_down)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key2_up)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key2_tongue)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key_run_toggle = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key_run_toggle = remapping_other2_player_key_dive)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key_jump)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key_crouch)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key_run)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key_left)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key_right)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key_down)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key_up)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key_tongue)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key_run_toggle = remapping_other2_player_key2_dive)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key2_jump)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key2_crouch)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key2_run)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key2_left)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key2_right)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key2_down)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key2_up)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key2_tongue)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key_run_toggle = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key_run_toggle = remapping_other3_player_key_dive)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key_jump)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key_crouch)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key_run)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key_left)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key_right)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key_down)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key_up)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key_tongue)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key_run_toggle = remapping_other3_player_key2_dive)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key2_jump)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key2_crouch)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key2_run)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key2_left)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key2_right)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key2_down)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key2_up)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key2_tongue)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key_run_toggle = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key_run_toggle > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_run_toggle + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_run_toggle + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Run Toggle Conflict END */

			#region /* Left Conflict */
			if (remapping_player_key_left = remapping_player_key_dive)
			|| (remapping_player_key_left = remapping_player_key_jump)
			|| (remapping_player_key_left = remapping_player_key_crouch)
			|| (remapping_player_key_left = remapping_player_key_crouch_toggle)
			|| (remapping_player_key_left = remapping_player_key_run)
			|| (remapping_player_key_left = remapping_player_key_run_toggle)
			|| (remapping_player_key_left = remapping_player_key_right)
			|| (remapping_player_key_left = remapping_player_key_down)
			|| (remapping_player_key_left = remapping_player_key_up)
			|| (remapping_player_key_left = remapping_player_key_tongue)
			|| (remapping_player_key_left = remapping_player_key_zoom_in)
			|| (remapping_player_key_left = remapping_player_key_zoom_out)

			|| (remapping_player_key_left = remapping_player_key2_dive)
			|| (remapping_player_key_left = remapping_player_key2_jump)
			|| (remapping_player_key_left = remapping_player_key2_crouch)
			|| (remapping_player_key_left = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key_left = remapping_player_key2_run)
			|| (remapping_player_key_left = remapping_player_key2_run_toggle)
			|| (remapping_player_key_left = remapping_player_key2_left)
			|| (remapping_player_key_left = remapping_player_key2_right)
			|| (remapping_player_key_left = remapping_player_key2_down)
			|| (remapping_player_key_left = remapping_player_key2_up)
			|| (remapping_player_key_left = remapping_player_key2_tongue)
			|| (remapping_player_key_left = remapping_player_key2_zoom_in)
			|| (remapping_player_key_left = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key_left > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_left + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_left + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key_left = remapping_other1_player_key_dive)
			|| (remapping_player_key_left = remapping_other1_player_key_jump)
			|| (remapping_player_key_left = remapping_other1_player_key_crouch)
			|| (remapping_player_key_left = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key_left = remapping_other1_player_key_run)
			|| (remapping_player_key_left = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key_left = remapping_other1_player_key_left)
			|| (remapping_player_key_left = remapping_other1_player_key_right)
			|| (remapping_player_key_left = remapping_other1_player_key_down)
			|| (remapping_player_key_left = remapping_other1_player_key_up)
			|| (remapping_player_key_left = remapping_other1_player_key_tongue)
			|| (remapping_player_key_left = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key_left = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key_left = remapping_other1_player_key2_dive)
			|| (remapping_player_key_left = remapping_other1_player_key2_jump)
			|| (remapping_player_key_left = remapping_other1_player_key2_crouch)
			|| (remapping_player_key_left = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key_left = remapping_other1_player_key2_run)
			|| (remapping_player_key_left = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key_left = remapping_other1_player_key2_left)
			|| (remapping_player_key_left = remapping_other1_player_key2_right)
			|| (remapping_player_key_left = remapping_other1_player_key2_down)
			|| (remapping_player_key_left = remapping_other1_player_key2_up)
			|| (remapping_player_key_left = remapping_other1_player_key2_tongue)
			|| (remapping_player_key_left = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key_left = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key_left = remapping_other2_player_key_dive)
			|| (remapping_player_key_left = remapping_other2_player_key_jump)
			|| (remapping_player_key_left = remapping_other2_player_key_crouch)
			|| (remapping_player_key_left = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key_left = remapping_other2_player_key_run)
			|| (remapping_player_key_left = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key_left = remapping_other2_player_key_left)
			|| (remapping_player_key_left = remapping_other2_player_key_right)
			|| (remapping_player_key_left = remapping_other2_player_key_down)
			|| (remapping_player_key_left = remapping_other2_player_key_up)
			|| (remapping_player_key_left = remapping_other2_player_key_tongue)
			|| (remapping_player_key_left = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key_left = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key_left = remapping_other2_player_key2_dive)
			|| (remapping_player_key_left = remapping_other2_player_key2_jump)
			|| (remapping_player_key_left = remapping_other2_player_key2_crouch)
			|| (remapping_player_key_left = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key_left = remapping_other2_player_key2_run)
			|| (remapping_player_key_left = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key_left = remapping_other2_player_key2_left)
			|| (remapping_player_key_left = remapping_other2_player_key2_right)
			|| (remapping_player_key_left = remapping_other2_player_key2_down)
			|| (remapping_player_key_left = remapping_other2_player_key2_up)
			|| (remapping_player_key_left = remapping_other2_player_key2_tongue)
			|| (remapping_player_key_left = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key_left = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key_left = remapping_other3_player_key_dive)
			|| (remapping_player_key_left = remapping_other3_player_key_jump)
			|| (remapping_player_key_left = remapping_other3_player_key_crouch)
			|| (remapping_player_key_left = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key_left = remapping_other3_player_key_run)
			|| (remapping_player_key_left = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key_left = remapping_other3_player_key_left)
			|| (remapping_player_key_left = remapping_other3_player_key_right)
			|| (remapping_player_key_left = remapping_other3_player_key_down)
			|| (remapping_player_key_left = remapping_other3_player_key_up)
			|| (remapping_player_key_left = remapping_other3_player_key_tongue)
			|| (remapping_player_key_left = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key_left = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key_left = remapping_other3_player_key2_dive)
			|| (remapping_player_key_left = remapping_other3_player_key2_jump)
			|| (remapping_player_key_left = remapping_other3_player_key2_crouch)
			|| (remapping_player_key_left = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key_left = remapping_other3_player_key2_run)
			|| (remapping_player_key_left = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key_left = remapping_other3_player_key2_left)
			|| (remapping_player_key_left = remapping_other3_player_key2_right)
			|| (remapping_player_key_left = remapping_other3_player_key2_down)
			|| (remapping_player_key_left = remapping_other3_player_key2_up)
			|| (remapping_player_key_left = remapping_other3_player_key2_tongue)
			|| (remapping_player_key_left = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key_left = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key_left > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_left + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_left + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Left Conflict END */

			#region /* Right Conflict */
			if (remapping_player_key_right = remapping_player_key_dive)
			|| (remapping_player_key_right = remapping_player_key_jump)
			|| (remapping_player_key_right = remapping_player_key_crouch)
			|| (remapping_player_key_right = remapping_player_key_crouch_toggle)
			|| (remapping_player_key_right = remapping_player_key_run)
			|| (remapping_player_key_right = remapping_player_key_run_toggle)
			|| (remapping_player_key_right = remapping_player_key_left)
			|| (remapping_player_key_right = remapping_player_key_down)
			|| (remapping_player_key_right = remapping_player_key_up)
			|| (remapping_player_key_right = remapping_player_key_tongue)
			|| (remapping_player_key_right = remapping_player_key_zoom_in)
			|| (remapping_player_key_right = remapping_player_key_zoom_out)

			|| (remapping_player_key_right = remapping_player_key2_dive)
			|| (remapping_player_key_right = remapping_player_key2_jump)
			|| (remapping_player_key_right = remapping_player_key2_crouch)
			|| (remapping_player_key_right = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key_right = remapping_player_key2_run)
			|| (remapping_player_key_right = remapping_player_key2_run_toggle)
			|| (remapping_player_key_right = remapping_player_key2_left)
			|| (remapping_player_key_right = remapping_player_key2_right)
			|| (remapping_player_key_right = remapping_player_key2_down)
			|| (remapping_player_key_right = remapping_player_key2_up)
			|| (remapping_player_key_right = remapping_player_key2_tongue)
			|| (remapping_player_key_right = remapping_player_key2_zoom_in)
			|| (remapping_player_key_right = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key_right > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_right + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_right + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key_right = remapping_other1_player_key_dive)
			|| (remapping_player_key_right = remapping_other1_player_key_jump)
			|| (remapping_player_key_right = remapping_other1_player_key_crouch)
			|| (remapping_player_key_right = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key_right = remapping_other1_player_key_run)
			|| (remapping_player_key_right = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key_right = remapping_other1_player_key_left)
			|| (remapping_player_key_right = remapping_other1_player_key_right)
			|| (remapping_player_key_right = remapping_other1_player_key_down)
			|| (remapping_player_key_right = remapping_other1_player_key_up)
			|| (remapping_player_key_right = remapping_other1_player_key_tongue)
			|| (remapping_player_key_right = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key_right = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key_right = remapping_other1_player_key2_dive)
			|| (remapping_player_key_right = remapping_other1_player_key2_jump)
			|| (remapping_player_key_right = remapping_other1_player_key2_crouch)
			|| (remapping_player_key_right = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key_right = remapping_other1_player_key2_run)
			|| (remapping_player_key_right = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key_right = remapping_other1_player_key2_left)
			|| (remapping_player_key_right = remapping_other1_player_key2_right)
			|| (remapping_player_key_right = remapping_other1_player_key2_down)
			|| (remapping_player_key_right = remapping_other1_player_key2_up)
			|| (remapping_player_key_right = remapping_other1_player_key2_tongue)
			|| (remapping_player_key_right = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key_right = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key_right = remapping_other2_player_key_dive)
			|| (remapping_player_key_right = remapping_other2_player_key_jump)
			|| (remapping_player_key_right = remapping_other2_player_key_crouch)
			|| (remapping_player_key_right = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key_right = remapping_other2_player_key_run)
			|| (remapping_player_key_right = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key_right = remapping_other2_player_key_left)
			|| (remapping_player_key_right = remapping_other2_player_key_right)
			|| (remapping_player_key_right = remapping_other2_player_key_down)
			|| (remapping_player_key_right = remapping_other2_player_key_up)
			|| (remapping_player_key_right = remapping_other2_player_key_tongue)
			|| (remapping_player_key_right = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key_right = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key_right = remapping_other2_player_key2_dive)
			|| (remapping_player_key_right = remapping_other2_player_key2_jump)
			|| (remapping_player_key_right = remapping_other2_player_key2_crouch)
			|| (remapping_player_key_right = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key_right = remapping_other2_player_key2_run)
			|| (remapping_player_key_right = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key_right = remapping_other2_player_key2_left)
			|| (remapping_player_key_right = remapping_other2_player_key2_right)
			|| (remapping_player_key_right = remapping_other2_player_key2_down)
			|| (remapping_player_key_right = remapping_other2_player_key2_up)
			|| (remapping_player_key_right = remapping_other2_player_key2_tongue)
			|| (remapping_player_key_right = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key_right = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key_right = remapping_other3_player_key_dive)
			|| (remapping_player_key_right = remapping_other3_player_key_jump)
			|| (remapping_player_key_right = remapping_other3_player_key_crouch)
			|| (remapping_player_key_right = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key_right = remapping_other3_player_key_run)
			|| (remapping_player_key_right = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key_right = remapping_other3_player_key_left)
			|| (remapping_player_key_right = remapping_other3_player_key_right)
			|| (remapping_player_key_right = remapping_other3_player_key_down)
			|| (remapping_player_key_right = remapping_other3_player_key_up)
			|| (remapping_player_key_right = remapping_other3_player_key_tongue)
			|| (remapping_player_key_right = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key_right = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key_right = remapping_other3_player_key2_dive)
			|| (remapping_player_key_right = remapping_other3_player_key2_jump)
			|| (remapping_player_key_right = remapping_other3_player_key2_crouch)
			|| (remapping_player_key_right = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key_right = remapping_other3_player_key2_run)
			|| (remapping_player_key_right = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key_right = remapping_other3_player_key2_left)
			|| (remapping_player_key_right = remapping_other3_player_key2_right)
			|| (remapping_player_key_right = remapping_other3_player_key2_down)
			|| (remapping_player_key_right = remapping_other3_player_key2_up)
			|| (remapping_player_key_right = remapping_other3_player_key2_tongue)
			|| (remapping_player_key_right = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key_right = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key_right > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_right + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_right + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Right Conflict END */

			#region /* Down Conflict */
			if (remapping_player_key_down = remapping_player_key_dive)
			|| (remapping_player_key_down = remapping_player_key_jump)
			|| (remapping_player_key_down = remapping_player_key_crouch)
			|| (remapping_player_key_down = remapping_player_key_crouch_toggle)
			|| (remapping_player_key_down = remapping_player_key_run)
			|| (remapping_player_key_down = remapping_player_key_run_toggle)
			|| (remapping_player_key_down = remapping_player_key_left)
			|| (remapping_player_key_down = remapping_player_key_right)
			|| (remapping_player_key_down = remapping_player_key_up)
			|| (remapping_player_key_down = remapping_player_key_tongue)
			|| (remapping_player_key_down = remapping_player_key_zoom_in)
			|| (remapping_player_key_down = remapping_player_key_zoom_out)

			|| (remapping_player_key_down = remapping_player_key2_dive)
			|| (remapping_player_key_down = remapping_player_key2_jump)
			|| (remapping_player_key_down = remapping_player_key2_crouch)
			|| (remapping_player_key_down = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key_down = remapping_player_key2_run)
			|| (remapping_player_key_down = remapping_player_key2_run_toggle)
			|| (remapping_player_key_down = remapping_player_key2_left)
			|| (remapping_player_key_down = remapping_player_key2_right)
			|| (remapping_player_key_down = remapping_player_key2_down)
			|| (remapping_player_key_down = remapping_player_key2_up)
			|| (remapping_player_key_down = remapping_player_key2_tongue)
			|| (remapping_player_key_down = remapping_player_key2_zoom_in)
			|| (remapping_player_key_down = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key_down > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_down + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_down + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key_down = remapping_other1_player_key_dive)
			|| (remapping_player_key_down = remapping_other1_player_key_jump)
			|| (remapping_player_key_down = remapping_other1_player_key_crouch)
			|| (remapping_player_key_down = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key_down = remapping_other1_player_key_run)
			|| (remapping_player_key_down = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key_down = remapping_other1_player_key_left)
			|| (remapping_player_key_down = remapping_other1_player_key_right)
			|| (remapping_player_key_down = remapping_other1_player_key_down)
			|| (remapping_player_key_down = remapping_other1_player_key_up)
			|| (remapping_player_key_down = remapping_other1_player_key_tongue)
			|| (remapping_player_key_down = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key_down = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key_down = remapping_other1_player_key2_dive)
			|| (remapping_player_key_down = remapping_other1_player_key2_jump)
			|| (remapping_player_key_down = remapping_other1_player_key2_crouch)
			|| (remapping_player_key_down = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key_down = remapping_other1_player_key2_run)
			|| (remapping_player_key_down = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key_down = remapping_other1_player_key2_left)
			|| (remapping_player_key_down = remapping_other1_player_key2_right)
			|| (remapping_player_key_down = remapping_other1_player_key2_down)
			|| (remapping_player_key_down = remapping_other1_player_key2_up)
			|| (remapping_player_key_down = remapping_other1_player_key2_tongue)
			|| (remapping_player_key_down = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key_down = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key_down = remapping_other2_player_key_dive)
			|| (remapping_player_key_down = remapping_other2_player_key_jump)
			|| (remapping_player_key_down = remapping_other2_player_key_crouch)
			|| (remapping_player_key_down = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key_down = remapping_other2_player_key_run)
			|| (remapping_player_key_down = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key_down = remapping_other2_player_key_left)
			|| (remapping_player_key_down = remapping_other2_player_key_right)
			|| (remapping_player_key_down = remapping_other2_player_key_down)
			|| (remapping_player_key_down = remapping_other2_player_key_up)
			|| (remapping_player_key_down = remapping_other2_player_key_tongue)
			|| (remapping_player_key_down = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key_down = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key_down = remapping_other2_player_key2_dive)
			|| (remapping_player_key_down = remapping_other2_player_key2_jump)
			|| (remapping_player_key_down = remapping_other2_player_key2_crouch)
			|| (remapping_player_key_down = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key_down = remapping_other2_player_key2_run)
			|| (remapping_player_key_down = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key_down = remapping_other2_player_key2_left)
			|| (remapping_player_key_down = remapping_other2_player_key2_right)
			|| (remapping_player_key_down = remapping_other2_player_key2_down)
			|| (remapping_player_key_down = remapping_other2_player_key2_up)
			|| (remapping_player_key_down = remapping_other2_player_key2_tongue)
			|| (remapping_player_key_down = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key_down = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key_down = remapping_other3_player_key_dive)
			|| (remapping_player_key_down = remapping_other3_player_key_jump)
			|| (remapping_player_key_down = remapping_other3_player_key_crouch)
			|| (remapping_player_key_down = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key_down = remapping_other3_player_key_run)
			|| (remapping_player_key_down = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key_down = remapping_other3_player_key_left)
			|| (remapping_player_key_down = remapping_other3_player_key_right)
			|| (remapping_player_key_down = remapping_other3_player_key_down)
			|| (remapping_player_key_down = remapping_other3_player_key_up)
			|| (remapping_player_key_down = remapping_other3_player_key_tongue)
			|| (remapping_player_key_down = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key_down = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key_down = remapping_other3_player_key2_dive)
			|| (remapping_player_key_down = remapping_other3_player_key2_jump)
			|| (remapping_player_key_down = remapping_other3_player_key2_crouch)
			|| (remapping_player_key_down = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key_down = remapping_other3_player_key2_run)
			|| (remapping_player_key_down = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key_down = remapping_other3_player_key2_left)
			|| (remapping_player_key_down = remapping_other3_player_key2_right)
			|| (remapping_player_key_down = remapping_other3_player_key2_down)
			|| (remapping_player_key_down = remapping_other3_player_key2_up)
			|| (remapping_player_key_down = remapping_other3_player_key2_tongue)
			|| (remapping_player_key_down = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key_down = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key_down > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_down + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_down + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Down Conflict END */

			#region /* Up Conflict */
			if (remapping_player_key_up = remapping_player_key_dive)
			|| (remapping_player_key_up = remapping_player_key_jump)
			|| (remapping_player_key_up = remapping_player_key_crouch)
			|| (remapping_player_key_up = remapping_player_key_crouch_toggle)
			|| (remapping_player_key_up = remapping_player_key_run)
			|| (remapping_player_key_up = remapping_player_key_run_toggle)
			|| (remapping_player_key_up = remapping_player_key_left)
			|| (remapping_player_key_up = remapping_player_key_right)
			|| (remapping_player_key_up = remapping_player_key_down)
			|| (remapping_player_key_up = remapping_player_key_tongue)
			|| (remapping_player_key_up = remapping_player_key_zoom_in)
			|| (remapping_player_key_up = remapping_player_key_zoom_out)

			|| (remapping_player_key_up = remapping_player_key2_dive)
			|| (remapping_player_key_up = remapping_player_key2_jump)
			|| (remapping_player_key_up = remapping_player_key2_crouch)
			|| (remapping_player_key_up = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key_up = remapping_player_key2_run)
			|| (remapping_player_key_up = remapping_player_key2_run_toggle)
			|| (remapping_player_key_up = remapping_player_key2_left)
			|| (remapping_player_key_up = remapping_player_key2_right)
			|| (remapping_player_key_up = remapping_player_key2_down)
			|| (remapping_player_key_up = remapping_player_key2_up)
			|| (remapping_player_key_up = remapping_player_key2_tongue)
			|| (remapping_player_key_up = remapping_player_key2_zoom_in)
			|| (remapping_player_key_up = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key_up > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_up + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_up + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key_up = remapping_other1_player_key_dive)
			|| (remapping_player_key_up = remapping_other1_player_key_jump)
			|| (remapping_player_key_up = remapping_other1_player_key_crouch)
			|| (remapping_player_key_up = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key_up = remapping_other1_player_key_run)
			|| (remapping_player_key_up = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key_up = remapping_other1_player_key_left)
			|| (remapping_player_key_up = remapping_other1_player_key_right)
			|| (remapping_player_key_up = remapping_other1_player_key_down)
			|| (remapping_player_key_up = remapping_other1_player_key_up)
			|| (remapping_player_key_up = remapping_other1_player_key_tongue)
			|| (remapping_player_key_up = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key_up = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key_up = remapping_other1_player_key2_dive)
			|| (remapping_player_key_up = remapping_other1_player_key2_jump)
			|| (remapping_player_key_up = remapping_other1_player_key2_crouch)
			|| (remapping_player_key_up = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key_up = remapping_other1_player_key2_run)
			|| (remapping_player_key_up = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key_up = remapping_other1_player_key2_left)
			|| (remapping_player_key_up = remapping_other1_player_key2_right)
			|| (remapping_player_key_up = remapping_other1_player_key2_down)
			|| (remapping_player_key_up = remapping_other1_player_key2_up)
			|| (remapping_player_key_up = remapping_other1_player_key2_tongue)
			|| (remapping_player_key_up = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key_up = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key_up = remapping_other2_player_key_dive)
			|| (remapping_player_key_up = remapping_other2_player_key_jump)
			|| (remapping_player_key_up = remapping_other2_player_key_crouch)
			|| (remapping_player_key_up = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key_up = remapping_other2_player_key_run)
			|| (remapping_player_key_up = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key_up = remapping_other2_player_key_left)
			|| (remapping_player_key_up = remapping_other2_player_key_right)
			|| (remapping_player_key_up = remapping_other2_player_key_down)
			|| (remapping_player_key_up = remapping_other2_player_key_up)
			|| (remapping_player_key_up = remapping_other2_player_key_tongue)
			|| (remapping_player_key_up = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key_up = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key_up = remapping_other2_player_key2_dive)
			|| (remapping_player_key_up = remapping_other2_player_key2_jump)
			|| (remapping_player_key_up = remapping_other2_player_key2_crouch)
			|| (remapping_player_key_up = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key_up = remapping_other2_player_key2_run)
			|| (remapping_player_key_up = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key_up = remapping_other2_player_key2_left)
			|| (remapping_player_key_up = remapping_other2_player_key2_right)
			|| (remapping_player_key_up = remapping_other2_player_key2_down)
			|| (remapping_player_key_up = remapping_other2_player_key2_up)
			|| (remapping_player_key_up = remapping_other2_player_key2_tongue)
			|| (remapping_player_key_up = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key_up = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key_up = remapping_other3_player_key_dive)
			|| (remapping_player_key_up = remapping_other3_player_key_jump)
			|| (remapping_player_key_up = remapping_other3_player_key_crouch)
			|| (remapping_player_key_up = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key_up = remapping_other3_player_key_run)
			|| (remapping_player_key_up = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key_up = remapping_other3_player_key_left)
			|| (remapping_player_key_up = remapping_other3_player_key_right)
			|| (remapping_player_key_up = remapping_other3_player_key_down)
			|| (remapping_player_key_up = remapping_other3_player_key_up)
			|| (remapping_player_key_up = remapping_other3_player_key_tongue)
			|| (remapping_player_key_up = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key_up = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key_up = remapping_other3_player_key2_dive)
			|| (remapping_player_key_up = remapping_other3_player_key2_jump)
			|| (remapping_player_key_up = remapping_other3_player_key2_crouch)
			|| (remapping_player_key_up = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key_up = remapping_other3_player_key2_run)
			|| (remapping_player_key_up = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key_up = remapping_other3_player_key2_left)
			|| (remapping_player_key_up = remapping_other3_player_key2_right)
			|| (remapping_player_key_up = remapping_other3_player_key2_down)
			|| (remapping_player_key_up = remapping_other3_player_key2_up)
			|| (remapping_player_key_up = remapping_other3_player_key2_tongue)
			|| (remapping_player_key_up = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key_up = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key_up > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_up + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_up + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Up Conflict END */

			#region /* Tongue Conflict */
			if (remapping_player_key_tongue = remapping_player_key_dive)
			|| (remapping_player_key_tongue = remapping_player_key_jump)
			|| (remapping_player_key_tongue = remapping_player_key_crouch)
			|| (remapping_player_key_tongue = remapping_player_key_crouch_toggle)
			|| (remapping_player_key_tongue = remapping_player_key_run)
			|| (remapping_player_key_tongue = remapping_player_key_run_toggle)
			|| (remapping_player_key_tongue = remapping_player_key_left)
			|| (remapping_player_key_tongue = remapping_player_key_right)
			|| (remapping_player_key_tongue = remapping_player_key_down)
			|| (remapping_player_key_tongue = remapping_player_key_up)
			|| (remapping_player_key_tongue = remapping_player_key_zoom_in)
			|| (remapping_player_key_tongue = remapping_player_key_zoom_out)

			|| (remapping_player_key_tongue = remapping_player_key2_dive)
			|| (remapping_player_key_tongue = remapping_player_key2_jump)
			|| (remapping_player_key_tongue = remapping_player_key2_crouch)
			|| (remapping_player_key_tongue = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key_tongue = remapping_player_key2_run)
			|| (remapping_player_key_tongue = remapping_player_key2_run_toggle)
			|| (remapping_player_key_tongue = remapping_player_key2_left)
			|| (remapping_player_key_tongue = remapping_player_key2_right)
			|| (remapping_player_key_tongue = remapping_player_key2_down)
			|| (remapping_player_key_tongue = remapping_player_key2_up)
			|| (remapping_player_key_tongue = remapping_player_key2_tongue)
			|| (remapping_player_key_tongue = remapping_player_key2_zoom_in)
			|| (remapping_player_key_tongue = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key_tongue > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_tongue + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_tongue + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key_tongue = remapping_other1_player_key_dive)
			|| (remapping_player_key_tongue = remapping_other1_player_key_jump)
			|| (remapping_player_key_tongue = remapping_other1_player_key_crouch)
			|| (remapping_player_key_tongue = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key_tongue = remapping_other1_player_key_run)
			|| (remapping_player_key_tongue = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key_tongue = remapping_other1_player_key_left)
			|| (remapping_player_key_tongue = remapping_other1_player_key_right)
			|| (remapping_player_key_tongue = remapping_other1_player_key_down)
			|| (remapping_player_key_tongue = remapping_other1_player_key_up)
			|| (remapping_player_key_tongue = remapping_other1_player_key_tongue)
			|| (remapping_player_key_tongue = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key_tongue = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key_tongue = remapping_other1_player_key2_dive)
			|| (remapping_player_key_tongue = remapping_other1_player_key2_jump)
			|| (remapping_player_key_tongue = remapping_other1_player_key2_crouch)
			|| (remapping_player_key_tongue = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key_tongue = remapping_other1_player_key2_run)
			|| (remapping_player_key_tongue = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key_tongue = remapping_other1_player_key2_left)
			|| (remapping_player_key_tongue = remapping_other1_player_key2_right)
			|| (remapping_player_key_tongue = remapping_other1_player_key2_down)
			|| (remapping_player_key_tongue = remapping_other1_player_key2_up)
			|| (remapping_player_key_tongue = remapping_other1_player_key2_tongue)
			|| (remapping_player_key_tongue = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key_tongue = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key_tongue = remapping_other2_player_key_dive)
			|| (remapping_player_key_tongue = remapping_other2_player_key_jump)
			|| (remapping_player_key_tongue = remapping_other2_player_key_crouch)
			|| (remapping_player_key_tongue = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key_tongue = remapping_other2_player_key_run)
			|| (remapping_player_key_tongue = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key_tongue = remapping_other2_player_key_left)
			|| (remapping_player_key_tongue = remapping_other2_player_key_right)
			|| (remapping_player_key_tongue = remapping_other2_player_key_down)
			|| (remapping_player_key_tongue = remapping_other2_player_key_up)
			|| (remapping_player_key_tongue = remapping_other2_player_key_tongue)
			|| (remapping_player_key_tongue = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key_tongue = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key_tongue = remapping_other2_player_key2_dive)
			|| (remapping_player_key_tongue = remapping_other2_player_key2_jump)
			|| (remapping_player_key_tongue = remapping_other2_player_key2_crouch)
			|| (remapping_player_key_tongue = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key_tongue = remapping_other2_player_key2_run)
			|| (remapping_player_key_tongue = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key_tongue = remapping_other2_player_key2_left)
			|| (remapping_player_key_tongue = remapping_other2_player_key2_right)
			|| (remapping_player_key_tongue = remapping_other2_player_key2_down)
			|| (remapping_player_key_tongue = remapping_other2_player_key2_up)
			|| (remapping_player_key_tongue = remapping_other2_player_key2_tongue)
			|| (remapping_player_key_tongue = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key_tongue = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key_tongue = remapping_other3_player_key_dive)
			|| (remapping_player_key_tongue = remapping_other3_player_key_jump)
			|| (remapping_player_key_tongue = remapping_other3_player_key_crouch)
			|| (remapping_player_key_tongue = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key_tongue = remapping_other3_player_key_run)
			|| (remapping_player_key_tongue = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key_tongue = remapping_other3_player_key_left)
			|| (remapping_player_key_tongue = remapping_other3_player_key_right)
			|| (remapping_player_key_tongue = remapping_other3_player_key_down)
			|| (remapping_player_key_tongue = remapping_other3_player_key_up)
			|| (remapping_player_key_tongue = remapping_other3_player_key_tongue)
			|| (remapping_player_key_tongue = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key_tongue = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key_tongue = remapping_other3_player_key2_dive)
			|| (remapping_player_key_tongue = remapping_other3_player_key2_jump)
			|| (remapping_player_key_tongue = remapping_other3_player_key2_crouch)
			|| (remapping_player_key_tongue = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key_tongue = remapping_other3_player_key2_run)
			|| (remapping_player_key_tongue = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key_tongue = remapping_other3_player_key2_left)
			|| (remapping_player_key_tongue = remapping_other3_player_key2_right)
			|| (remapping_player_key_tongue = remapping_other3_player_key2_down)
			|| (remapping_player_key_tongue = remapping_other3_player_key2_up)
			|| (remapping_player_key_tongue = remapping_other3_player_key2_tongue)
			|| (remapping_player_key_tongue = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key_tongue = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key_tongue > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_tongue + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_tongue + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Tongue Conflict END */

			#region /* Zoom In Conflict */
			if (remapping_player_key_zoom_in = remapping_player_key_dive)
			|| (remapping_player_key_zoom_in = remapping_player_key_jump)
			|| (remapping_player_key_zoom_in = remapping_player_key_crouch)
			|| (remapping_player_key_zoom_in = remapping_player_key_crouch_toggle)
			|| (remapping_player_key_zoom_in = remapping_player_key_run)
			|| (remapping_player_key_zoom_in = remapping_player_key_run_toggle)
			|| (remapping_player_key_zoom_in = remapping_player_key_left)
			|| (remapping_player_key_zoom_in = remapping_player_key_right)
			|| (remapping_player_key_zoom_in = remapping_player_key_down)
			|| (remapping_player_key_zoom_in = remapping_player_key_up)
			|| (remapping_player_key_zoom_in = remapping_player_key_tongue)
			|| (remapping_player_key_zoom_in = remapping_player_key_zoom_out)

			|| (remapping_player_key_zoom_in = remapping_player_key2_dive)
			|| (remapping_player_key_zoom_in = remapping_player_key2_jump)
			|| (remapping_player_key_zoom_in = remapping_player_key2_crouch)
			|| (remapping_player_key_zoom_in = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key_zoom_in = remapping_player_key2_run)
			|| (remapping_player_key_zoom_in = remapping_player_key2_run_toggle)
			|| (remapping_player_key_zoom_in = remapping_player_key2_left)
			|| (remapping_player_key_zoom_in = remapping_player_key2_right)
			|| (remapping_player_key_zoom_in = remapping_player_key2_down)
			|| (remapping_player_key_zoom_in = remapping_player_key2_up)
			|| (remapping_player_key_zoom_in = remapping_player_key2_tongue)
			|| (remapping_player_key_zoom_in = remapping_player_key2_zoom_in)
			|| (remapping_player_key_zoom_in = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key_zoom_in > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_zoom_in + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_zoom_in + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key_zoom_in = remapping_other1_player_key_dive)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key_jump)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key_crouch)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key_run)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key_left)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key_right)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key_down)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key_up)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key_tongue)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key_zoom_in = remapping_other1_player_key2_dive)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key2_jump)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key2_crouch)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key2_run)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key2_left)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key2_right)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key2_down)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key2_up)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key2_tongue)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key_zoom_in = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key_zoom_in = remapping_other2_player_key_dive)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key_jump)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key_crouch)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key_run)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key_left)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key_right)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key_down)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key_up)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key_tongue)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key_zoom_in = remapping_other2_player_key2_dive)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key2_jump)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key2_crouch)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key2_run)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key2_left)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key2_right)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key2_down)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key2_up)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key2_tongue)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key_zoom_in = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key_zoom_in = remapping_other3_player_key_dive)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key_jump)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key_crouch)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key_run)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key_left)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key_right)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key_down)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key_up)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key_tongue)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key_zoom_in = remapping_other3_player_key2_dive)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key2_jump)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key2_crouch)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key2_run)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key2_left)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key2_right)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key2_down)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key2_up)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key2_tongue)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key_zoom_in = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key_zoom_in > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_zoom_in + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_zoom_in + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Zoom In Conflict END */

			#region /* Zoom Out Conflict */
			if (remapping_player_key_zoom_out = remapping_player_key_dive)
			|| (remapping_player_key_zoom_out = remapping_player_key_jump)
			|| (remapping_player_key_zoom_out = remapping_player_key_crouch)
			|| (remapping_player_key_zoom_out = remapping_player_key_crouch_toggle)
			|| (remapping_player_key_zoom_out = remapping_player_key_run)
			|| (remapping_player_key_zoom_out = remapping_player_key_run_toggle)
			|| (remapping_player_key_zoom_out = remapping_player_key_left)
			|| (remapping_player_key_zoom_out = remapping_player_key_right)
			|| (remapping_player_key_zoom_out = remapping_player_key_down)
			|| (remapping_player_key_zoom_out = remapping_player_key_up)
			|| (remapping_player_key_zoom_out = remapping_player_key_tongue)
			|| (remapping_player_key_zoom_out = remapping_player_key_zoom_in)

			|| (remapping_player_key_zoom_out = remapping_player_key2_dive)
			|| (remapping_player_key_zoom_out = remapping_player_key2_jump)
			|| (remapping_player_key_zoom_out = remapping_player_key2_crouch)
			|| (remapping_player_key_zoom_out = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key_zoom_out = remapping_player_key2_run)
			|| (remapping_player_key_zoom_out = remapping_player_key2_run_toggle)
			|| (remapping_player_key_zoom_out = remapping_player_key2_left)
			|| (remapping_player_key_zoom_out = remapping_player_key2_right)
			|| (remapping_player_key_zoom_out = remapping_player_key2_down)
			|| (remapping_player_key_zoom_out = remapping_player_key2_up)
			|| (remapping_player_key_zoom_out = remapping_player_key2_tongue)
			|| (remapping_player_key_zoom_out = remapping_player_key2_zoom_in)
			|| (remapping_player_key_zoom_out = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key_zoom_out > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_zoom_out + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_zoom_out + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key_zoom_out = remapping_other1_player_key_dive)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key_jump)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key_crouch)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key_run)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key_left)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key_right)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key_down)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key_up)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key_tongue)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key_zoom_out = remapping_other1_player_key2_dive)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key2_jump)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key2_crouch)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key2_run)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key2_left)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key2_right)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key2_down)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key2_up)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key2_tongue)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key_zoom_out = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key_zoom_out = remapping_other2_player_key_dive)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key_jump)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key_crouch)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key_run)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key_left)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key_right)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key_down)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key_up)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key_tongue)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key_zoom_out = remapping_other2_player_key2_dive)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key2_jump)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key2_crouch)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key2_run)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key2_left)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key2_right)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key2_down)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key2_up)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key2_tongue)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key_zoom_out = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key_zoom_out = remapping_other3_player_key_dive)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key_jump)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key_crouch)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key_run)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key_left)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key_right)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key_down)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key_up)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key_tongue)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key_zoom_out = remapping_other3_player_key2_dive)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key2_jump)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key2_crouch)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key2_run)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key2_left)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key2_right)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key2_down)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key2_up)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key2_tongue)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key_zoom_out = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key_zoom_out > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key1_x - 34, menu_y_remap_key_zoom_out + menu_y_offset - 34, key1_x + 33, menu_y_remap_key_zoom_out + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Zoom Out Conflict END */

			#endregion /* Key 1 Conflicts END */

			#region /* Key 2 Conflicts */

			#region /* Dive 2 Conflict */
			if (remapping_player_key2_dive = remapping_player_key_dive)
			|| (remapping_player_key2_dive = remapping_player_key_jump)
			|| (remapping_player_key2_dive = remapping_player_key_crouch)
			|| (remapping_player_key2_dive = remapping_player_key_crouch_toggle)
			|| (remapping_player_key2_dive = remapping_player_key_run)
			|| (remapping_player_key2_dive = remapping_player_key_run_toggle)
			|| (remapping_player_key2_dive = remapping_player_key_left)
			|| (remapping_player_key2_dive = remapping_player_key_right)
			|| (remapping_player_key2_dive = remapping_player_key_down)
			|| (remapping_player_key2_dive = remapping_player_key_up)
			|| (remapping_player_key2_dive = remapping_player_key_tongue)
			|| (remapping_player_key2_dive = remapping_player_key_zoom_in)
			|| (remapping_player_key2_dive = remapping_player_key_zoom_out)

			|| (remapping_player_key2_dive = remapping_player_key2_jump)
			|| (remapping_player_key2_dive = remapping_player_key2_crouch)
			|| (remapping_player_key2_dive = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key2_dive = remapping_player_key2_run)
			|| (remapping_player_key2_dive = remapping_player_key2_run_toggle)
			|| (remapping_player_key2_dive = remapping_player_key2_left)
			|| (remapping_player_key2_dive = remapping_player_key2_right)
			|| (remapping_player_key2_dive = remapping_player_key2_down)
			|| (remapping_player_key2_dive = remapping_player_key2_up)
			|| (remapping_player_key2_dive = remapping_player_key2_tongue)
			|| (remapping_player_key2_dive = remapping_player_key2_zoom_in)
			|| (remapping_player_key2_dive = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key2_dive > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_dive + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_dive + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key2_dive = remapping_other1_player_key_dive)
			|| (remapping_player_key2_dive = remapping_other1_player_key_jump)
			|| (remapping_player_key2_dive = remapping_other1_player_key_crouch)
			|| (remapping_player_key2_dive = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key2_dive = remapping_other1_player_key_run)
			|| (remapping_player_key2_dive = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key2_dive = remapping_other1_player_key_left)
			|| (remapping_player_key2_dive = remapping_other1_player_key_right)
			|| (remapping_player_key2_dive = remapping_other1_player_key_down)
			|| (remapping_player_key2_dive = remapping_other1_player_key_up)
			|| (remapping_player_key2_dive = remapping_other1_player_key_tongue)
			|| (remapping_player_key2_dive = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key2_dive = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key2_dive = remapping_other1_player_key2_dive)
			|| (remapping_player_key2_dive = remapping_other1_player_key2_jump)
			|| (remapping_player_key2_dive = remapping_other1_player_key2_crouch)
			|| (remapping_player_key2_dive = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key2_dive = remapping_other1_player_key2_run)
			|| (remapping_player_key2_dive = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key2_dive = remapping_other1_player_key2_left)
			|| (remapping_player_key2_dive = remapping_other1_player_key2_right)
			|| (remapping_player_key2_dive = remapping_other1_player_key2_down)
			|| (remapping_player_key2_dive = remapping_other1_player_key2_up)
			|| (remapping_player_key2_dive = remapping_other1_player_key2_tongue)
			|| (remapping_player_key2_dive = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key2_dive = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key2_dive = remapping_other2_player_key_dive)
			|| (remapping_player_key2_dive = remapping_other2_player_key_jump)
			|| (remapping_player_key2_dive = remapping_other2_player_key_crouch)
			|| (remapping_player_key2_dive = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key2_dive = remapping_other2_player_key_run)
			|| (remapping_player_key2_dive = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key2_dive = remapping_other2_player_key_left)
			|| (remapping_player_key2_dive = remapping_other2_player_key_right)
			|| (remapping_player_key2_dive = remapping_other2_player_key_down)
			|| (remapping_player_key2_dive = remapping_other2_player_key_up)
			|| (remapping_player_key2_dive = remapping_other2_player_key_tongue)
			|| (remapping_player_key2_dive = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key2_dive = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key2_dive = remapping_other2_player_key2_dive)
			|| (remapping_player_key2_dive = remapping_other2_player_key2_jump)
			|| (remapping_player_key2_dive = remapping_other2_player_key2_crouch)
			|| (remapping_player_key2_dive = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key2_dive = remapping_other2_player_key2_run)
			|| (remapping_player_key2_dive = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key2_dive = remapping_other2_player_key2_left)
			|| (remapping_player_key2_dive = remapping_other2_player_key2_right)
			|| (remapping_player_key2_dive = remapping_other2_player_key2_down)
			|| (remapping_player_key2_dive = remapping_other2_player_key2_up)
			|| (remapping_player_key2_dive = remapping_other2_player_key2_tongue)
			|| (remapping_player_key2_dive = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key2_dive = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key2_dive = remapping_other3_player_key_dive)
			|| (remapping_player_key2_dive = remapping_other3_player_key_jump)
			|| (remapping_player_key2_dive = remapping_other3_player_key_crouch)
			|| (remapping_player_key2_dive = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key2_dive = remapping_other3_player_key_run)
			|| (remapping_player_key2_dive = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key2_dive = remapping_other3_player_key_left)
			|| (remapping_player_key2_dive = remapping_other3_player_key_right)
			|| (remapping_player_key2_dive = remapping_other3_player_key_down)
			|| (remapping_player_key2_dive = remapping_other3_player_key_up)
			|| (remapping_player_key2_dive = remapping_other3_player_key_tongue)
			|| (remapping_player_key2_dive = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key2_dive = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key2_dive = remapping_other3_player_key2_dive)
			|| (remapping_player_key2_dive = remapping_other3_player_key2_jump)
			|| (remapping_player_key2_dive = remapping_other3_player_key2_crouch)
			|| (remapping_player_key2_dive = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key2_dive = remapping_other3_player_key2_run)
			|| (remapping_player_key2_dive = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key2_dive = remapping_other3_player_key2_left)
			|| (remapping_player_key2_dive = remapping_other3_player_key2_right)
			|| (remapping_player_key2_dive = remapping_other3_player_key2_down)
			|| (remapping_player_key2_dive = remapping_other3_player_key2_up)
			|| (remapping_player_key2_dive = remapping_other3_player_key2_tongue)
			|| (remapping_player_key2_dive = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key2_dive = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key2_dive > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_dive + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_dive + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Dive 2 Conflict END */

			#region /* Jump 2 Conflict */
			if (remapping_player_key2_jump = remapping_player_key_dive)
			|| (remapping_player_key2_jump = remapping_player_key_jump)
			|| (remapping_player_key2_jump = remapping_player_key_crouch)
			|| (remapping_player_key2_jump = remapping_player_key_crouch_toggle)
			|| (remapping_player_key2_jump = remapping_player_key_run)
			|| (remapping_player_key2_jump = remapping_player_key_run_toggle)
			|| (remapping_player_key2_jump = remapping_player_key_left)
			|| (remapping_player_key2_jump = remapping_player_key_right)
			|| (remapping_player_key2_jump = remapping_player_key_down)
			|| (remapping_player_key2_jump = remapping_player_key_up)
			|| (remapping_player_key2_jump = remapping_player_key_tongue)
			|| (remapping_player_key2_jump = remapping_player_key_zoom_in)
			|| (remapping_player_key2_jump = remapping_player_key_zoom_out)

			|| (remapping_player_key2_jump = remapping_player_key2_dive)
			|| (remapping_player_key2_jump = remapping_player_key2_crouch)
			|| (remapping_player_key2_jump = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key2_jump = remapping_player_key2_run)
			|| (remapping_player_key2_jump = remapping_player_key2_run_toggle)
			|| (remapping_player_key2_jump = remapping_player_key2_left)
			|| (remapping_player_key2_jump = remapping_player_key2_right)
			|| (remapping_player_key2_jump = remapping_player_key2_down)
			|| (remapping_player_key2_jump = remapping_player_key2_up)
			|| (remapping_player_key2_jump = remapping_player_key2_tongue)
			|| (remapping_player_key2_jump = remapping_player_key2_zoom_in)
			|| (remapping_player_key2_jump = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key2_jump > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_jump + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_jump + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key2_jump = remapping_other1_player_key_dive)
			|| (remapping_player_key2_jump = remapping_other1_player_key_jump)
			|| (remapping_player_key2_jump = remapping_other1_player_key_crouch)
			|| (remapping_player_key2_jump = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key2_jump = remapping_other1_player_key_run)
			|| (remapping_player_key2_jump = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key2_jump = remapping_other1_player_key_left)
			|| (remapping_player_key2_jump = remapping_other1_player_key_right)
			|| (remapping_player_key2_jump = remapping_other1_player_key_down)
			|| (remapping_player_key2_jump = remapping_other1_player_key_up)
			|| (remapping_player_key2_jump = remapping_other1_player_key_tongue)
			|| (remapping_player_key2_jump = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key2_jump = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key2_jump = remapping_other1_player_key2_dive)
			|| (remapping_player_key2_jump = remapping_other1_player_key2_jump)
			|| (remapping_player_key2_jump = remapping_other1_player_key2_crouch)
			|| (remapping_player_key2_jump = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key2_jump = remapping_other1_player_key2_run)
			|| (remapping_player_key2_jump = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key2_jump = remapping_other1_player_key2_left)
			|| (remapping_player_key2_jump = remapping_other1_player_key2_right)
			|| (remapping_player_key2_jump = remapping_other1_player_key2_down)
			|| (remapping_player_key2_jump = remapping_other1_player_key2_up)
			|| (remapping_player_key2_jump = remapping_other1_player_key2_tongue)
			|| (remapping_player_key2_jump = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key2_jump = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key2_jump = remapping_other2_player_key_dive)
			|| (remapping_player_key2_jump = remapping_other2_player_key_jump)
			|| (remapping_player_key2_jump = remapping_other2_player_key_crouch)
			|| (remapping_player_key2_jump = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key2_jump = remapping_other2_player_key_run)
			|| (remapping_player_key2_jump = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key2_jump = remapping_other2_player_key_left)
			|| (remapping_player_key2_jump = remapping_other2_player_key_right)
			|| (remapping_player_key2_jump = remapping_other2_player_key_down)
			|| (remapping_player_key2_jump = remapping_other2_player_key_up)
			|| (remapping_player_key2_jump = remapping_other2_player_key_tongue)
			|| (remapping_player_key2_jump = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key2_jump = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key2_jump = remapping_other2_player_key2_dive)
			|| (remapping_player_key2_jump = remapping_other2_player_key2_jump)
			|| (remapping_player_key2_jump = remapping_other2_player_key2_crouch)
			|| (remapping_player_key2_jump = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key2_jump = remapping_other2_player_key2_run)
			|| (remapping_player_key2_jump = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key2_jump = remapping_other2_player_key2_left)
			|| (remapping_player_key2_jump = remapping_other2_player_key2_right)
			|| (remapping_player_key2_jump = remapping_other2_player_key2_down)
			|| (remapping_player_key2_jump = remapping_other2_player_key2_up)
			|| (remapping_player_key2_jump = remapping_other2_player_key2_tongue)
			|| (remapping_player_key2_jump = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key2_jump = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key2_jump = remapping_other3_player_key_dive)
			|| (remapping_player_key2_jump = remapping_other3_player_key_jump)
			|| (remapping_player_key2_jump = remapping_other3_player_key_crouch)
			|| (remapping_player_key2_jump = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key2_jump = remapping_other3_player_key_run)
			|| (remapping_player_key2_jump = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key2_jump = remapping_other3_player_key_left)
			|| (remapping_player_key2_jump = remapping_other3_player_key_right)
			|| (remapping_player_key2_jump = remapping_other3_player_key_down)
			|| (remapping_player_key2_jump = remapping_other3_player_key_up)
			|| (remapping_player_key2_jump = remapping_other3_player_key_tongue)
			|| (remapping_player_key2_jump = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key2_jump = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key2_jump = remapping_other3_player_key2_dive)
			|| (remapping_player_key2_jump = remapping_other3_player_key2_jump)
			|| (remapping_player_key2_jump = remapping_other3_player_key2_crouch)
			|| (remapping_player_key2_jump = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key2_jump = remapping_other3_player_key2_run)
			|| (remapping_player_key2_jump = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key2_jump = remapping_other3_player_key2_left)
			|| (remapping_player_key2_jump = remapping_other3_player_key2_right)
			|| (remapping_player_key2_jump = remapping_other3_player_key2_down)
			|| (remapping_player_key2_jump = remapping_other3_player_key2_up)
			|| (remapping_player_key2_jump = remapping_other3_player_key2_tongue)
			|| (remapping_player_key2_jump = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key2_jump = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key2_jump > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_jump + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_jump + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Jump 2 Conflict END */

			#region /* Crouch 2 Conflict */
			if (remapping_player_key2_crouch = remapping_player_key_dive)
			|| (remapping_player_key2_crouch = remapping_player_key_jump)
			|| (remapping_player_key2_crouch = remapping_player_key_crouch)
			|| (remapping_player_key2_crouch = remapping_player_key_crouch_toggle)
			|| (remapping_player_key2_crouch = remapping_player_key_run)
			|| (remapping_player_key2_crouch = remapping_player_key_run_toggle)
			|| (remapping_player_key2_crouch = remapping_player_key_left)
			|| (remapping_player_key2_crouch = remapping_player_key_right)
			|| (remapping_player_key2_crouch = remapping_player_key_down)
			|| (remapping_player_key2_crouch = remapping_player_key_up)
			|| (remapping_player_key2_crouch = remapping_player_key_tongue)
			|| (remapping_player_key2_crouch = remapping_player_key_zoom_in)
			|| (remapping_player_key2_crouch = remapping_player_key_zoom_out)

			|| (remapping_player_key2_crouch = remapping_player_key2_dive)
			|| (remapping_player_key2_crouch = remapping_player_key2_jump)
			|| (remapping_player_key2_crouch = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key2_crouch = remapping_player_key2_run)
			|| (remapping_player_key2_crouch = remapping_player_key2_run_toggle)
			|| (remapping_player_key2_crouch = remapping_player_key2_left)
			|| (remapping_player_key2_crouch = remapping_player_key2_right)
			|| (remapping_player_key2_crouch = remapping_player_key2_down)
			|| (remapping_player_key2_crouch = remapping_player_key2_up)
			|| (remapping_player_key2_crouch = remapping_player_key2_tongue)
			|| (remapping_player_key2_crouch = remapping_player_key2_zoom_in)
			|| (remapping_player_key2_crouch = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key2_crouch > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_crouch + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_crouch + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key2_crouch = remapping_other1_player_key_dive)
			|| (remapping_player_key2_crouch = remapping_other1_player_key_jump)
			|| (remapping_player_key2_crouch = remapping_other1_player_key_crouch)
			|| (remapping_player_key2_crouch = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key2_crouch = remapping_other1_player_key_run)
			|| (remapping_player_key2_crouch = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key2_crouch = remapping_other1_player_key_left)
			|| (remapping_player_key2_crouch = remapping_other1_player_key_right)
			|| (remapping_player_key2_crouch = remapping_other1_player_key_down)
			|| (remapping_player_key2_crouch = remapping_other1_player_key_up)
			|| (remapping_player_key2_crouch = remapping_other1_player_key_tongue)
			|| (remapping_player_key2_crouch = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key2_crouch = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key2_crouch = remapping_other1_player_key2_dive)
			|| (remapping_player_key2_crouch = remapping_other1_player_key2_jump)
			|| (remapping_player_key2_crouch = remapping_other1_player_key2_crouch)
			|| (remapping_player_key2_crouch = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key2_crouch = remapping_other1_player_key2_run)
			|| (remapping_player_key2_crouch = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key2_crouch = remapping_other1_player_key2_left)
			|| (remapping_player_key2_crouch = remapping_other1_player_key2_right)
			|| (remapping_player_key2_crouch = remapping_other1_player_key2_down)
			|| (remapping_player_key2_crouch = remapping_other1_player_key2_up)
			|| (remapping_player_key2_crouch = remapping_other1_player_key2_tongue)
			|| (remapping_player_key2_crouch = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key2_crouch = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key2_crouch = remapping_other2_player_key_dive)
			|| (remapping_player_key2_crouch = remapping_other2_player_key_jump)
			|| (remapping_player_key2_crouch = remapping_other2_player_key_crouch)
			|| (remapping_player_key2_crouch = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key2_crouch = remapping_other2_player_key_run)
			|| (remapping_player_key2_crouch = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key2_crouch = remapping_other2_player_key_left)
			|| (remapping_player_key2_crouch = remapping_other2_player_key_right)
			|| (remapping_player_key2_crouch = remapping_other2_player_key_down)
			|| (remapping_player_key2_crouch = remapping_other2_player_key_up)
			|| (remapping_player_key2_crouch = remapping_other2_player_key_tongue)
			|| (remapping_player_key2_crouch = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key2_crouch = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key2_crouch = remapping_other2_player_key2_dive)
			|| (remapping_player_key2_crouch = remapping_other2_player_key2_jump)
			|| (remapping_player_key2_crouch = remapping_other2_player_key2_crouch)
			|| (remapping_player_key2_crouch = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key2_crouch = remapping_other2_player_key2_run)
			|| (remapping_player_key2_crouch = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key2_crouch = remapping_other2_player_key2_left)
			|| (remapping_player_key2_crouch = remapping_other2_player_key2_right)
			|| (remapping_player_key2_crouch = remapping_other2_player_key2_down)
			|| (remapping_player_key2_crouch = remapping_other2_player_key2_up)
			|| (remapping_player_key2_crouch = remapping_other2_player_key2_tongue)
			|| (remapping_player_key2_crouch = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key2_crouch = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key2_crouch = remapping_other3_player_key_dive)
			|| (remapping_player_key2_crouch = remapping_other3_player_key_jump)
			|| (remapping_player_key2_crouch = remapping_other3_player_key_crouch)
			|| (remapping_player_key2_crouch = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key2_crouch = remapping_other3_player_key_run)
			|| (remapping_player_key2_crouch = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key2_crouch = remapping_other3_player_key_left)
			|| (remapping_player_key2_crouch = remapping_other3_player_key_right)
			|| (remapping_player_key2_crouch = remapping_other3_player_key_down)
			|| (remapping_player_key2_crouch = remapping_other3_player_key_up)
			|| (remapping_player_key2_crouch = remapping_other3_player_key_tongue)
			|| (remapping_player_key2_crouch = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key2_crouch = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key2_crouch = remapping_other3_player_key2_dive)
			|| (remapping_player_key2_crouch = remapping_other3_player_key2_jump)
			|| (remapping_player_key2_crouch = remapping_other3_player_key2_crouch)
			|| (remapping_player_key2_crouch = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key2_crouch = remapping_other3_player_key2_run)
			|| (remapping_player_key2_crouch = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key2_crouch = remapping_other3_player_key2_left)
			|| (remapping_player_key2_crouch = remapping_other3_player_key2_right)
			|| (remapping_player_key2_crouch = remapping_other3_player_key2_down)
			|| (remapping_player_key2_crouch = remapping_other3_player_key2_up)
			|| (remapping_player_key2_crouch = remapping_other3_player_key2_tongue)
			|| (remapping_player_key2_crouch = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key2_crouch = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key2_crouch > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_crouch + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_crouch + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Crouch 2 Conflict END */

			#region /* Crouch Toggle 2 Conflict */
			if (remapping_player_key2_crouch_toggle = remapping_player_key_dive)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key_jump)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key_crouch)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key_crouch_toggle)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key_run)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key_run_toggle)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key_left)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key_right)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key_down)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key_up)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key_tongue)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key_zoom_in)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key_zoom_out)

			|| (remapping_player_key2_crouch_toggle = remapping_player_key2_dive)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key2_jump)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key2_crouch)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key2_run)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key2_run_toggle)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key2_left)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key2_right)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key2_down)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key2_up)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key2_tongue)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key2_zoom_in)
			|| (remapping_player_key2_crouch_toggle = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key2_crouch_toggle > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_crouch_toggle + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_crouch_toggle + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key2_crouch_toggle = remapping_other1_player_key_dive)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key_jump)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key_crouch)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key_run)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key_left)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key_right)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key_down)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key_up)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key_tongue)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key2_dive)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key2_jump)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key2_crouch)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key2_run)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key2_left)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key2_right)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key2_down)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key2_up)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key2_tongue)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key2_crouch_toggle = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key_dive)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key_jump)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key_crouch)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key_run)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key_left)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key_right)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key_down)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key_up)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key_tongue)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key2_dive)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key2_jump)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key2_crouch)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key2_run)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key2_left)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key2_right)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key2_down)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key2_up)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key2_tongue)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key2_crouch_toggle = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key_dive)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key_jump)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key_crouch)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key_run)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key_left)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key_right)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key_down)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key_up)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key_tongue)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key2_dive)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key2_jump)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key2_crouch)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key2_run)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key2_left)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key2_right)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key2_down)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key2_up)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key2_tongue)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key2_crouch_toggle = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key2_crouch_toggle > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_crouch_toggle + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_crouch_toggle + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Crouch Toggle 2 Conflict END */

			#region /* Run 2 Conflict */
			if (remapping_player_key2_run = remapping_player_key_dive)
			|| (remapping_player_key2_run = remapping_player_key_jump)
			|| (remapping_player_key2_run = remapping_player_key_crouch)
			|| (remapping_player_key2_run = remapping_player_key_crouch_toggle)
			|| (remapping_player_key2_run = remapping_player_key_run)
			|| (remapping_player_key2_run = remapping_player_key_run_toggle)
			|| (remapping_player_key2_run = remapping_player_key_left)
			|| (remapping_player_key2_run = remapping_player_key_right)
			|| (remapping_player_key2_run = remapping_player_key_down)
			|| (remapping_player_key2_run = remapping_player_key_up)
			|| (remapping_player_key2_run = remapping_player_key_tongue)
			|| (remapping_player_key2_run = remapping_player_key_zoom_in)
			|| (remapping_player_key2_run = remapping_player_key_zoom_out)

			|| (remapping_player_key2_run = remapping_player_key2_dive)
			|| (remapping_player_key2_run = remapping_player_key2_jump)
			|| (remapping_player_key2_run = remapping_player_key2_crouch)
			|| (remapping_player_key2_run = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key2_run = remapping_player_key2_run_toggle)
			|| (remapping_player_key2_run = remapping_player_key2_left)
			|| (remapping_player_key2_run = remapping_player_key2_right)
			|| (remapping_player_key2_run = remapping_player_key2_down)
			|| (remapping_player_key2_run = remapping_player_key2_up)
			|| (remapping_player_key2_run = remapping_player_key2_tongue)
			|| (remapping_player_key2_run = remapping_player_key2_zoom_in)
			|| (remapping_player_key2_run = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key2_run > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_run + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_run + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key2_run = remapping_other1_player_key_dive)
			|| (remapping_player_key2_run = remapping_other1_player_key_jump)
			|| (remapping_player_key2_run = remapping_other1_player_key_crouch)
			|| (remapping_player_key2_run = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key2_run = remapping_other1_player_key_run)
			|| (remapping_player_key2_run = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key2_run = remapping_other1_player_key_left)
			|| (remapping_player_key2_run = remapping_other1_player_key_right)
			|| (remapping_player_key2_run = remapping_other1_player_key_down)
			|| (remapping_player_key2_run = remapping_other1_player_key_up)
			|| (remapping_player_key2_run = remapping_other1_player_key_tongue)
			|| (remapping_player_key2_run = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key2_run = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key2_run = remapping_other1_player_key2_dive)
			|| (remapping_player_key2_run = remapping_other1_player_key2_jump)
			|| (remapping_player_key2_run = remapping_other1_player_key2_crouch)
			|| (remapping_player_key2_run = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key2_run = remapping_other1_player_key2_run)
			|| (remapping_player_key2_run = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key2_run = remapping_other1_player_key2_left)
			|| (remapping_player_key2_run = remapping_other1_player_key2_right)
			|| (remapping_player_key2_run = remapping_other1_player_key2_down)
			|| (remapping_player_key2_run = remapping_other1_player_key2_up)
			|| (remapping_player_key2_run = remapping_other1_player_key2_tongue)
			|| (remapping_player_key2_run = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key2_run = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key2_run = remapping_other2_player_key_dive)
			|| (remapping_player_key2_run = remapping_other2_player_key_jump)
			|| (remapping_player_key2_run = remapping_other2_player_key_crouch)
			|| (remapping_player_key2_run = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key2_run = remapping_other2_player_key_run)
			|| (remapping_player_key2_run = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key2_run = remapping_other2_player_key_left)
			|| (remapping_player_key2_run = remapping_other2_player_key_right)
			|| (remapping_player_key2_run = remapping_other2_player_key_down)
			|| (remapping_player_key2_run = remapping_other2_player_key_up)
			|| (remapping_player_key2_run = remapping_other2_player_key_tongue)
			|| (remapping_player_key2_run = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key2_run = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key2_run = remapping_other2_player_key2_dive)
			|| (remapping_player_key2_run = remapping_other2_player_key2_jump)
			|| (remapping_player_key2_run = remapping_other2_player_key2_crouch)
			|| (remapping_player_key2_run = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key2_run = remapping_other2_player_key2_run)
			|| (remapping_player_key2_run = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key2_run = remapping_other2_player_key2_left)
			|| (remapping_player_key2_run = remapping_other2_player_key2_right)
			|| (remapping_player_key2_run = remapping_other2_player_key2_down)
			|| (remapping_player_key2_run = remapping_other2_player_key2_up)
			|| (remapping_player_key2_run = remapping_other2_player_key2_tongue)
			|| (remapping_player_key2_run = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key2_run = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key2_run = remapping_other3_player_key_dive)
			|| (remapping_player_key2_run = remapping_other3_player_key_jump)
			|| (remapping_player_key2_run = remapping_other3_player_key_crouch)
			|| (remapping_player_key2_run = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key2_run = remapping_other3_player_key_run)
			|| (remapping_player_key2_run = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key2_run = remapping_other3_player_key_left)
			|| (remapping_player_key2_run = remapping_other3_player_key_right)
			|| (remapping_player_key2_run = remapping_other3_player_key_down)
			|| (remapping_player_key2_run = remapping_other3_player_key_up)
			|| (remapping_player_key2_run = remapping_other3_player_key_tongue)
			|| (remapping_player_key2_run = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key2_run = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key2_run = remapping_other3_player_key2_dive)
			|| (remapping_player_key2_run = remapping_other3_player_key2_jump)
			|| (remapping_player_key2_run = remapping_other3_player_key2_crouch)
			|| (remapping_player_key2_run = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key2_run = remapping_other3_player_key2_run)
			|| (remapping_player_key2_run = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key2_run = remapping_other3_player_key2_left)
			|| (remapping_player_key2_run = remapping_other3_player_key2_right)
			|| (remapping_player_key2_run = remapping_other3_player_key2_down)
			|| (remapping_player_key2_run = remapping_other3_player_key2_up)
			|| (remapping_player_key2_run = remapping_other3_player_key2_tongue)
			|| (remapping_player_key2_run = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key2_run = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key2_run > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_run + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_run + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Run 2 Conflict END */

			#region /* Run Toggle 2 Conflict */
			if (remapping_player_key2_run_toggle = remapping_player_key_dive)
			|| (remapping_player_key2_run_toggle = remapping_player_key_jump)
			|| (remapping_player_key2_run_toggle = remapping_player_key_crouch)
			|| (remapping_player_key2_run_toggle = remapping_player_key_crouch_toggle)
			|| (remapping_player_key2_run_toggle = remapping_player_key_run)
			|| (remapping_player_key2_run_toggle = remapping_player_key_run_toggle)
			|| (remapping_player_key2_run_toggle = remapping_player_key_left)
			|| (remapping_player_key2_run_toggle = remapping_player_key_right)
			|| (remapping_player_key2_run_toggle = remapping_player_key_down)
			|| (remapping_player_key2_run_toggle = remapping_player_key_up)
			|| (remapping_player_key2_run_toggle = remapping_player_key_tongue)
			|| (remapping_player_key2_run_toggle = remapping_player_key_zoom_in)
			|| (remapping_player_key2_run_toggle = remapping_player_key_zoom_out)

			|| (remapping_player_key2_run_toggle = remapping_player_key2_dive)
			|| (remapping_player_key2_run_toggle = remapping_player_key2_jump)
			|| (remapping_player_key2_run_toggle = remapping_player_key2_crouch)
			|| (remapping_player_key2_run_toggle = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key2_run_toggle = remapping_player_key2_run)
			|| (remapping_player_key2_run_toggle = remapping_player_key2_left)
			|| (remapping_player_key2_run_toggle = remapping_player_key2_right)
			|| (remapping_player_key2_run_toggle = remapping_player_key2_down)
			|| (remapping_player_key2_run_toggle = remapping_player_key2_up)
			|| (remapping_player_key2_run_toggle = remapping_player_key2_tongue)
			|| (remapping_player_key2_run_toggle = remapping_player_key2_zoom_in)
			|| (remapping_player_key2_run_toggle = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key2_run_toggle > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_run_toggle + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_run + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key2_run_toggle = remapping_other1_player_key_dive)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key_jump)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key_crouch)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key_run)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key_left)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key_right)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key_down)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key_up)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key_tongue)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key2_run_toggle = remapping_other1_player_key2_dive)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key2_jump)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key2_crouch)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key2_run)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key2_left)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key2_right)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key2_down)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key2_up)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key2_tongue)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key2_run_toggle = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key2_run_toggle = remapping_other2_player_key_dive)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key_jump)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key_crouch)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key_run)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key_left)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key_right)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key_down)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key_up)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key_tongue)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key2_run_toggle = remapping_other2_player_key2_dive)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key2_jump)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key2_crouch)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key2_run)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key2_left)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key2_right)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key2_down)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key2_up)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key2_tongue)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key2_run_toggle = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key2_run_toggle = remapping_other3_player_key_dive)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key_jump)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key_crouch)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key_run)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key_left)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key_right)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key_down)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key_up)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key_tongue)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key2_run_toggle = remapping_other3_player_key2_dive)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key2_jump)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key2_crouch)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key2_run)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key2_left)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key2_right)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key2_down)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key2_up)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key2_tongue)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key2_run_toggle = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key2_run_toggle > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_run_toggle + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_run_toggle + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Run Toggle 2 Conflict END */

			#region /* Left 2 Conflict */
			if (remapping_player_key2_left = remapping_player_key_dive)
			|| (remapping_player_key2_left = remapping_player_key_jump)
			|| (remapping_player_key2_left = remapping_player_key_crouch)
			|| (remapping_player_key2_left = remapping_player_key_crouch_toggle)
			|| (remapping_player_key2_left = remapping_player_key_run)
			|| (remapping_player_key2_left = remapping_player_key_run_toggle)
			|| (remapping_player_key2_left = remapping_player_key_left)
			|| (remapping_player_key2_left = remapping_player_key_right)
			|| (remapping_player_key2_left = remapping_player_key_down)
			|| (remapping_player_key2_left = remapping_player_key_up)
			|| (remapping_player_key2_left = remapping_player_key_tongue)
			|| (remapping_player_key2_left = remapping_player_key_zoom_in)
			|| (remapping_player_key2_left = remapping_player_key_zoom_out)

			|| (remapping_player_key2_left = remapping_player_key2_dive)
			|| (remapping_player_key2_left = remapping_player_key2_jump)
			|| (remapping_player_key2_left = remapping_player_key2_crouch)
			|| (remapping_player_key2_left = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key2_left = remapping_player_key2_run)
			|| (remapping_player_key2_left = remapping_player_key2_run_toggle)
			|| (remapping_player_key2_left = remapping_player_key2_right)
			|| (remapping_player_key2_left = remapping_player_key2_down)
			|| (remapping_player_key2_left = remapping_player_key2_up)
			|| (remapping_player_key2_left = remapping_player_key2_tongue)
			|| (remapping_player_key2_left = remapping_player_key2_zoom_in)
			|| (remapping_player_key2_left = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key2_left > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_left + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_left + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key2_left = remapping_other1_player_key_dive)
			|| (remapping_player_key2_left = remapping_other1_player_key_jump)
			|| (remapping_player_key2_left = remapping_other1_player_key_crouch)
			|| (remapping_player_key2_left = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key2_left = remapping_other1_player_key_run)
			|| (remapping_player_key2_left = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key2_left = remapping_other1_player_key_left)
			|| (remapping_player_key2_left = remapping_other1_player_key_right)
			|| (remapping_player_key2_left = remapping_other1_player_key_down)
			|| (remapping_player_key2_left = remapping_other1_player_key_up)
			|| (remapping_player_key2_left = remapping_other1_player_key_tongue)
			|| (remapping_player_key2_left = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key2_left = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key2_left = remapping_other1_player_key2_dive)
			|| (remapping_player_key2_left = remapping_other1_player_key2_jump)
			|| (remapping_player_key2_left = remapping_other1_player_key2_crouch)
			|| (remapping_player_key2_left = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key2_left = remapping_other1_player_key2_run)
			|| (remapping_player_key2_left = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key2_left = remapping_other1_player_key2_left)
			|| (remapping_player_key2_left = remapping_other1_player_key2_right)
			|| (remapping_player_key2_left = remapping_other1_player_key2_down)
			|| (remapping_player_key2_left = remapping_other1_player_key2_up)
			|| (remapping_player_key2_left = remapping_other1_player_key2_tongue)
			|| (remapping_player_key2_left = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key2_left = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key2_left = remapping_other2_player_key_dive)
			|| (remapping_player_key2_left = remapping_other2_player_key_jump)
			|| (remapping_player_key2_left = remapping_other2_player_key_crouch)
			|| (remapping_player_key2_left = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key2_left = remapping_other2_player_key_run)
			|| (remapping_player_key2_left = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key2_left = remapping_other2_player_key_left)
			|| (remapping_player_key2_left = remapping_other2_player_key_right)
			|| (remapping_player_key2_left = remapping_other2_player_key_down)
			|| (remapping_player_key2_left = remapping_other2_player_key_up)
			|| (remapping_player_key2_left = remapping_other2_player_key_tongue)
			|| (remapping_player_key2_left = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key2_left = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key2_left = remapping_other2_player_key2_dive)
			|| (remapping_player_key2_left = remapping_other2_player_key2_jump)
			|| (remapping_player_key2_left = remapping_other2_player_key2_crouch)
			|| (remapping_player_key2_left = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key2_left = remapping_other2_player_key2_run)
			|| (remapping_player_key2_left = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key2_left = remapping_other2_player_key2_left)
			|| (remapping_player_key2_left = remapping_other2_player_key2_right)
			|| (remapping_player_key2_left = remapping_other2_player_key2_down)
			|| (remapping_player_key2_left = remapping_other2_player_key2_up)
			|| (remapping_player_key2_left = remapping_other2_player_key2_tongue)
			|| (remapping_player_key2_left = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key2_left = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key2_left = remapping_other3_player_key_dive)
			|| (remapping_player_key2_left = remapping_other3_player_key_jump)
			|| (remapping_player_key2_left = remapping_other3_player_key_crouch)
			|| (remapping_player_key2_left = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key2_left = remapping_other3_player_key_run)
			|| (remapping_player_key2_left = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key2_left = remapping_other3_player_key_left)
			|| (remapping_player_key2_left = remapping_other3_player_key_right)
			|| (remapping_player_key2_left = remapping_other3_player_key_down)
			|| (remapping_player_key2_left = remapping_other3_player_key_up)
			|| (remapping_player_key2_left = remapping_other3_player_key_tongue)
			|| (remapping_player_key2_left = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key2_left = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key2_left = remapping_other3_player_key2_dive)
			|| (remapping_player_key2_left = remapping_other3_player_key2_jump)
			|| (remapping_player_key2_left = remapping_other3_player_key2_crouch)
			|| (remapping_player_key2_left = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key2_left = remapping_other3_player_key2_run)
			|| (remapping_player_key2_left = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key2_left = remapping_other3_player_key2_left)
			|| (remapping_player_key2_left = remapping_other3_player_key2_right)
			|| (remapping_player_key2_left = remapping_other3_player_key2_down)
			|| (remapping_player_key2_left = remapping_other3_player_key2_up)
			|| (remapping_player_key2_left = remapping_other3_player_key2_tongue)
			|| (remapping_player_key2_left = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key2_left = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key2_left > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_left + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_left + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Left 2 Conflict END */

			#region /* Right 2 Conflict */
			if (remapping_player_key2_right = remapping_player_key_dive)
			|| (remapping_player_key2_right = remapping_player_key_jump)
			|| (remapping_player_key2_right = remapping_player_key_crouch)
			|| (remapping_player_key2_right = remapping_player_key_crouch_toggle)
			|| (remapping_player_key2_right = remapping_player_key_run)
			|| (remapping_player_key2_right = remapping_player_key_run_toggle)
			|| (remapping_player_key2_right = remapping_player_key_left)
			|| (remapping_player_key2_right = remapping_player_key_right)
			|| (remapping_player_key2_right = remapping_player_key_down)
			|| (remapping_player_key2_right = remapping_player_key_up)
			|| (remapping_player_key2_right = remapping_player_key_tongue)
			|| (remapping_player_key2_right = remapping_player_key_zoom_in)
			|| (remapping_player_key2_right = remapping_player_key_zoom_out)

			|| (remapping_player_key2_right = remapping_player_key2_dive)
			|| (remapping_player_key2_right = remapping_player_key2_jump)
			|| (remapping_player_key2_right = remapping_player_key2_crouch)
			|| (remapping_player_key2_right = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key2_right = remapping_player_key2_run)
			|| (remapping_player_key2_right = remapping_player_key2_run_toggle)
			|| (remapping_player_key2_right = remapping_player_key2_left)
			|| (remapping_player_key2_right = remapping_player_key2_down)
			|| (remapping_player_key2_right = remapping_player_key2_up)
			|| (remapping_player_key2_right = remapping_player_key2_tongue)
			|| (remapping_player_key2_right = remapping_player_key2_zoom_in)
			|| (remapping_player_key2_right = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key2_right > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_right + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_right + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key2_right = remapping_other1_player_key_dive)
			|| (remapping_player_key2_right = remapping_other1_player_key_jump)
			|| (remapping_player_key2_right = remapping_other1_player_key_crouch)
			|| (remapping_player_key2_right = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key2_right = remapping_other1_player_key_run)
			|| (remapping_player_key2_right = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key2_right = remapping_other1_player_key_left)
			|| (remapping_player_key2_right = remapping_other1_player_key_right)
			|| (remapping_player_key2_right = remapping_other1_player_key_down)
			|| (remapping_player_key2_right = remapping_other1_player_key_up)
			|| (remapping_player_key2_right = remapping_other1_player_key_tongue)
			|| (remapping_player_key2_right = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key2_right = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key2_right = remapping_other1_player_key2_dive)
			|| (remapping_player_key2_right = remapping_other1_player_key2_jump)
			|| (remapping_player_key2_right = remapping_other1_player_key2_crouch)
			|| (remapping_player_key2_right = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key2_right = remapping_other1_player_key2_run)
			|| (remapping_player_key2_right = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key2_right = remapping_other1_player_key2_left)
			|| (remapping_player_key2_right = remapping_other1_player_key2_right)
			|| (remapping_player_key2_right = remapping_other1_player_key2_down)
			|| (remapping_player_key2_right = remapping_other1_player_key2_up)
			|| (remapping_player_key2_right = remapping_other1_player_key2_tongue)
			|| (remapping_player_key2_right = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key2_right = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key2_right = remapping_other2_player_key_dive)
			|| (remapping_player_key2_right = remapping_other2_player_key_jump)
			|| (remapping_player_key2_right = remapping_other2_player_key_crouch)
			|| (remapping_player_key2_right = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key2_right = remapping_other2_player_key_run)
			|| (remapping_player_key2_right = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key2_right = remapping_other2_player_key_left)
			|| (remapping_player_key2_right = remapping_other2_player_key_right)
			|| (remapping_player_key2_right = remapping_other2_player_key_down)
			|| (remapping_player_key2_right = remapping_other2_player_key_up)
			|| (remapping_player_key2_right = remapping_other2_player_key_tongue)
			|| (remapping_player_key2_right = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key2_right = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key2_right = remapping_other2_player_key2_dive)
			|| (remapping_player_key2_right = remapping_other2_player_key2_jump)
			|| (remapping_player_key2_right = remapping_other2_player_key2_crouch)
			|| (remapping_player_key2_right = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key2_right = remapping_other2_player_key2_run)
			|| (remapping_player_key2_right = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key2_right = remapping_other2_player_key2_left)
			|| (remapping_player_key2_right = remapping_other2_player_key2_right)
			|| (remapping_player_key2_right = remapping_other2_player_key2_down)
			|| (remapping_player_key2_right = remapping_other2_player_key2_up)
			|| (remapping_player_key2_right = remapping_other2_player_key2_tongue)
			|| (remapping_player_key2_right = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key2_right = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key2_right = remapping_other3_player_key_dive)
			|| (remapping_player_key2_right = remapping_other3_player_key_jump)
			|| (remapping_player_key2_right = remapping_other3_player_key_crouch)
			|| (remapping_player_key2_right = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key2_right = remapping_other3_player_key_run)
			|| (remapping_player_key2_right = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key2_right = remapping_other3_player_key_left)
			|| (remapping_player_key2_right = remapping_other3_player_key_right)
			|| (remapping_player_key2_right = remapping_other3_player_key_down)
			|| (remapping_player_key2_right = remapping_other3_player_key_up)
			|| (remapping_player_key2_right = remapping_other3_player_key_tongue)
			|| (remapping_player_key2_right = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key2_right = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key2_right = remapping_other3_player_key2_dive)
			|| (remapping_player_key2_right = remapping_other3_player_key2_jump)
			|| (remapping_player_key2_right = remapping_other3_player_key2_crouch)
			|| (remapping_player_key2_right = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key2_right = remapping_other3_player_key2_run)
			|| (remapping_player_key2_right = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key2_right = remapping_other3_player_key2_left)
			|| (remapping_player_key2_right = remapping_other3_player_key2_right)
			|| (remapping_player_key2_right = remapping_other3_player_key2_down)
			|| (remapping_player_key2_right = remapping_other3_player_key2_up)
			|| (remapping_player_key2_right = remapping_other3_player_key2_tongue)
			|| (remapping_player_key2_right = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key2_right = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key2_right > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_right + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_right + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Right 2 Conflict END */

			#region /* Down 2 Conflict */
			if (remapping_player_key2_down = remapping_player_key_dive)
			|| (remapping_player_key2_down = remapping_player_key_jump)
			|| (remapping_player_key2_down = remapping_player_key_crouch)
			|| (remapping_player_key2_down = remapping_player_key_crouch_toggle)
			|| (remapping_player_key2_down = remapping_player_key_run)
			|| (remapping_player_key2_down = remapping_player_key_run_toggle)
			|| (remapping_player_key2_down = remapping_player_key_left)
			|| (remapping_player_key2_down = remapping_player_key_right)
			|| (remapping_player_key2_down = remapping_player_key_down)
			|| (remapping_player_key2_down = remapping_player_key_up)
			|| (remapping_player_key2_down = remapping_player_key_tongue)
			|| (remapping_player_key2_down = remapping_player_key_zoom_in)
			|| (remapping_player_key2_down = remapping_player_key_zoom_out)

			|| (remapping_player_key2_down = remapping_player_key2_dive)
			|| (remapping_player_key2_down = remapping_player_key2_jump)
			|| (remapping_player_key2_down = remapping_player_key2_crouch)
			|| (remapping_player_key2_down = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key2_down = remapping_player_key2_run)
			|| (remapping_player_key2_down = remapping_player_key2_run_toggle)
			|| (remapping_player_key2_down = remapping_player_key2_left)
			|| (remapping_player_key2_down = remapping_player_key2_right)
			|| (remapping_player_key2_down = remapping_player_key2_up)
			|| (remapping_player_key2_down = remapping_player_key2_tongue)
			|| (remapping_player_key2_down = remapping_player_key2_zoom_in)
			|| (remapping_player_key2_down = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key2_down > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_down + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_down + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key2_down = remapping_other1_player_key_dive)
			|| (remapping_player_key2_down = remapping_other1_player_key_jump)
			|| (remapping_player_key2_down = remapping_other1_player_key_crouch)
			|| (remapping_player_key2_down = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key2_down = remapping_other1_player_key_run)
			|| (remapping_player_key2_down = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key2_down = remapping_other1_player_key_left)
			|| (remapping_player_key2_down = remapping_other1_player_key_right)
			|| (remapping_player_key2_down = remapping_other1_player_key_down)
			|| (remapping_player_key2_down = remapping_other1_player_key_up)
			|| (remapping_player_key2_down = remapping_other1_player_key_tongue)
			|| (remapping_player_key2_down = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key2_down = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key2_down = remapping_other1_player_key2_dive)
			|| (remapping_player_key2_down = remapping_other1_player_key2_jump)
			|| (remapping_player_key2_down = remapping_other1_player_key2_crouch)
			|| (remapping_player_key2_down = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key2_down = remapping_other1_player_key2_run)
			|| (remapping_player_key2_down = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key2_down = remapping_other1_player_key2_left)
			|| (remapping_player_key2_down = remapping_other1_player_key2_right)
			|| (remapping_player_key2_down = remapping_other1_player_key2_down)
			|| (remapping_player_key2_down = remapping_other1_player_key2_up)
			|| (remapping_player_key2_down = remapping_other1_player_key2_tongue)
			|| (remapping_player_key2_down = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key2_down = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key2_down = remapping_other2_player_key_dive)
			|| (remapping_player_key2_down = remapping_other2_player_key_jump)
			|| (remapping_player_key2_down = remapping_other2_player_key_crouch)
			|| (remapping_player_key2_down = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key2_down = remapping_other2_player_key_run)
			|| (remapping_player_key2_down = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key2_down = remapping_other2_player_key_left)
			|| (remapping_player_key2_down = remapping_other2_player_key_right)
			|| (remapping_player_key2_down = remapping_other2_player_key_down)
			|| (remapping_player_key2_down = remapping_other2_player_key_up)
			|| (remapping_player_key2_down = remapping_other2_player_key_tongue)
			|| (remapping_player_key2_down = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key2_down = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key2_down = remapping_other2_player_key2_dive)
			|| (remapping_player_key2_down = remapping_other2_player_key2_jump)
			|| (remapping_player_key2_down = remapping_other2_player_key2_crouch)
			|| (remapping_player_key2_down = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key2_down = remapping_other2_player_key2_run)
			|| (remapping_player_key2_down = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key2_down = remapping_other2_player_key2_left)
			|| (remapping_player_key2_down = remapping_other2_player_key2_right)
			|| (remapping_player_key2_down = remapping_other2_player_key2_down)
			|| (remapping_player_key2_down = remapping_other2_player_key2_up)
			|| (remapping_player_key2_down = remapping_other2_player_key2_tongue)
			|| (remapping_player_key2_down = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key2_down = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key2_down = remapping_other3_player_key_dive)
			|| (remapping_player_key2_down = remapping_other3_player_key_jump)
			|| (remapping_player_key2_down = remapping_other3_player_key_crouch)
			|| (remapping_player_key2_down = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key2_down = remapping_other3_player_key_run)
			|| (remapping_player_key2_down = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key2_down = remapping_other3_player_key_left)
			|| (remapping_player_key2_down = remapping_other3_player_key_right)
			|| (remapping_player_key2_down = remapping_other3_player_key_down)
			|| (remapping_player_key2_down = remapping_other3_player_key_up)
			|| (remapping_player_key2_down = remapping_other3_player_key_tongue)
			|| (remapping_player_key2_down = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key2_down = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key2_down = remapping_other3_player_key2_dive)
			|| (remapping_player_key2_down = remapping_other3_player_key2_jump)
			|| (remapping_player_key2_down = remapping_other3_player_key2_crouch)
			|| (remapping_player_key2_down = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key2_down = remapping_other3_player_key2_run)
			|| (remapping_player_key2_down = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key2_down = remapping_other3_player_key2_left)
			|| (remapping_player_key2_down = remapping_other3_player_key2_right)
			|| (remapping_player_key2_down = remapping_other3_player_key2_down)
			|| (remapping_player_key2_down = remapping_other3_player_key2_up)
			|| (remapping_player_key2_down = remapping_other3_player_key2_tongue)
			|| (remapping_player_key2_down = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key2_down = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key2_down > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_down + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_down + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Down 2 Conflict END */

			#region /* Up 2 Conflict */
			if (remapping_player_key2_up = remapping_player_key_dive)
			|| (remapping_player_key2_up = remapping_player_key_jump)
			|| (remapping_player_key2_up = remapping_player_key_crouch)
			|| (remapping_player_key2_up = remapping_player_key_crouch_toggle)
			|| (remapping_player_key2_up = remapping_player_key_run)
			|| (remapping_player_key2_up = remapping_player_key_run_toggle)
			|| (remapping_player_key2_up = remapping_player_key_left)
			|| (remapping_player_key2_up = remapping_player_key_right)
			|| (remapping_player_key2_up = remapping_player_key_down)
			|| (remapping_player_key2_up = remapping_player_key_up)
			|| (remapping_player_key2_up = remapping_player_key_tongue)
			|| (remapping_player_key2_up = remapping_player_key_zoom_in)
			|| (remapping_player_key2_up = remapping_player_key_zoom_out)

			|| (remapping_player_key2_up = remapping_player_key2_dive)
			|| (remapping_player_key2_up = remapping_player_key2_jump)
			|| (remapping_player_key2_up = remapping_player_key2_crouch)
			|| (remapping_player_key2_up = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key2_up = remapping_player_key2_run)
			|| (remapping_player_key2_up = remapping_player_key2_run_toggle)
			|| (remapping_player_key2_up = remapping_player_key2_left)
			|| (remapping_player_key2_up = remapping_player_key2_right)
			|| (remapping_player_key2_up = remapping_player_key2_down)
			|| (remapping_player_key2_up = remapping_player_key2_tongue)
			|| (remapping_player_key2_up = remapping_player_key2_zoom_in)
			|| (remapping_player_key2_up = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key2_up > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_up + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_up + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key2_up = remapping_other1_player_key_dive)
			|| (remapping_player_key2_up = remapping_other1_player_key_jump)
			|| (remapping_player_key2_up = remapping_other1_player_key_crouch)
			|| (remapping_player_key2_up = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key2_up = remapping_other1_player_key_run)
			|| (remapping_player_key2_up = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key2_up = remapping_other1_player_key_left)
			|| (remapping_player_key2_up = remapping_other1_player_key_right)
			|| (remapping_player_key2_up = remapping_other1_player_key_down)
			|| (remapping_player_key2_up = remapping_other1_player_key_up)
			|| (remapping_player_key2_up = remapping_other1_player_key_tongue)
			|| (remapping_player_key2_up = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key2_up = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key2_up = remapping_other1_player_key2_dive)
			|| (remapping_player_key2_up = remapping_other1_player_key2_jump)
			|| (remapping_player_key2_up = remapping_other1_player_key2_crouch)
			|| (remapping_player_key2_up = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key2_up = remapping_other1_player_key2_run)
			|| (remapping_player_key2_up = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key2_up = remapping_other1_player_key2_left)
			|| (remapping_player_key2_up = remapping_other1_player_key2_right)
			|| (remapping_player_key2_up = remapping_other1_player_key2_down)
			|| (remapping_player_key2_up = remapping_other1_player_key2_up)
			|| (remapping_player_key2_up = remapping_other1_player_key2_tongue)
			|| (remapping_player_key2_up = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key2_up = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key2_up = remapping_other2_player_key_dive)
			|| (remapping_player_key2_up = remapping_other2_player_key_jump)
			|| (remapping_player_key2_up = remapping_other2_player_key_crouch)
			|| (remapping_player_key2_up = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key2_up = remapping_other2_player_key_run)
			|| (remapping_player_key2_up = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key2_up = remapping_other2_player_key_left)
			|| (remapping_player_key2_up = remapping_other2_player_key_right)
			|| (remapping_player_key2_up = remapping_other2_player_key_down)
			|| (remapping_player_key2_up = remapping_other2_player_key_up)
			|| (remapping_player_key2_up = remapping_other2_player_key_tongue)
			|| (remapping_player_key2_up = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key2_up = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key2_up = remapping_other2_player_key2_dive)
			|| (remapping_player_key2_up = remapping_other2_player_key2_jump)
			|| (remapping_player_key2_up = remapping_other2_player_key2_crouch)
			|| (remapping_player_key2_up = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key2_up = remapping_other2_player_key2_run)
			|| (remapping_player_key2_up = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key2_up = remapping_other2_player_key2_left)
			|| (remapping_player_key2_up = remapping_other2_player_key2_right)
			|| (remapping_player_key2_up = remapping_other2_player_key2_down)
			|| (remapping_player_key2_up = remapping_other2_player_key2_up)
			|| (remapping_player_key2_up = remapping_other2_player_key2_tongue)
			|| (remapping_player_key2_up = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key2_up = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key2_up = remapping_other3_player_key_dive)
			|| (remapping_player_key2_up = remapping_other3_player_key_jump)
			|| (remapping_player_key2_up = remapping_other3_player_key_crouch)
			|| (remapping_player_key2_up = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key2_up = remapping_other3_player_key_run)
			|| (remapping_player_key2_up = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key2_up = remapping_other3_player_key_left)
			|| (remapping_player_key2_up = remapping_other3_player_key_right)
			|| (remapping_player_key2_up = remapping_other3_player_key_down)
			|| (remapping_player_key2_up = remapping_other3_player_key_up)
			|| (remapping_player_key2_up = remapping_other3_player_key_tongue)
			|| (remapping_player_key2_up = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key2_up = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key2_up = remapping_other3_player_key2_dive)
			|| (remapping_player_key2_up = remapping_other3_player_key2_jump)
			|| (remapping_player_key2_up = remapping_other3_player_key2_crouch)
			|| (remapping_player_key2_up = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key2_up = remapping_other3_player_key2_run)
			|| (remapping_player_key2_up = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key2_up = remapping_other3_player_key2_left)
			|| (remapping_player_key2_up = remapping_other3_player_key2_right)
			|| (remapping_player_key2_up = remapping_other3_player_key2_down)
			|| (remapping_player_key2_up = remapping_other3_player_key2_up)
			|| (remapping_player_key2_up = remapping_other3_player_key2_tongue)
			|| (remapping_player_key2_up = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key2_up = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key2_up > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_up + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_up + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Up 2 Conflict END */

			#region /* Tongue 2 Conflict */
			if (remapping_player_key2_tongue = remapping_player_key_dive)
			|| (remapping_player_key2_tongue = remapping_player_key_jump)
			|| (remapping_player_key2_tongue = remapping_player_key_crouch)
			|| (remapping_player_key2_tongue = remapping_player_key_crouch_toggle)
			|| (remapping_player_key2_tongue = remapping_player_key_run)
			|| (remapping_player_key2_tongue = remapping_player_key_run_toggle)
			|| (remapping_player_key2_tongue = remapping_player_key_left)
			|| (remapping_player_key2_tongue = remapping_player_key_right)
			|| (remapping_player_key2_tongue = remapping_player_key_down)
			|| (remapping_player_key2_tongue = remapping_player_key_up)
			|| (remapping_player_key2_tongue = remapping_player_key_tongue)
			|| (remapping_player_key2_tongue = remapping_player_key_zoom_in)
			|| (remapping_player_key2_tongue = remapping_player_key_zoom_out)

			|| (remapping_player_key2_tongue = remapping_player_key2_dive)
			|| (remapping_player_key2_tongue = remapping_player_key2_jump)
			|| (remapping_player_key2_tongue = remapping_player_key2_crouch)
			|| (remapping_player_key2_tongue = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key2_tongue = remapping_player_key2_run)
			|| (remapping_player_key2_tongue = remapping_player_key2_run_toggle)
			|| (remapping_player_key2_tongue = remapping_player_key2_left)
			|| (remapping_player_key2_tongue = remapping_player_key2_right)
			|| (remapping_player_key2_tongue = remapping_player_key2_down)
			|| (remapping_player_key2_tongue = remapping_player_key2_up)
			|| (remapping_player_key2_tongue = remapping_player_key2_zoom_in)
			|| (remapping_player_key2_tongue = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key2_tongue > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_tongue + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_tongue + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key2_tongue = remapping_other1_player_key_dive)
			|| (remapping_player_key2_tongue = remapping_other1_player_key_jump)
			|| (remapping_player_key2_tongue = remapping_other1_player_key_crouch)
			|| (remapping_player_key2_tongue = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key2_tongue = remapping_other1_player_key_run)
			|| (remapping_player_key2_tongue = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key2_tongue = remapping_other1_player_key_left)
			|| (remapping_player_key2_tongue = remapping_other1_player_key_right)
			|| (remapping_player_key2_tongue = remapping_other1_player_key_down)
			|| (remapping_player_key2_tongue = remapping_other1_player_key_up)
			|| (remapping_player_key2_tongue = remapping_other1_player_key_tongue)
			|| (remapping_player_key2_tongue = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key2_tongue = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key2_tongue = remapping_other1_player_key2_dive)
			|| (remapping_player_key2_tongue = remapping_other1_player_key2_jump)
			|| (remapping_player_key2_tongue = remapping_other1_player_key2_crouch)
			|| (remapping_player_key2_tongue = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key2_tongue = remapping_other1_player_key2_run)
			|| (remapping_player_key2_tongue = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key2_tongue = remapping_other1_player_key2_left)
			|| (remapping_player_key2_tongue = remapping_other1_player_key2_right)
			|| (remapping_player_key2_tongue = remapping_other1_player_key2_down)
			|| (remapping_player_key2_tongue = remapping_other1_player_key2_up)
			|| (remapping_player_key2_tongue = remapping_other1_player_key2_tongue)
			|| (remapping_player_key2_tongue = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key2_tongue = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key2_tongue = remapping_other2_player_key_dive)
			|| (remapping_player_key2_tongue = remapping_other2_player_key_jump)
			|| (remapping_player_key2_tongue = remapping_other2_player_key_crouch)
			|| (remapping_player_key2_tongue = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key2_tongue = remapping_other2_player_key_run)
			|| (remapping_player_key2_tongue = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key2_tongue = remapping_other2_player_key_left)
			|| (remapping_player_key2_tongue = remapping_other2_player_key_right)
			|| (remapping_player_key2_tongue = remapping_other2_player_key_down)
			|| (remapping_player_key2_tongue = remapping_other2_player_key_up)
			|| (remapping_player_key2_tongue = remapping_other2_player_key_tongue)
			|| (remapping_player_key2_tongue = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key2_tongue = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key2_tongue = remapping_other2_player_key2_dive)
			|| (remapping_player_key2_tongue = remapping_other2_player_key2_jump)
			|| (remapping_player_key2_tongue = remapping_other2_player_key2_crouch)
			|| (remapping_player_key2_tongue = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key2_tongue = remapping_other2_player_key2_run)
			|| (remapping_player_key2_tongue = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key2_tongue = remapping_other2_player_key2_left)
			|| (remapping_player_key2_tongue = remapping_other2_player_key2_right)
			|| (remapping_player_key2_tongue = remapping_other2_player_key2_down)
			|| (remapping_player_key2_tongue = remapping_other2_player_key2_up)
			|| (remapping_player_key2_tongue = remapping_other2_player_key2_tongue)
			|| (remapping_player_key2_tongue = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key2_tongue = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key2_tongue = remapping_other3_player_key_dive)
			|| (remapping_player_key2_tongue = remapping_other3_player_key_jump)
			|| (remapping_player_key2_tongue = remapping_other3_player_key_crouch)
			|| (remapping_player_key2_tongue = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key2_tongue = remapping_other3_player_key_run)
			|| (remapping_player_key2_tongue = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key2_tongue = remapping_other3_player_key_left)
			|| (remapping_player_key2_tongue = remapping_other3_player_key_right)
			|| (remapping_player_key2_tongue = remapping_other3_player_key_down)
			|| (remapping_player_key2_tongue = remapping_other3_player_key_up)
			|| (remapping_player_key2_tongue = remapping_other3_player_key_tongue)
			|| (remapping_player_key2_tongue = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key2_tongue = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key2_tongue = remapping_other3_player_key2_dive)
			|| (remapping_player_key2_tongue = remapping_other3_player_key2_jump)
			|| (remapping_player_key2_tongue = remapping_other3_player_key2_crouch)
			|| (remapping_player_key2_tongue = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key2_tongue = remapping_other3_player_key2_run)
			|| (remapping_player_key2_tongue = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key2_tongue = remapping_other3_player_key2_left)
			|| (remapping_player_key2_tongue = remapping_other3_player_key2_right)
			|| (remapping_player_key2_tongue = remapping_other3_player_key2_down)
			|| (remapping_player_key2_tongue = remapping_other3_player_key2_up)
			|| (remapping_player_key2_tongue = remapping_other3_player_key2_tongue)
			|| (remapping_player_key2_tongue = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key2_tongue = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key2_tongue > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_tongue + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_tongue + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Tongue 2 Conflict END */

			#region /* Zoom In 2 Conflict */
			if (remapping_player_key2_zoom_in = remapping_player_key_dive)
			|| (remapping_player_key2_zoom_in = remapping_player_key_jump)
			|| (remapping_player_key2_zoom_in = remapping_player_key_crouch)
			|| (remapping_player_key2_zoom_in = remapping_player_key_crouch_toggle)
			|| (remapping_player_key2_zoom_in = remapping_player_key_run)
			|| (remapping_player_key2_zoom_in = remapping_player_key_run_toggle)
			|| (remapping_player_key2_zoom_in = remapping_player_key_left)
			|| (remapping_player_key2_zoom_in = remapping_player_key_right)
			|| (remapping_player_key2_zoom_in = remapping_player_key_down)
			|| (remapping_player_key2_zoom_in = remapping_player_key_up)
			|| (remapping_player_key2_zoom_in = remapping_player_key_tongue)
			|| (remapping_player_key2_zoom_in = remapping_player_key_zoom_in)
			|| (remapping_player_key2_zoom_in = remapping_player_key_zoom_out)

			|| (remapping_player_key2_zoom_in = remapping_player_key2_dive)
			|| (remapping_player_key2_zoom_in = remapping_player_key2_jump)
			|| (remapping_player_key2_zoom_in = remapping_player_key2_crouch)
			|| (remapping_player_key2_zoom_in = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key2_zoom_in = remapping_player_key2_run)
			|| (remapping_player_key2_zoom_in = remapping_player_key2_run_toggle)
			|| (remapping_player_key2_zoom_in = remapping_player_key2_left)
			|| (remapping_player_key2_zoom_in = remapping_player_key2_right)
			|| (remapping_player_key2_zoom_in = remapping_player_key2_down)
			|| (remapping_player_key2_zoom_in = remapping_player_key2_up)
			|| (remapping_player_key2_zoom_in = remapping_player_key2_tongue)
			|| (remapping_player_key2_zoom_in = remapping_player_key2_zoom_out)
			{
				if (remapping_player_key2_zoom_in > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_zoom_in + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_zoom_in + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key2_zoom_in = remapping_other1_player_key_dive)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key_jump)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key_crouch)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key_run)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key_left)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key_right)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key_down)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key_up)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key_tongue)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key2_zoom_in = remapping_other1_player_key2_dive)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key2_jump)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key2_crouch)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key2_run)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key2_left)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key2_right)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key2_down)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key2_up)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key2_tongue)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key2_zoom_in = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key2_zoom_in = remapping_other2_player_key_dive)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key_jump)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key_crouch)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key_run)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key_left)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key_right)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key_down)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key_up)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key_tongue)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key2_zoom_in = remapping_other2_player_key2_dive)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key2_jump)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key2_crouch)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key2_run)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key2_left)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key2_right)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key2_down)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key2_up)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key2_tongue)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key2_zoom_in = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key2_zoom_in = remapping_other3_player_key_dive)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key_jump)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key_crouch)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key_run)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key_left)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key_right)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key_down)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key_up)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key_tongue)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key2_zoom_in = remapping_other3_player_key2_dive)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key2_jump)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key2_crouch)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key2_run)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key2_left)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key2_right)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key2_down)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key2_up)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key2_tongue)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key2_zoom_in = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key2_zoom_in > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_zoom_in + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_zoom_in + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Zoom In 2 Conflict END */

			#region /* Zoom Out 2 Conflict */
			if (remapping_player_key2_zoom_out = remapping_player_key_dive)
			|| (remapping_player_key2_zoom_out = remapping_player_key_jump)
			|| (remapping_player_key2_zoom_out = remapping_player_key_crouch)
			|| (remapping_player_key2_zoom_out = remapping_player_key_crouch_toggle)
			|| (remapping_player_key2_zoom_out = remapping_player_key_run)
			|| (remapping_player_key2_zoom_out = remapping_player_key_run_toggle)
			|| (remapping_player_key2_zoom_out = remapping_player_key_left)
			|| (remapping_player_key2_zoom_out = remapping_player_key_right)
			|| (remapping_player_key2_zoom_out = remapping_player_key_down)
			|| (remapping_player_key2_zoom_out = remapping_player_key_up)
			|| (remapping_player_key2_zoom_out = remapping_player_key_tongue)
			|| (remapping_player_key2_zoom_out = remapping_player_key_zoom_in)
			|| (remapping_player_key2_zoom_out = remapping_player_key_zoom_out)

			|| (remapping_player_key2_zoom_out = remapping_player_key2_dive)
			|| (remapping_player_key2_zoom_out = remapping_player_key2_jump)
			|| (remapping_player_key2_zoom_out = remapping_player_key2_crouch)
			|| (remapping_player_key2_zoom_out = remapping_player_key2_crouch_toggle)
			|| (remapping_player_key2_zoom_out = remapping_player_key2_run)
			|| (remapping_player_key2_zoom_out = remapping_player_key2_run_toggle)
			|| (remapping_player_key2_zoom_out = remapping_player_key2_left)
			|| (remapping_player_key2_zoom_out = remapping_player_key2_right)
			|| (remapping_player_key2_zoom_out = remapping_player_key2_down)
			|| (remapping_player_key2_zoom_out = remapping_player_key2_up)
			|| (remapping_player_key2_zoom_out = remapping_player_key2_tongue)
			|| (remapping_player_key2_zoom_out = remapping_player_key2_zoom_in)
			{
				if (remapping_player_key2_zoom_out > 0)
				{
					draw_set_alpha(1);
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_zoom_out + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_zoom_out + menu_y_offset + 33, c_yellow, c_yellow, false);
					draw_set_alpha(1);
				}
			}
			if (remapping_player_key2_zoom_out = remapping_other1_player_key_dive)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key_jump)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key_crouch)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key_crouch_toggle)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key_run)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key_run_toggle)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key_left)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key_right)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key_down)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key_up)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key_tongue)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key_zoom_in)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key_zoom_out)

			|| (remapping_player_key2_zoom_out = remapping_other1_player_key2_dive)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key2_jump)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key2_crouch)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key2_crouch_toggle)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key2_run)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key2_run_toggle)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key2_left)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key2_right)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key2_down)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key2_up)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key2_tongue)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key2_zoom_in)
			|| (remapping_player_key2_zoom_out = remapping_other1_player_key2_zoom_out)

			|| (remapping_player_key2_zoom_out = remapping_other2_player_key_dive)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key_jump)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key_crouch)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key_crouch_toggle)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key_run)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key_run_toggle)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key_left)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key_right)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key_down)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key_up)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key_tongue)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key_zoom_in)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key_zoom_out)

			|| (remapping_player_key2_zoom_out = remapping_other2_player_key2_dive)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key2_jump)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key2_crouch)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key2_crouch_toggle)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key2_run)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key2_run_toggle)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key2_left)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key2_right)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key2_down)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key2_up)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key2_tongue)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key2_zoom_in)
			|| (remapping_player_key2_zoom_out = remapping_other2_player_key2_zoom_out)

			|| (remapping_player_key2_zoom_out = remapping_other3_player_key_dive)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key_jump)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key_crouch)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key_crouch_toggle)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key_run)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key_run_toggle)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key_left)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key_right)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key_down)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key_up)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key_tongue)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key_zoom_in)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key_zoom_out)

			|| (remapping_player_key2_zoom_out = remapping_other3_player_key2_dive)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key2_jump)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key2_crouch)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key2_crouch_toggle)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key2_run)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key2_run_toggle)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key2_left)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key2_right)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key2_down)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key2_up)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key2_tongue)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key2_zoom_in)
			|| (remapping_player_key2_zoom_out = remapping_other3_player_key2_zoom_out)
			{
				if (global.settings_sidebar_menu == "keyboard_and_mouse_settings")
				&& (remapping_player_key2_zoom_out > 0)
				{
					draw_set_alpha(scr_wave(1, 0.1, 1, 0));
					draw_roundrect_color(key2_x - 34, menu_y_remap_key_zoom_out + menu_y_offset - 34, key2_x + 33, menu_y_remap_key_zoom_out + menu_y_offset + 33, c_red, c_red, false);
					draw_set_alpha(1);
				}
			}
			#endregion /* Zoom Out 2 Conflict END */

			#endregion /* Key 2 Conflicts END */

			#endregion /* Make keys red if in conflict with other keys END */

			/* The legacy warnings above cover three other players. Check the remaining
			   keyboard profiles too, without drawing a second warning for those three. */
			if (global.settings_sidebar_menu == "keyboard_and_mouse_settings" && global.max_players > 4)
			{
			var conflict_actions = [action.dive, action.jump, action.crouch, action.crouch_toggle,
				action.run, action.run_toggle, action.left, action.right, action.down, action.up,
				action.tongue, action.zoom_in, action.zoom_out];
			var conflict_rows = [menu_y_remap_key_dive, menu_y_remap_key_jump, menu_y_remap_key_crouch,
				menu_y_remap_key_crouch_toggle, menu_y_remap_key_run, menu_y_remap_key_run_toggle,
				menu_y_remap_key_left, menu_y_remap_key_right, menu_y_remap_key_down, menu_y_remap_key_up,
				menu_y_remap_key_tongue, menu_y_remap_key_zoom_in, menu_y_remap_key_zoom_out];
			for (var conflict_row = 0; conflict_row < array_length(conflict_actions); conflict_row++)
			{
				for (var conflict_column = 1; conflict_column <= 2; conflict_column++)
				{
					var conflict_key = global.player_[inp.key][selected_remapping_player][conflict_column][conflict_actions[conflict_row]];
					if (scr_keyboard_conflict_in_remaining_players(global.player_[inp.key], global.max_players,
						selected_remapping_player, conflict_key, other1_remapping_player,
						other2_remapping_player, other3_remapping_player, conflict_actions))
					{
						var conflict_x = conflict_column == 1 ? key1_x : key2_x;
						var conflict_y = conflict_rows[conflict_row] + menu_y_offset;
						draw_set_alpha(scr_wave(1, 0.1, 1, 0));
						draw_roundrect_color(conflict_x - 34, conflict_y - 34, conflict_x + 33, conflict_y + 33, c_red, c_red, false);
						draw_set_alpha(1);
					}
				}
			}
			}

			scr_draw_remap_key("remap_key_dive", l10n_text("Dive"), remapping_player_key_dive, remapping_player_key2_dive, key1_x, menu_y_remap_key_dive);
			scr_draw_remap_key("remap_key_jump", l10n_text("Jump"), remapping_player_key_jump, remapping_player_key2_jump, key1_x, menu_y_remap_key_jump);
			if (allow_player_double_jump[what_player] >= 3)
			{
				scr_draw_remap_key("remap_key_double_jump", l10n_text("Multi Jump"), remapping_player_key_double_jump, remapping_player_key2_double_jump, key1_x, menu_y_remap_key_double_jump);
			}
			else
			if (allow_player_double_jump[what_player] == -1)
			{
				scr_draw_remap_key("remap_key_double_jump", l10n_text("Infinite Jump"), remapping_player_key_double_jump, remapping_player_key2_double_jump, key1_x, menu_y_remap_key_double_jump);
			}
			else
			{
				scr_draw_remap_key("remap_key_double_jump", l10n_text("Double Jump"), remapping_player_key_double_jump, remapping_player_key2_double_jump, key1_x, menu_y_remap_key_double_jump);
			}
			scr_draw_remap_key("remap_key_crouch", l10n_text("Crouch"), remapping_player_key_crouch, remapping_player_key2_crouch, key1_x, menu_y_remap_key_crouch);
			scr_draw_remap_key("remap_key_crouch_toggle", l10n_text("Crouch Toggle"), remapping_player_key_crouch_toggle, remapping_player_key2_crouch_toggle, key1_x, menu_y_remap_key_crouch_toggle);
			scr_draw_remap_key("remap_key_run", l10n_text("Run"), remapping_player_key_run, remapping_player_key2_run, key1_x, menu_y_remap_key_run);
			scr_draw_remap_key("remap_key_run_toggle", l10n_text("Run Toggle"), remapping_player_key_run_toggle, remapping_player_key2_run_toggle, key1_x, menu_y_remap_key_run_toggle);
			scr_draw_remap_key("remap_key_left", l10n_text("Left"), remapping_player_key_left, remapping_player_key2_left, key1_x, menu_y_remap_key_left);
			scr_draw_remap_key("remap_key_right", l10n_text("Right"), remapping_player_key_right, remapping_player_key2_right, key1_x, menu_y_remap_key_right);
			scr_draw_remap_key("remap_key_down", l10n_text("Down"), remapping_player_key_down, remapping_player_key2_down, key1_x, menu_y_remap_key_down);
			scr_draw_remap_key("remap_key_up", l10n_text("Up"), remapping_player_key_up, remapping_player_key2_up, key1_x, menu_y_remap_key_up);
			scr_draw_remap_key("remap_key_tongue", l10n_text("Tongue"), remapping_player_key_tongue, remapping_player_key2_tongue, key1_x, menu_y_remap_key_tongue);
			scr_draw_remap_key("remap_key_zoom_in", l10n_text("Zoom In"), remapping_player_key_zoom_in, remapping_player_key2_zoom_in, key1_x, menu_y_remap_key_zoom_in);
			scr_draw_remap_key("remap_key_zoom_out", l10n_text("Zoom Out"), remapping_player_key_zoom_out, remapping_player_key2_zoom_out, key1_x, menu_y_remap_key_zoom_out);
			scr_draw_remap_key("remap_key_accept", l10n_text("Accept"), remapping_player_key_accept, remapping_player_key2_accept, key1_x, menu_y_remap_key_accept);
			scr_draw_remap_key("remap_key_back", l10n_text("Back"), remapping_player_key_back, remapping_player_key2_back, key1_x, menu_y_remap_key_back);

			#endregion /* Show the keys for every player END */

		#endregion /* Show what key is used END */

		if (show_filter_binding)
		{
			var filter_binding_index = global.texture_filtering.key == ord("G") ? 1 : 0;
			scr_set_default_dropdown_description("filter_binding", "Ctrl+Shift+F", 0);
			var selected_filter_binding = draw_menu_dropdown(390, menu_y_filter_binding + menu_y_offset,
				l10n_text("Toggle Texture Filtering"), "filter_binding", filter_binding_index,
				"Ctrl+Shift+F", "Ctrl+Shift+G", "", "", "", "", "", "", "", "", "", false, 0);
			if (selected_filter_binding != filter_binding_index)
			{
				global.texture_filtering.set_binding_index(selected_filter_binding);
			}
			if (menu == "filter_binding" && menu_delay == 0 && menu_joystick_delay == 0
				&& !input_key && !can_remap_key && !scr_texture_filtering_blocks_input())
			{
				if (!open_dropdown)
				{
					if (key_up) { menu = "remap_key_back"; menu_delay = 3; }
					else if (key_down) { menu = "remap_reset"; menu_delay = 3; }
				}
				else if (key_up && selected_filter_binding > 0)
				{
					global.texture_filtering.set_binding_index(0);
					menu_delay = 3;
				}
				else if (key_down && selected_filter_binding < 1)
				{
					global.texture_filtering.set_binding_index(1);
					menu_delay = 3;
				}
			}
		}
		scr_option_reset_controls_to_default_settings(430, menu_y_remap_reset);

		#region /* Keyboards Controls Remapping Navigation */
		if (menu_delay == 0 && menu_joystick_delay == 0)
		{

			#region /* Remap key dive */
			if (menu == "remap_key_dive")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					menu = "remap_select_profile";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "remap_key_jump";
					menu_delay = 3;
				}
			}
			#endregion /* Remap key dive END */

			else

			#region /* Remap key jump */
			if (menu == "remap_key_jump")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					if (allow_player_dive[what_player])
					{
						menu = "remap_key_dive";
					}
					else
					{
						menu = "remap_select_profile";
					}
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "remap_key_crouch";
					menu_delay = 3;
				}
			}
			#endregion /* Remap key jump END */

			else

			#region /* Remap key crouch */
			if (menu == "remap_key_crouch")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					menu = "remap_key_jump";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "remap_key_crouch_toggle";
					menu_delay = 3;
				}
			}
			#endregion /* Remap key crouch END */

			else

			#region /* Remap key crouch toggle */
			if (menu == "remap_key_crouch_toggle")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					menu = "remap_key_crouch";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "remap_key_run";
					menu_delay = 3;
				}
			}
			#endregion /* Remap key crouch toggle END */

			else

			#region /* Remap key run */
			if (menu == "remap_key_run")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					menu = "remap_key_crouch_toggle";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "remap_key_run_toggle";
					menu_delay = 3;
				}
			}
			#endregion /* Remap key run END */

			else

			#region /* Remap key run toggle */
			if (menu == "remap_key_run_toggle")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					menu = "remap_key_run";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "remap_key_left";
					menu_delay = 3;
				}
			}
			#endregion /* Remap key run toggle END */

			else

			#region /* Remap key left */
			if (menu == "remap_key_left")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					menu = "remap_key_run_toggle";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "remap_key_right";
					menu_delay = 3;
				}
			}
			#endregion /* Remap key left END */

			else

			#region /* Remap key right */
			if (menu == "remap_key_right")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					menu = "remap_key_left";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "remap_key_down";
					menu_delay = 3;
				}
			}
			#endregion /* Remap key right END */

			else

			#region /* Remap key down */
			if (menu == "remap_key_down")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					menu = "remap_key_right";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "remap_key_up";
					menu_delay = 3;
				}
			}
			#endregion /* Remap key down END */

			else

			#region /* Remap key up */
			if (menu == "remap_key_up")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					menu = "remap_key_down";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					if (allow_player_tongue[what_player])
					{
						menu = "remap_key_tongue";
					}
					else
					{
						menu = "remap_key_zoom_in";
					}
					menu_delay = 3;
				}
			}
			#endregion /* Remap key up END */

			else

			#region /* Remap Key Tongue */
			if (menu == "remap_key_tongue")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					menu = "remap_key_up";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "remap_key_zoom_in";
					menu_delay = 3;
				}
			}
			#endregion /* Remap Key Tongue END */

			else

			#region /* Remap Key Zoom In */
			if (menu == "remap_key_zoom_in")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					if (allow_player_tongue[what_player])
					{
						menu = "remap_key_tongue";
					}
					else
					{
						menu = "remap_key_up";
					}
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "remap_key_zoom_out";
					menu_delay = 3;
				}
			}
			#endregion /* Remap Key Zoom In END */

			else

			#region /* Remap Key Zoom Out */
			if (menu == "remap_key_zoom_out")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					menu = "remap_key_zoom_in";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "remap_key_accept";
					menu_delay = 3;
				}
			}
			#endregion /* Remap Key Zoom Out END */

			else

			#region /* Remap Key Accept */
			if (menu == "remap_key_accept")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					menu = "remap_key_zoom_out";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "remap_key_back";
					menu_delay = 3;
				}
			}
			#endregion /* Remap Key Accept END */

			else

			#region /* Remap Key Back */
			if (menu == "remap_key_back")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					menu = "remap_key_accept";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = show_filter_binding ? "filter_binding" : "remap_reset";
					menu_delay = 3;
				}
			}
			#endregion /* Remap Key Back END */

			else

			#region /* Remap reset */
			if (menu == "remap_reset")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					menu = show_filter_binding ? "filter_binding" : "remap_key_back";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "up_is_also_jump";
					menu_delay = 3;
				}
			}
			#endregion /* Remap reset END */

			#region /* Menu remap key number */
			if (menu == "remap_key_dive")
			|| (menu == "remap_key_jump")
			|| (menu == "remap_key_double_jump")
			|| (menu == "remap_key_crouch")
			|| (menu == "remap_key_crouch_toggle")
			|| (menu == "remap_key_run")
			|| (menu == "remap_key_run_toggle")
			|| (menu == "remap_key_left")
			|| (menu == "remap_key_right")
			|| (menu == "remap_key_down")
			|| (menu == "remap_key_up")
			|| (menu == "remap_key_tongue")
			|| (menu == "remap_key_zoom_in")
			|| (menu == "remap_key_zoom_out")
			|| (menu == "remap_key_accept")
			|| (menu == "remap_key_back")
			{
				if (key_left)
				&& (!can_remap_key)
				&& (!input_key)
				|| (key_right)
				&& (!can_remap_key)
				&& (!input_key)
				{
					if (menu_remap_key_number == 0)
					{
						menu_remap_key_number = 2;
						menu_delay = 3;
					}
					else
					if (menu_remap_key_number == 2)
					{
						menu_remap_key_number = 0;
						menu_delay = 3;
					}
				}
			}
			#endregion /* Menu remap key number */

		}

		#endregion /* Keyboards Controls Remapping Navigation END */

		#endregion /* Remap Keyboard and Mouse or Gamepad END */

		#region /* Controls checkmarks and dropdown menu settings */
		draw_menu_checkmark(390, menu_y_up_is_also_jump + menu_y_offset, l10n_text("Up is also jump"), "up_is_also_jump", global.player_up_is_also_jump[what_player], false);
		var double_jump_label = l10n_text("Double jump uses jump");
		var key_for_jump = remapping_player_key_jump != noone
			? remapping_player_key_jump : remapping_player_key2_jump;
		var jump_glyph_sprite = global.settings_sidebar_menu == "controller_settings"
			? global.what_controller_sprites_to_use[what_player] : spr_keyboard_keys;
		if (key_for_jump == noone || !sprite_exists(jump_glyph_sprite)) jump_glyph_sprite = spr_keyboard_keys_none;
		var jump_glyph_scale = 0.5;
		var jump_label_outline = global.draw_text_outline ? max(1, round(global.default_text_size)) : 0;
		var jump_label_right = 390 + 82 + string_width(double_jump_label) * global.default_text_size + jump_label_outline;
		var jump_glyph_left = jump_label_right + 16;
		var jump_glyph_right = jump_glyph_left + sprite_get_width(jump_glyph_sprite) * jump_glyph_scale;
		var jump_row_width = ceil(jump_glyph_right - 390 + 12);
		var jump_glyph_x = jump_glyph_left + sprite_get_xoffset(jump_glyph_sprite) * jump_glyph_scale;
		/* The row, glyph and reset share one measured layout. */
		draw_menu_checkmark(390, menu_y_double_jump_uses_jump_key + menu_y_offset, double_jump_label,
			"double_jump_uses_jump_key", global.player_double_jump_uses_jump_key[what_player], true,
			"", true, jump_row_width, 32, 390 + jump_row_width + 12);
		if (global.settings_sidebar_menu == "controller_settings")
		{
			scr_draw_gamepad_buttons(key_for_jump, jump_glyph_x, menu_y_double_jump_uses_jump_key + menu_y_offset + 16,
				jump_glyph_scale, c_white, 1, 1, 1, what_player);
		}
		else
		{
			draw_sprite_ext(jump_glyph_sprite, key_for_jump == noone ? 0 : key_for_jump, jump_glyph_x,
				menu_y_double_jump_uses_jump_key + menu_y_offset + 16, jump_glyph_scale, jump_glyph_scale, 0, c_white, 1);
		}
		
		draw_menu_checkmark(390, menu_y_down_is_also_crouch + menu_y_offset, l10n_text("Down is also crouch"), "down_is_also_crouch", global.player_down_is_also_crouch[what_player], true);
		draw_menu_checkmark(390, menu_y_double_tap_direction_to_run + menu_y_offset, l10n_text("Double-tap direction to run"), "double_tap_to_run", global.player_double_tap_to_run[what_player], true);
		draw_menu_checkmark(390, menu_y_always_run + menu_y_offset, l10n_text("Always run"), "always_run", global.player_run_toggle[what_player], false);
		draw_menu_checkmark(390, menu_y_double_tap_direction_to_dive + menu_y_offset, l10n_text("Double-tap direction to dive"), "double_tap_to_dive", global.player_double_tap_to_dive[what_player], false);
		draw_menu_checkmark(390, menu_y_cancel_dive_by_jump_or_dive + menu_y_offset, l10n_text("Cancel dive by pressing jump or dive"), "cancel_dive_by_jump_or_dive", global.player_cancel_dive_by_jump_or_dive[what_player], false);
		draw_menu_checkmark(390, menu_y_cancel_dive_by_opposite_direction + menu_y_offset, l10n_text("Cancel dive by pressing the opposite direction"), "cancel_dive_by_pressing_opposite_direction", global.player_cancel_dive_by_opposite_direction[what_player], false);
		draw_menu_checkmark(390, menu_y_down_and_jump_to_groundpound + menu_y_offset, l10n_text("Down + Jump to Ground Pound"), "down_and_jump_to_groundpound", global.player_down_and_jump_to_groundpound[what_player], false,
			l10n_text("Adds Down + Jump as a ground pound shortcut."));
		if (global.enable_option_for_pc)
		{
			if (global.settings_sidebar_menu == "controller_settings")
			{
				draw_menu_checkmark(390, menu_y_show_prompt_when_changing_controller + menu_y_offset, l10n_text("Show prompt when changing to gamepad"), "show_prompt_when_changing_controller", global.show_prompt_when_changing_to_gamepad, true);
			}
			else
			{
				draw_menu_checkmark(390, menu_y_show_prompt_when_changing_controller + menu_y_offset, l10n_text("Show prompt when changing to keyboard and mouse"), "show_prompt_when_changing_controller", global.show_prompt_when_changing_to_keyboard_and_mouse, true);
				menu_cursor_y_position_end = menu_y_show_prompt_when_changing_controller + 100;
			}
			draw_menu_checkmark(390, menu_y_always_show_gamepad_buttons + menu_y_offset, l10n_text("Always Show Gamepad Buttons"), "always_show_gamepad_buttons", global.always_show_gamepad_buttons, false);
		}

		if (global.settings_sidebar_menu == "controller_settings")
		{
			draw_menu_slider(420, menu_y_vibration_strength + menu_y_offset, l10n_text("Vibration Strength"), "vibration_strength", global.vibration_strength[what_player]);
			menu_cursor_y_position_end = menu_y_vibration_strength;
		}

		if (global.enable_option_for_pc)
		&& (global.settings_sidebar_menu == "controller_settings")
		&& (global.debug_screen)
		{
			if (global.chosen_controller_used[what_player] == 0) /* If you have chosen to autodetect controller, display the gamepad description */
			{
				draw_set_halign(fa_left);
				scr_draw_text_outlined(420, menu_y_chosen_controller_used + menu_y_offset + 70, scr_control_player_device_text(what_player), global.default_text_size, c_menu_outline, c_menu_fill, 1);
				draw_set_halign(fa_center);
			}

			scr_set_default_dropdown_description("chosen_controller_used", l10n_text("Auto Detect"), 0);
			draw_menu_dropdown(390, menu_y_chosen_controller_used + menu_y_offset, l10n_text("Chosen Controller Used"), "chosen_controller_used", global.chosen_controller_used[what_player],
			l10n_text("Auto Detect"),
			l10n_text("Xbox One"),
			l10n_text("Xbox Series X/S"),
			l10n_text("Switch (console)"),
			l10n_text("Playstation 4"),
			l10n_text("Playstation 5"), "", "", "", "", "", false, 0);
		}
		
		if (os_type != os_ios
		&& os_type != os_android)
		{
			scr_set_default_dropdown_description("show_controls", l10n_text("After 1 Second"), 1);
			draw_menu_dropdown(390, menu_y_show_controls + menu_y_offset, l10n_text("Show Controls"), "show_controls", global.player_show_controls[what_player],
			l10n_text("Never Show"),
			l10n_text("After 1 Second"),
			l10n_text("After 2 Seconds"),
			l10n_text("After 3 Seconds"),
			l10n_text("After 4 Seconds"),
			l10n_text("After 5 Seconds"),
			l10n_text("After 6 Seconds"),
			l10n_text("After 7 Seconds"),
			l10n_text("After 8 Seconds"),
			l10n_text("After 9 Seconds"),
			l10n_text("Always Show"), false, 1);
		}
		
		scr_set_default_dropdown_description("drop_from_rope", l10n_text("Down or Jump"), 1);
		draw_menu_dropdown(390, menu_y_drop_down_from_rope + menu_y_offset, l10n_text("Drop down from rope"), "drop_from_rope", global.player_drop_from_rope[what_player],
		l10n_text("Release Jump"),
		l10n_text("Down or Jump"),
		l10n_text("Only Down"),
		l10n_text("Only Jump"),
		l10n_text("Down + Jump"), "", "", "", "", "", "", false, 1);

		scr_set_default_dropdown_description("wall_jump_setting", l10n_text("When touching wall"), 1);
		draw_menu_dropdown(390, menu_y_wall_jump_setting + menu_y_offset, l10n_text("Wall Jump"), "wall_jump_setting", global.player_wall_jump_setting[what_player],
		l10n_text("Off"),
		l10n_text("When touching wall"),
		l10n_text("When holding towards the wall"), "", "", "", "", "", "", "", "", false, 1);
		#endregion /* Controls checkmarks and dropdown menu settings END */

		/* Have multiple remapping profiles that players can save and change to easily */
		remapping_player = clamp(remapping_player, 0, global.max_players - 1);
		var remapping_profile = global.player_profile[what_player];
		scr_set_default_dropdown_description("remap_select_profile", l10n_text("Profile 1"), 0);
		draw_menu_dropdown(390, 120 + controller_info_height + menu_y_offset, l10n_text("Remap This Profile"), "remap_select_profile", remapping_profile,
		l10n_text("Profile 1"),
		l10n_text("Profile 2"),
		l10n_text("Profile 3"),
		l10n_text("Profile 4"), "", "", "", "", "", "", "", false, 0); /* Remap Select Profile - Which profile do you want to remap the controls for? */
		remapping_player = draw_menu_left_right_buttons(490, 50 + menu_y_offset, 250, l10n_text("Player"), remapping_player, "remap_select_player", 1, false, +1, global.max_players - 1);
		remapping_player = clamp(remapping_player, 0, global.max_players - 1);
		if (global.settings_sidebar_menu == "controller_settings")
		{
			draw_set_halign(fa_left);
			draw_set_valign(fa_top);
			scr_draw_text_outlined(410, 102 + menu_y_offset, controller_info, controller_info_scale,
				c_menu_outline, c_menu_fill, 1);
			draw_set_valign(fa_middle);
		}

		if (menu == "remap_select_player") /* Update the character select sprites whenever you change which player to remap */
		{
			if (key_left)
			&& (!open_dropdown)
			&& (remapping_player > -1)
			{
				if (global.sprite_select_player[what_player] == noone)
				{
					scr_change_character_portrait();
				}
				menu_delay = 3;
			}
			else
			if (key_right)
			&& (!open_dropdown)
			&& (remapping_player < global.max_players)
			{
				if (global.sprite_select_player[what_player] == noone)
				{
					scr_change_character_portrait();
				}
				menu_delay = 3;
			}
		}

		#region /* Show the player when they can input a gamepad button to remap controls */
		if (input_key)
		{
			draw_set_alpha(1);
			draw_roundrect_color_ext(display_get_gui_width() * 0.5 - 350, 12, display_get_gui_width() * 0.5 + 350, 84, 50, 50, c_black, c_black, false);

			/* Text saying input gamepad button now for player */
			draw_set_halign(fa_center);
			scr_draw_text_outlined(display_get_gui_width() * 0.5, 32, l10n_text("INPUT NOW FOR PLAYER " + string(what_player)), global.default_text_size, c_menu_outline, c_menu_fill, 1);

			scr_draw_text_outlined(display_get_gui_width() * 0.5 - 10, 64, l10n_text("Buttons can be disabled using"), global.default_text_size, c_menu_outline, c_menu_fill, 1);
			if (global.controls_used_for_navigation == "gamepad" || global.always_show_gamepad_buttons)
			{
				scr_draw_gamepad_buttons(gp_start, display_get_gui_width() * 0.5 + (string_width(l10n_text("Buttons can be disabled using")) * 0.5), 64, 0.5, c_white, 1, 1, 1, what_player);
			}
			else
			{
				draw_sprite_ext(spr_keyboard_keys, vk_escape, display_get_gui_width() * 0.5 + (string_width(l10n_text("Buttons can be disabled using")) * 0.5) + 32, 64, 0.5, 0.5, 0, c_white, 1);
			}
		}
		#endregion /* Show the player when they can input a gamepad button to remap controls END */

		#region /* Menu Navigation */
		if (menu_delay == 0 && menu_joystick_delay == 0)
		&& (can_navigate)
		{

			#region /* Remap Select Player Navigation */
			if (menu == "remap_select_player")
			{
				if (key_up)
				&& (!open_dropdown)
				{
					if (global.settings_sidebar_menu == "controller_settings")
					{
						menu = "vibration_strength"
					}
					else
					if (global.enable_option_for_pc)
					{
						menu = "show_prompt_when_changing_controller";
					}
					else
					{
						menu = "show_controls";
					}
					menu_delay = 3;
				}
				else
				if (key_down)
				&& (!open_dropdown)
				{
					menu = "remap_select_profile";
					menu_delay = 3;
				}
			}
			#endregion /* Remap Select Player Navigation END */

			else

			#region /* Remap Select Profile Navigation */
			if (menu == "remap_select_profile")
			{
				if (key_up && !open_dropdown) {
					menu = "remap_select_player";
					menu_delay = 3;
				}
				else if (key_down && !open_dropdown) {
					if (allow_player_dive[what_player]) {
						menu = "remap_key_dive";
					}
					else {
						menu = "remap_key_jump";
					}
					menu_delay = 3;
				}
				else
				if ((key_up
				|| key_down)
				&& open_dropdown)
				{
					menu_delay = 3;
					var key_or_gamepad = 0;
					
					if (global.settings_sidebar_menu == "controller_settings")
					{
						key_or_gamepad = 1;
					}
					
					scr_save_player_control_profile(remapping_player + 1, key_or_gamepad);

					if (key_up
					&& global.player_profile[what_player] > 0)
					{
						global.player_profile[what_player]--;
					}
					else
					if (key_down
					&& global.player_profile[what_player] < 3)
					{
						global.player_profile[what_player]++;
					}
					
					scr_set_default_remapping_player_gamepad(what_player, false);
					scr_set_default_remapping_player_keyboard(what_player, false);
					scr_config_load();
				}
			}
			#endregion /* Remap Select Profile Navigation END */

			else

			#region /* Up Key is Jump Key Navigation */
			if (menu == "up_is_also_jump")
			{
				if (key_up)
				{
					menu = "remap_reset";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					if (allow_player_double_jump[what_player] >= 2)
					|| (allow_player_double_jump[what_player] == -1)
					{
						menu = "double_jump_uses_jump_key";
					}
					else
					{
						menu = "down_is_also_crouch";
					}
					menu_delay = 3;
				}
			}
			#endregion /* Up Key is Jump Key Navigation END */

			else

			#region /* Double Jump Uses Jump Key Navigation */
			if (menu == "double_jump_uses_jump_key")
			{
				if (key_up)
				{
					menu = "up_is_also_jump";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					if (allow_player_double_jump[what_player] >= 2 || allow_player_double_jump[what_player] == -1)
					&& (!global.player_double_jump_uses_jump_key[what_player])
					{
						menu = "remap_key_double_jump";
					}
					else
					{
						menu = "down_is_also_crouch";
					}
					menu_delay = 3;
				}
			}
			#endregion /* Double Jump Uses Jump Key Navigation END */

			else

			#region /* Remap key double jump */
			if (menu == "remap_key_double_jump")
			&& (!can_remap_key)
			&& (!input_key)
			{
				if (key_up)
				{
					menu = "double_jump_uses_jump_key";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "down_is_also_crouch";
					menu_delay = 3;
				}
			}
			#endregion /* Remap key double jump END */

			else

			#region /* Down Key is Crouch Key Navigation */
			if (menu == "down_is_also_crouch")
			{
				if (key_up)
				{
					if (allow_player_double_jump[what_player] >= 2 || allow_player_double_jump[what_player] == -1)
					{
						if (!global.player_double_jump_uses_jump_key[what_player])
						{
							menu = "remap_key_double_jump";
						}
						else
						{
							menu = "double_jump_uses_jump_key";
						}
					}
					else
					{
						menu = "up_is_also_jump";
					}
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "double_tap_to_run";
					menu_delay = 3;
				}
			}
			#endregion /* Up Key is Jump Key Navigation END */

			else

			#region /* Double Tap To Run Navigation */
			if (menu == "double_tap_to_run")
			{
				if (key_up)
				{
					menu = "down_is_also_crouch";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "always_run";
					menu_delay = 3;
				}
			}
			#endregion /* Double Tap To Run Navigation END */

			else

			#region /* Always Run Navigation */
			if (menu == "always_run")
			{
				if (key_up)
				{
					menu = "double_tap_to_run";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					if (allow_player_dive[what_player])
					{
						menu = "double_tap_to_dive";
					}
					else
					{
						menu = "down_and_jump_to_groundpound";
					}
					menu_delay = 3;
				}
			}
			#endregion /* Always Run Navigation END */

			else

			#region /* Double tap to dive Navigation */
			if (menu == "double_tap_to_dive")
			{
				if (key_up)
				{
					menu = "always_run";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					if (allow_player_dive[what_player])
					{
						menu = "cancel_dive_by_jump_or_dive";
					}
					else
					{
						menu = "down_and_jump_to_groundpound";
					}
					menu_delay = 3;
				}
			}
			#endregion /* Double tap to dive Navigation END */

			else

			#region /* Cancel dive by pressing the jump or dive key Navigation */
			if (menu == "cancel_dive_by_jump_or_dive")
			{
				if (key_up)
				{
					if (allow_player_dive[what_player])
					{
						menu = "double_tap_to_dive";
					}
					else
					{
						menu = "always_run";
					}
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					if (allow_player_dive[what_player])
					{
						menu = "cancel_dive_by_pressing_opposite_direction";
					}
					else
					{
						menu = "down_and_jump_to_groundpound";
					}
					menu_delay = 3;
				}
			}
			#endregion /* Cancel dive by pressing the jump or dive key Navigation END */

			else

			#region /* Cancel dive by pressing the opposite direction Navigation */
			if (menu == "cancel_dive_by_pressing_opposite_direction")
			{
				if (key_up)
				{
					if (allow_player_dive[what_player])
					{
						menu = "cancel_dive_by_jump_or_dive";
					}
					else
					{
						menu = "always_run";
					}
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "down_and_jump_to_groundpound";
					menu_delay = 3;
				}
			}
			#endregion /* Cancel dive by pressing the opposite direction Navigation END */

			else

			#region /* Down + Jump to Ground Pound Navigation */
			if (menu == "down_and_jump_to_groundpound")
			{
				if (key_up)
				{
					if (allow_player_dive[what_player])
					{
						menu = "cancel_dive_by_pressing_opposite_direction";
					}
					else
					{
						menu = "always_run";
					}
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					menu = "wall_jump_setting";
					menu_delay = 3;
				}
			}
			#endregion /* Down + Jump to Ground Pound Navigation END */

			else

			#region /* Navigate Wall Jump Setting */
			if (menu == "wall_jump_setting")
			{
				if (key_up)
				&& (!open_dropdown)
				{
					menu = "down_and_jump_to_groundpound";
					menu_delay = 3;
				}
				else
				if (key_down)
				&& (!open_dropdown)
				{
					menu = "drop_from_rope";
					menu_delay = 3;
				}
				else
				if (key_up)
				&& (open_dropdown)
				&& (global.player_wall_jump_setting[what_player] > 0)
				{
					global.player_wall_jump_setting[what_player]--;
					menu_delay = 3;
				}
				else
				if (key_down)
				&& (open_dropdown)
				&& (global.player_wall_jump_setting[what_player] < 2)
				{
					global.player_wall_jump_setting[what_player]++;
					menu_delay = 3;
				}
			}
			#endregion /* Navigate Wall Jump Setting END */

			else

			#region /* Navigate Drop From Rope Setting */
			if (menu == "drop_from_rope")
			{
				if (key_up)
				&& (!open_dropdown)
				{
					menu = "wall_jump_setting";
					menu_delay = 3;
				}
				else
				if (key_down)
				&& (!open_dropdown)
				{
					menu = "show_controls";
					menu_delay = 3;
				}
				else
				if (key_up)
				&& (open_dropdown)
				&& (global.player_drop_from_rope[what_player] > 0)
				{
					global.player_drop_from_rope[what_player]--;
					menu_delay = 3;
				}
				else
				if (key_down)
				&& (open_dropdown)
				&& (global.player_drop_from_rope[what_player] < 4)
				{
					global.player_drop_from_rope[what_player]++;
					menu_delay = 3;
				}
			}
			#endregion /* Navigate Drop From Rope Setting END */

			else

			#region /* Navigate Show Controls Settings */
			if (menu == "show_controls")
			{
				if (key_up)
				&& (!open_dropdown)
				{
					menu = "drop_from_rope";
					menu_delay = 3;
				}
				else
				if (key_down)
				&& (!open_dropdown)
				{
					if (global.enable_option_for_pc)
					{
						menu = "show_prompt_when_changing_controller";
					}
					else
					if (global.settings_sidebar_menu == "controller_settings")
					{
						menu = "vibration_strength"
					}
					else
					{
						menu = "remap_select_player";
					}
					menu_delay = 3;
				}
				else
				if (key_up)
				&& (open_dropdown)
				&& (global.player_show_controls[what_player] > 0)
				{
					global.player_show_controls[what_player]--;
					menu_delay = 3;
				}
				else
				if (key_down)
				&& (open_dropdown)
				&& (global.player_show_controls[what_player] < 10)
				{
					global.player_show_controls[what_player]++;
					menu_delay = 3;
				}
			}
			#endregion /* Navigate Show Controls Settings END */

			else

			#region /* Show prompt when changing controller Navigation */
			if (menu == "show_prompt_when_changing_controller")
			{
				if (key_up)
				{
					menu = "show_controls";
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					if (global.settings_sidebar_menu == "controller_settings")
					&& (global.enable_option_for_pc)
					{
						menu = "always_show_gamepad_buttons";
					}
					else
					if (global.settings_sidebar_menu == "controller_settings")
					{
						menu = "vibration_strength"
					}
					else
					{
						menu = "remap_select_player";
					}
					menu_delay = 3;
				}
			}
			#endregion /* Show prompt when changing controller Navigation END */

			else

			#region /* Always Show Gamepad Buttons Navigation */
			if (menu == "always_show_gamepad_buttons")
			{
				if (key_up)
				{
					if (global.enable_option_for_pc)
					{
						menu = "show_prompt_when_changing_controller"
					}
					else
					{
						menu = "show_controls";
					}
					menu_delay = 3;
				}
				else
				if (key_down)
				{
					if (global.settings_sidebar_menu == "controller_settings")
					&& (global.enable_option_for_pc)
					&& (global.debug_screen)
					{
						menu = "chosen_controller_used"
					}
					else
					if (global.settings_sidebar_menu == "controller_settings")
					{
						menu = "vibration_strength"
					}
					else
					{
						menu = "remap_select_player";
					}
					menu_delay = 3;
				}
			}
			#endregion /* Always Show Gamepad Buttons Navigation END */

			else

			#region /* Navigate Chosen Controller Used Settings */
			if (menu == "chosen_controller_used")
			{
				if (key_up)
				&& (!open_dropdown)
				{
					if (global.settings_sidebar_menu == "controller_settings")
					&& (global.enable_option_for_pc)
					{
						menu = "always_show_gamepad_buttons";
					}
					else
					if (global.enable_option_for_pc)
					{
						menu = "show_prompt_when_changing_controller";
					}
					else
					{
						menu = "show_controls";
					}
					menu_delay = 3;
				}
				else
				if (key_down)
				&& (!open_dropdown)
				{
					if (global.settings_sidebar_menu == "controller_settings")
					{
						menu = "vibration_strength"
					}
					else
					{
						menu = "remap_select_player";
					}
					menu_delay = 3;
				}
				else
				if (key_up)
				&& (open_dropdown)
				&& (global.chosen_controller_used[what_player] > 0)
				&& (global.debug_screen)
				{
					global.chosen_controller_used[what_player]--;
					menu_delay = 3;
					set_controller_sprites_to_use();
				}
				else
				if (key_down)
				&& (open_dropdown)
				&& (global.chosen_controller_used[what_player] < 5)
				&& (global.debug_screen)
				{
					global.chosen_controller_used[what_player]++;
					menu_delay = 3;
					set_controller_sprites_to_use();
				}
			}
			#endregion /* Navigate Show Controls Settings END */

			else

			#region /* Navigate Vibration Strength Settings */
			if (menu == "vibration_strength")
			{
				if (key_up)
				&& (!open_dropdown)
				{
					if (global.settings_sidebar_menu == "controller_settings")
					&& (global.enable_option_for_pc)
					{
						if (global.debug_screen)
						{
							menu = "chosen_controller_used";
						}
						else
						if (global.settings_sidebar_menu == "controller_settings")
						&& (global.enable_option_for_pc)
						{
							menu = "always_show_gamepad_buttons";
						}
						else
						if (global.enable_option_for_pc)
						{
							menu = "show_prompt_when_changing_controller";
						}
						else
						{
							menu = "show_controls";
						}
					}
					else
					if (global.enable_option_for_pc)
					{
						menu = "show_prompt_when_changing_controller";
					}
					else
					{
						menu = "show_controls";
					}
					menu_delay = 3;
				}
				else
				if (key_down)
				&& (!open_dropdown)
				{
					menu = "remap_select_player";
					menu_delay = 3;
				}
				else
				if (key_left)
				&& (!open_dropdown)
				&& (global.vibration_strength[what_player] > 0)
				{
					global.vibration_strength[what_player] -= 0.05;
					menu_delay = 3;
				}
				else
				if (key_right)
				&& (!open_dropdown)
				&& (global.vibration_strength[what_player] < 1)
				{
					global.vibration_strength[what_player] += 0.05;
					menu_delay = 3;
				}
			}
			#endregion /* Navigate Vibration Strength Settings END */

		}

		#region /* Accept */
		if (key_accept_pressed || mouse_check_button_released(mb_left) && mouse_get_x > 370)
		&& (menu_delay == 0 && menu_joystick_delay == 0)
		{
			menu_delay = 3;
			if (menu == "up_is_also_jump") {
				global.player_up_is_also_jump[what_player] = !global.player_up_is_also_jump[what_player];
			}
			if (menu == "double_jump_uses_jump_key") {
				global.player_double_jump_uses_jump_key[what_player] = !global.player_double_jump_uses_jump_key[what_player];
			}
			if (menu == "down_is_also_crouch") {
				global.player_down_is_also_crouch[what_player] = !global.player_down_is_also_crouch[what_player];
			}
			if (menu == "double_tap_to_run") {
				global.player_double_tap_to_run[what_player] = !global.player_double_tap_to_run[what_player];
			}
			if (menu == "always_run") {
				global.player_run_toggle[what_player] = !global.player_run_toggle[what_player];
			}
			if (menu == "double_tap_to_dive") {
				global.player_double_tap_to_dive[what_player] = !global.player_double_tap_to_dive[what_player];
			}
			if (menu == "cancel_dive_by_jump_or_dive") {
				global.player_cancel_dive_by_jump_or_dive[what_player] = !global.player_cancel_dive_by_jump_or_dive[what_player];
			}
			if (menu == "cancel_dive_by_pressing_opposite_direction") {
					global.player_cancel_dive_by_opposite_direction[what_player] = !global.player_cancel_dive_by_opposite_direction[what_player];
			}
			if (menu == "down_and_jump_to_groundpound") {
				global.player_down_and_jump_to_groundpound[what_player] = !global.player_down_and_jump_to_groundpound[what_player];
			}
			if (menu == "show_prompt_when_changing_controller") {
				if (global.settings_sidebar_menu == "controller_settings") {
					global.show_prompt_when_changing_to_gamepad = !global.show_prompt_when_changing_to_gamepad;
				}
				else {
					global.show_prompt_when_changing_to_keyboard_and_mouse = !global.show_prompt_when_changing_to_keyboard_and_mouse;
				}
			}
			if (menu == "always_show_gamepad_buttons") {
				global.always_show_gamepad_buttons = !global.always_show_gamepad_buttons;
			}
		}
		#endregion /* Accept END */

		#endregion /* Menu Navigation END */

	}
	#endregion /* Controls Options END */

}

/* Show only a live routed controller as available to this player. */
function scr_control_player_device_text(_player)
{
	var _port = scr_controller_player_port(_player);
	/* Windows runner ports can be sparse, including DirectInput ports 4-11. */
	var _port_limit = scr_device_get_device_count();
	if (os_type == os_windows) _port_limit = max(12, _port_limit);
	var _status = l10n_text("Not assigned");
	if (_port >= 0 && _port < _port_limit && scr_device_is_connected(_port))
	{
		var _description = string(scr_device_get_description(_port));
		if (_description == "") _description = l10n_text("Controller");
		_status = _description + " (" + l10n_text("Port") + " " + string(_port) + ")";
	}
	else if (global.player_can_play[_player])
	{
		/* Only the eight-seat router records a controller reservation. */
		if (variable_global_exists("local_player_router"))
		{
			var _router = global.local_player_router;
			if (_player < array_length(_router.ports) && _router.ports[_player] >= 0)
			{
				var _reserved_port = _router.ports[_player];
				if (_reserved_port >= _port_limit || !scr_device_is_connected(_reserved_port))
					_status = l10n_text("Disconnected");
				else
				{
					var _reserved_description = string(scr_device_get_description(_reserved_port));
					if (_reserved_description == "") _reserved_description = l10n_text("Controller");
					_status = _reserved_description + " (" + l10n_text("Port") + " " + string(_reserved_port)
						+ ") - " + l10n_text("Release and press Start to reconnect");
				}
			}
		}
	}
	return l10n_text("Controller") + ": " + _status;
}

/* Check keyboard profiles not covered by the original three-player warnings. */
function scr_keyboard_conflict_in_remaining_players(_bindings, _max_players, _selected, _key, _other1, _other2, _other3, _actions)
{
	if (_key <= 0) return false;
	for (var _player = 1; _player <= _max_players; _player++)
	{
		if (_player == _selected || _player == _other1 || _player == _other2 || _player == _other3) continue;
		for (var _column = 1; _column <= 2; _column++)
		{
			for (var _index = 0; _index < array_length(_actions); _index++)
			{
				if (_bindings[_player][_column][_actions[_index]] == _key) return true;
			}
		}
	}
	return false;
}
