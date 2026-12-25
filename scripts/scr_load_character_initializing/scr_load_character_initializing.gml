function scr_load_character_initializing()
{
	ds_list_clear(global.all_loaded_characters);
	ds_list_add(global.all_loaded_characters, "sticky", "catlyn");
	ds_list_clear(global.official_characters);
	ds_list_add(global.official_characters, "sticky", "catlyn");

	/* Keep the original two indexes stable for old saves. Windows can discover
	   additional bundled character folders without mixing in custom characters. */
	if (os_type == os_windows && os_browser == browser_not_a_browser)
	{
		var extra_characters = ds_list_create();
		var official_folder = file_find_first("characters/*", fa_directory);
		while (official_folder != "")
		{
			var character_id = string_lower(official_folder);
			if (character_id != "sticky" && character_id != "catlyn"
			&& file_exists("characters/" + official_folder + "/data/character_config.ini"))
			{
				ds_list_add(extra_characters, official_folder);
			}
			official_folder = file_find_next();
		}
		file_find_close();
		ds_list_sort(extra_characters, true);
		for (var c = 0; c < ds_list_size(extra_characters); c++)
		{
			ds_list_add(global.official_characters, ds_list_find_value(extra_characters, c));
		}
		ds_list_destroy(extra_characters);
	}

	first_character = string(file_find_first(game_save_id + "custom_characters/*", fa_directory))
	if (file_exists(game_save_id + "custom_characters/" + first_character + "/data/character_config.ini"))
	{
		ds_list_add(global.all_loaded_characters, first_character);
		file_found = ""; /* Reset "file found" so it's empty */
	}
}

/* Custom entries keep their old indexes. New official entries are appended. */
function scr_finish_loading_characters()
{
	for (var c = 2; c < ds_list_size(global.official_characters); c++)
	{
		var character_id = ds_list_find_value(global.official_characters, c);
		if (ds_list_find_index(global.all_loaded_characters, character_id) < 0)
		{
			ds_list_add(global.all_loaded_characters, character_id);
		}
	}
	if (global.character_defaults_resolved) return;
	var official_count = ds_list_size(global.official_characters);
	if (official_count == 0) return;
	for (var p = 1; p <= global.max_players; p++)
	{
		var default_id = ds_list_find_value(global.official_characters, (p - 1) mod official_count);
		var default_index = ds_list_find_index(global.all_loaded_characters, default_id);
		var chosen_index = global.character_index[p - 1];
		if (global.saved_character_name[p] != "")
		{
			chosen_index = ds_list_find_index(global.all_loaded_characters, global.saved_character_name[p]);
		}
		if (!global.character_choice_saved[p] || chosen_index < 0 || chosen_index >= ds_list_size(global.all_loaded_characters))
		{
			chosen_index = default_index;
		}
		global.character_index[p - 1] = chosen_index;
		global.character_for_player[p] = ds_list_find_value(global.all_loaded_characters, chosen_index);
		if (!global.skin_choice_saved[p])
		{
			var character_folder_path = "characters/" + string(global.character_for_player[p]);
			if (!file_exists(character_folder_path + "/data/character_config.ini"))
			{
				character_folder_path = game_save_id + "custom_characters/" + string(global.character_for_player[p]);
			}
			var skin_count = 1;
			while (file_exists(character_folder_path + "/sprites/skin" + string(skin_count) + "/mask.png")) skin_count++;
			global.actual_skin_for_player[p] = (p - 1) mod skin_count;
		}
		global.skin_for_player[p] = global.actual_skin_for_player[p];
	}
	global.character_defaults_resolved = true;
}
