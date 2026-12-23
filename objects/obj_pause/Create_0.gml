selected_skin = 0;
pickup_model = undefined;
pickup_model_time = 0;
quit_nevermind_y = 0;

#region /* Set variables for character select in pause menu */
for(var p = 1; p <= global.max_players; p += 1)
{
	show_player_controls_y[p] = -64;

	show_player_controller_cant_use[p] = 0;
	show_player_controller_cant_use_y[p] = display_get_gui_height() * 2;
	
	var show_controls_x = 32;
	
	if (global.character_select_in_this_menu == "level_editor" && global.search_id != "")
	{
		show_controls_x = 128 + 74;
	}
	
	scr_set_show_controls_x(p, show_controls_x);

	player_accept_selection[p] = -1;
	player_automatically_join[p] = false;
	player_menu[p] = "select_character";
	can_input_player_name[p] = 2; /* What player can enter a name */

	scr_set_character_folder(p);
	ini_open(character_folder + "/data/character_config.ini"); /* First open the character folder ini before initializing custom character abilities */
	allow_player_tongue[p] = scr_initialize_character_abilities(p - 1, "allow_tongue", false);
	allow_player_double_jump[p] = 2; /* The upgrade action can be configured before acquisition. */
	allow_player_dive[p] = scr_initialize_character_abilities(p - 1, "allow_dive", false);
	ini_close(); /* Don't commit the save data on Switch, this is only temporary! */

	menu_specific_joystick_delay[p] = 3;
	player_display_x[p] = 0;
	xx[p] = 0;
	xx_delay[p] = 0;
	/* Player Key Accept Pressed */ player_key_a_pressed[p] = noone;
	/* Player Key Back Pressed */ player_key_b_pressed[p] = noone;
	/* Player Key Accept Hold */ player_key_a_hold[p] = noone;
	character_portrait_for_player_dir_exists_1[p] = false;
	character_portrait_for_player_dir_exists_2[p] = false;
	character_portrait_for_player_dir_exists_3[p] = false;
	character_portrait_for_player_dir_exists_4[p] = false;
}
in_character_select_menu = false;
file_load_timer = 0;
player_start_game = false;
voice_select_character = noone;
initialized_copy = false;
can_save_to_character_config = false;
#endregion /* Set variables for character select in pause menu END */

hud_show_big_collectibles_y = -32;
big_collectible_pause_scroll = 0;
big_collectible_selector = scr_big_collectible_selector_create();
big_collectible_pause_model = function()
{
	var model = scr_big_collectible_runtime_model();
	if (global.doing_clear_check_level || global.doing_clear_check_character)
	{
		model.unlocked = [false, false, false];
		model.unlocked[model.active_tier] = model.counts[model.active_tier] > 0;
	}
	return model;
};
big_collectible_pause_bounds = function()
{
	return {left:16, top:136, width:max(32, min(400, display_get_gui_width() * 0.5 - 225)),
		height:max(24, display_get_gui_height() - 136 - 180)};
};
/* Keep these wrappers for existing native inspection calls. */
big_collectible_pause_layout = function()
{
	var bounds = big_collectible_pause_bounds();
	big_collectible_selector.scroll = big_collectible_pause_scroll;
	return scr_big_collectible_selector_layout(big_collectible_pause_model(), bounds.left, bounds.top,
		bounds.width, bounds.height, big_collectible_selector.scroll);
};
big_collectible_pause_reveal_tier = function(tier)
{
	var layout = big_collectible_pause_layout();
	for (var row_index = 0; row_index < array_length(layout.rows); row_index++)
	{
		var row = layout.rows[row_index];
		if (row.tier != tier) continue;
		if (row.content_y < big_collectible_pause_scroll || row.content_y + row.height > big_collectible_pause_scroll + layout.height)
		{
			big_collectible_pause_scroll = clamp(row.content_y, 0, layout.max_scroll);
			big_collectible_selector.scroll = big_collectible_pause_scroll;
		}
		break;
	}
};
content_type = "level";

mouse_x_position = device_mouse_x_to_gui(0);
mouse_y_position = device_mouse_y_to_gui(0);

depth = -20;
game_set_speed(global.max_fps, gamespeed_fps);

show_loading_icon = false;

set_pause_button_y_positions();

#region /* Mouse x and mouse y initializing */
mx = mouse_x;
my = mouse_y;
#endregion /* Mouse x and mouse y initializing END */

#region /* Narrator Voice variable handeling */

menuvoice_1player = noone;
menuvoice_2player = noone;
menuvoice_3player = noone;
menuvoice_4player = noone;
menuvoice_leveleditor = noone;
menuvoice_leveleditor_denied = noone;

holding_key_timer = 0; /* Player needs to hold down button to reset level or quit level, so you can't misclick */

#region /* No Narrator */
if (global.narrator = -1)
{
	voice_game_title = noone;
	voice_options = noone;
}
#endregion /* No Narrator END */

else

#region /* Character as Narrator */
if (global.narrator >= 0)
{
	if (file_exists("characters/" + string(ds_list_find_value(global.all_loaded_characters, global.narrator)) + "/sound/voicepack" + string(global.voicepack_for_player[1]) + "/game_title.ogg"))
	{
		voice_game_title = audio_create_stream("characters/" + string(ds_list_find_value(global.all_loaded_characters, global.narrator)) + "/sound/voicepack" + string(global.voicepack_for_player[1]) + "/game_title.ogg");
	}
	else
	if (file_exists(game_save_id + "custom_characters/" + string(ds_list_find_value(global.all_loaded_characters, global.narrator)) + "/sound/voicepack" + string(global.voicepack_for_player[1]) + "/game_title.ogg"))
	{
		voice_game_title = audio_create_stream(game_save_id + "custom_characters/" + string(ds_list_find_value(global.all_loaded_characters, global.narrator)) + "/sound/voicepack" + string(global.voicepack_for_player[1]) + "/game_title.ogg");
	}
	else
	{
		voice_game_title = noone;
	}
	if (file_exists("characters/" + string(ds_list_find_value(global.all_loaded_characters, global.narrator)) + "/sound/voicepack" + string(global.voicepack_for_player[1]) + "/options.ogg"))
	{
		voice_options = audio_create_stream("characters/" + string(ds_list_find_value(global.all_loaded_characters, global.narrator)) + "/sound/voicepack" + string(global.voicepack_for_player[1]) + "/options.ogg");
	}
	else
	if (file_exists(game_save_id + "custom_characters/" + string(ds_list_find_value(global.all_loaded_characters, global.narrator)) + "/sound/voicepack" + string(global.voicepack_for_player[1]) + "/options.ogg"))
	{
		voice_options = audio_create_stream(game_save_id + "custom_characters/" + string(ds_list_find_value(global.all_loaded_characters, global.narrator)) + "/sound/voicepack" + string(global.voicepack_for_player[1]) + "/options.ogg");
	}
	else
	{
		voice_options = noone;
	}
}
#endregion /* Character as Narrator END */

#endregion /* Narrator Voice variable handeling END */

menu = "continue";
scr_ability_pause_initialize();
menu_delay = 3;
last_key = noone;

#region /* Remapping options variables */
remapping_player = 0;
input_key = false;
can_remap_key = false;
input_gamepad_button = false;
can_remap_gamepad_button = false;
#endregion /* Remapping options variables END */

in_edit_character_menu = false;
open_dropdown = false;
menu_joystick_delay = 0;
can_navigate = true;
remap_y_pos = 0;
menu_cursor_index = 0;
in_settings = false;
target_length_confirmed = false;
old_selected_resource_pack = global.selected_resource_pack;
can_navigate_settings_sidebar = false;
navigate_slider = false;
menu_remap_key_number = 0;
menu_remap_gamepad_button_number = 0;
menu_y_offset = 0; /* This is the y offset that will have lerping to make the menu scrolling smooth */
menu_y_offset_real = 0; /* This is the real y offset for the menu, used for menu scrolling */
menu_cursor_y_position = 0;
menu_cursor_y_position_end = 0;
scrolling_menu_with_mousewheel = false;
background_brightness_menu_lerp = 0;
language_mouse_scroll = 0;
fade_in_pause_alpha = 0.001;
darken_settings_alpha = 0;
darken_settings_sidebar_alpha = 0;
left_sidebar_x =-400;
hide_menu_for_clean_screenshots = false;

#region /* Load Custom Title Background */
title_bg_layer = 1; /* Selected Title Background Layer to change */
title_background_scale_lerp[1] = global.title_background_scale[1];
title_background_scale_lerp[2] = global.title_background_scale[2];
title_background_scale_lerp[3] = global.title_background_scale[3];
background_layer_x[1] = 0;
background_layer_x[2] = 0;
background_layer_x[3] = 0;
background_layer_y[1] = 0;
background_layer_y[2] = 0;
background_layer_y[3] = 0;
title_background_blink[1] = 1;
title_background_blink[2] = 1;
title_background_blink[3] = 1;
#endregion /* Load Custom Title Background END */

#region /* Character Name */
if (file_exists("characters/" + string(ds_list_find_value(global.all_loaded_characters, global.narrator)) + "/data/character_config.ini"))
|| (file_exists(game_save_id + "custom_characters/" + string(ds_list_find_value(global.all_loaded_characters, global.narrator)) + "/data/character_config.ini"))
{
	if (file_exists("characters/" + string(ds_list_find_value(global.all_loaded_characters, global.narrator)) + "/data/character_config.ini"))
	{
		ini_open("characters/" + string(ds_list_find_value(global.all_loaded_characters, global.narrator)) + "/data/character_config.ini");
	}
	else
	{
		ini_open(game_save_id + "custom_characters/" + string(ds_list_find_value(global.all_loaded_characters, global.narrator)) + "/data/character_config.ini");
	}

	#region /* Character Name */
	narrator_name = string(ds_list_find_value(global.all_loaded_characters, global.narrator));
	#endregion /* Character Name END */

	ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
}
else
{
	narrator_name = string(global.narrator + 1);
}
#endregion /* Character Name END */

#region /* Customize look of Options Menu */
c_menu_outline = c_black;
c_menu_fill = c_white;
#endregion /* Customize look of Options Menu END */

audio_pause_all(); /* Pause sound effects and music */

#region /* Save Level Editor Checkpoint */
if (room == rm_leveleditor)
&& (!global.big_collectible_test_override && !global.doing_clear_check_level && !global.doing_clear_check_character)
&& (global.character_select_in_this_menu == "main_game")
{
	var level_name = scr_level_progress_section();

	scr_save_ini_open(game_save_id + "save_file/file" + string(global.file) + ".ini");

	ini_write_real(level_name, "checkpoint_x", global.checkpoint_x);
	ini_write_real(level_name, "checkpoint_y", global.checkpoint_y);
	ini_write_real(level_name, "checkpoint_big_collectible_tier", global.big_collectible_active_tier);
	ini_write_real(level_name, "checkpoint_millisecond", global.timeattack_millisecond);
	ini_write_real(level_name, "checkpoint_second", global.timeattack_second);
	ini_write_real(level_name, "checkpoint_minute", global.timeattack_minute);
	ini_write_real(level_name, "checkpoint_realmillisecond", global.timeattack_realmillisecond);

	ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
}
else
if (room == rm_leveleditor)
&& (!global.big_collectible_test_override && !global.doing_clear_check_level && !global.doing_clear_check_character)
&& (global.character_select_in_this_menu == "level_editor")
{
	var level_name = scr_level_progress_section();

	scr_save_ini_open(scr_level_progress_path());

	ini_write_real(level_name, "checkpoint_x", global.checkpoint_x);
	ini_write_real(level_name, "checkpoint_y", global.checkpoint_y);
	ini_write_real(level_name, "checkpoint_big_collectible_tier", global.big_collectible_active_tier);
	ini_write_real(level_name, "checkpoint_millisecond", global.timeattack_millisecond);
	ini_write_real(level_name, "checkpoint_second", global.timeattack_second);
	ini_write_real(level_name, "checkpoint_minute", global.timeattack_minute);
	ini_write_real(level_name, "checkpoint_realmillisecond", global.timeattack_realmillisecond);

	ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
}
#endregion /* Save Level Editor Checkpoint END */

set_controller_sprites_to_use();

#region /* Load level information that can be displayed in pause menu */
var level_information_path = scr_get_active_level_information_path();

display_level_name = string(global.level_name);
display_level_author = "";
display_level_id = "";

if (file_exists(level_information_path))
{
	ini_open(level_information_path);
	display_level_name = ini_read_string("info", "level_name", display_level_name);
	display_level_author = ini_read_string("info", "username", "");
	display_level_id = ini_read_string("info", "level_id", "");
	ini_close();
}

scr_load_level_tags(level_information_path);
#endregion /* Load level information that can be displayed in pause menu END */
