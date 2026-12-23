enum ABILITY
{
	double_jump = 0,
	count = 1
}

function scr_ability_initialize()
{
	global.ability_registry = [{key:"double_jump", name:"Double Jump", item:104}];
	global.ability_owned = array_create(ABILITY.count, false);
	global.ability_starting = array_create(ABILITY.count, false);
	global.ability_enabled = [];
	for (var p = 1; p <= global.max_players; p++) global.ability_enabled[p] = array_create(ABILITY.count, true);
	global.ability_seen = array_create(ABILITY.count, false);
	global.ability_context = "";
	global.ability_save_path = "";
	global.ability_save_section = "";
	global.ability_signature = "";
	global.ability_can_save = false;
	global.ability_format_supported = true;
	global.ability_force_fresh = false;
	global.ability_notice = -1;
	global.ability_notice_pending = 0;
	global.ability_notice_player = 1;
	global.ability_notice_active = false;
	global.ability_notice_owner = noone;
	global.ability_notice_release_frames = 0;
	global.ability_input_lock = array_create(global.max_players + 1, 0);
	global.ability_loading_pending = false;
}

/* Protection starts at acquisition, before the live card finishes opening. */
function scr_ability_notice_blocks_players()
{
	return room == rm_leveleditor && global.play_edited_level
		&& (global.ability_notice_pending > 0 || global.ability_notice_active
		|| global.ability_notice_release_frames > 0);
}

function scr_ability_notice_queue_unseen()
{
	for (var ability = 0; ability < ABILITY.count; ability++)
	{
		if (global.ability_owned[ability] && !global.ability_seen[ability])
		{
			global.ability_notice = ability;
			global.ability_notice_pending = 2;
			global.ability_notice_player = 1;
			return;
		}
	}
}

function scr_ability_notice_suspend()
{
	if (instance_exists(global.ability_notice_owner))
	{
		with (global.ability_notice_owner)
		{
			ability_card_ready = false;
			ability_card_mouse_pressed = false;
			menu = "ability_continue";
		}
	}
}

function scr_ability_notice_close()
{
	var ability = global.ability_notice;
	if (ability >= 0 && ability < ABILITY.count)
	{
		global.ability_seen[ability] = true;
		scr_ability_save();
	}
	global.ability_notice = -1;
	global.ability_notice_pending = 0;
	global.ability_notice_active = false;
	global.ability_notice_release_frames = 6;
	for (var p = 1; p <= global.max_players; p++) global.ability_input_lock[p] = 6;
	if (instance_exists(global.ability_notice_owner))
		with (global.ability_notice_owner) instance_destroy();
	global.ability_notice_owner = noone;
}

function scr_ability_discovered(ability)
{
	return global.ability_owned[ability] || global.ability_starting[ability];
}

function scr_ability_inventory_available()
{
	var source_room = room == rm_pause ? global.pause_room : room;
	if (source_room == rm_leveleditor && !global.play_edited_level) return false;
	if (source_room == rm_world
	&& (global.ability_save_section != "Ability Upgrades"
	|| global.ability_save_path != game_save_id + "save_file/file" + string(global.file) + ".ini")) return false;
	for (var ability = 0; ability < ABILITY.count; ability++)
		if (global.ability_owned[ability] || (source_room != rm_world && global.ability_starting[ability])) return true;
	return false;
}

function scr_ability_has(ability, what_player = 1)
{
	return (global.ability_owned[ability] || global.ability_starting[ability])
		&& global.ability_enabled[clamp(what_player, 1, global.max_players)][ability];
}

function scr_ability_metadata_open()
{
	var format = ini_read_real("info", "ability_format_version", 0);
	global.ability_format_supported = format >= 0 && format <= 1;
	for (var ability = 0; ability < ABILITY.count; ability++)
		global.ability_starting[ability] = global.ability_format_supported
			&& ini_read_real("Starting Upgrades", global.ability_registry[ability].key, false) == 1;
}

function scr_ability_read_text(path)
{
	if (!file_exists(path)) return "";
	var handle = file_text_open_read(path);
	var contents = "";
	while (!file_text_eof(handle))
	{
		contents += file_text_read_string(handle);
		file_text_readln(handle);
	}
	file_text_close(handle);
	return contents;
}

function scr_ability_begin_level()
{
	/* A new/restarted room cannot retain an old control lock or card. */
	with (obj_ability_notice) instance_destroy();
	global.ability_notice_active = false;
	global.ability_notice_owner = noone;
	global.ability_notice_release_frames = 0;
	global.ability_notice = -1;
	global.ability_notice_pending = 0;
	var context = scr_level_progress_current();
	var test = global.doing_clear_check_level || global.doing_clear_check_character
		|| global.big_collectible_test_override || !global.actually_play_edited_level;
	var info_path = scr_get_active_level_information_path();
	var placement_path = string_replace(info_path, "level_information.ini", "object_placement_all.json");
	var placement_text = scr_ability_read_text(placement_path);
	if (placement_text != "") placement_text = json_stringify(json_parse(placement_text));
	var signature = sha1_string_utf8(placement_text
		+ "|" + string(global.ability_starting) + "|" + string(global.difficulty)
		+ "|" + string(global.big_collectible_active_tier));
	var key = context.path + "|" + context.key + "|" + string(test) + "|" + signature;
	if (global.ability_context == key && !global.ability_force_fresh)
	{
		with (obj_ability_upgrade) if (scr_ability_discovered(self.ability)) instance_destroy();
		scr_ability_notice_queue_unseen();
		return;
	}
	global.ability_context = key;
	global.ability_signature = signature;
	global.ability_save_path = context.path;
	global.ability_save_section = context.official ? "Ability Upgrades" : "Abilities_" + context.key;
	global.ability_can_save = !test && global.ability_format_supported;
	global.ability_notice = -1;
	global.ability_notice_pending = 0;
	global.ability_owned = array_create(ABILITY.count, false);
	global.ability_seen = array_create(ABILITY.count, false);
	for (var p = 1; p <= global.max_players; p++) global.ability_enabled[p] = array_create(ABILITY.count, true);
	if (global.ability_can_save && !global.ability_force_fresh && file_exists(context.path))
	{
		ini_open(context.path);
		var section = global.ability_save_section;
		var record_format = ini_read_real(section, "format", 0);
		if (record_format > 1) global.ability_can_save = false;
		var compatible = record_format == 1
			&& (context.official || (ini_read_real(section, "active", false)
			&& ini_read_string(section, "signature", "") == signature));
		if (compatible)
		{
			for (var ability = 0; ability < ABILITY.count; ability++)
			{
				var id_key = global.ability_registry[ability].key;
				global.ability_owned[ability] = ini_read_real(section, "owned_" + id_key, false) == 1;
				global.ability_seen[ability] = ini_read_real(section, "seen_" + id_key, false) == 1;
				for (var p = 1; p <= global.max_players; p++)
					global.ability_enabled[p][ability] = ini_read_real(section, "player" + string(p) + "_" + id_key, true) == 1;
			}
		}
		else if (!context.official)
		{
			/* A changed moveset cannot resume a checkpoint made for another route. */
			global.checkpoint_x = 0;
			global.checkpoint_y = 0;
		}
		ini_close();
	}
	if (!context.official && global.ability_force_fresh)
	{
		global.checkpoint_x = 0;
		global.checkpoint_y = 0;
	}
	with (obj_ability_upgrade) if (scr_ability_discovered(self.ability)) instance_destroy();
	scr_ability_notice_queue_unseen();
	global.ability_force_fresh = false;
	show_debug_message("[Upgrades] Level state ready. " + context.key + " save=" + string(global.ability_can_save)
		+ " owned=" + string(global.ability_owned) + " starting=" + string(global.ability_starting));
}

function scr_ability_save()
{
	if (!global.ability_can_save || global.ability_save_path == "") return;
	scr_save_ini_open(global.ability_save_path);
	var section = global.ability_save_section;
	ini_write_real(section, "format", 1);
	ini_write_real(section, "active", true);
	ini_write_string(section, "signature", global.ability_signature);
	for (var ability = 0; ability < ABILITY.count; ability++)
	{
		var id_key = global.ability_registry[ability].key;
		ini_write_real(section, "owned_" + id_key, global.ability_owned[ability]);
		ini_write_real(section, "seen_" + id_key, global.ability_seen[ability]);
		for (var p = 1; p <= global.max_players; p++)
			ini_write_real(section, "player" + string(p) + "_" + id_key, global.ability_enabled[p][ability]);
	}
	ini_close();
	switch_save_data_commit();
}

function scr_ability_reset_attempt()
{
	if (global.character_select_in_this_menu == "main_game") return;
	if (global.ability_can_save && global.ability_save_path != "")
	{
		scr_save_ini_open(global.ability_save_path);
		ini_write_real(global.ability_save_section, "active", false);
		ini_close();
	}
	global.ability_force_fresh = true;
}

function scr_ability_player_initialize()
{
	/* Keep author data separate from the effective ground-plus-air budget. */
	ability_authored_jumps = number_of_jumps;
	number_of_jumps = ability_authored_jumps == 0 ? 0 : (scr_ability_has(ABILITY.double_jump, player) ? 2 : 1);
	midair_jumps_left = on_ground ? number_of_jumps : (number_of_jumps > 1 && !ability_air_spent ? 1 : 0);
}

function scr_ability_player_update()
{
	if (!variable_instance_exists(self, "ability_authored_jumps")) return;
	var capacity = ability_authored_jumps == 0 ? 0 : (scr_ability_has(ABILITY.double_jump, player) ? 2 : 1);
	if (number_of_jumps != capacity)
	{
		/* Changing a preference never refills a spent airborne use. */
		number_of_jumps = capacity;
		midair_jumps_left = on_ground ? capacity : (capacity > 1 && !ability_air_spent ? 1 : 0);
	}
	if (on_ground && vspeed >= 0) ability_air_spent = false;
	if (global.ability_input_lock[player] > 0)
	{
		global.ability_input_lock[player]--;
		key_jump = false;
		key_jump_hold = false;
		key_double_jump = false;
		buffer_jump = 0;
	}
}

function scr_ability_set_enabled(ability, what_player, enabled)
{
	if (!(global.ability_owned[ability] || global.ability_starting[ability])) return;
	global.ability_enabled[what_player][ability] = enabled;
	scr_ability_save();
}

function scr_ability_award(ability, what_player)
{
	if (global.ability_owned[ability] || global.ability_starting[ability]) return false;
	global.ability_owned[ability] = true;
	with (obj_player)
	{
		if (ability_authored_jumps != 0)
		{
			number_of_jumps = scr_ability_has(ability, player) ? 2 : 1;
			if (scr_ability_has(ability, player))
			{
				ability_air_spent = false;
				midair_jumps_left = on_ground ? number_of_jumps : 1;
			}
		}
	}
	scr_ability_save();
	global.ability_notice = ability;
	global.ability_notice_player = clamp(what_player, 1, global.max_players);
	global.ability_notice_pending = 2;
	with (obj_player) scr_player_notice_block_controls();
	show_debug_message("[Upgrades] Acquired " + global.ability_registry[ability].key + " by player " + string(what_player));
	return true;
}

function scr_ability_notice_step()
{
	if (global.ability_notice_release_frames > 0) global.ability_notice_release_frames--;
	if (global.ability_notice_pending <= 0 || global.ability_notice_active || global.pause || global.goal_active) return;
	if (!instance_exists(obj_player)) return;
	/* Let script-owned movement and the incoming reveal finish before opening. */
	if (global.iris_zoom_in) return;
	if (global.enable_transitions && instance_exists(obj_camera)
	&& (obj_camera.black_screen_gui_alpha > 0.2 || obj_camera.iris_xscale < 24)) return;
	var transition_active = false;
	with (obj_player) if (intro_animation != "") transition_active = true;
	with (obj_door) if (open_door) transition_active = true;
	if (transition_active) return;
	global.ability_notice_pending--;
	if (global.ability_notice_pending > 0) return;
	/* Only player input is locked. The room, audio and world simulation continue. */
	instance_create_depth(obj_camera.x,obj_camera.y,-10000,obj_ability_notice);
}

function scr_ability_icon_sprite()
{
	return spr_ability_double_jump;
}

function scr_ability_starting_text()
{
	var names = "";
	for (var ability = 0; ability < ABILITY.count; ability++)
	{
		if (!(global.ability_starting[ability] || global.ability_owned[ability])) continue;
		if (names != "") names += ", ";
		names += l10n_text(global.ability_registry[ability].name);
		var disabled_slots = "";
		for (var p = 1; p <= global.max_players; p++)
		{
			if (global.player_can_play[p] && !global.ability_enabled[p][ability])
				disabled_slots += (disabled_slots == "" ? "" : ", ") + "P" + string(p);
		}
		if (disabled_slots != "") names += " (" + l10n_text("Off") + ": " + disabled_slots + ")";
	}
	return names;
}

/* This uses the existing incoming loading cover, without extending its duration. */
function scr_ability_loading_summary_draw(text, alpha = 1)
{
	if (text == "") return;
	var center_x = display_get_gui_width() * 0.5;
	var title_y = display_get_gui_height() * 0.5 + 112;
	var metrics = scr_get_wrapped_text_metrics(text, max(80,display_get_gui_width()-96), 0, global.default_text_size);
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	scr_draw_text_outlined(center_x,title_y,l10n_text("Starting Upgrades"),global.default_text_size,c_black,c_lime,alpha);
	for (var line = 0; line < array_length(metrics.lines); line++)
		scr_draw_text_outlined(center_x,title_y+36+line*(metrics.line_box_height+metrics.line_gap),metrics.lines[line],global.default_text_size,c_black,c_white,alpha);
}
