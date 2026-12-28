function scr_draw_menu_search_id(what_kind_of_id = "level")
{
	if (in_online_search_id)
	{
		var get_window_width = display_get_gui_width();
		var get_window_height = display_get_gui_height();
		var mouse_get_x = device_mouse_x_to_gui(0);
		var mouse_get_y = device_mouse_y_to_gui(0);
		var id_max_length = 9;
		var downloaded_file_name = "";
		var content_type_add_s = string(what_kind_of_id) + "s";
		var delete_file_after_download = true; /* Should be set to true when creating executable, otherwise you can only download one single file before the system breaks */
		var back_to_list_x = 0;
		var back_to_list_y = 0;
		var back_to_list_button_width = 1;
		var fixed_player = 1;
		var draw_name_input_screen_y = get_window_height * 0.5;
		var thumbnail_scale = 1;
		if (!variable_instance_exists(id, "big_collectible_online_entry_cache")) big_collectible_online_entry_cache = scr_big_collectible_entry_cache_create();
		var tier_detail_menu = menu == "play_from_temp" || menu == "download_to_working" || menu == "searched_file_downloaded_play"
			|| menu == "searched_file_downloaded_make" || menu == "open_downloaded_level_folder" || menu == "searched_file_downloaded_delete"
			|| menu == "searched_file_downloaded_back_to_list" || menu == "searched_file_downloaded_report";
		if (!tier_detail_menu || what_kind_of_id != "level" || inform_about_report_feature) big_collectible_online_entry_cache.source_key = "";
		
		var download_temp_path = temp_directory;
		var downloaded_folder_path = normalize_path_seps(download_temp_path + "downloaded_" + string(what_kind_of_id));
		var downloaded_zip_file_path = normalize_path_seps(downloaded_folder_path + "/" + string_upper(search_id) + ".zip");
		if (variable_global_exists("expected_download_zip_path")
		&& global.expected_download_zip_path != "")
		{
			downloaded_zip_file_path = normalize_path_seps(global.expected_download_zip_path);
		}
		
		var please_enter_what = l10n_text("Please enter a level ID");
		
		#region /* Search ID menu */
		if (menu == "search_id_ok")
		|| (menu == "search_id_cancel")
		{
			
			#region /* Set name input screen to always be above the virtual keyboard */
			if (keyboard_virtual_status()
			&& keyboard_virtual_height() != 0
			&& keyboard_virtual_height() != undefined)
			{
				draw_name_input_screen_y = min(get_window_height * 0.5, get_window_height - keyboard_virtual_height() - 160);
			}
			#endregion /* Set name input screen to always be above the virtual keyboard END */
			
			if (!in_online_download_list_menu)
			&& (!automatically_search_for_id)
			{
				search_id = scr_draw_name_input_screen(search_id, id_max_length, c_black, 1, false, get_window_width * 0.5, draw_name_input_screen_y, "search_id_ok", "search_id_cancel", true, false, true);
				draw_set_halign(fa_center);
				draw_set_valign(fa_middle);
				
				if (what_kind_of_id == "character")
				{
					please_enter_what = l10n_text("Please enter a character ID");
				}
				
				scr_draw_text_outlined(get_window_width * 0.5, draw_name_input_screen_y - 64, string(please_enter_what), global.default_text_size * 2, c_black, c_white, 1)
			}
			else
			{
				
				#region /* Opaque transparent black rectangle over whole screen, but underneath text */
				draw_set_alpha(0.75);
				draw_rectangle_color(- 32, - 32, get_window_width + 32, get_window_height + 32, c_black, c_black, c_black, c_black, false);
				draw_set_alpha(1);
				#endregion /* Opaque transparent black rectangle over whole screen, but underneath text END */
				
			}
			
			#region /* Search ID Button Navigation */
			if (menu_delay == 0
			&& menu_joystick_delay == 0)
			{
				if (menu == "search_id_ok")
				{
					if (keyboard_check_pressed(vk_up))
					|| (scr_device_button_check_pressed(global.player_slot[fixed_player], gp_padu))
					|| (scr_device_axis_value(global.player_slot[fixed_player], gp_axislv) < -0.3)
					|| (keyboard_check_pressed(vk_down))
					|| (scr_device_button_check_pressed(global.player_slot[fixed_player], gp_padd))
					|| (scr_device_axis_value(global.player_slot[fixed_player], gp_axislv) > +0.3)
					{
						menu_delay = 3;
						can_navigate = true;
						menu = "search_id_cancel";
					}
				}
				else
				if (menu == "search_id_cancel")
				{
					if (keyboard_check_pressed(vk_up))
					|| (scr_device_button_check_pressed(global.player_slot[fixed_player], gp_padu))
					|| (scr_device_axis_value(global.player_slot[fixed_player], gp_axislv) < -0.3)
					|| (keyboard_check_pressed(vk_down))
					|| (scr_device_button_check_pressed(global.player_slot[fixed_player], gp_padd))
					|| (scr_device_axis_value(global.player_slot[fixed_player], gp_axislv) > +0.3)
					{
						menu_delay = 3;
						can_navigate = true;
						menu = "search_id_ok";
					}
				}
			}
			#endregion /* Search ID Button Navigation END */
			
			#region /* Press Escape to back out from Search ID menu */
			if (global.clicking_cancel_input_screen)
			&& (scr_online_token_is_valid() == true)
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			{
				show_level_editor_corner_menu = true;
				search_for_id_still = false;
				global.download_request_timeout_end = undefined;
				global.download_failure_reason = "";
				global.expected_download_zip_path = "";
				search_id = "";
				online_retry_context = undefined;
				select_custom_level_menu_open = false;
				menu_delay = 3;
				menu = "online_download_list_load"; /* Go back to online level list */
			}
			#endregion /* Press Escape to back out from Search ID menu END */
			
			#region /* If game is retrieving a level ID over id_max_length, then show download failed and why */
			if (automatically_search_for_id)
			&& (search_for_id_still)
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			{
				if (string_length(search_id) < id_max_length)
				|| (string_length(search_id) > id_max_length)
				{
					menu = "searched_file_downloaded_failed";
					menu_delay = 3;
				}
			}
			#endregion /* If game is retrieving a level ID over id_max_length, then show download failed and why */
			
			#region /* Press Enter to search for the inputted ID */
			if (menu_delay == 0 && menu_joystick_delay == 0)
			&& (keyboard_string != "")
			&& (string_length(search_id) == id_max_length)
			&& (search_id != undefined)
			{
				if (global.clicking_ok_input_screen)
				|| (automatically_search_for_id) /* If you enter this menu from "online level list menu", automatically enter the search ID and search for the level */
				{
					if (scr_begin_user_online_flow("search_id_ok", "download_online_search_id", what_kind_of_id, "scr_draw_menu_search_id")) /* Need to check if OS is connected to network before getting online */
					{
						if (what_kind_of_id == "level")
						{
							global.save_data_size_is_sufficient = true; /* Online levels are staged in temporary storage, so skip Switch save-data checks here. */
						}
						else
						{
							scr_switch_expand_save_data(); /* Character downloads still end up in user save data. */
						}
						
						if (global.save_data_size_is_sufficient)
						{
							search_for_id_still = true; /* Turn this on when you want to search for ID */
							global.download_failure_reason = "";
							
							/* Create DS Map to hold the HTTP Header info */
							var id_search_request_headers = ds_map_create();
							
							/* Add to the header DS Map */
							ds_map_add(id_search_request_headers, "Content-Type", "application/json");
							ds_map_add(id_search_request_headers, "User-Agent", "gmdownloader");
							ds_map_add(id_search_request_headers, "X-API-Key", global.api_key);
							
							/* Send the HTTP GET request to the /download endpoint */
							global.search_id = string_upper(search_id);
							global.expected_download_zip_path = normalize_path_seps(downloaded_folder_path + "/" + global.search_id + ".zip");
							global.http_request_id = http_request(
								"https://" + global.base_url + "/download/" + string(content_type_add_s) + "/" + global.search_id,
								"GET",
								id_search_request_headers,
								""
							);
							
							if (global.http_request_id != -1)
							{
								if (!variable_global_exists("http_request_contexts")
								|| global.http_request_contexts == noone)
								{
									global.http_request_contexts = ds_map_create();
								}

								var _req_key = string(global.http_request_id);
								if (ds_map_exists(global.http_request_contexts, _req_key))
								{
									ds_map_replace(global.http_request_contexts, _req_key, "online_content_primary");
								}
								else
								{
									ds_map_add(global.http_request_contexts, _req_key, "online_content_primary");
								}

								global.online_primary_request_active = global.http_request_id;
								global.language_update_blocked = true;
								global.language_update_pending = true;
								global.download_request_timeout_end = current_time + 15000;
							}
							else
							{
								scr_invalidate_online_session("search_id_http_request_failed", "scr_draw_menu_search_id");
								scr_route_network_async_failure_to_menu(true);
							}
							ds_map_destroy(id_search_request_headers);
							
							automatically_search_for_id = false;
							in_online_download_list_menu = false; show_debug_message("[scr_draw_menu_search_id] 'In online download list menu' is set to false");
							global.online_download_list = ""; /* Reset "global online download list" so you can reload online download list next time you go to this menu */
							global.level_description = ""; /* Reset the description to be empty */
							//online_content_data = undefined; show_debug_message("[scr_draw_menu_search_id] 'online content data' is set to undefined"); /* Reset "online content data" so you can reload online level list next time you go to this menu */
							//info_data = undefined; /* Don't forget to reset info data too */
							if (menu != "searched_file_downloaded_failed")
							&& (menu != "network_error")
							&& (menu != "network_error_copy_error_code")
							&& (menu != "network_error_main_menu")
							{
								menu = "searching_for_id";
								menu_delay = 3;
							}
						}
						else
						{
							search_for_id_still = false;
							global.download_request_timeout_end = undefined;
							global.download_failure_reason = "save_data_insufficient";
							global.expected_download_zip_path = "";
							in_online_download_list_menu = false; show_debug_message("[scr_draw_menu_search_id] 'In online download list menu' is set to false");
							menu = "searched_file_downloaded_failed";
							menu_delay = 3;
						}
					}
					else
					{
						menu_delay = 3;
					}
				}
			}
			#endregion /* Press Enter to search for the inputted ID END */
			
			if (!global.online_token_validated
			|| !scr_check_network_connection(network_connect_passive))
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			{
				global.download_request_timeout_end = undefined;
				global.download_failure_reason = "";
				global.expected_download_zip_path = "";
				in_online_download_list_menu = false; show_debug_message("[scr_draw_menu_search_id] 'In online download list menu' is set to false");
				
				if (content_type == "character")
				{
					scr_handle_no_network_connection("scr_draw_menu_search_id", "download_online_search_id");
					menu_delay = 3;
				}
				else
				if (content_type == "level")
				{
					select_custom_level_menu_open = true;
					show_level_editor_corner_menu = false;
					open_sub_menu = false;
					scr_handle_no_network_connection("scr_draw_menu_search_id"); /* Make sure you don't set specific retry menu here */
					menu_delay = 3;
				}
			}
			
		}
		#endregion /* Search ID menu END */
		
		else
		
		#region /* Searching for ID menu */
		if (menu == "searching_for_id")
		&& (menu_delay == 0 && menu_joystick_delay == 0)
		{
			/* Dedicated timeout for ID download flow so this state never loops forever */
			if (global.download_request_timeout_end != undefined)
			&& (current_time >= global.download_request_timeout_end)
			{
				scr_log("WARN", "LANG.UPDATE", "release_block_on_search_timeout", "request_id=" + string(global.online_primary_request_active));
				scr_invalidate_online_session("search_id_timeout", "scr_draw_menu_search_id");
				scr_route_network_async_failure_to_menu(true);
			}
			
			#region /* Download file */
			if (menu == "searching_for_id")
			&& file_exists(normalize_path_seps(downloaded_zip_file_path)) /* Find if a new "zip" file has been downloaded */
			{
				online_retry_context = undefined;
				if (what_kind_of_id == "level")
				{
					global.save_data_size_is_sufficient = true; /* Online levels are unpacked into temporary storage, so skip Switch save-data checks here. */
				}
				else
				{
					scr_switch_expand_save_data(); /* Character downloads still end up in user save data. */
				}
				
				if (global.save_data_size_is_sufficient)
				{
					/* First, unzip the downloaded file */
					zip_unzip(normalize_path_seps(downloaded_zip_file_path), normalize_path_seps(downloaded_folder_path)); /* Unzip the downloaded file when the game finds it */
					show_debug_message("[scr_draw_menu_search_id] zip_unzip(" + normalize_path_seps(downloaded_zip_file_path) + ", " + normalize_path_seps(downloaded_folder_path) + ");");
					
					/* Must delete downloaded "zip" file after unzipping the downloaded zip file, before game can properly recognize the unzipped folder */
					if (delete_file_after_download)
					{
						file_delete(downloaded_zip_file_path); /* When the downloaded zip file is unzipped, immediately delete the zip file that is left */
					}
					
					/* Important that you retrieve the correct level name, one time it retrieved "undefined.zip" by mistake */
					downloaded_file_name = string(file_find_first(normalize_path_seps(downloaded_folder_path + "/*"), fa_directory)); /* After deleting the zip file left after unzipping, get the name of the directory that is left in the download folder */
					show_debug_message("[scr_draw_menu_search_id] downloaded_file_name = " + string(downloaded_file_name) + "\n");
					
					/* Copy the downloaded file lastly */
					if (what_kind_of_id == "level")
					{
						scr_copy_move_files(normalize_path_seps(downloaded_folder_path + "/" + string(downloaded_file_name)),
											normalize_path_seps(download_temp_path + "custom_" + string(what_kind_of_id) + "s/" + string(downloaded_file_name)), delete_file_after_download);
					}
					else
					if (what_kind_of_id == "character")
					{
						scr_copy_move_files(normalize_path_seps(downloaded_folder_path + "/" + string(downloaded_file_name)),
											normalize_path_seps(game_save_id + "custom_" + string(what_kind_of_id) + "s/" + string(downloaded_file_name)), delete_file_after_download);
					}
					
					#region /* Get downloaded level info */
					if (what_kind_of_id == "level")
					{
						global.level_folder_name = downloaded_file_name;

						var display_name_for_download = string(downloaded_file_name);
						var downloaded_info_path = normalize_path_seps(download_temp_path + "custom_levels/" + string(downloaded_file_name) + "/data/level_information.ini");

						if (file_exists(downloaded_info_path))
						{
							ini_open(downloaded_info_path);
							display_name_for_download = ini_read_string("info", "level_name", display_name_for_download);
							ini_close();
						}

						if (switch_check_profanity(display_name_for_download))
						{
							masked_level_name = string(switch_mask_profanity(display_name_for_download));
						}
						else
						{
							masked_level_name = string(display_name_for_download);
						}

						global.level_name = display_name_for_download;
						
						global.select_level_index = ds_list_find_index(global.all_loaded_custom_levels, global.level_folder_name); /* "Select level index" should be set to where the downloaded custom level is saved */
						
						if (downloaded_thumbnail_sprite == noone)
						{
							if (file_exists(normalize_path_seps(download_temp_path + "custom_levels/" + scr_get_custom_level_folder_name() + "/thumbnail.png")))
							{
								downloaded_thumbnail_sprite = sprite_add(normalize_path_seps(download_temp_path + "custom_levels/" + scr_get_custom_level_folder_name() + "/thumbnail.png"), 0, false, true, 0, 0);
							}
							else
							if (file_exists(normalize_path_seps(download_temp_path + "custom_levels/" + scr_get_custom_level_folder_name() + "/automatic_thumbnail.png")))
							{
								downloaded_thumbnail_sprite = sprite_add(normalize_path_seps(download_temp_path + "custom_levels/" + scr_get_custom_level_folder_name() + "/automatic_thumbnail.png"), 0, false, true, 0, 0);
							}
						}
						
						if (file_exists(normalize_path_seps(download_temp_path + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini")))
						{
							
							#region /* Load level info before anything */
							ini_open(normalize_path_seps(download_temp_path + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini"));
							level_has_custom_background = ini_read_real("info", "level_has_custom_background", false); /* Show if level uses custom backgrounds */
							downloaded_level_is_daily_build = ini_read_real("info", "if_daily_build", false);
							global.level_description = ini_read_string("info", "level_description", "");
							masked_username = ini_read_string("info", "username", "");
							development_stage_index = ini_read_string("info", "development_stage_index", 1);
							downloaded_content_is_unlisted = ini_read_string("info", "visibility_index", 0);
							
							#region /* Show what version of the game the level was first created in */
							/* This should make it easier to port old levels to new game versions */
							/* Showing the original version number makes it easier to pinpoint what changes happened from one version to another */
							made_in_what_version_text = "";
							first_created_on_version = "";
							
							if (ini_key_exists("info", "first_created_on_version"))
							{
								if (string_digits(ini_read_string("info", "first_created_on_version", "v" + scr_get_build_date())) < string_digits(scr_get_build_date()))
								{
									made_in_what_version_text = l10n_text("Level made in old version");
								}
								else
								if (string_digits(ini_read_string("info", "first_created_on_version", "v" + scr_get_build_date())) > string_digits(scr_get_build_date()))
								{
									made_in_what_version_text = l10n_text("Level made in new version");
								}
								
								first_created_on_version = ini_read_string("info", "first_created_on_version", "v" + scr_get_build_date());
							}
							#endregion /* Show what version of the game the level was first created in END */
							
							ini_close();
							
							if (switch_check_profanity(global.level_description))
							{
								global.level_description = string(switch_mask_profanity(global.level_description));
							}
							
							if (switch_check_profanity(masked_username))
							{
								masked_username = string(switch_mask_profanity(masked_username));
							}
							#endregion /* Load level info before anything END */
							
						}
						
						if (file_exists(normalize_path_seps(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini")))
						{
							menu = "searched_file_downloaded_play"; /* Go to the screen where you play or make a level from the working directory */
						}
						else
						{
							menu = "play_from_temp"; /* Go to the screen where you get so choose if you want to play from temp directory, or download to working directory */
						}
					}
					#endregion /* Get downloaded level info END */
					
					else
					
					#region /* Get downloaded character info */
					if (what_kind_of_id == "character")
					{
						downloaded_character_name = string(downloaded_file_name);
						
						if (switch_check_profanity(downloaded_file_name))
						{
							masked_character_name = string(switch_mask_profanity(downloaded_file_name));
						}
						else
						{
							masked_character_name = string(downloaded_file_name);
						}
						
						scr_delete_sprite_properly(downloaded_thumbnail_sprite);
						downloaded_thumbnail_sprite = noone;
						
						scr_set_character_folder(fixed_player, 0, string(downloaded_character_name));
						ini_open(string(character_folder) + "/data/sprite_origin_point.ini");
						downloaded_thumbnail_sprite = scr_initialize_character_sprite("idle", downloaded_thumbnail_sprite);
						downloaded_thumbnail_sprite = scr_initialize_character_sprite("stand", downloaded_thumbnail_sprite);
						downloaded_thumbnail_sprite = scr_initialize_character_sprite("character_select_portrait", downloaded_thumbnail_sprite);
						ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
						
						if (file_exists(normalize_path_seps(game_save_id + "custom_characters/" + string(downloaded_character_name) + "/data/character_config.ini")))
						{
							ini_open(normalize_path_seps(game_save_id + "custom_characters/" + string(downloaded_character_name) + "/data/character_config.ini"));
							global.level_description = ini_read_string("info", "character_description", "");
							masked_username = ini_read_string("info", "username", "");
							
							#region /* Show what version of the game the character was first created in */
							/* This should make it easier to port old characters to new game versions */
							/* Showing the original version number makes it easier to pinpoint what changes happened from one version to another */
							made_in_what_version_text = "";
							first_created_on_version = "";
							
							if (ini_key_exists("info", "first_created_on_version"))
							{
								if (string_digits(ini_read_string("info", "first_created_on_version", "v" + scr_get_build_date())) < string_digits(scr_get_build_date()))
								{
									made_in_what_version_text = l10n_text("Character made in old version");
								}
								else
								if (string_digits(ini_read_string("info", "first_created_on_version", "v" + scr_get_build_date())) > string_digits(scr_get_build_date()))
								{
									made_in_what_version_text = l10n_text("Character made in new version");
								}
								
								first_created_on_version = ini_read_string("info", "first_created_on_version", "v" + scr_get_build_date());
							}
							#endregion /* Show what version of the game the level was first created in END */
							
							ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
							
							if (switch_check_profanity(global.level_description))
							{
								global.level_description = string(switch_mask_profanity(global.level_description));
							}
							
							if (switch_check_profanity(masked_username))
							{
								masked_username = string(switch_mask_profanity(masked_username));
							}
						}
						
						have_downloaded_from_server = true;
						menu = "searched_file_downloaded_back_to_list"; /* Go to the screen where you see the file has been downloaded */
					}
					#endregion /* Get downloaded character info END */
					
					search_for_id_still = false;
					global.download_request_timeout_end = undefined;
					global.download_failure_reason = "";
					global.expected_download_zip_path = "";
					menu_delay = 3;
				}
				else
				{
					search_for_id_still = false;
					global.download_request_timeout_end = undefined;
					global.download_failure_reason = "save_data_insufficient";
					global.expected_download_zip_path = "";
					menu = "searched_file_downloaded_failed";
					menu_delay = 3;
				}
			}
			#endregion /* Download file END */

			/* Menu changed during processing (success/failure/timeout), stop drawing this state immediately. */
			if (menu != "searching_for_id")
			{
				exit;
			}
			
			#region /* Draw text explaining to the player that the file is downloading, and a loading icon that is spinning */
			
			/* Opaque transparent black rectangle over whole screen, but underneath name input screen */
			draw_set_alpha(0.75);
			draw_rectangle_color(- 32, - 32, get_window_width + 32, get_window_height + 32, c_black, c_black, c_black, c_black, false);
			draw_set_alpha(1);
			
			draw_set_halign(fa_center);
			draw_set_valign(fa_middle);
			scr_draw_text_outlined(get_window_width * 0.5, get_window_height * 0.5, l10n_text("Downloading" + " " + string(what_kind_of_id) + "..."), global.default_text_size * 2, c_black, c_white, 1);
			scr_draw_text_outlined(get_window_width * 0.5, get_window_height * 0.5 + 64, string(global.search_id), global.default_text_size, c_black, c_white, 1);
			
			/* If we could show the player the growing http buffer, that would be great feedback that the files are downloading */
			/* var growing_http_buffer = buffer_get_size(global.http_request_id) */
			/* scr_draw_text_outlined(get_window_width * 0.5, get_window_height * 0.5 + 128, "Growing http buffer to: " + string(growing_http_buffer), global.default_text_size, c_black, c_white, 1) */
			
			/* Draw loading icon when waiting for download */
			draw_set_halign(fa_center);
			draw_set_valign(fa_middle);
			scr_draw_loading(1, get_window_width * 0.5, get_window_height * 0.5 + 64 + 64, "");
			
			#endregion /* Draw text explaining to the player that the file is downloading, and a loading icon that is spinning END */
			
			#region /* You can always cancel searching if game can't find file on server */
			var cancel_button_y = get_window_height * 0.5 + 100 + 64;
			draw_menu_button(get_window_width * 0.5 - 185, cancel_button_y, l10n_text("Cancel"), "searching_for_id", "searching_for_id");
			draw_sprite_ext(spr_icon_back, 0, get_window_width * 0.5 - 185 + 16, cancel_button_y + 20, 1, 1, 0, c_white, 1);
			
			if (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 - 185, cancel_button_y, get_window_width * 0.5 + 185, cancel_button_y + 41))
			&& (global.controls_used_for_navigation == "mouse")
			&& (mouse_check_button_released(mb_left))
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			|| (menu == "searching_for_id")
			&& (key_accept_pressed || key_back_pressed)
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			{
				if (scr_online_token_is_valid())
				{
					search_for_id_still = false;
					global.download_request_timeout_end = undefined;
					global.download_failure_reason = "";
					global.expected_download_zip_path = "";
					in_online_download_list_menu = true; show_debug_message("[scr_draw_menu_search_id] 'In online download list menu' is set to true\n");
					menu_delay = 3;
					menu = "online_download_list_load";
				}
			}
			#endregion /* You can always cancel searching if game can't find file on server END */
			
			if (!global.online_token_validated
			|| !scr_check_network_connection(network_connect_passive))
			{
				search_for_id_still = false;
				global.download_request_timeout_end = undefined;
				global.download_failure_reason = "network";
				global.expected_download_zip_path = "";
				in_online_download_list_menu = false; show_debug_message("[scr_draw_menu_search_id] 'In online download list menu' is set to false");
				
				if (content_type == "character")
				{
					scr_handle_no_network_connection("scr_draw_menu_search_id", "download_online_search_id");
				}
				else
				if (content_type == "level")
				{
					select_custom_level_menu_open = true;
					show_level_editor_corner_menu = false;
					scr_handle_no_network_connection("scr_draw_menu_search_id"); /* Make sure you don't set specific retry menu here */
				}
			}
		}
		#endregion /* Searching for ID menu END */
		
		else
		
		#region /* Searched file downloaded menu */
		if (menu == "play_from_temp") /* Play from temp directory */
		|| (menu == "download_to_working") /* Or Download to working directory */
		|| (menu == "searched_file_downloaded_play")
		|| (menu == "searched_file_downloaded_make")
		|| (menu == "open_downloaded_level_folder")
		|| (menu == "searched_file_downloaded_delete")
		|| (menu == "searched_file_downloaded_back_to_list")
		|| (menu == "searched_file_downloaded_report")
		|| (menu == "searched_file_downloaded_i_understand")
		{
			
			/* Opaque transparent black rectangle over whole screen, but underneath text */
			draw_set_alpha(0.75);
			draw_rectangle_color(- 32, - 32, get_window_width + 32, get_window_height + 32, c_black, c_black, c_black, c_black, false);
			draw_set_alpha(1);
			
			/* If content is early access, tell the player that at this screen */
			if (development_stage_index == 0)
			{
				draw_rectangle_color(- 32, get_window_height - 128, get_window_width + 32, get_window_height + 32, c_black, c_black, c_blue, c_blue, false);
				draw_set_halign(fa_left);
				scr_draw_text_outlined(32, get_window_height - 64, l10n_text("Early Access"), global.default_text_size, c_black, c_white, 1);
				draw_set_halign(fa_center);
			}
			
			#region /* If level existed and is downloaded, show this menu */
			if (file_exists(normalize_path_seps(download_temp_path + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini")))
			|| (file_exists(normalize_path_seps(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini")))
			|| (file_exists(normalize_path_seps(game_save_id + "custom_characters/" + string(downloaded_character_name) + "/data/character_config.ini")))
			{
				
				if (what_kind_of_id == "level")
				{
					/* Show level name, level thumbnail, and level description */
					var tier_detail_visible = false;
					var tier_detail_width = min(370, max(32, get_window_width * 0.3));
					var tier_detail_height = max(24, get_window_height - 64 - 16);
					if (!inform_about_report_feature && can_navigate)
					{
						var tier_folder = scr_get_custom_level_folder_name();
						var tier_root = file_exists(normalize_path_seps(game_save_id + "custom_levels/" + tier_folder + "/data/level_information.ini"))
							? game_save_id : normalize_path_seps(download_temp_path);
						var tier_data_path = tier_root + "custom_levels/" + tier_folder + "/data/";
						scr_big_collectible_entry_cache_refresh(big_collectible_online_entry_cache, tier_data_path + "level_information.ini",
							tier_data_path + "object_placement_all.json", false, "", tier_folder, global.level_name);
						tier_detail_visible = scr_big_collectible_entry_has_rows(big_collectible_online_entry_cache.model);
					}
					
					#region /* Draw Level Thumbnail */
					if (get_window_height <= 720)
					{
						thumbnail_scale = 1.1;
					}
					else
					{
						thumbnail_scale = 2;
					}
					thumbnail_scale = min(thumbnail_scale, max(64, get_window_width - 32) / 384);
					var tier_thumbnail_left = (get_window_width - 384 * thumbnail_scale) * 0.5;
					var tier_detail_left = 0;
					if (tier_detail_visible)
					{
						/* Keep the thumbnail centered. The independent progress panel uses the right gutter. */
						thumbnail_scale = min(thumbnail_scale, max(64, get_window_width - 2 * (min(220, get_window_width * 0.3) + 32)) / 384,
							max(48, get_window_height - (global.enable_option_for_pc ? 9 : 8) * 42 - 80) / 216);
						tier_thumbnail_left = (get_window_width - 384 * thumbnail_scale) * 0.5;
						tier_detail_width = min(370, max(32, tier_thumbnail_left - 32));
						var tier_fitted = scr_big_collectible_selector_layout(big_collectible_online_entry_cache.model,
							0, 64, tier_detail_width, tier_detail_height, big_collectible_online_entry_cache.state.scroll);
						tier_detail_left = get_window_width - 16 - tier_fitted.width;
						if (menu_delay == 0 && menu_joystick_delay == 0)
						{
							var tier_choice = scr_big_collectible_selector_step(big_collectible_online_entry_cache.state, big_collectible_online_entry_cache.model,
								tier_detail_left, 64, tier_detail_width, tier_detail_height, fixed_player);
							if (tier_choice >= 0 && scr_big_collectible_preview_choose(big_collectible_online_entry_cache.model, tier_choice)) menu_delay = 3;
						}
					}
					
					if (sprite_exists(downloaded_thumbnail_sprite))
					{
						draw_sprite_ext(
							downloaded_thumbnail_sprite,
							0,
							tier_thumbnail_left,
							64,
							(384 / sprite_get_width(downloaded_thumbnail_sprite)) * thumbnail_scale,
							(216 / sprite_get_height(downloaded_thumbnail_sprite)) * thumbnail_scale,
							0,
							c_white,
							1
						);
					}
					else
					{
						if (tier_detail_visible)
						{
							draw_sprite_ext(spr_thumbnail_missing, 0, tier_thumbnail_left, 64,
								384 * thumbnail_scale / sprite_get_width(spr_thumbnail_missing), 216 * thumbnail_scale / sprite_get_height(spr_thumbnail_missing), 0, c_white, 1);
						}
						else draw_sprite_ext(spr_thumbnail_missing, 0, tier_thumbnail_left, 64,
							384 * thumbnail_scale / sprite_get_width(spr_thumbnail_missing), 216 * thumbnail_scale / sprite_get_height(spr_thumbnail_missing), 0, c_white, 1);
					}
					if (tier_detail_visible) scr_big_collectible_entry_draw(big_collectible_online_entry_cache, tier_detail_left, 64, tier_detail_width, tier_detail_height, fixed_player);
					#endregion /* Draw Level Thumbnail END */
					
				}
				else
				if (what_kind_of_id == "character")
				{
					
					#region /* Draw Character Thumbnail */
					if (sprite_exists(downloaded_thumbnail_sprite))
					{
						var scale_offset = 1;
						var scale_x = (392 / sprite_get_width(downloaded_thumbnail_sprite)) * scale_offset;
						var scale_y = scale_x;

						/* Center the sprite by its bbox center (ignores whatever origin the sprite has) */
						var target_x = get_window_width * 0.5;
						var target_y = get_window_height * 0.5 - 100;
						var bbox_cx = (sprite_get_bbox_left(downloaded_thumbnail_sprite) + sprite_get_bbox_right(downloaded_thumbnail_sprite)) * 0.5;
						var bbox_cy = (sprite_get_bbox_top(downloaded_thumbnail_sprite) + sprite_get_bbox_bottom(downloaded_thumbnail_sprite)) * 0.5;
						var origin_adjust_x = bbox_cx - sprite_get_xoffset(downloaded_thumbnail_sprite);
						var origin_adjust_y = bbox_cy - sprite_get_yoffset(downloaded_thumbnail_sprite);
						var draw_x = target_x - origin_adjust_x * scale_x;
						var draw_y = target_y - origin_adjust_y * scale_y;

						draw_sprite_ext(
							downloaded_thumbnail_sprite,
							0,
							draw_x,
							draw_y,
							scale_x,
							scale_y,
							0,
							c_white,
							1
						);
					}
					else
					{
						draw_sprite_ext(spr_thumbnail_missing, 0, get_window_width * 0.5 - 192, 64, 1, 1, 0, c_white, 1);
					}
					#endregion /* Draw Character Thumbnail END */
					
				}
				
				draw_set_halign(fa_center);
				draw_set_valign(fa_middle);
				search_for_id_still = false;
				
				/* Declare once so they're in scope everywhere in this script */
				var draw_id_y = 32;
				var draw_name_y;
				var draw_unlisted_y;
				var draw_author_name_y;
				var draw_description_y;
				var searched_file_play_y;
				var searched_file_make_y;
				var searched_file_open_folder_y;
				var searched_file_downloaded_delete_y;

				if (global.enable_option_for_pc)
				{
					if (downloaded_content_is_unlisted)
					{
						draw_name_y = get_window_height - (42 * 9);
						draw_unlisted_y = get_window_height - (42 * 8);
					}
					else
					{
						draw_name_y = get_window_height - (42 * 8);
						draw_unlisted_y = get_window_height + 999;
					}

					draw_author_name_y = get_window_height - (42 * 7);
					draw_description_y = get_window_height - (42 * 6);
					searched_file_play_y = get_window_height - (42 * 5);
					searched_file_make_y = get_window_height - (42 * 4);
					searched_file_open_folder_y = get_window_height - (42 * 3);
					searched_file_downloaded_delete_y = get_window_height - (42 * 2);
				}
				else
				{
					if (downloaded_content_is_unlisted)
					{
						draw_name_y = get_window_height - (42 * 8);
						draw_unlisted_y = get_window_height - (42 * 7);
					}
					else
					{
						draw_name_y = get_window_height - (42 * 7);
						draw_unlisted_y = get_window_height + 999;
					}

					draw_author_name_y = get_window_height - (42 * 6);
					draw_description_y = get_window_height - (42 * 5);
					searched_file_play_y = get_window_height - (42 * 4);
					searched_file_make_y = get_window_height - (42 * 3);
					searched_file_open_folder_y = -999;
					searched_file_downloaded_delete_y = get_window_height - (42 * 2);
				}
				
				var back_to_list_text = l10n_text("Back"); /* Back to online character list */
				var searched_file_downloaded_back_text = l10n_text("Back to character select");
				
				if (what_kind_of_id == "level")
				{
					/* Draw Level Name */
					draw_set_halign(fa_center);
					scr_draw_text_outlined(get_window_width * 0.5, draw_name_y, string(masked_level_name), global.default_text_size * 1.9, c_black, c_white, 1);
					
					/* Draw if level is unlisted */
					if (downloaded_content_is_unlisted)
					{
						scr_draw_text_outlined(get_window_width * 0.5, draw_unlisted_y, l10n_text("Unlisted"), global.default_text_size, c_black, c_white, 1);
						draw_sprite_ext(spr_icon_unlisted, 1, get_window_width * 0.5 - 100, draw_unlisted_y, 1, 1, 0, c_white, 1);
					}
					
					/* Level is downloaded, so you get a choice if you want to play, make, or go back to custom level select*/
					if (file_exists(normalize_path_seps(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini")))
					&& (!inform_about_report_feature)
					{
						draw_menu_button(get_window_width * 0.5 - 185, searched_file_play_y, l10n_text("Play"), "searched_file_downloaded_play", "searched_file_downloaded_play");
						draw_menu_button(get_window_width * 0.5 - 185, searched_file_make_y, l10n_text("Make"), "searched_file_downloaded_make", "searched_file_downloaded_make");
					}
					
					else
					
					/* Level is only downloaded to temp directory, now you get to choose if you want to play from temp directory or if you want to download to working directory */
					if (file_exists(normalize_path_seps(download_temp_path + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini")))
					&& (!inform_about_report_feature)
					{
						draw_menu_button(get_window_width * 0.5 - 185, searched_file_play_y, l10n_text("Play"), "play_from_temp", "play_from_temp");
						
						if (ds_list_size(global.all_loaded_custom_levels) - 1 < global.max_custom_levels) /* Don't let player download levels if they have reached the max amount of levels stored */
						{
							draw_menu_button(get_window_width * 0.5 - 185, searched_file_make_y, l10n_text("Download to Level Select"), "download_to_working", "download_to_working");
						}
					}
					
					back_to_list_text = l10n_text("Back"); /* Back to online level list */
					searched_file_downloaded_back_text = l10n_text("Back to custom level select");
				}
				else
				if (!inform_about_report_feature)
				{
					/* Draw Character Name */
					draw_set_halign(fa_center);
					scr_draw_text_outlined(get_window_width * 0.5, draw_name_y, string(downloaded_character_name), global.default_text_size * 1.9, c_black, c_white, 1);
				}
				
				draw_set_halign(fa_center);
				draw_set_valign(fa_middle);
				
				/* Draw if level was made with Daily Build */
				if (downloaded_level_is_daily_build)
				{
					draw_sprite_ext(spr_icon_daily_build, 0, get_window_width * 0.5 - 216, draw_id_y, 1, 1, 0, c_white, 1);
				}
				
				/* Draw ID */
				scr_draw_text_outlined(get_window_width * 0.5, draw_id_y, l10n_text(string(what_kind_of_id)) + " " + l10n_text("ID") + ": " + string_upper(search_id), global.default_text_size * 1.25, c_black, c_white, 1);
				
				/* Draw who made the level */
				if (masked_username != "")
				{
					scr_draw_text_outlined(get_window_width * 0.5, draw_author_name_y, l10n_text("By") + ": " + string(masked_username), global.default_text_size, c_black, c_white, 1);
				}
				
				/* Draw Description */
				scr_draw_text_outlined(get_window_width * 0.5, draw_description_y, string(global.level_description), global.default_text_size, c_black, c_white, 1);
				
				#region /* Show what version of the game the content was first created in */
				/* This should make it easier to port old content to new game versions */
				/* Showing the original version number makes it easier to pinpoint what changes happened from one version to another */
				draw_set_halign(fa_right);
				draw_set_valign(fa_middle);
				
				if (made_in_what_version_text != "")
				{
					scr_draw_text_outlined(get_window_width - 8, 16, string(made_in_what_version_text), global.default_text_size * 0.75, c_black, c_white, 1);
				}
				
				if (first_created_on_version != "")
				{
					scr_draw_text_outlined(get_window_width - 8, 40, l10n_text("First created on version") + ": " + string(first_created_on_version), global.default_text_size * 0.75, c_black, c_white, 1);
				}
				#endregion /* Show what version of the game the content was first created in END */
				
				if (what_kind_of_id == "level")
				&& (variable_instance_exists(self, "level_has_custom_background"))
				&& (level_has_custom_background)
				{
					draw_sprite_ext(spr_icon_pen, 1, get_window_width - string_width(l10n_text("Uses Custom Background")), 80, 1, 1, 0, c_white, 1);
					scr_draw_text_outlined(get_window_width - 8, 80, l10n_text("Uses Custom Background"), global.default_text_size, c_black, c_white, 1);
				}
				
				draw_set_halign(fa_center);
				
				if (!inform_about_report_feature)
				{
					if (what_kind_of_id == "level")
					&& (file_exists(normalize_path_seps(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini")))
					|| (what_kind_of_id == "character")
					&& (file_exists(normalize_path_seps(game_save_id + "custom_characters/" + string(downloaded_character_name) + "/data/character_config.ini")))
					{
						draw_menu_button(get_window_width * 0.5 - 185, searched_file_downloaded_delete_y, l10n_text("Delete"), "searched_file_downloaded_delete", "searched_file_downloaded_delete", c_red);
						draw_sprite_ext(spr_icon_delete, 0, get_window_width * 0.5 - 185 + 16, searched_file_downloaded_delete_y + 20, 1, 1, 0, c_white, 1);
					}
					
					if (what_kind_of_id == "character")
					&& (file_exists(normalize_path_seps(game_save_id + "custom_characters/" + string(downloaded_character_name) + "/data/character_config.ini")))
					{
						back_to_list_x = get_window_width * 0.5 - 185;
						back_to_list_y = searched_file_downloaded_delete_y - 42;
					}
					
					draw_menu_button_sprite(spr_menu_button, back_to_list_x, back_to_list_y, 0, 0, back_to_list_button_width, 1, 370 * back_to_list_button_width, 42, back_to_list_text, "searched_file_downloaded_back_to_list", "searched_file_downloaded_back_to_list");
					draw_sprite_ext(spr_icon_back, 0, back_to_list_x + 16, back_to_list_y + 20, 1, 1, 0, c_white, 1);
				}
				
				#region /* Inform about report feature. Needs to be above all other buttons */
				if (inform_about_report_feature)
				{
					if (menu == "searched_file_downloaded_report")
					&& (menu_delay == 0 && menu_joystick_delay == 0)
					{
						if (key_left)
						|| (key_right)
						|| (key_up)
						|| (key_down)
						{
							menu = "searched_file_downloaded_i_understand";
						}
					}
					else
					if (menu_delay == 0 && menu_joystick_delay == 0)
					{
						menu = "searched_file_downloaded_i_understand";
					}
					
					inform_about_report_feature_alpha = lerp(inform_about_report_feature_alpha, 1, 0.05);
					
					/* Darken background behind report button even more when giving information about the report button */
					draw_set_alpha(inform_about_report_feature_alpha * 0.9);
					draw_rectangle_color(- 32, - 32, get_window_width + 32, get_window_height + 32, c_black, c_black, c_black, c_black, false);
					draw_set_alpha(inform_about_report_feature_alpha);
					
					var inform_about_report_feature_x = 32;
					var inform_about_report_feature_y = 252;
					draw_roundrect_color_ext(16, get_window_height - inform_about_report_feature_y - 32, display_get_gui_width - 16, get_window_height - inform_about_report_feature_y + 64, 50, 50, c_black, c_black, false);
					
					draw_sprite_ext(spr_arrow_swirly, menu_cursor_index, 64, get_window_height - 132 + scr_wave(0, 16, 1), 1, 1, 0, c_white, inform_about_report_feature_alpha);
					draw_set_halign(fa_left);
					scr_draw_text_outlined(inform_about_report_feature_x, get_window_height - inform_about_report_feature_y, l10n_text("If you see any inappropriate content when downloading user-generated content online"), global.default_text_size, c_black, c_white, inform_about_report_feature_alpha);
					scr_draw_text_outlined(inform_about_report_feature_x, get_window_height - inform_about_report_feature_y + 32, l10n_text("Please report it by selecting this button"), global.default_text_size, c_black, c_white, inform_about_report_feature_alpha);
					draw_set_halign(fa_center);
					
					if (inform_about_report_feature_alpha >= 0.99)
					{
						draw_menu_button(get_window_width * 0.5 - 185, get_window_height - 64, l10n_text("I understand"), "searched_file_downloaded_i_understand", "searched_file_downloaded_i_understand", c_lime, inform_about_report_feature_alpha);
					}
					
					if (menu_delay == 0 && menu_joystick_delay == 0)
					&& (inform_about_report_feature_alpha >= 0.99)
					&& (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 - 185, get_window_height - 64, get_window_width * 0.5 + 185, get_window_height - 64 + 41))
					&& (menu == "searched_file_downloaded_i_understand")
					&& (global.controls_used_for_navigation == "mouse")
					&& (mouse_check_button_released(mb_left))
					|| (menu_delay == 0 && menu_joystick_delay == 0)
					&& (inform_about_report_feature_alpha >= 0.99)
					&& (menu == "searched_file_downloaded_i_understand")
					&& (key_accept_pressed)
					{
						menu_delay = 3;
						
						scr_save_ini_open(normalize_path_seps(game_save_id + "save_file/config.ini"));
						ini_write_real("config", "inform_about_report_feature", false);
						ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
						
						inform_about_report_feature = false;
						
						if (what_kind_of_id == "level")
						{
							if (file_exists(normalize_path_seps(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini")))
							{
								menu = "searched_file_downloaded_play"; /* Go to the screen where you play or make a level from the working directory */
							}
							else
							{
								menu = "play_from_temp"; /* Go to the screen where you get so choose if you want to play from temp directory, or download to working directory */
							}
						}
						else
						{
							menu = "searched_file_downloaded_back_to_list"; /* Go to the screen where you see the file has been downloaded */
						}
					}
					
					draw_set_alpha(1);
				}
				#endregion /* Inform about report feature. Needs to be above all other buttons END */
				
				/* Report Button in bottom left corner */
				draw_menu_button(0, get_window_height - 42, l10n_text("Report"), "searched_file_downloaded_report", "searched_file_downloaded_report");
				draw_sprite_ext(spr_icon_report, 0, 16, get_window_height - 42 + 20, 1, 1, 0, c_white, 1);
				
				#region /* Play, Download, Make, Delete, Back Navigation */
				
				#region /* Click Play */
				if (menu_delay == 0 && menu_joystick_delay == 0)
				&& (what_kind_of_id == "level")
				&& (!inform_about_report_feature)
				{
					if (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 - 185, searched_file_play_y, get_window_width * 0.5 + 185, searched_file_play_y + 41))
					&& (global.controls_used_for_navigation == "mouse")
					&& (mouse_check_button_released(mb_left))
					|| (menu == "searched_file_downloaded_play")
					&& (key_accept_pressed)
					|| (menu == "play_from_temp")
					&& (key_accept_pressed)
					{
						/* Play the level */
						global.character_select_in_this_menu = "level_editor"; /* Make sure this variable is set to level editor, as it's necessary when playing levels from online level list */
						global.doing_clear_check_level = false;
						global.actually_play_edited_level = true; /* Even before going to the level, set this variable to true */
						global.play_edited_level = true;
						global.go_to_menu_when_going_back_to_title = "online_download_list_load"; /* If you are playing from Online Level List, game needs to remember this so that you go back to Online Level List after exiting level */
						can_navigate = false;
						menu_delay = 9999;
						
						if (file_exists(normalize_path_seps(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini")))
						{
							global.use_temp_or_working = game_save_id; /* If the level is saved to working directory, then play from working directory */
						}
						else
						{
							global.use_temp_or_working = normalize_path_seps(download_temp_path); /* If the level is saved to temp directory, then play from temp directory */
						}
					}
				}
				#endregion /* Click Play END */
				
				#region /* Click Download */
				if (menu_delay == 0 && menu_joystick_delay == 0)
				&& (what_kind_of_id == "level")
				&& (!inform_about_report_feature)
				&& (!file_exists(normalize_path_seps(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini")))
				{
					if (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 - 185, searched_file_make_y, get_window_width * 0.5 + 185, searched_file_make_y + 41))
					&& (global.controls_used_for_navigation == "mouse")
					&& (mouse_check_button_released(mb_left))
					|| (menu == "download_to_working")
					&& (key_accept_pressed)
					{
						if (ds_list_size(global.all_loaded_custom_levels) - 1 < global.max_custom_levels) /* Don't let player download levels if they have reached the max amount of levels stored */
						{
							/* Download the level to working directory */
							have_downloaded_from_server = true;
							menu_delay = 3;
							global.use_temp_or_working = game_save_id;
							var folder_name_for_copy = scr_get_custom_level_folder_name(); /* Use the actual folder name, not the display name */
							
							var copy_source_path = normalize_path_seps(download_temp_path + "custom_" + string(what_kind_of_id) + "s/" + folder_name_for_copy);
							var copy_target_path = normalize_path_seps(game_save_id + "custom_" + string(what_kind_of_id) + "s/" + folder_name_for_copy);
							scr_copy_move_files(copy_source_path, copy_target_path, delete_file_after_download);
							
							/* Make sure the files have actualy been copied correctly before going to the intended menu */
							if (directory_exists(copy_target_path))
							{
								#region /* After files have been moved to the working directory, check if game doesn't accept photographic images, and if they are found, remove them */
								if (what_kind_of_id == "level"
								&& !global.can_load_photographic_images) /* If you are not allowed to load photographic images */
								{
									ini_open(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini");
									
									if (ini_read_real("Custom Backgrounds", "background1_uses_photographic_image", false) == true)
									{
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background1.png");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background1.bmp");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background1.gif");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background1.jpg");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background1.jpeg");
										ini_write_real("Custom Backgrounds", "background1_uses_photographic_image", false);
									}
									
									if (ini_read_real("Custom Backgrounds", "background2_uses_photographic_image", false) == true)
									{
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background2.png");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background2.bmp");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background2.gif");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background2.jpg");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background2.jpeg");
										ini_write_real("Custom Backgrounds", "background2_uses_photographic_image", false);
									}
									
									if (ini_read_real("Custom Backgrounds", "background3_uses_photographic_image", false) == true)
									{
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background3.png");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background3.bmp");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background3.gif");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background3.jpg");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background3.jpeg");
										ini_write_real("Custom Backgrounds", "background3_uses_photographic_image", false);
									}
									
									if (ini_read_real("Custom Backgrounds", "background4_uses_photographic_image", false) == true)
									{
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background4.png");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background4.bmp");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background4.gif");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background4.jpg");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/background4.jpeg");
										ini_write_real("Custom Backgrounds", "background4_uses_photographic_image", false);
									}
									
									if (ini_read_real("Custom Backgrounds", "foreground1_uses_photographic_image", false) == true)
									{
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground1.png");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground1.bmp");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground1.gif");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground1.jpg");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground1.jpeg");
										ini_write_real("Custom Backgrounds", "foreground1_uses_photographic_image", false);
									}
									
									if (ini_read_real("Custom Backgrounds", "foreground1_5_uses_photographic_image", false) == true)
									{
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground1_5.png");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground1_5.bmp");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground1_5.gif");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground1_5.jpg");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground1_5.jpeg");
										ini_write_real("Custom Backgrounds", "foreground1_5_uses_photographic_image", false);
									}
									
									if (ini_read_real("Custom Backgrounds", "foreground2_uses_photographic_image", false) == true)
									{
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground2.png");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground2.bmp");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground2.gif");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground2.jpg");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground2.jpeg");
										ini_write_real("Custom Backgrounds", "foreground2_uses_photographic_image", false);
									}
									
									if (ini_read_real("Custom Backgrounds", "foreground_secret_uses_photographic_image", false) == true)
									{
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground_secret.png");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground_secret.bmp");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground_secret.gif");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground_secret.jpg");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/background/foreground_secret.jpeg");
										ini_write_real("Custom Backgrounds", "foreground_secret_uses_photographic_image", false);
									}
									
									if (ini_read_real("Custom Backgrounds", "thumbnail_uses_photographic_image", false) == true)
									{
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/thumbnail.png");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/thumbnail.bmp");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/thumbnail.gif");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/thumbnail.jpg");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/thumbnail.jpeg");
										file_delete(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/automatic_thumbnail.png");
										ini_write_real("Custom Backgrounds", "thumbnail_uses_photographic_image", false);
									}
									
									ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
								}
								#endregion /* After files have been moved to the working directory, check if game doesn't accept photographic images, and if they are found, remove them END */
								
								menu = "searched_file_downloaded_play";
							}
						}
					}
				}
				#endregion /* Click Download END */
				
				#region /* Click Make */
				if (menu_delay == 0 && menu_joystick_delay == 0)
				&& (what_kind_of_id == "level")
				&& (!inform_about_report_feature)
				&& (file_exists(normalize_path_seps(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini")))
				{
					if (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 - 185, searched_file_make_y, get_window_width * 0.5 + 185, searched_file_make_y + 41))
					&& (global.controls_used_for_navigation == "mouse")
					&& (mouse_check_button_released(mb_left))
					|| (menu == "searched_file_downloaded_make")
					&& (key_accept_pressed)
					{
						/* Edit the downloaded level */
						global.character_select_in_this_menu = "level_editor"; /* Make sure this variable is set to level editor, as it's necessary when editing levels from online level list */
						global.doing_clear_check_level = false;
						global.actually_play_edited_level = false;
						global.play_edited_level = false;
						global.use_temp_or_working = game_save_id;
						can_navigate = false;
						menu_delay = 9999;
					}
				}
				#endregion /* Click Make END */
				
				#region /* Open Custom Levels Folder */
				if (global.enable_option_for_pc)
				&& (file_exists(normalize_path_seps(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini")))
				{
					draw_menu_button(get_window_width * 0.5 - 185, searched_file_open_folder_y, l10n_text("Open Custom Levels Folder"), "open_downloaded_level_folder", "open_downloaded_level_folder", c_lime, 1, 370, spr_icon_folder);
					
					if (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 - 185, searched_file_open_folder_y, get_window_width * 0.5 - 185 + 371, searched_file_open_folder_y + 41))
					&& (global.controls_used_for_navigation == "mouse")
					&& (mouse_check_button_released(mb_left))
					&& (menu_delay == 0 && menu_joystick_delay == 0)
					|| (menu == "open_downloaded_level_folder")
					&& (key_accept_pressed)
					&& (menu_delay == 0 && menu_joystick_delay == 0)
					{
						if (global.level_name != "")
						{
							scr_open_folder(game_save_id + "\custom_levels\\" + scr_get_custom_level_folder_name())
						}
					}
				}
				#endregion /* Open Custom Levels Folder END */
				
				#region /* Click Delete */
				if (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 - 185, searched_file_downloaded_delete_y, get_window_width * 0.5 + 185, searched_file_downloaded_delete_y + 41))
				&& (global.controls_used_for_navigation == "mouse")
				&& (mouse_check_button_released(mb_left))
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				&& (!inform_about_report_feature)
				|| (menu == "searched_file_downloaded_delete")
				&& (key_accept_pressed)
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				&& (!inform_about_report_feature)
				{
					if (what_kind_of_id == "level")
					&& (file_exists(normalize_path_seps(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini")))
					{
						if (delete_file_after_download)
						{
							directory_destroy(normalize_path_seps(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name()));
						}
						
						/* Deleting authored files keeps canonical and unresolved player history. */
						
						global.select_level_index = 0;
						global.level_name = "";
						global.level_folder_name = "";
					}
					else
					if (what_kind_of_id == "character")
					&& (file_exists(normalize_path_seps(game_save_id + "custom_characters/" + string(downloaded_character_name) + "/data/character_config.ini")))
					{
						if (delete_file_after_download)
						{
							directory_destroy(normalize_path_seps(game_save_id + "custom_characters/" + string(downloaded_character_name)));
							directory_destroy(normalize_path_seps(download_temp_path + "custom_characters/" + string(downloaded_character_name)));
						}
						
						#region /* After deleting character, go to previous character, so you don't accidentally go to a undefined character */
						global.character_index[fixed_player - 1] = clamp(global.character_index[fixed_player - 1] - 1, 0, ds_list_size(global.all_loaded_characters) - 1);
						global.character_for_player[fixed_player] = ds_list_find_value(global.all_loaded_characters, global.character_index[fixed_player - 1])
						xx_delay[fixed_player] = -1;
						
						/* Update the player sprite */
						scr_delete_sprite_properly(global.sprite_select_player[fixed_player]);
						global.sprite_select_player[fixed_player] = spr_noone;
						scr_set_character_folder(fixed_player, global.skin_for_player[fixed_player]);
						
						ini_open(string(character_folder) + "/data/sprite_origin_point.ini");
						global.sprite_select_player[fixed_player] = scr_initialize_character_sprite("idle", global.sprite_select_player[fixed_player]);
						global.sprite_select_player[fixed_player] = scr_initialize_character_sprite("stand", global.sprite_select_player[fixed_player]);
						global.sprite_select_player[fixed_player] = scr_initialize_character_sprite("character_select_portrait", global.sprite_select_player[fixed_player]);
						ini_close(); /* Don't commit the save data on Switch, this is only temporary! */
						#endregion /* After deleting character, go to previous character, so you don't accidentally go to a undefined character END */
						
					}
					
					menu = "searched_file_downloaded_deleted_back_to_list";
					menu_delay = 3;
				}
				#endregion /* Click Delete END */
				
				#region /* Click back to online level list */
				if (point_in_rectangle(mouse_get_x, mouse_get_y, back_to_list_x, back_to_list_y, back_to_list_x + (370 * back_to_list_button_width), back_to_list_y + 41))
				&& (global.controls_used_for_navigation == "mouse")
				&& (mouse_check_button_released(mb_left))
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				&& (!inform_about_report_feature)
				|| (menu == "searched_file_downloaded_back_to_list")
				&& (key_accept_pressed)
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				&& (!inform_about_report_feature)
				|| (key_back_pressed)
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				&& (!inform_about_report_feature)
				{
					if (scr_online_token_is_valid() == true)
					{
						global.server_timeout_end = undefined; /* Reset timeout flag */
						global.download_request_timeout_end = undefined;
						global.download_failure_reason = "";
						global.expected_download_zip_path = "";
						global.use_temp_or_working = game_save_id;
						select_custom_level_menu_open = false;
						/* Don't set the "select level index" or "level name" here, because we want it saved still */
						menu = "online_download_list_load"; /* Go back to online level list */
						menu_delay = 3;
						
						var page_offset = global.download_current_page * global.download_items_per_page;
						info_queue_index = page_offset;
					}
				}
				#endregion /* Click back to online level list END */
				
				#region /* Click Report */
				if (point_in_rectangle(mouse_get_x, mouse_get_y, 0, get_window_height - 42, 370, get_window_height))
				&& (global.controls_used_for_navigation == "mouse")
				&& (mouse_check_button_released(mb_left))
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				&& (!inform_about_report_feature)
				|| (menu == "searched_file_downloaded_report")
				&& (key_accept_pressed)
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				&& (!inform_about_report_feature)
				{
					report_back_to_menu = "searched_file_downloaded_report";
					menu = "report_next";
					menu_delay = 3;
				}
				#endregion /* Click Report END */
				
				if (key_down)
				&& (!key_up)
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				&& (what_kind_of_id == "level")
				&& (!inform_about_report_feature)
				{
					menu_delay = 3;
					
					if (menu == "searched_file_downloaded_back_to_list")
					{
						if (file_exists(normalize_path_seps(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini")))
						{
							menu = "searched_file_downloaded_play";
						}
						else
						{
							menu = "play_from_temp";
						}
					}
					else
					if (menu == "searched_file_downloaded_play")
					{
						menu = "searched_file_downloaded_make";
					}
					else
					if (menu == "searched_file_downloaded_make")
					{
						if (global.enable_option_for_pc)
						{
							menu = "open_downloaded_level_folder";
						}
						else
						{
							menu = "searched_file_downloaded_delete";
						}
					}
					else
					if (menu == "open_downloaded_level_folder")
					{
						menu = "searched_file_downloaded_delete";
					}
					else
					if (menu == "searched_file_downloaded_delete")
					{
						menu = "searched_file_downloaded_report";
					}
					else
					if (menu == "searched_file_downloaded_report")
					{
						menu = "searched_file_downloaded_back_to_list";
					}
					else
					if (menu == "play_from_temp")
					{
						if (ds_list_size(global.all_loaded_custom_levels) - 1 < global.max_custom_levels) /* Don't let player download levels if they have reached the max amount of levels stored */
						{
							menu = "download_to_working";
						}
						else
						{
							menu = "searched_file_downloaded_report";
						}
					}
					else
					if (menu == "download_to_working")
					{
						menu = "searched_file_downloaded_report";
					}
				}
				else
				if (key_up)
				&& (!key_down)
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				&& (what_kind_of_id == "level")
				&& (!inform_about_report_feature)
				{
					menu_delay = 3;
					
					if (menu == "searched_file_downloaded_back_to_list")
					{
						menu = "searched_file_downloaded_report";
					}
					else
					if (menu == "searched_file_downloaded_play")
					{
						menu = "searched_file_downloaded_back_to_list";
					}
					else
					if (menu == "searched_file_downloaded_make")
					{
						menu = "searched_file_downloaded_play";
					}
					else
					if (menu == "open_downloaded_level_folder")
					{
						menu = "searched_file_downloaded_make";
					}
					else
					if (menu == "searched_file_downloaded_delete")
					{
						if (global.enable_option_for_pc)
						{
							menu = "open_downloaded_level_folder";
						}
						else
						{
							menu = "searched_file_downloaded_make";
						}
					}
					else
					if (menu == "searched_file_downloaded_report")
					{
						if (file_exists(normalize_path_seps(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini")))
						{
							menu = "searched_file_downloaded_delete";
						}
						else
						if (ds_list_size(global.all_loaded_custom_levels) - 1 < global.max_custom_levels) /* Don't let player download levels if they have reached the max amount of levels stored */
						{
							menu = "download_to_working";
						}
						else
						{
							menu = "play_from_temp";
						}
					}
					else
					if (menu == "play_from_temp")
					{
						menu = "searched_file_downloaded_back_to_list";
					}
					else
					if (menu == "download_to_working")
					{
						menu = "play_from_temp";
					}
				}
				else
				if (key_down)
				&& (!key_up)
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				&& (what_kind_of_id == "character")
				&& (!inform_about_report_feature)
				{
					menu_delay = 3;
					
					if (menu == "searched_file_downloaded_back_to_list")
					{
						menu = "searched_file_downloaded_delete";
					}
					else
					if (menu == "searched_file_downloaded_delete")
					{
						menu = "searched_file_downloaded_report";
					}
					else
					if (menu == "searched_file_downloaded_report")
					{
						menu = "searched_file_downloaded_back_to_list";
					}
				}
				else
				if (key_up)
				&& (!key_down)
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				&& (what_kind_of_id == "character")
				&& (!inform_about_report_feature)
				{
					menu_delay = 3;
					
					if (menu == "searched_file_downloaded_back_to_list")
					{
						menu = "searched_file_downloaded_report";
					}
					else
					if (menu == "searched_file_downloaded_delete")
					{
						menu = "searched_file_downloaded_back_to_list";
					}
					else
					if (menu == "searched_file_downloaded_report")
					{
						menu = "searched_file_downloaded_delete";
					}
				}
				#endregion /* Play, Download, Make, Delete, Back Navigation END */
				
			}
			#endregion /* If level existed and is downloaded, show this menu END */
			
			else
			
			#region /* Level was not uploaded correctly */
			if (menu_delay == 0
			&& menu_joystick_delay == 0)
			{
				if (what_kind_of_id == "level")
				{
					scr_draw_text_outlined(get_window_width * 0.5, get_window_height * 0.5 - 128, l10n_text("Level name") + ": " + global.level_name, global.default_text_size, c_black, c_white, 1)
					scr_draw_text_outlined(get_window_width * 0.5, get_window_height * 0.5 - 64, l10n_text("Level was not correctly uploaded"), global.default_text_size * 2, c_black, c_white, 1)
					scr_draw_text_outlined(get_window_width * 0.5, get_window_height * 0.5, l10n_text("Uploaded level was missing level_information.ini"), global.default_text_size, c_black, c_white, 1)
				}
				else
				if (what_kind_of_id == "character")
				{
					scr_draw_text_outlined(get_window_width * 0.5, get_window_height * 0.5 - 128, l10n_text("Character name") + ": " + string(downloaded_character_name), global.default_text_size, c_black, c_white, 1)
					scr_draw_text_outlined(get_window_width * 0.5, get_window_height * 0.5 - 64, l10n_text("Character was not correctly uploaded"), global.default_text_size * 2, c_black, c_white, 1)
					scr_draw_text_outlined(get_window_width * 0.5, get_window_height * 0.5, l10n_text("Uploaded character was missing character_config.ini"), global.default_text_size, c_black, c_white, 1)
				}
				
				menu = "searched_file_downloaded_play";
				draw_menu_button(get_window_width * 0.5 - 185, get_window_height * 0.5 + 50, l10n_text("OK"), "searched_file_downloaded_play", "searched_file_downloaded_play");
				draw_sprite_ext(spr_icon_back, 0, get_window_width * 0.5 - 185 + 16, get_window_height * 0.5 + 50 + 20, 1, 1, 0, c_white, 1);
				
				if (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 - 185, get_window_height * 0.5 + 50, get_window_width * 0.5 + 185, get_window_height * 0.5 + 50 + 41))
				&& (global.controls_used_for_navigation == "mouse")
				&& (mouse_check_button_released(mb_left))
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				|| (menu == "searched_file_downloaded_play")
				&& (key_accept_pressed)
				&& (menu_delay == 0 && menu_joystick_delay == 0)
				{
					if (scr_online_token_is_valid() == true)
					{
						menu_delay = 3;
						menu = "online_download_list_load"; /* Go back to online level list */
					}
				}
			}
			#endregion /* Level was not uploaded correctly END */
			
			#region /* The level have been successfully downloaded, so delete temporary folders and zip files now */
			if (delete_file_after_download)
			{
				file_delete(downloaded_folder_path + "/" + string_upper(search_id) + ".zip"); /* Destroy the unzipped file first */
				directory_destroy(downloaded_folder_path); /* Destroy the now empty directory, it's only temporary */
			}
			#endregion /* The level have been successfully downloaded, so delete temporary folders and zip files now END */
			
		}
		#endregion /* Searched file downloaded menu END */
		
		else
		
		#region /* Deleted file */
		if (menu == "searched_file_downloaded_deleted_download_again")
		|| (menu == "searched_file_downloaded_deleted_back_to_list")
		{
			
			#region /* Opaque transparent black rectangle over whole screen, but underneath text */
			draw_set_alpha(0.75);
			draw_rectangle_color(- 32, - 32, get_window_width + 32, get_window_height + 32, c_black, c_black, c_black, c_black, false);
			draw_set_alpha(1);
			#endregion /* Opaque transparent black rectangle over whole screen, but underneath text END */
			
			var deleted_download_again_y = get_window_height * 0.5;
			var deleted_back_to_list_y = deleted_download_again_y + 42;
			draw_set_halign(fa_center);
			draw_set_valign(fa_middle);
			
			if (what_kind_of_id == "level")
			{
				scr_draw_text_outlined(get_window_width * 0.5, get_window_height * 0.5 - 32, l10n_text("Deleted") + " " + string(masked_level_name), global.default_text_size * 2, c_black, c_white, 1);
				draw_menu_button(get_window_width * 0.5 - 185, deleted_back_to_list_y + 50, l10n_text("Back to online level list"), "searched_file_downloaded_deleted_back_to_list", "searched_file_downloaded_deleted_back_to_list");
				draw_sprite_ext(spr_icon_back, 0, get_window_width * 0.5 - 185 + 16, deleted_back_to_list_y + 50 + 20, 1, 1, 0, c_white, 1);
			}
			else
			if (what_kind_of_id == "character")
			{
				scr_draw_text_outlined(get_window_width * 0.5, get_window_height * 0.5 - 32, l10n_text("Deleted") + " " + string(masked_character_name), global.default_text_size * 2, c_black, c_white, 1);
				draw_menu_button(get_window_width * 0.5 - 185, deleted_back_to_list_y + 50, l10n_text("Back to online character list"), "searched_file_downloaded_deleted_back_to_list", "searched_file_downloaded_deleted_back_to_list");
				draw_sprite_ext(spr_icon_back, 0, get_window_width * 0.5 - 185 + 16, deleted_back_to_list_y + 50 + 20, 1, 1, 0, c_white, 1);
			}
			
			draw_menu_button(get_window_width * 0.5 - 185, deleted_download_again_y + 50, l10n_text("Oops... Download Again"), "searched_file_downloaded_deleted_download_again", "searched_file_downloaded_deleted_download_again");
			
			if (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 - 185, deleted_back_to_list_y + 50, get_window_width * 0.5 + 185, deleted_back_to_list_y + 50 + 41))
			&& (global.controls_used_for_navigation == "mouse")
			&& (mouse_check_button_released(mb_left))
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			|| (menu == "searched_file_downloaded_deleted_back_to_list")
			&& (key_accept_pressed)
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			{
				
				#region /* If any "character index" is set to undefined, reset it to 0 */
				for(var i = 1; i <= global.max_players; i += 1)
				{
					if (ds_list_find_value(global.all_loaded_characters, global.character_index[i - 1]) == undefined)
					{
						global.character_index[i - 1] = 0;
					}
				}
				#endregion /* If any "character index" is set to undefined, reset it to 0 END */
				
			}
			
			#region /* Click download again */
			if (menu == "searched_file_downloaded_deleted_download_again")
			&& (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 - 185, deleted_download_again_y + 50, get_window_width * 0.5 + 185, deleted_download_again_y + 50 + 41))
			&& (global.controls_used_for_navigation == "mouse")
			&& (mouse_check_button_released(mb_left))
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			|| (menu == "searched_file_downloaded_deleted_download_again")
			&& (key_accept_pressed)
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			{
				/* Begin downloading again */
				automatically_search_for_id = true;
				keyboard_string = search_id;
				menu = "search_id_ok"; /* Go back to online level list */
				menu_delay = 3;
			}
			#endregion /* Click download again END */
			
			#region /* Click back to online list */
			if (menu == "searched_file_downloaded_deleted_back_to_list")
			&& (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 - 185, deleted_back_to_list_y + 50, get_window_width * 0.5 + 185, deleted_back_to_list_y + 50 + 41))
			&& (global.controls_used_for_navigation == "mouse")
			&& (mouse_check_button_released(mb_left))
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			|| (menu == "searched_file_downloaded_deleted_back_to_list")
			&& (key_accept_pressed)
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			{
				if (scr_online_token_is_valid() == true)
				{
					select_custom_level_menu_open = false;
					/* Don't set the "select level index" or "level name" here, because we want it saved still */
					menu = "online_download_list_load"; /* Go back to online level list */
					menu_delay = 3;
				}
			}
			#endregion /* Click back to online list END */
			
			if (key_down)
			&& (!key_up)
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			{
				if (menu == "searched_file_downloaded_deleted_download_again")
				{
					menu = "searched_file_downloaded_deleted_back_to_list";
				}
				else
				if (menu == "searched_file_downloaded_deleted_back_to_list")
				{
					menu = "searched_file_downloaded_deleted_download_again";
				}
				
				menu_delay = 3;
			}
			else
			if (key_up)
			&& (!key_down)
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			{
				if (menu == "searched_file_downloaded_deleted_download_again")
				{
					menu = "searched_file_downloaded_deleted_back_to_list";
				}
				else
				if (menu == "searched_file_downloaded_deleted_back_to_list")
				{
					menu = "searched_file_downloaded_deleted_download_again";
				}
				
				menu_delay = 3;
			}
		}
		#endregion /* Deleted file END */
		
		else
		
		#region /* Show Download Failed message */
		if (menu == "searched_file_downloaded_failed")
		{
			
			#region /* Opaque transparent black rectangle over whole screen, but underneath text */
			draw_set_alpha(0.75);
			draw_rectangle_color(- 32, - 32, get_window_width + 32, get_window_height + 32, c_black, c_black, c_black, c_black, false);
			draw_set_alpha(1);
			#endregion /* Opaque transparent black rectangle over whole screen, but underneath text END */
			
			var downloaded_message_y = get_window_height * 0.5;
			draw_set_halign(fa_center);
			draw_set_valign(fa_middle);
			var failed_to_download_what = l10n_text("Failed to download character");
			var failure_reason_text = "";
			var failure_reason = "";

			if (variable_global_exists("download_failure_reason"))
			{
				failure_reason = string(global.download_failure_reason);
			}
			
			if (what_kind_of_id == "level")
			{
				failed_to_download_what = l10n_text("Failed to download level");
			}
			
			scr_draw_text_outlined(get_window_width * 0.5, get_window_height * 0.5 - 32, string(failed_to_download_what), global.default_text_size * 2, c_black, c_white, 1);
			
			if (failure_reason == "timeout")
			{
				failure_reason_text = l10n_text("Connection timed out while downloading");
			}
			else
			if (failure_reason == "network")
			{
				failure_reason_text = l10n_text("Network connection was lost");
			}
			else
			if (failure_reason == "http_non_200")
			{
				failure_reason_text = l10n_text("Server returned an error");
			}
			else
			if (failure_reason == "http_request_failed")
			{
				failure_reason_text = l10n_text("Failed to start HTTP request");
			}
			else
			if (failure_reason == "invalid_json")
			{
				failure_reason_text = l10n_text("Server response could not be parsed");
			}
			else
			if (failure_reason == "missing_payload")
			{
				failure_reason_text = l10n_text("Downloaded payload was missing");
			}
			else
			if (failure_reason == "save_failed")
			{
				failure_reason_text = l10n_text("Downloaded file could not be saved");
			}
			else
			if (failure_reason == "save_data_insufficient")
			{
				failure_reason_text = l10n_text("Not enough save data space");
			}

			if (failure_reason_text != "")
			{
				scr_draw_text_outlined(get_window_width * 0.5, get_window_height * 0.5 + 22, failure_reason_text, global.default_text_size, c_black, c_white, 1);
			}
			else
			if (string_length(search_id) > id_max_length)
			{
				scr_draw_text_outlined(get_window_width * 0.5, get_window_height * 0.5 + 22, l10n_text("Retrieved ID with more than max character length"), global.default_text_size, c_black, c_white, 1)
			}
			else
			if (string_length(search_id) < id_max_length)
			{
				scr_draw_text_outlined(get_window_width * 0.5, get_window_height * 0.5 + 22, l10n_text("Retrieved ID with less than max character length"), global.default_text_size, c_black, c_white, 1)
			}
			
			draw_menu_button(get_window_width * 0.5 - 185, downloaded_message_y + 50, l10n_text("OK"), "searched_file_downloaded_failed", "searched_file_downloaded_failed");
			draw_sprite_ext(spr_icon_back, 0, get_window_width * 0.5 - 185 + 16, downloaded_message_y + 50 + 20, 1, 1, 0, c_white, 1);
			
			if (point_in_rectangle(mouse_get_x, mouse_get_y, get_window_width * 0.5 - 185, downloaded_message_y + 50, get_window_width * 0.5 + 185, downloaded_message_y + 50 + 41))
			&& (global.controls_used_for_navigation == "mouse")
			&& (mouse_check_button_released(mb_left))
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			|| (menu == "searched_file_downloaded_failed")
			&& (key_accept_pressed)
			&& (menu_delay == 0 && menu_joystick_delay == 0)
			{
				if (scr_online_token_is_valid() == true)
				{
					menu_delay = 3;
					search_for_id_still = false;
					global.download_request_timeout_end = undefined;
					global.download_failure_reason = "";
					global.expected_download_zip_path = "";
					
					if (delete_file_after_download)
					{
						file_delete(downloaded_folder_path + "/" + string_upper(search_id) + ".zip"); /* Destroy any leftover files in temporary folder */
						directory_destroy(downloaded_folder_path); /* Destroy the now empty directory, it's only temporary */
					}
					
					menu = "online_download_list_load";
				}
			}
		}
		#endregion /* Show Download Failed message END */
		
	}
}
