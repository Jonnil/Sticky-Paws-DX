function menu_dropdown_variable_to_change(variable_to_change, change_to_value)
{
	if (menu == "fps_warning_metric" || menu == "fps_warning_game_target" || menu == "fps_warning_processing_target" || menu == "fps_warning_delay")
	{
		var settings = scr_fps_warning_settings();
		var field = string_replace(menu, "fps_warning_", "");
		var maximum = field == "metric" ? 2 : (field == "delay" ? 4 : 6);
		variable_struct_set(settings, field, clamp(round(change_to_value), 0, maximum));
		return;
	}
	if (menu == "reset_button_style" && variable_to_change == global.reset_button_style)
	{
		global.reset_button_style = clamp(round(change_to_value), 0, 2);
	}
	else
	if (menu == "dropdown_default_label_mode" && variable_to_change == global.dropdown_default_label_mode)
	{
		global.dropdown_default_label_mode = clamp(round(change_to_value), 0, 3);
	}
	else
	if (menu == "checkbox_default_marker")
	&& (variable_to_change == global.checkbox_default_marker)
	{
		global.checkbox_default_marker = scr_menu_checkmark_style_validate(change_to_value);
	}
	else
	if (menu == "assist_item_appear")
	&& (variable_to_change == global.assist_item_appear)
	{
		global.assist_item_appear = change_to_value;
	}
	else
	if (menu == "assist_extra_hp")
	&& (variable_to_change == global.assist_extra_hp)
	{
		global.assist_extra_hp = change_to_value;
	}
	else
	if (menu == "challenge_limited_lives")
	&& (variable_to_change == global.challenge_limited_lives)
	{
		global.challenge_limited_lives = change_to_value;
	}
	else
	if (menu == "challenge_lower_hp")
	&& (variable_to_change == global.challenge_lower_hp)
	{
		global.challenge_lower_hp = change_to_value;
	}
	else
	if (menu == "challenge_game_speed")
	&& (variable_to_change == global.challenge_game_speed)
	{
		global.challenge_game_speed = change_to_value;
	}
	else
	if (menu == "remap_select_profile")
	&& (variable_to_change == global.player_profile[remapping_player + 1])
	{
		var key_or_gamepad = 0;
		
		if (global.settings_sidebar_menu == "controller_settings")
		{
			key_or_gamepad = 1;
		}
		
		scr_save_player_control_profile(remapping_player + 1, key_or_gamepad);
		global.player_profile[remapping_player + 1] = change_to_value;
		scr_set_default_remapping_player_gamepad(remapping_player + 1, false);
		scr_set_default_remapping_player_keyboard(remapping_player + 1, false);
		scr_config_load();
	}
	else
	if (menu == "drop_from_rope")
	&& (variable_to_change == global.player_drop_from_rope[remapping_player + 1])
	{
		global.player_drop_from_rope[remapping_player + 1] = change_to_value;
	}
	else
	if (menu == "wall_jump_setting")
	&& (variable_to_change == global.player_wall_jump_setting[remapping_player + 1])
	{
		global.player_wall_jump_setting[remapping_player + 1] = change_to_value;
	}
	else
	if (menu == "show_controls")
	&& (variable_to_change == global.player_show_controls[remapping_player + 1])
	{
		global.player_show_controls[remapping_player + 1] = change_to_value;
	}
	else
	if (menu == "chosen_controller_used")
	&& (variable_to_change == global.chosen_controller_used[remapping_player + 1])
	{
		global.chosen_controller_used[remapping_player + 1] = change_to_value;
		set_controller_sprites_to_use();
	}
	else
	if (menu == "difficulty_settings")
	&& (variable_to_change == global.difficulty)
	{
		global.difficulty = change_to_value;
	}
	else
	if (menu == "hud_hide_time")
	&& (variable_to_change == global.hud_hide_time)
	{
		global.hud_hide_time = change_to_value;
	}
	else
	if (menu == "player_labels_mode")
	&& (variable_to_change == global.player_labels_mode)
	{
		global.player_labels_mode = change_to_value;
	}
	else
	if (menu == "number_of_audio_channels")
	&& (variable_to_change == global.number_of_audio_channels)
	{
		global.number_of_audio_channels = change_to_value;
	}
	else
	if (menu == "select_level_editing_music")
	&& (variable_to_change == global.selected_level_editing_music)
	{
		global.selected_level_editing_music = change_to_value;
	}
	else
	if (menu == "gui_scale_modifier")
	&& (variable_to_change == global.gui_scale_modifier)
	&& !scr_capture_mode_is_active()
	{
		global.gui_scale_modifier = change_to_value;
	}
	else
	if (menu == "intended_level_difficulty")
	&& (variable_instance_exists(self, "intended_level_difficulty"))
	&& (variable_to_change == intended_level_difficulty)
	{
		intended_level_difficulty = change_to_value;
	}
	else
	if (menu == "select_font")
	&& (variable_to_change == global.selected_font)
	{
		global.selected_font = change_to_value;
		scr_set_font();
	}
	else
	if (menu == "customize_button_design_transparency")
	&& (variable_to_change == global.button_design_transparency)
	{
		global.button_design_transparency = change_to_value;
	}
	else
	if (menu == "customize_button_design_shape")
	&& (variable_to_change == global.button_design_shape)
	{
		global.button_design_shape = change_to_value;
	}
	else
	if (menu == "customize_button_design_color")
	&& (variable_to_change == global.button_design_color)
	{
		global.button_design_color = change_to_value;
	}
	else
	if (menu == "resolution_setting")
	&& (variable_to_change == global.resolution_setting)
	&& !scr_capture_mode_owns_window()
	{
		global.resolution_setting = change_to_value;

		/* Resolution Current Display Size */
		if (global.resolution_setting == 0){display_set_gui_size(display_get_width(), display_get_height());window_set_size(display_get_width(), display_get_height());}else
		if (global.resolution_setting == 1){display_set_gui_size(1920, 1080);window_set_size(1920, 1080);}else
		if (global.resolution_setting == 2){display_set_gui_size(1600, 900);window_set_size(1600, 900);}else
		if (global.resolution_setting == 3){display_set_gui_size(1280, 720);window_set_size(1280, 720);}else
		if (global.resolution_setting == 4){display_set_gui_size(1024, 576);window_set_size(1024, 576);}else
		if (global.resolution_setting == 5){display_set_gui_size(960, 540);window_set_size(960, 540);}else
		if (global.resolution_setting == 6){display_set_gui_size(480, 270);window_set_size(480, 270);}
	}
	else
	if (menu == "upload_edit_development_stage")
	&& (variable_to_change == development_stage_index)
	{
		development_stage_index = change_to_value;
		ini_open(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini");
		ini_write_real("info", "development_stage_index", development_stage_index);
		ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
	}
	else
	if (menu == "upload_edit_visibility")
	&& (variable_to_change == visibility_index)
	{
		visibility_index = change_to_value;
		thumbnail_level_unlisted[global.select_level_index] = visibility_index;
		ini_open(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini");
		ini_write_real("info", "visibility_index", visibility_index);
		ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
	}
	else
	if (menu == "upload_character_edit_visibility")
	&& (variable_to_change == visibility_index)
	{
		visibility_index = change_to_value;
		var fixed_player = 1;
		var character_name = string(ds_list_find_value(global.all_loaded_characters, global.character_index[fixed_player - 1]))
		ini_open(game_save_id + "custom_characters/" + string(character_name) + "/data/character_config.ini");
		ini_write_real("info", "visibility_index", visibility_index);
		ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
	}
	else
	if (menu == "language_auto_update")
	&& (variable_to_change == global.language_auto_update_interval)
	{
		global.language_auto_update_interval = change_to_value;
	}
}
