function scr_set_default_remapping_player_gamepad(what_player = 1, save_default_controls_to_config = false)
{

	#region /* Player Gamepad Remapping */

	scr_apply_default_player_bindings(inp.gp, what_player);

	global.player_up_is_also_jump[what_player] = false;
	global.player_double_jump_uses_jump_key[what_player] = true;
	global.player_down_is_also_crouch[what_player] = true;
	global.player_double_tap_to_run[what_player] = true;
	global.player_run_toggle[what_player] = false;
	global.player_double_tap_to_dive[what_player] = false;
	global.player_cancel_dive_by_jump_or_dive[what_player] = false;
	global.player_cancel_dive_by_opposite_direction[what_player] = false;
	global.player_down_and_jump_to_groundpound[what_player] = false;
	global.player_wall_jump_setting[what_player] = 1;
	global.player_drop_from_rope[what_player] = 1;
	global.player_show_controls[what_player] = 1; /* Set to 1 to show after 1 second, so everyone will learn the controls. Set to 0 for best performance */
	#endregion /* Player Gamepad Remapping END */

	#region /* After setting the gamepad controls back to default, save these settings in config */
	if (save_default_controls_to_config) {
		scr_save_player_control_profile(what_player, 1);
	}
	#endregion /* After setting the gamepad controls back to default, save these settings in config END */

}

function scr_set_default_remapping_player_keyboard(what_player = 1, save_default_controls_to_config = false)
{

	#region /* Player Key Remapping */

	scr_apply_default_player_bindings(inp.key, what_player);

	global.player_up_is_also_jump[what_player] = false;
	global.player_double_jump_uses_jump_key[what_player] = true;
	global.player_down_is_also_crouch[what_player] = true;
	global.player_double_tap_to_run[what_player] = true;
	global.player_run_toggle[what_player] = false;
	global.player_double_tap_to_dive[what_player] = false;
	global.player_cancel_dive_by_jump_or_dive[what_player] = false;
	global.player_cancel_dive_by_opposite_direction[what_player] = false;
	global.player_down_and_jump_to_groundpound[what_player] = false;
	global.player_wall_jump_setting[what_player] = 1;
	global.player_drop_from_rope[what_player] = 1;
	global.player_show_controls[what_player] = 1; /* Set to 1 to show after 1 second, so everyone will learn the controls. Set to 0 for best performance */
	#endregion /* Player Keyboard Remapping END */

	#region /* After setting the keyboard controls back to default, save these settings in config */
	if (save_default_controls_to_config) {
		scr_save_player_control_profile(what_player, 0);
	}
	#endregion /* After setting the keyboard controls back to default, save these settings in config END */

}

/* Read one authored binding without changing a player, profile or saved setting. */
function scr_get_default_player_binding(input_type, what_player, key_number, player_action)
{
	if (!is_numeric(input_type) || !is_numeric(what_player)
	|| !is_numeric(key_number) || !is_numeric(player_action)) return undefined;
	if (what_player < 1 || what_player > global.max_players || floor(what_player) != what_player
	|| (key_number != 1 && key_number != 2)) return undefined;

	if (input_type == inp.gp)
	{
		switch (player_action)
		{
			case action.dive: return key_number == 1 ? gp_face3 : noone;
			case action.jump: return key_number == 1 ? gp_face1 : noone;
			case action.double_jump: return key_number == 1 ? gp_face1 : noone;
			case action.crouch: return key_number == 1 ? gp_padd : JOYSTICK_VALUE.JOYLEFT_DOWN;
			case action.crouch_toggle: return noone;
			case action.run: return key_number == 1 ? gp_face3 : gp_shoulderrb;
			case action.run_toggle: return noone;
			case action.left: return key_number == 1 ? gp_padl : JOYSTICK_VALUE.JOYLEFT_LEFT;
			case action.right: return key_number == 1 ? gp_padr : JOYSTICK_VALUE.JOYLEFT_RIGHT;
			case action.down: return key_number == 1 ? gp_padd : JOYSTICK_VALUE.JOYLEFT_DOWN;
			case action.up: return key_number == 1 ? gp_padu : JOYSTICK_VALUE.JOYLEFT_UP;
			case action.tongue: return noone;
			case action.zoom_in: return key_number == 1 ? JOYSTICK_VALUE.JOYRIGHT_UP : noone;
			case action.zoom_out: return key_number == 1 ? JOYSTICK_VALUE.JOYRIGHT_DOWN : noone;
			case action.accept: return key_number == 2 ? noone : (os_type == os_switch ? gp_face2 : gp_face1);
			case action.back: return key_number == 2 ? noone : (os_type == os_switch ? gp_face1 : gp_face2);
		}
	}
	else
	if (input_type == inp.key)
	{
		var keyboard_default = undefined;
		switch (player_action)
		{
			case action.dive: keyboard_default = key_number == 1 ? ord("X") : noone; break;
			case action.jump: keyboard_default = key_number == 1 ? ord("Z") : vk_space; break;
			case action.double_jump: keyboard_default = key_number == 1 ? ord("Z") : vk_space; break;
			case action.crouch: keyboard_default = key_number == 1 ? vk_down : vk_shift; break;
			case action.crouch_toggle: keyboard_default = noone; break;
			case action.run: keyboard_default = key_number == 1 ? vk_lcontrol : ord("X"); break;
			case action.run_toggle: keyboard_default = key_number == 1 ? 20 : noone; break;
			case action.left: keyboard_default = key_number == 1 ? vk_left : ord("A"); break;
			case action.right: keyboard_default = key_number == 1 ? vk_right : ord("D"); break;
			case action.down: keyboard_default = key_number == 1 ? vk_down : ord("S"); break;
			case action.up: keyboard_default = key_number == 1 ? vk_up : ord("W"); break;
			case action.tongue: keyboard_default = noone; break;
			case action.zoom_in: keyboard_default = key_number == 1 ? 187 : vk_add; break;
			case action.zoom_out: keyboard_default = key_number == 1 ? 189 : vk_subtract; break;
			case action.accept: keyboard_default = key_number == 1 ? ord("Z") : vk_enter; break;
			case action.back: keyboard_default = key_number == 1 ? ord("X") : vk_backspace; break;
		}
		if (!is_undefined(keyboard_default)) return what_player == 1 ? keyboard_default : noone;
	}

	return undefined;
}

/* Startup and the existing full-player reset share the same authored bindings. */
function scr_apply_default_player_bindings(input_type, what_player)
{
	var binding_actions = [action.dive, action.jump, action.double_jump, action.crouch,
		action.crouch_toggle, action.run, action.run_toggle, action.left, action.right,
		action.down, action.up, action.tongue, action.zoom_in, action.zoom_out, action.accept, action.back];
	for (var key_number = 1; key_number <= 2; key_number++)
	{
		for (var action_index = 0; action_index < array_length(binding_actions); action_index++)
		{
			var player_action = binding_actions[action_index];
			global.player_[input_type][what_player][key_number][player_action] =
				scr_get_default_player_binding(input_type, what_player, key_number, player_action);
		}
	}
}
