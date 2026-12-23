if (room != rm_leveleditor || !global.play_edited_level || global.ability_notice < 0)
{
	instance_destroy();
	exit;
}
if (global.pause)
{
	ability_card_ready = false;
	ability_card_mouse_pressed = false;
	exit;
}
pickup_model_time += 1 / game_get_speed(gamespeed_fps);
scr_set_controls_used_to_navigate();
ability_card_layout = scr_ability_notice_layout();
var input_player = clamp(global.ability_notice_player,1,global.max_players);
var keyboard_available = global.enable_keyboard_and_mouse_settings;
if (!gamepad_is_connected(global.player_slot[input_player])
&& (!keyboard_available || (global.player_[inp.key][input_player][1][action.accept] == noone
&& global.player_[inp.key][input_player][2][action.accept] == noone)))
{
	for (var p = 1; p <= global.max_players; p++)
	{
		if (global.player_can_play[p] && gamepad_is_connected(global.player_slot[p])
		&& (global.player_[inp.gp][p][1][action.accept] != noone
		|| global.player_[inp.gp][p][2][action.accept] != noone))
		{ input_player = p; break; }
	}
}
if (scr_block_menu_input_for_network_request() || scr_texture_filtering_blocks_modal())
{
	ability_card_ready = false;
	ability_card_mouse_pressed = false;
	exit;
}
key_accept_pressed = scr_ability_notice_accept_input(1,input_player,keyboard_available);
key_accept_hold = scr_ability_notice_accept_input(0,input_player,keyboard_available);
key_accept_released = scr_ability_notice_accept_input(2,input_player,keyboard_available);
var mouse_down = keyboard_available && mouse_check_button(mb_left);
var mouse_pressed = keyboard_available && mouse_check_button_pressed(mb_left);
var mouse_released = keyboard_available && mouse_check_button_released(mb_left);
if (menu_delay > 0) menu_delay--;
if (!ability_card_ready)
{
	ability_card_mouse_pressed = false;
	if (!key_accept_hold && !key_accept_released
	&& !mouse_down && !mouse_released)
		ability_card_ready = true;
}
if (!ability_card_ready) exit;
var card = ability_card_layout;
var mouse_inside = mouse_x_position >= card.button_left && mouse_x_position < card.button_left+card.button_width
	&& mouse_y_position >= card.button_top && mouse_y_position < card.button_top+card.button_height;
if (mouse_pressed)
{
	/* A fresh press must begin on Continue after the neutral-input gate. */
	ability_card_mouse_pressed = mouse_inside;
	if (mouse_inside) global.controls_used_for_navigation = "mouse";
}
var mouse_confirm = mouse_released && ability_card_mouse_pressed && mouse_inside;
if (mouse_released || (!mouse_down && !mouse_pressed)) ability_card_mouse_pressed = false;
if (mouse_confirm || key_accept_pressed) scr_ability_notice_close();
