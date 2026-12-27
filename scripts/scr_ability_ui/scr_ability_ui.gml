function scr_ability_draw_binding(binding, player, xx, yy, scale, alpha)
{
	if (binding.kind == inp.gp)
	{
		scr_draw_gamepad_buttons(binding.key,xx,yy,scale,c_white,alpha,1,1,player,binding.sprite);
		return;
	}
	var frame = -1;
	switch (binding.key)
	{
		case MOUSE_BUTTON_VALUE.MOUSEB_LEFT: frame = 1; break;
		case MOUSE_BUTTON_VALUE.MOUSEB_MIDDLE: frame = 2; break;
		case MOUSE_BUTTON_VALUE.MOUSEB_RIGHT: frame = 3; break;
		case MOUSE_BUTTON_VALUE.MOUSEB_SIDE1: frame = 4; break;
		case MOUSE_BUTTON_VALUE.MOUSEB_SIDE2: frame = 5; break;
		case MOUSE_BUTTON_VALUE.MOUSEWHEEL_DOWN: frame = 6; break;
		case MOUSE_BUTTON_VALUE.MOUSEWHEEL_UP: frame = 7; break;
	}
	if (frame >= 0) draw_sprite_ext(spr_mouse_buttons,frame,xx,yy,scale,scale,0,c_white,alpha);
	else draw_sprite_ext(spr_keyboard_keys,binding.key,xx,yy,scale,scale,0,c_white,alpha);
}

function scr_ability_instruction_layout(what_player, max_width, show_player = false)
{
	var text_scale = global.default_text_size * 0.85;
	var player_label = show_player ? l10n_text("Player") + " " + string(what_player) : "";
	var label_width = show_player ? string_width(player_label) * text_scale + 16 : 0;
	var metrics = scr_get_wrapped_text_metrics(l10n_text("Jump again in midair"),max(80,max_width-label_width-48),0,text_scale);
	return {player:what_player, label:player_label, label_width:label_width, metrics:metrics,
		scale:text_scale, width:label_width+48+metrics.widest_line_width, height:max(52,metrics.text_height+12)};
}

function scr_ability_instruction_draw(layout, center_x, center_y)
{
	var actual_action = global.player_double_jump_uses_jump_key[layout.player] ? action.jump : action.double_jump;
	var binding = scr_ability_notice_binding(layout.player,actual_action);
	if (is_undefined(binding)) return;
	var left = center_x-layout.width*0.5;
	draw_set_halign(fa_left);
	draw_set_valign(fa_middle);
	if (layout.label != "")
		scr_draw_text_outlined(left,center_y,layout.label,layout.scale,c_black,c_white,1);
	scr_ability_draw_binding(binding,layout.player,left+layout.label_width+16,center_y,0.5,1);
	var text_x = left+layout.label_width+48+layout.metrics.widest_line_width*0.5;
	var yy = center_y-layout.metrics.text_height*0.5+layout.metrics.line_box_height*0.5;
	draw_set_halign(fa_center);
	for (var line = 0; line < array_length(layout.metrics.lines); line++)
	{
		scr_draw_text_outlined(text_x,yy,layout.metrics.lines[line],layout.scale,c_black,c_white,1);
		yy += layout.metrics.line_box_height+layout.metrics.line_gap;
	}
}

/* Only show controls that the player can currently use. */
function scr_ability_notice_binding(player,player_action)
{
	var port = scr_controller_player_port(player);
	var connected = port >= 0 && scr_device_is_connected(port);
	var binding = scr_control_prompt_binding(player,player_action);
	if (!is_undefined(binding))
	{
		if (binding.kind == inp.gp && connected) return binding;
		if (binding.kind == inp.key && global.enable_keyboard_and_mouse_settings) return binding;
	}
	if (connected)
	{
		var button = global.player_[inp.gp][player][1][player_action];
		if (button == noone) button = global.player_[inp.gp][player][2][player_action];
		if (button != noone) return {kind:inp.gp,key:button,sprite:global.what_controller_sprites_to_use[player]};
	}
	if (global.enable_keyboard_and_mouse_settings)
	{
		var key = global.player_[inp.key][player][1][player_action];
		if (key == noone) key = global.player_[inp.key][player][2][player_action];
		if (key != noone) return {kind:inp.key,key:key,sprite:spr_keyboard_keys};
	}
	return undefined;
}

/* Match the gameplay hint's device and icon, omitting unassigned controls. */
function scr_ability_notice_groups()
{
	var groups = [];
	for (var p = 1; p <= global.max_players; p++)
	{
		if (!global.player_can_play[p]) continue;
		var player_action = global.player_double_jump_uses_jump_key[p] ? action.jump : action.double_jump;
		var binding = scr_ability_notice_binding(p,player_action);
		if (is_undefined(binding)) continue;
		var index = -1;
		for (var g = 0; g < array_length(groups); g++)
		{
			if (groups[g].kind == binding.kind && groups[g].key == binding.key && groups[g].sprite == binding.sprite)
			{
				index = g;
				break;
			}
		}
		if (index < 0)
		{
			index = array_length(groups);
			array_push(groups,{kind:binding.kind,key:binding.key,sprite:binding.sprite,players:[]});
		}
		array_push(groups[index].players,p);
	}
	return groups;
}

/* Each page fits the available top portion of the GUI. */
function scr_ability_notice_layout()
{
	var gui_width = display_get_gui_width();
	var gui_height = display_get_gui_height();
	var width = max(1,min(740,gui_width-24));
	var scale = global.default_text_size * 0.75;
	var groups = scr_ability_notice_groups();
	var active_players = 0;
	for (var p = 1; p <= global.max_players; p++) if (global.player_can_play[p]) active_players++;
	var cue_width = 0;
	for (var g = 0; g < array_length(groups); g++)
	{
		var group_width = 0;
		for (var n = 0; n < array_length(groups[g].players); n++)
			group_width += string_width("P"+string(groups[g].players[n])) * scale * 0.8 + 5;
		if (active_players > 1) cue_width = max(cue_width,group_width);
	}
	var metrics = scr_get_wrapped_text_metrics(l10n_text("Jump again in midair"),max(40,width-62-cue_width),0,scale);
	var title = scr_get_wrapped_text_metrics(l10n_text(global.ability_registry[global.ability_notice].name),max(40,width-24),0,global.default_text_size);
	var header_height = max(42,title.text_height+16);
	var row_height = max(28,metrics.text_height+8);
	var capacity = max(1,floor((gui_height*0.40-header_height)/row_height));
	var page_count = max(1,ceil(array_length(groups)/capacity));
	var visible_rows = min(capacity,array_length(groups));
	var height = header_height + visible_rows*row_height + (page_count > 1 ? 14 : 0);
	return {width:width, left:(gui_width-width)*0.5, height:height, groups:groups,
		title:title, header_height:header_height, active_players:active_players,
		metrics:metrics, scale:scale, cue_width:cue_width, row_height:row_height,
		capacity:capacity, page_count:page_count};
}

function scr_ability_notice_draw()
{
	if (!global.ability_notice_active || global.pause || room != rm_leveleditor) return;
	var card = ability_card_layout;
	var duration = max(5,card.page_count*3+1);
	var alpha = clamp(min(ability_notice_elapsed*4,(duration-ability_notice_elapsed)*4),0,1);
	var top = 8 - (1-alpha)*24;
	var left = card.left;
	draw_set_alpha(alpha*0.9);
	draw_set_color(c_black);
	draw_roundrect(left,top,left+card.width,top+card.height,false);
	draw_set_alpha(1);
	draw_set_color(c_white);
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	var title_y = top+(card.header_height-card.title.text_height)*0.5+card.title.line_box_height*0.5;
	for (var line = 0; line < array_length(card.title.lines); line++)
	{
		scr_draw_text_outlined(left+card.width*0.5,title_y,card.title.lines[line],global.default_text_size,c_black,c_lime,alpha);
		title_y += card.title.line_box_height+card.title.line_gap;
	}
	var page = min(card.page_count-1,floor(max(0,ability_notice_elapsed-0.5)/3));
	var first = page*card.capacity;
	var last = min(array_length(card.groups),first+card.capacity);
	for (var g = first; g < last; g++)
	{
		var group = card.groups[g];
		var row_y = top+card.header_height+(g-first)*card.row_height+card.row_height*0.5;
		var prompt_x = left+16;
		scr_ability_draw_binding(group,group.players[0],prompt_x,row_y,0.4,alpha);
		prompt_x += 20;
		draw_set_halign(fa_left);
		if (card.active_players > 1)
		{
			for (var n = 0; n < array_length(group.players); n++)
			{
				var cue = "P"+string(group.players[n]);
				scr_draw_text_outlined(prompt_x,row_y,cue,card.scale*0.8,c_black,global.player_color[group.players[n]],alpha);
				prompt_x += string_width(cue)*card.scale*0.8+5;
			}
		}
		prompt_x = left+36+card.cue_width;
		var yy = row_y-card.metrics.text_height*0.5+card.metrics.line_box_height*0.5;
		for (var line = 0; line < array_length(card.metrics.lines); line++)
		{
			if (card.active_players > 1) scr_draw_control_prompt_text(prompt_x,yy,card.metrics.lines[line],card.scale,group.players,alpha);
			else scr_draw_text_outlined(prompt_x,yy,card.metrics.lines[line],card.scale,c_black,c_white,alpha);
			yy += card.metrics.line_box_height+card.metrics.line_gap;
		}
	}
	if (card.page_count > 1)
	{
		draw_set_halign(fa_center);
		scr_draw_text_outlined(left+card.width*0.5,top+card.height-8,string(page+1)+" / "+string(card.page_count),card.scale*0.7,c_black,c_white,alpha);
	}
}

function scr_ability_pause_initialize()
{
	ability_selected_player = clamp(global.pause_player+1,1,global.max_players);
	ability_row = 0;
}

function scr_ability_pause_step()
{
	if (menu == "upgrades_button" && !scr_ability_inventory_available()) menu = "change_character";
	if (menu == "upgrades_button" && !in_settings && !in_character_select_menu)
	{
		if (menu_delay == 0 && menu_joystick_delay == 0)
		{
			if (key_accept_pressed)
			{
				menu = "ability_toggle";
				ability_selected_player = clamp(global.pause_player+1,1,global.max_players);
				menu_delay = 8;
			}
			else if (key_up) { menu = "change_character"; menu_delay = 6; }
			else if (key_down) { menu = edit_level_y > 0 ? "edit_level" : "options"; menu_delay = 6; }
		}
		return false;
	}
	/* Old instruction routes now lead to the instruction already in this view. */
	if (menu == "upgrades" || menu == "ability_instructions" || menu == "ability_notice"
	|| menu == "ability_continue" || menu == "ability_confirm") menu = "ability_input";
	var inventory = menu == "ability_toggle" || menu == "ability_back"
		|| menu == "ability_player" || menu == "ability_input" || menu == "ability_close";
	if (!inventory) return false;
	if (!scr_ability_inventory_available() || !scr_ability_discovered(ABILITY.double_jump))
	{
		menu = "continue";
		return false;
	}
	if (menu_delay > 0) menu_delay--;
	set_pause_button_y_positions();
	fade_in_pause_alpha = lerp(fade_in_pause_alpha,1,0.1);
	can_navigate_settings_sidebar = false;
	if (global.controls_used_for_navigation == "gamepad"
	&& !scr_device_is_connected(global.player_slot[clamp(global.pause_player+1,1,global.max_players)]))
	{
		global.pause_player = 0;
		global.controls_used_for_navigation = "keyboard";
	}
	if (menu_delay == 0 && menu_joystick_delay == 0)
	{
		if (key_back_pressed || menu == "ability_close" || (menu == "ability_back" && key_accept_pressed))
		{
			menu = "upgrades_button";
			menu_delay = 8;
		}
		else if (key_up || key_down)
		{
			var rows = ["ability_player", "ability_toggle", "ability_input", "ability_back"];
			for (var row = 0; row < array_length(rows); row++) if (menu == rows[row]) ability_row = row;
			ability_row = (ability_row+(key_up ? -1 : 1)+array_length(rows)) mod array_length(rows);
			menu = rows[ability_row];
			menu_delay = 8;
		}
	}
	return true;
}

function scr_ability_pause_draw()
{
	var inventory = menu == "ability_toggle" || menu == "ability_back"
		|| menu == "ability_player" || menu == "ability_input" || menu == "ability_close";
	if (!inventory || !scr_ability_inventory_available() || !scr_ability_discovered(ABILITY.double_jump)) return false;
	var width = min(780,display_get_gui_width()-48);
	var cx = display_get_gui_width()*0.5;
	var left = cx-width*0.5;
	var instruction = scr_ability_instruction_layout(ability_selected_player,width-240);
	var extra_height = max(0,instruction.height-52);
	var height = 440+extra_height;
	var top = max(24,(display_get_gui_height()-height)*0.5);
	draw_set_alpha(0.90);
	draw_set_color(c_black);
	draw_roundrect(left,top,left+width,top+height,false);
	draw_set_alpha(1);
	draw_set_color(c_white);
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	scr_draw_text_outlined(cx,top+48,l10n_text("Upgrades"),global.default_text_size*1.35,c_black,c_lime,1);
	ability_selected_player = 1+clamp(draw_menu_left_right_buttons(left+140,top+90,250,l10n_text("Player"),ability_selected_player-1,"ability_player",1,false,1,global.max_players-1),0,global.max_players-1);
	if (!sprite_exists(global.sprite_select_player[ability_selected_player])) scr_change_character_portrait();
	var portrait = global.sprite_select_player[ability_selected_player];
	if (sprite_exists(portrait))
	{
		var portrait_scale = 90/max(1,sprite_get_width(portrait),sprite_get_height(portrait));
		draw_sprite_ext(portrait,0,left+width-90,top+115,portrait_scale,portrait_scale,0,c_white,1);
	}
	scr_draw_pickup_badge(id,pickup_model_time,left+74,top+196,1,1);
	/* Reserve the reset slot inside the panel, outside the checkbox hit region. */
	var row_width = width-212;
	var old_enabled = global.ability_enabled[ability_selected_player][ABILITY.double_jump];
	var enabled = draw_menu_checkmark(left+124,top+180,l10n_text("Double Jump"),"ability_toggle",old_enabled,true,"",false,row_width);
	if (old_enabled != enabled)
	{
		scr_ability_set_enabled(ABILITY.double_jump,ability_selected_player,enabled);
		menu_delay = 8;
	}
	var old_input = global.player_double_jump_uses_jump_key[ability_selected_player];
	var shared_input = draw_menu_checkmark(left+124,top+256,l10n_text("Use Jump Button"),"ability_input",old_input,true,"",false,row_width);
	if (old_input != shared_input)
	{
		global.player_double_jump_uses_jump_key[ability_selected_player] = shared_input;
		scr_save_player_control_profile(ability_selected_player);
		menu_delay = 8;
	}
	/* Each owner above saves its returned reset value in its own scope. */
	if (variable_instance_exists(self,"menu_setting_reset_dirty")) menu_setting_reset_dirty = false;
	instruction = scr_ability_instruction_layout(ability_selected_player,width-240);
	scr_ability_instruction_draw(instruction,cx,top+332+extra_height*0.5);
	draw_menu_button(cx-185,top+378+extra_height,l10n_text("Back"),"ability_back","ability_close");
	return true;
}

function scr_ability_editor_options()
{
	if (menu != "starting_upgrades" && menu != "starting_ability_double_jump" && menu != "starting_ability_back") return false;
	var cx = display_get_gui_width()*0.5;
	menu_y_offset = 100;
	if (menu_delay == 0 && menu_joystick_delay == 0)
	{
		if (key_back_pressed || menu == "starting_ability_back" && key_accept_pressed)
		{
			menu = "starting_upgrades_button";
			menu_delay = 8;
			return true;
		}
		if (key_up || key_down)
		{
			menu = menu == "starting_ability_back" ? "starting_ability_double_jump" : "starting_ability_back";
			menu_delay = 8;
		}
	}
	if (menu == "starting_upgrades") menu = "starting_ability_double_jump";
	draw_set_halign(fa_center);
	scr_draw_text_outlined(cx,160,l10n_text("Starting Upgrades"),global.default_text_size*1.3,c_black,c_lime,1);
	var previous = global.ability_starting[ABILITY.double_jump];
	var selected = draw_menu_checkmark(cx-230,220,l10n_text("Double Jump"),"starting_ability_double_jump",previous,-1,"",false,460);
	if (previous != selected && global.ability_format_supported)
	{
		global.ability_starting[ABILITY.double_jump] = selected;
		ini_open(game_save_id + "custom_levels/" + scr_get_custom_level_folder_name() + "/data/level_information.ini");
		ini_write_real("Starting Upgrades","double_jump",selected);
		ini_write_real("info","ability_format_version",1);
		ini_write_string("info","ability_minimum_client","Ability Upgrades 1");
		ini_write_real("info","clear_check",false);
		ini_close();
		if_clear_checked = false;
		menu_delay = 8;
	}
	draw_set_halign(fa_center);
	scr_draw_text_outlined(cx,300,l10n_text("Available to every player at the start"),global.default_text_size*0.8,c_black,c_white,1);
	draw_menu_button(cx-185,370,l10n_text("Back"),"starting_ability_back","starting_upgrades_button");
	return true;
}
