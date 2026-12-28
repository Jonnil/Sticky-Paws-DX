/* Keep pickup rotation and bobbing on the game's unpaused Step clock */
if (!global.pause && !global.goal_active)
{
	pickup_model_time += 1 / game_get_speed(gamespeed_fps);
}

/* Script functions */
scr_set_screen_size();
scr_set_controls_used_to_navigate();
scr_zoom_camera_controls();
scr_toggle_fullscreen();
scr_resize_application_surface();
scr_audio_update_underwater_music_transition();
scr_ability_notice_step();

if (!have_set_numbers) /* Have to set numbers in step event like this for it to work in every case */
{
	have_set_numbers = true;

	#region /* Set big collectible numbers for every big collectible */
	scr_big_collectible_assign_numbers();
	#endregion /* Set big collectible numbers for every big collectible END */

	#region /* Set key fragment numbers for every key fragment */
	for(set_all_key_fragment = 0; set_all_key_fragment < instance_number(obj_key_fragment_number) + 1; set_all_key_fragment += 1)
	{
		if (instance_number(obj_key_fragment_number) >= set_all_key_fragment)
		{
			with (instance_nth_nearest(global.level_player_start_x[1], global.level_player_start_y[1], obj_key_fragment_number, set_all_key_fragment))
			{
				key_fragment = obj_camera.set_all_key_fragment;
			}
		}
	}
	#endregion /* Set key fragment numbers for every key fragment END */

	#region /* Set checkpoint numbers for every checkpoint */
	for(checkpoint_number = 0;checkpoint_number < instance_number(obj_checkpoint) + 1;checkpoint_number += 1)
	{
		if (instance_number(obj_checkpoint) >= checkpoint_number)
		{
			with (instance_nth_nearest(global.level_player_start_x[1], global.level_player_start_y[1], obj_checkpoint, checkpoint_number))
			{
				checkpoint_number = obj_camera.checkpoint_number;
			}
		}
	}
	#endregion /* Set checkpoint numbers for every checkpoint END */

}

global.appear_block_timer++;
if (global.appear_block_timer > 60 * 5)
{
	global.appear_block_timer = 0;
}

global.collectible_index = image_index; /* Make all the collectibles animate in sync */

var get_room_speed = 60;

if (!global.goal_active && !scr_ability_notice_blocks_players())
{

	/* Timer Countup */
	global.timeattack_millisecond++;
	global.timeattack_realmillisecond++;
	if (global.timeattack_millisecond > 60)
	{
		global.timeattack_millisecond = 0;
		global.timeattack_second++;
		if (global.timeattack_second > 59)
		{
			global.timeattack_second = 0;
			global.timeattack_minute++;
		}
	}

	/* Time Countdown */
	time_second++;
	if (time_second > get_room_speed)
	{
		time_second = 0;
		global.time_countdown_bonus--;
		if (global.enable_time_countdown)
		{
			global.time_countdown--;
		}
	}

}

/* Spikes Emerge Time increment */
global.spikes_emerge_time++;
if (global.spikes_emerge_time >= get_room_speed * 4)
{
	global.spikes_emerge_time = 0;
}

#region /* Rain Effect */
if (global.effect_rain && part_system_exists(part_system_rain))
{
	part_emitter_region(part_system_rain, 0, camera_get_view_x(view_get_camera(view_current)), camera_get_view_x(view_get_camera(view_current)) + camera_get_view_width(view_get_camera(view_current)), camera_get_view_y(view_get_camera(view_current)) - 32, camera_get_view_y(view_get_camera(view_current)) - 32, ps_shape_rectangle, ps_distr_linear);
}
#endregion /* Rain Effect END */

#region /* Snow Effect */
if (global.effect_snow && part_system_exists(part_system_snow))
{
	part_emitter_region(part_system_snow, 0, camera_get_view_x(view_get_camera(view_current)), camera_get_view_x(view_get_camera(view_current)) + camera_get_view_width(view_get_camera(view_current)), camera_get_view_y(view_get_camera(view_current)), camera_get_view_y(view_get_camera(view_current)) + camera_get_view_height(view_get_camera(view_current)), ps_shape_rectangle, ps_distr_linear);
	if (irandom(9) == 0) /* Reduce the frequency of snowflakes. irandom generates a random integer between 0 and 9 */
	{
		effect_create_depth(depth + 1, ef_snow, x, y, 2, c_white);
	}
}
#endregion /* Snow Effect END */

for(var i = 1; i <= global.max_players; i += 1)
{

	#region /* Player Show Controls HUD timer */
	if (player[i] >= 1)
	&& (instance_exists(player[i]))
	&& (iris_xscale >= 10)
	{
		if (global.player_show_controls[i] == 0)
		|| (!player[i].can_move)
		|| (global.goal_active)
		{
			player_show_controls_alpha[i] = lerp(player_show_controls_alpha[i], 0, 0.2);
		}
		else
		if (global.player_show_controls[i] >= 1)
		&& (global.player_show_controls[i] <= 9)
		{
			if (player_show_controls_timer[i] >= 1)
			{
				player_show_controls_alpha[i] = lerp(player_show_controls_alpha[i], 0, 0.2);
				player_show_controls_timer[i]--;
			}
			if (player_show_controls_timer[i] <= 0)
			&& (player[i].speed == 0)
			{
				player_show_controls_alpha[i] = lerp(player_show_controls_alpha[i], 1, 0.1);
			}
		}
		else
		if (global.player_show_controls[i] == 10)
		{
			player_show_controls_alpha[i] = lerp(player_show_controls_alpha[i], 1, 0.1);
		}
		if (player[i].speed > 0)
		|| (player[i].intro_animation != "")
		{
			player_show_controls_timer[i] = get_room_speed * global.player_show_controls[i];
		}
	}
	else
	if (global.player_can_play[i] || scr_can_player_join_level(i))
	{
		player_show_controls_alpha[i] = lerp(player_show_controls_alpha[i], 1, 0.1);
	}
	else
	{
		player_show_controls_alpha[i] = lerp(player_show_controls_alpha[i], 0, 0.2);
		player_show_controls_timer[i] = get_room_speed * global.player_show_controls[i];
	}
	#endregion /* Player Show Controls HUD timer */

	#region /* Stop gamepad vibration for player */
	if (is_array(player_vibration_active))
	{
		if (player_vibration_active[i] <= 0)
		{
			player_motor_speed[i] = lerp(player_motor_speed[i], 0, 0.1);
		}
		else
		{
			player_vibration_active[i]--;
		}
	}
	else
	{
		player_motor_speed[i] = lerp(player_motor_speed[i], 0, 0.1);
	}

	if (os_type == os_switch)
	{
		switch_controller_vibrate_hd(global.player_slot[i], player_motor_speed[i], player_motor_speed[i], player_motor_speed[i], player_motor_speed[i], player_motor_speed[i]);
	}
	else
	{
		scr_device_set_vibration(global.player_slot[i], player_motor_speed[i], player_motor_speed[i]);
	}
	#endregion /* Stop gamepad vibration for player END */

}

/* Spawn newly selected seats after the paused room has resumed. */
var join_axis_pause_return = pause_join_pending;
scr_pause_reconcile_players();

/* A stick direction used for Accept must cross its threshold after a neutral
   sample. Keep sampling while joining is blocked so a held direction cannot
   join when a cutscene, pause or door transition ends. */
if (!variable_instance_exists(id, "join_axis_states")) join_axis_states = [];
var join_axis_pressed = array_create(global.max_players + 1, false);
var join_axis_focused = !scr_window_focus_options_available() || window_has_focus();
var join_axis_scene_open = !join_axis_pause_return && !global.pause && !global.goal_active
	&& !scr_ability_notice_blocks_players() && !scr_player_join_blocked_by_scene() && instance_exists(obj_player);
for (var join_player = 1; join_player <= global.max_players; join_player++)
{
	if (array_length(join_axis_states) <= join_player)
	{
		join_axis_states[join_player] = [
			{port: -1, binding: noone, armed: false, eligible: false},
			{port: -1, binding: noone, armed: false, eligible: false}
		];
	}
	var join_port = scr_controller_player_port(join_player);
	var join_connected = join_axis_focused && join_port >= 0 && scr_device_is_connected(join_port);
	var join_eligible = join_axis_scene_open;
	var join_bindings = join_axis_states[join_player];
	for (var join_binding = 1; join_binding <= 2; join_binding++)
	{
		var join_axis_binding = global.player_[inp.gp][join_player][join_binding][action.accept];
		var join_axis_held = join_connected && _joystick_axis(join_axis_binding, join_port);
		var join_axis_previous = join_bindings[join_binding - 1];
		var join_axis_same = join_connected && join_axis_previous.port == join_port
			&& join_axis_previous.binding == join_axis_binding;
		if (join_axis_same && join_axis_previous.armed && join_axis_previous.eligible
		&& join_eligible && join_axis_held) join_axis_pressed[join_player] = true;
		join_axis_previous.port = join_connected ? join_port : -1;
		join_axis_previous.binding = join_axis_binding;
		join_axis_previous.armed = join_connected && !join_axis_held;
		join_axis_previous.eligible = join_connected && join_eligible;
	}
	join_axis_states[join_player] = join_bindings;
}

#region /* Spawn Players in multiplayer */
if (!global.goal_active)
&& (!scr_ability_notice_blocks_players())
&& (instance_exists(obj_player))
{
	for(var i = 1; i <= global.max_players; i += 1)
	{
		var join_button_port = scr_controller_player_port(i);
		if (join_button_port >= 0 && scr_device_is_connected(join_button_port)
		&& (scr_device_button_check_pressed(join_button_port, global.player_[inp.gp][i][1][action.accept])
		|| scr_device_button_check_pressed(join_button_port, global.player_[inp.gp][i][2][action.accept])
		|| join_axis_pressed[i]))
		|| (keyboard_check_pressed(global.player_[inp.key][i][1][action.accept]))
		|| (keyboard_check_pressed(global.player_[inp.key][i][2][action.accept]))
		{
			if (scr_can_player_join_level(i))
			{
				var joining_for_first_time = !global.player_can_play[i];
				if (!global.player_can_play[i])
				{
					global.player_can_play[i] = true;
				}
				player[i] = instance_create_depth(instance_nearest(x, y, obj_player).x, instance_nearest(x, y, obj_player).y, 0, obj_player);
				with(player[i])
				{
					custom_character = global.character_for_player[i];
					selected_voicepack = global.voicepack_for_player[i];
					selected_skin = global.skin_for_player[i];
					player = i;
					find_join_spawn = joining_for_first_time;
				}
			}
			else
			if (global.player_lives <= 0)
			{
				hud_show_lives_timer = global.hud_hide_time * 60;
			}
		}
	}
}
#endregion /* Spawn Players in multiplayer END */

scr_camera_logic();

#region /* Iris */
if (allow_iris && !save_level_as_png)
{

	#region /* Zoom In */
	if (global.player_has_entered_goal)
	&& (global.time_countdown_bonus <= 0)
	|| (global.iris_zoom_in) /* Zoom In Global Switch */
	{
		if (iris_zoom == 1)
		{
			iris_xscale = lerp(iris_xscale, 1, 0.15);
			iris_yscale = lerp(iris_yscale, 1, 0.15);
			if (iris_xscale <= 1.1)
			{
				iris_zoom = 0;
			}
		}
		else
		{
			iris_xscale = lerp(iris_xscale, 0, 0.15);
			iris_yscale = lerp(iris_yscale, 0, 0.15);
			if (iris_xscale <= 1.1)
			{
				iris_zoom = 0;
			}
		}
	}
	#endregion /* Zoom In END */

	else

	#region /* Zoom Out */
	if (iris_zoom == 0)
	{
		iris_xscale = lerp(iris_xscale, 1, 0.15);
		iris_yscale = lerp(iris_yscale, 1, 0.15);
		if (iris_xscale >= 0.99)
		{
			iris_zoom = 1;
		}
	}
	else
	{
		iris_xscale = lerp(iris_xscale, 32, 0.015);
		iris_yscale = lerp(iris_yscale, 32, 0.015);
		if (iris_xscale >= 0.99)
		{
			iris_zoom = 1;
		}
	}
	#endregion /* Zoom Out END */

}
#endregion /* Iris END */

#region /* Step Run Toggling */
if (!scr_ability_notice_blocks_players())
{
for(var i = 1; i <= global.max_players; i += 1)
{
	key_player_run_toggle_pressed[i] = scr_key_initialize(key_player_run_toggle_pressed[i], 1, i, action.run_toggle);

	if (key_player_run_toggle_pressed[i])
	{
		show_run_toggle_for_player[i] = 100;
		/* Reset other player toggles */
		for(var j = 1; j <= global.max_players; j += 1)
		{
			if (j != i)
			{
				show_run_toggle_for_player[j] = 0;
			}
		}
		global.player_run_toggle[i] = !global.player_run_toggle[i];
	}
}
}
#endregion /* Step Run Toggling END */

#region /* Show HUD timers */

#region /* If HUD show timer is set to always hide */
if (global.hud_hide_time <= 0)
{
	hud_show_lives_timer = 0;
	hud_show_defeats_timer = 0;
	hud_show_basic_collectibles_timer = 0;
	hud_show_big_collectibles_timer = 0;
	hud_show_key_fragment_timer = 0;
	hud_show_score_timer = 0;
}
else
if (show_letterbox > 0)
{
	/* Even when there is letterbox, like after you lose, you should still be able to see how many lives you have */
	hud_show_basic_collectibles_timer = 0;
	hud_show_big_collectibles_timer = 0;
	hud_show_key_fragment_timer = 0;
	hud_show_score_timer = 0;
}
#endregion /* If HUD show timer is set to always hide */

#region /* If HUD show timer is set to never hide */
if (global.hud_hide_time >= 10)
{
	hud_show_lives_timer = global.hud_hide_time * 60;
	if (global.show_defeats_counter)
	{
		hud_show_defeats_timer = global.hud_hide_time * 60;
	}
	hud_show_basic_collectibles_timer = global.hud_hide_time * 60;
	hud_show_big_collectibles_timer = global.hud_hide_time * 60;
	hud_show_key_fragment_timer = global.hud_hide_time * 60;
	hud_show_score_timer = global.hud_hide_time * 60;
}
#endregion /* If HUD show timer is set to never hide */

if (global.hud_hide_time >= 10)
{
	if (global.show_defeats_counter)
	{
		hud_show_defeats_timer = global.hud_hide_time * 60;
	}
	hud_show_lives_timer = global.hud_hide_time * 60;
	hud_show_defeats_timer = global.hud_hide_time * 60;
	hud_show_basic_collectibles_timer = global.hud_hide_time * 60;
	hud_show_big_collectibles_timer = global.hud_hide_time * 60;
	hud_show_key_fragment_timer = global.hud_hide_time * 60;
	hud_show_score_timer = global.hud_hide_time * 60;
}
else
{
	if (hud_show_lives_timer > 0)
	{
		hud_show_lives_timer--;
	}
	if (hud_show_defeats_timer > 0)
	{
		hud_show_defeats_timer--;
	}
	if (hud_show_big_collectibles_timer > 0)
	{
		hud_show_big_collectibles_timer--;
	}
	if (hud_show_key_fragment_timer > 0)
	{
		hud_show_key_fragment_timer--;
	}
	if (hud_show_score_timer > 0)
	{
		hud_show_score_timer--;
	}
}

#region /* Y position of all HUD should be lerping onto screen when it's relevant */
if (global.hud_hide_time > 0)
{
	/*
	Show these in right order:
	Lives
	Defeats
	Big Collectibles
	Basic Collectibles
	*/

	#region /* Show Lives y position */
	if (room == rm_world)
	{
		hud_show_lives_y = 32;
	}
	else
	{
		if (hud_show_lives_timer > 0)
		{
			hud_show_lives_y = lerp(hud_show_lives_y, 32, 0.1);
		}
		else
		{
			hud_show_lives_y = lerp(hud_show_lives_y, -64, 0.1);
		}
	}
	#endregion /* Show Lives y position END */

	#region /* Show Defeats y position */
	if (hud_show_defeats_timer > 0 && global.show_defeats_counter)
	{
		if (hud_show_lives_y > 0)
		{
			hud_show_defeats_y = lerp(hud_show_defeats_y, 70, 0.1);
		}
		else
		{
			hud_show_defeats_y = lerp(hud_show_defeats_y, 32, 0.1);
		}
	}
	else
	{
		hud_show_defeats_y = lerp(hud_show_defeats_y, -64, 0.1);
	}
	#endregion /* Show Defeats y position END */

	#region /* Show Big Collectibles y position */
	if (hud_show_big_collectibles_timer > 0) /* Make sure it says BIG collectibles */
	{
		if (hud_show_lives_y > 0 && hud_show_defeats_y > 0)
		{
			hud_show_big_collectibles_y = lerp(hud_show_big_collectibles_y, 110, 0.1);
		}
		else
		if (hud_show_lives_y > 0)
		{
			hud_show_big_collectibles_y = lerp(hud_show_big_collectibles_y, 70, 0.1);
		}
		else
		{
			hud_show_big_collectibles_y = lerp(hud_show_big_collectibles_y, 30, 0.1);
		}
	}
	else
	{
		hud_show_big_collectibles_y = lerp(hud_show_big_collectibles_y, -64, 0.1);
	}
	#endregion /* Show Big Collectibles y position END */

	#region /* Show Basic Collectible y position */
	if (hud_show_basic_collectibles_timer > 0) /* Make sure it says BASIC collectibles */
	{
		hud_show_basic_collectibles_timer--;

		if (hud_show_lives_y > 0)
		&& (hud_show_defeats_y > 0)
		&& (hud_show_big_collectibles_y > 0)
		{
			hud_show_basic_collectibles_y = lerp(hud_show_basic_collectibles_y, 150, 0.1);
		}
		else
		if (hud_show_lives_y < 0)
		&& (hud_show_defeats_y > 0)
		&& (hud_show_big_collectibles_y > 0)
		|| (hud_show_lives_y > 0)
		&& (hud_show_defeats_y < 0)
		&& (hud_show_big_collectibles_y > 0)
		|| (hud_show_lives_y > 0)
		&& (hud_show_defeats_y > 0)
		&& (hud_show_big_collectibles_y < 0)
		{
			hud_show_basic_collectibles_y = lerp(hud_show_basic_collectibles_y, 110, 0.1);
		}
		else
		if (hud_show_lives_y > 0)
		&& (hud_show_defeats_y < 0)
		&& (hud_show_big_collectibles_y < 0)
		|| (hud_show_lives_y < 0)
		&& (hud_show_defeats_y > 0)
		&& (hud_show_big_collectibles_y < 0)
		|| (hud_show_lives_y < 0)
		&& (hud_show_defeats_y < 0)
		&& (hud_show_big_collectibles_y > 0)
		{
			hud_show_basic_collectibles_y = lerp(hud_show_basic_collectibles_y, 64, 0.1);
		}
		else
		{
			hud_show_basic_collectibles_y = lerp(hud_show_basic_collectibles_y, 32, 0.1);
		}
	}
	else
	{
		hud_show_basic_collectibles_y = lerp(hud_show_basic_collectibles_y, -64, 0.1);
	}
	#endregion /* Show Basic Collectible y position END */

	#region /* Show Key Fragment y position */
	if (hud_show_key_fragment_timer > 0)
	{
		if (hud_show_basic_collectibles_y > 0)
		{
			hud_show_key_fragment_y = lerp(hud_show_key_fragment_y, hud_show_basic_collectibles_y + 40, 0.1);
		}
		else
		if (hud_show_big_collectibles_y > 0)
		{
			hud_show_key_fragment_y = lerp(hud_show_key_fragment_y, hud_show_big_collectibles_y + 40, 0.1);
		}
		else
		if (hud_show_defeats_y > 0)
		{
			hud_show_key_fragment_y = lerp(hud_show_key_fragment_y, hud_show_defeats_y + 40, 0.1);
		}
		else
		if (hud_show_lives_y > 0)
		{
			hud_show_key_fragment_y = lerp(hud_show_key_fragment_y, hud_show_lives_y + 40, 0.1);
		}
		else
		{
			hud_show_key_fragment_y = lerp(hud_show_key_fragment_y, 32, 0.1);
		}
	}
	else
	{
		hud_show_key_fragment_y = lerp(hud_show_key_fragment_y, -64, 0.1);
	}
	#endregion /* Show Key Fragment y position END */

	#region /* Show Score y position */
	if (hud_show_score_timer > 0)
	{
		hud_show_score_y = lerp(hud_show_score_y, 32, 0.1);
	}
	else
	{
		hud_show_score_y = lerp(hud_show_score_y, -128, 0.1);
	}
	#endregion /* Show Score y position END */

}
#endregion /* Y position of all HUD should be lerping onto screen when it's relevant END */

#endregion /* Show HUD timers END */

scr_set_show_controls_y();

#region /* Show what input is used */
if (show_controller_input_change_prompt > 0)
{
	show_controller_input_change_prompt--;
	show_keyboard_and_mouse_input_change_prompt = 0;
	show_controller_input_change_prompt_y = lerp(show_controller_input_change_prompt_y, -400, 0.1);
}
else
{
	show_controller_input_change_prompt_y = lerp(show_controller_input_change_prompt_y, 0, 0.1);
}

if (show_keyboard_and_mouse_input_change_prompt > 0)
{
	show_keyboard_and_mouse_input_change_prompt--;
	show_controller_input_change_prompt = 0;
	show_keyboard_and_mouse_input_change_prompt_y = lerp(show_keyboard_and_mouse_input_change_prompt_y, -400, 0.1);
}
else
{
	show_keyboard_and_mouse_input_change_prompt_y = lerp(show_keyboard_and_mouse_input_change_prompt_y, 0, 0.1);
}
#endregion /* Show what input is used END */

#region /* Letterboxing during cutscenes (when the player object is absent) */
if (!instance_exists(obj_player))
|| (instance_exists(obj_player))
&& (!obj_player.can_move)
{
	letterbox_top_y = lerp(letterbox_top_y, + 64, 0.1);
	letterbox_bottom_y = lerp(letterbox_bottom_y, display_get_gui_height() - 64, 0.1);
	show_letterbox = 60;
}
else
{
	letterbox_top_y = lerp(letterbox_top_y, 0, 0.1);
	letterbox_bottom_y = lerp(letterbox_bottom_y, display_get_gui_height(), 0.1);
	if (show_letterbox > 0)
	{
		show_letterbox--;
	}
}
#endregion /* Letterboxing during cutscenes (when the player object is absent) END */

#region /* Make the screen completly black in Draw GUI, so there is no chance to see something you're not supposed to see */
if (iris_xscale <= 1)
&& (iris_zoom != 0)
&& (delay <= 1)
|| (instance_exists(obj_player_lose))
&& (obj_player_lose.iris_xscale <= 1)
&& (obj_player_lose.iris_zoom != 0)
&& (delay <= 1)
{
	black_screen_gui_alpha = lerp(black_screen_gui_alpha, 1, 0.1);
}
else
{
	black_screen_gui_alpha = lerp(black_screen_gui_alpha, 0, 0.1);
}
#endregion /* Make the screen completly black in Draw GUI, so there is no chance to see something you're not supposed to see END */

/* Once the incoming cover ends, later fades cannot bring the entry summary back. */
if (!global.enable_transitions || black_screen_gui_alpha <= 0.2
|| global.pause || global.pause_room != noone || pause_playtest || global.iris_zoom_in
|| global.goal_active || global.player_has_entered_goal || instance_exists(obj_player_lose)
|| !global.play_edited_level)
	ability_loading_start = false;

if (!scr_ability_notice_blocks_players())
{
if (global.character_select_in_this_menu == "main_game")
&& (global.debug_screen)
&& (!global.doing_clear_check_level)
&& (!global.doing_clear_check_character)
|| (global.play_edited_level) /* When playtesting the level */
&& (!global.actually_play_edited_level) /* But not actually playing the level */
&& (!global.doing_clear_check_level)
&& (!global.doing_clear_check_character)
{

	show_playtest_buttons = true;

	#region /* Press Pause button */
	if (point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), pause_x - 32 + 1, display_get_gui_height() - 64, pause_x + 32, display_get_gui_height() + 64 - 1)
	|| scr_device_button_check_pressed(global.player_slot[1], gp_select))
	&& (pause_x > 0)
	{
		if (mouse_check_button_pressed(mb_left))
		{
			can_click_on_pause_key = true;
		}
		if (mouse_check_button_released(mb_left))
		&& (can_click_on_pause_key)
		&& (point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), pause_x - 32 + 1, display_get_gui_height() - 64, pause_x + 32, display_get_gui_height() + 64 - 1))
		|| (scr_device_button_check_pressed(global.player_slot[1], gp_select))
		{
			scr_gamepad_vibration(0, 0, 0); /* Reset gamepad vibration when exiting playtest */
			scr_gamepad_vibration(1, 0, 0);
			scr_gamepad_vibration(2, 0, 0);
			scr_gamepad_vibration(3, 0, 0);
			scr_gamepad_vibration(4, 0, 0);
			pause_playtest = true;
			black_screen_gui_alpha = 1;
			global.actually_play_edited_level = false;
			global.play_edited_level = false;
			global.level_score = 0;

			#region /* Save Level Information when in level editor */
			if (global.level_name != ""
			&& !global.actually_play_edited_level)
			{
				ini_open(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini");
				ini_write_real("info", "view_xview", camera_get_view_x(view_get_camera(view_current)));
				ini_write_real("info", "view_yview", camera_get_view_y(view_get_camera(view_current)));
				ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
			}
			#endregion /* Save Level Information when in level editor END */

			var time_source = time_source_create(time_source_game, 1, time_source_units_frames, function()
			{
				room_restart();
			}
			, [], 1);
			time_source_start(time_source);
		}
	}
	else
	if (mouse_check_button_released(mb_left) && can_click_on_pause_key)
	{
		can_click_on_pause_key = false;
	}
	#endregion /* Press Pause button END */

	/* Press Invincibility button */
	if (mouse_check_button_released(mb_left))
	&& (global.controls_used_for_navigation == "mouse")
	&& (point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), playtest_invincibility_x - 32, display_get_gui_height() - 64, playtest_invincibility_x + 32, display_get_gui_height() + 64 - 1))
	|| (keyboard_check_pressed(invincibility_key))
	|| (scr_device_button_check_pressed(global.player_slot[1], invincibility_button))
	{
		global.playtest_invincibility = !global.playtest_invincibility;

		if (global.playtest_invincibility)
		{
			global.debug_mode_activated_once = true;
		}
	}

	/* Press Moonjump button */
	if (mouse_check_button_released(mb_left))
	&& (global.controls_used_for_navigation == "mouse")
	&& (point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), playtest_moonjump_x - 32, display_get_gui_height() - 64, playtest_moonjump_x + 32, display_get_gui_height() + 64 - 1))
	|| (keyboard_check_pressed(moonjump_key))
	|| (scr_device_button_check_pressed(global.player_slot[1], moonjump_button))
	{
		global.playtest_moonjump = !global.playtest_moonjump;

		if (global.playtest_moonjump)
		{
			global.debug_mode_activated_once = true;
		}
	}

}
else
{
	show_playtest_buttons = false;
}

}
else show_playtest_buttons = false;

/* Prevent cheating with playtest tools when playing actual level or doing clear check */
if (global.actually_play_edited_level
&& !global.debug_screen)
|| (global.doing_clear_check_level)
|| (global.doing_clear_check_character)
{
	global.playtest_invincibility = false;
	global.playtest_moonjump = false;
	global.debug_mode_activated_once = false;
}

#region /* Time Countdown */
if (global.enable_time_countdown)
{
	if (global.controls_used_for_navigation == "mouse")
	{
		time_countup_y = 94 + 42;
	}
	else
	{
		time_countup_y = 94;
	}

	#region /* Show the Time Countdown */
	if (global.hud_hide_time > 0 && global.time_countdown >= 0)
	{
		if (global.controls_used_for_navigation == "mouse")
		{
			time_countdown_y = 42 + 42;
		}
		else
		{
			time_countdown_y = 42;
		}
		if (!global.player_has_entered_goal)
		{
			if (global.time_countdown == 0)
			{
				time_fill_color = c_red;
				time_fill_color_blink = c_red;
			}
			else
			{
				if (global.time_countdown >= 100)
				{
					time_fill_color = c_yellow;
					time_fill_color_blink = c_orange;
				}
				else
				{
					time_fill_color = c_orange;
					time_fill_color_blink = c_red;
				}
			}
			if (global.timeattack_millisecond < 60 * 0.5)
			{
				timer_blinking_alpha = lerp(timer_blinking_alpha, 1, 0.2);
			}
			else
			{
				timer_blinking_alpha = lerp(timer_blinking_alpha, 0, 0.2);
			}
		}
		else
		{
			time_fill_color = c_white;
			time_fill_color_blink = c_white;
		}
	}
	#endregion /* Show the Time Countdown END */

}
#endregion /* Time Countdown END */

scr_deactivate_objects_outside_view(); /* This function needs to be at the very end of the step event */
