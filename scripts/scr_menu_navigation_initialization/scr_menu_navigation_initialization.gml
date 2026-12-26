function scr_menu_navigation_initialization(key_direction_hold_press_release = 0, only_player_one_can_navigate = false, editor_controller_player = 0)
{
	/* Wall-clock time can advance between Step and individual Draw helpers. */
	if (!variable_instance_exists(self, "setting_reset_frame")) setting_reset_frame = 0;
	setting_reset_frame++;

	#region /* Menu Navigation Controls */

	key_up = noone;
	key_left = noone;
	key_right = noone;
	key_down = noone;
	key_accept_pressed = noone;
	key_accept_hold = noone;
	key_accept_released = noone;
	key_back_pressed = noone;

	if (scr_block_menu_input_for_network_request())
	{
		key_up = false;
		key_left = false;
		key_right = false;
		key_down = false;
		key_accept_pressed = false;
		key_accept_hold = false;
		key_accept_released = false;
		key_back_pressed = false;
		return;
	}

	var what_player = 1;

	if (room == rm_pause && !only_player_one_can_navigate)
	{
		/* Pause ownership also applies to Options opened inside the pause room. */
		what_player = clamp(global.pause_player + 1, 1, global.max_players);
	}
	else
	{
		for(var i = 1; i <= global.max_players; i += 1)
		{
			if (global.player_can_play[i]
			|| i == 1 && only_player_one_can_navigate)
			{
				what_player = i;
				break; /* exit the loop if conditions are met */
			}
		}
	}
	if (editor_controller_player >= 1 && editor_controller_player <= global.max_players)
	{
		what_player = editor_controller_player;
	}

	key_up = scr_key_initialize(key_up, key_direction_hold_press_release, what_player, action.up);
	key_left = scr_key_initialize(key_left, key_direction_hold_press_release, what_player, action.left);
	key_right = scr_key_initialize(key_right, key_direction_hold_press_release, what_player, action.right);
	key_down = scr_key_initialize(key_down, key_direction_hold_press_release, what_player, action.down);
	/* Key Accept Pressed */ key_accept_pressed = scr_key_initialize(key_accept_pressed, 1, what_player, action.accept) || (keyboard_check_pressed(vk_space));
	/* Key Accept Hold */ key_accept_hold = scr_key_initialize(key_accept_hold, 0, what_player, action.accept) || (keyboard_check(vk_space));
	/* Key Accept Released */ key_accept_released = scr_key_initialize(key_accept_released, 2, what_player, action.accept) || (keyboard_check_released(vk_space));
	/* Key Back Pressed */ key_back_pressed = scr_key_initialize(key_back_pressed, 1, what_player, action.back) || (keyboard_check_pressed(vk_escape));
	/* The editor's fallback controller must not disable P1's keyboard or mouse bindings. */
	if (editor_controller_player > 1)
	{
		key_up = key_up || scr_key_initialize(key_up, key_direction_hold_press_release, 1, action.up, false);
		key_left = key_left || scr_key_initialize(key_left, key_direction_hold_press_release, 1, action.left, false);
		key_right = key_right || scr_key_initialize(key_right, key_direction_hold_press_release, 1, action.right, false);
		key_down = key_down || scr_key_initialize(key_down, key_direction_hold_press_release, 1, action.down, false);
		key_accept_pressed = key_accept_pressed || scr_key_initialize(key_accept_pressed, 1, 1, action.accept, false);
		key_accept_hold = key_accept_hold || scr_key_initialize(key_accept_hold, 0, 1, action.accept, false);
		key_accept_released = key_accept_released || scr_key_initialize(key_accept_released, 2, 1, action.accept, false);
		key_back_pressed = key_back_pressed || scr_key_initialize(key_back_pressed, 1, 1, action.back, false);
	}
	setting_reset_input_player = what_player;
	/* Pre-consume reset clicks before legacy raw mouse-release menu handlers. */
	scr_menu_setting_reset_input(what_player);
	#endregion /* Menu Navigation Controls END */

}
