var get_window_height = display_get_gui_height();
var get_window_width = display_get_gui_width();
var mouse_get_x = device_mouse_x_to_gui(0);
var mouse_get_y = device_mouse_y_to_gui(0);

#region /* Game Over */
if (global.player_lives <= 0)
{

	#region /* When you get a game over, reset checkpoints */
	global.checkpoint_x = 0;
	global.checkpoint_y = 0;
	global.checkpoint_millisecond = 0;
	global.checkpoint_second = 0;
	global.checkpoint_minute = 0;
	global.checkpoint_realmillisecond = 0;
	if (!game_over_checkpoint_cleared && !global.big_collectible_test_override && !global.doing_clear_check_level && !global.doing_clear_check_character)
	{
		var level_name = scr_level_progress_section();
		if (global.character_select_in_this_menu == "main_game")
		{
			scr_save_ini_open(game_save_id + "save_file/file" + string(global.file) + ".ini");
		}
		else
		{
			scr_save_ini_open(scr_level_progress_path());
		}
		ini_key_delete(level_name, "checkpoint_x");
		ini_key_delete(level_name, "checkpoint_y");
		ini_key_delete(level_name, "checkpoint_what_player");
		ini_key_delete(level_name, "checkpoint_direction");
		ini_key_delete(level_name, "checkpoint_millisecond");
		ini_key_delete(level_name, "checkpoint_second");
		ini_key_delete(level_name, "checkpoint_minute");
		ini_key_delete(level_name, "checkpoint_realmillisecond");
		ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
		game_over_checkpoint_cleared = true;
	}
	#endregion /* When you get a game over, reset checkpoints END */

	draw_set_halign(fa_center);
	if (iris_xscale <= 0.3)
	{
		game_over_sprite_y = lerp(game_over_sprite_y, get_window_height * 0.5 + 170, 0.07);
		game_over_text_y = lerp(game_over_text_y, get_window_height * 0.5 - 180, 0.1);
	}

	if (sprite_game_over_character_portrait > noone)
	{
		draw_sprite(sprite_game_over_character_portrait, image_index, get_window_width * 0.5, game_over_sprite_y);
	}

	draw_sprite(spr_game_over_text, image_index, get_window_width * 0.5, game_over_text_y);

	#region /* Continue / Quit from Game Over */
	if (game_over_text_y >= get_window_height * 0.5 - 190)
	{
		draw_menu_button(get_window_width * 0.5 - 370 - game_over_menu_seperation_distance, get_window_height - game_over_menu_y, l10n_text("Continue"), "continue", "continue");
		
		var quit_to_title_name = "Quit to Map";
		
		if (global.go_to_menu_when_going_back_to_title == "online_download_list_load")
		{
			quit_to_title_name = "Quit to Online Level List";
		}
		else
		if (global.character_select_in_this_menu == "level_editor")
		{
			quit_to_title_name = "Quit to Level Select";
		}
		
		draw_menu_button(get_window_width * 0.5 + game_over_menu_seperation_distance, get_window_height - game_over_menu_y, l10n_text(string(quit_to_title_name)), "quit", "quit", c_red);

		var player_changes_choice = false;
		var player_accepts_choice = false;
		for (var player_number = 1; player_number <= global.max_players; player_number++)
		{
			var player_port = scr_controller_player_port(player_number);
			for (var binding = 1; binding <= 2; binding++)
			{
				var left_key = global.player_[inp.key][player_number][binding][action.left];
				var right_key = global.player_[inp.key][player_number][binding][action.right];
				var accept_key = global.player_[inp.key][player_number][binding][action.accept];
				if ((left_key > 0 && keyboard_check_pressed(left_key))
				|| (right_key > 0 && keyboard_check_pressed(right_key))) player_changes_choice = true;
				if (accept_key > 0 && keyboard_check_pressed(accept_key)) player_accepts_choice = true;
				if (player_port >= 0 && scr_device_is_connected(player_port))
				{
					var accept_button = global.player_[inp.gp][player_number][binding][action.accept];
					if (accept_button != noone && scr_device_button_check_pressed(player_port, accept_button)) player_accepts_choice = true;
				}
			}
			if (player_port >= 0 && scr_device_is_connected(player_port))
			{
				if (scr_device_button_check_pressed(player_port, gp_padl)
				|| scr_device_button_check_pressed(player_port, gp_padr)
				|| abs(scr_device_axis_value(player_port, gp_axislh)) > 0.3) player_changes_choice = true;
			}
		}

		if (player_changes_choice)
		{
			if (menu_delay == 0 && menu_joystick_delay == 0)
			{
				if (menu == "continue")
				{
					menu = "quit";
					menu_delay = 3;
				}
				else
				if (menu == "quit")
				{
					menu = "continue";
					menu_delay = 3;
				}
			}
		}

		if (keyboard_check_pressed(vk_enter))
		|| (keyboard_check_pressed(vk_space))
		|| (player_accepts_choice)
		|| (menu == "continue")
		&& (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 - 370 - game_over_menu_seperation_distance, get_window_height - game_over_menu_y + 2, get_window_width * 0.5 - 370 + 370 - game_over_menu_seperation_distance, get_window_height - game_over_menu_y + 41))
		&& (mouse_check_button_released(mb_left))
		|| (menu == "quit")
		&& (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 + game_over_menu_seperation_distance, get_window_height - game_over_menu_y + 2, get_window_width * 0.5 + 370 + game_over_menu_seperation_distance, get_window_height - game_over_menu_y + 41))
		&& (mouse_check_button_released(mb_left))
		{

			#region /* Click Menu */
			global.player_lives = 5 * global.playergame; /* Add 5 lives times the amount of players playing. So 2 players = 10, 3 players = 15, 4 players = 20, and so on */
			if (global.character_select_in_this_menu == "main_game" && !global.big_collectible_test_override && !global.doing_clear_check_level && !global.doing_clear_check_character)
			{
				scr_save_ini_open(game_save_id + "save_file/file" + string(global.file) + ".ini");
				ini_write_real("Player", "lives", global.player_lives);
				ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
			}

			#region /* Reset Level */
			global.timeattack_realmillisecond = 0;
			global.level_score = 0;
			scr_save_level();
			audio_stop_all();

			#region /* Go to level editor if you die in level editor */
			if (global.character_select_in_this_menu == "level_editor")
			{
				global.play_edited_level = false;
			}
			#endregion /* Go to level editor if you die in level editor END */

			if (menu == "quit")
			{
				room_persistent = false; /* Turn OFF Room Persistency */
				if (global.character_select_in_this_menu == "level_editor")
				{
					room_goto(rm_title);
				}
				else
				{
					global.quit_level = true; /* Quit level and go to map screen */
					room_goto(rm_world);
				}
			}
			else
			{
				room_restart();
			}

			#endregion /* Reset Level END */

			#endregion /* Click Menu END */

		}
	}
	#endregion /* Continue / Quit from Game Over END */

}
#endregion /* Game Over END */

#region /* Draw loading screen when reloading level */
if (iris_xscale <= 0.01)
&& (global.player_lives >= 1)
{
	if (global.enable_transitions)
	{
		draw_rectangle_color(0, 0, get_window_width, get_window_height, c_black, c_black, c_black, c_black, false); /* Make the screen completly black in Draw GUI whenever the iris is small enough, to make sure that effects are completly hidden */
	}
	scr_draw_loading(1);
}
#endregion /* Draw loading screen when reloading level END */
