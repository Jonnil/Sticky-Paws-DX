function scr_cant_use_controller_notification()
{
	if (!variable_instance_exists(self, "show_player_controller_cant_use"))
	{
		for(var p = 1; p <= global.max_players; p += 1)
		{
			show_player_controller_cant_use[p] = 0;
			show_player_controller_cant_use_y[p] = display_get_gui_height() * 2;
		}
	}

	/* The title menu uses P1 while the pause menu uses the pause owner. */
	var menu_owner_player = room == rm_pause ? clamp(global.pause_player + 1, 1, global.max_players) : 1;
	var character_select_active = in_character_select_menu && !in_settings && no_players_are_inputting_names
		&& (menu == "select_character" || menu == "back_from_character_select"
			|| menu == "manage_character" || menu == "online_character_list");

	for (var i = 1; i <= global.max_players; i++)
	{
		/* Each player can join or operate their own visible selector. Shared
		   dialogs and name entry still belong to their menu controller. */
		var own_character_menu = character_select_active
			&& (player_accept_selection[i] <= -1 || (character_select_visible[i]
				&& (player_menu[i] == "select_character" || player_menu[i] == "select_skin"
					|| player_menu[i] == "select_voicepack" || player_menu[i] == "select_name")));
		if (own_character_menu)
		{
			/* A warning raised in the previous menu must not linger here. */
			show_player_controller_cant_use[i] = 0;
			show_player_controller_cant_use_y[i] = display_get_gui_height() * 2;
			continue;
		}
		if (scr_device_is_connected(scr_controller_player_port(i)))
		{

			#region /* Detect when a player is trying to use the controller when they can't */
			if (menu_owner_player != i)
			&& (scr_device_is_connected(global.player_slot[i]))
			{
				if (scr_device_button_check(global.player_slot[i], gp_face1))
				|| (scr_device_button_check(global.player_slot[i], gp_face2))
				|| (scr_device_button_check(global.player_slot[i], gp_face3))
				|| (scr_device_button_check(global.player_slot[i], gp_face4))
				{
					show_player_controller_cant_use[i] = 60;
				}
			}
			#endregion /* Detect when a player is trying to use the controller when they can't END */

			#region /* Hide and show controllers that can't be used */
			if (show_player_controller_cant_use[i] > 0)
			{
				show_player_controller_cant_use_y[i] = lerp(show_player_controller_cant_use_y[i], display_get_gui_height() - 32, 0.1);
				show_player_controller_cant_use[i]--;
			}
			else
			{
				show_player_controller_cant_use_y[i] = lerp(show_player_controller_cant_use_y[i], display_get_gui_height() * 2, 0.1);
			}
			#endregion /* Hide and show controllers that can't be used END */

			#region /* Draw the controllers that can't be used */
			if (show_player_controller_cant_use_y[i] < display_get_gui_height() + 64)
			{
				draw_set_halign(fa_center);
				scr_draw_text_outlined(
					display_get_gui_width() * 0.5,
					show_player_controller_cant_use_y[i] - 16,
					l10n_text("Player " + string(i) + " can't control menu"),
					global.default_text_size * 0.75,
					c_black,
					global.player_color[i],
					1
				);

				/* Notification spacing must not change character-select hit positions */
				var icon_offset = ((i - 0.5) / global.max_players - 0.5) * 150;
				draw_sprite_ext(spr_icon_gamepad, 0, display_get_gui_width() * 0.5 + icon_offset, show_player_controller_cant_use_y[i], 1, 1, 0, global.player_color[i], 1);
			}
			#endregion /* Draw the controllers that can't be used END */

		}
	}
}
