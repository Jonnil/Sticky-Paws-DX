function scr_ability_draw_action_glyph(player_action, what_player, xx, yy, scale = 0.5)
{
	if (player_action == action.double_jump && global.player_double_jump_uses_jump_key[what_player]) player_action = action.jump;
	var key = global.player_[inp.key][what_player][1][player_action];
	var button = global.player_[inp.gp][what_player][1][player_action];
	if (key == noone) key = global.player_[inp.key][what_player][2][player_action];
	if (button == noone) button = global.player_[inp.gp][what_player][2][player_action];
	if (global.controls_used_for_navigation != "gamepad" && key == noone)
		draw_sprite_ext(spr_keyboard_keys_none,0,xx,yy,scale,scale,0,c_white,1);
	else scr_draw_input_glyph(key,button,xx,yy,scale,1,what_player);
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
	var left = center_x-layout.width*0.5;
	draw_set_halign(fa_left);
	draw_set_valign(fa_middle);
	if (layout.label != "")
		scr_draw_text_outlined(left,center_y,layout.label,layout.scale,c_black,c_white,1);
	scr_ability_draw_action_glyph(action.double_jump,layout.player,left+layout.label_width+16,center_y,0.5);
	var text_x = left+layout.label_width+48+layout.metrics.widest_line_width*0.5;
	var yy = center_y-layout.metrics.text_height*0.5+layout.metrics.line_box_height*0.5;
	draw_set_halign(fa_center);
	for (var line = 0; line < array_length(layout.metrics.lines); line++)
	{
		scr_draw_text_outlined(text_x,yy,layout.metrics.lines[line],layout.scale,c_black,c_white,1);
		yy += layout.metrics.line_box_height+layout.metrics.line_gap;
	}
}

/* Step and Draw share the same measured card and Continue hit rectangle. */
function scr_ability_notice_layout()
{
	var width = min(780,display_get_gui_width()-48);
	var cx = display_get_gui_width()*0.5;
	var left = cx-width*0.5;
	var active_players = 0;
	for (var p = 1; p <= global.max_players; p++) if (global.player_can_play[p]) active_players++;
	var rows = [];
	var row_height = 0;
	for (var p = 1; p <= global.max_players; p++)
	{
		if (!global.player_can_play[p] && p != global.ability_notice_player) continue;
		var layout = scr_ability_instruction_layout(p,width-240,active_players > 1);
		array_push(rows,layout);
		row_height += layout.height;
	}
	var height = max(272,220+row_height);
	var top = max(24,(display_get_gui_height()-height)*0.5);
	return {width:width, center_x:cx, left:left, top:top, height:height,
		rows:rows, row_height:row_height, button_left:cx-185,
		button_top:top+height-64, button_width:370, button_height:42};
}

/* Mouse-bound Accept belongs to the button hit test, not a global dismissal. */
function scr_ability_notice_accept_input(hold, what_player, keyboard_available)
{
	var accepted = scr_key_initialize(false,hold,what_player,action.accept);
	var key1 = global.player_[inp.key][what_player][1][action.accept];
	var key2 = global.player_[inp.key][what_player][2][action.accept];
	var button1 = global.player_[inp.gp][what_player][1][action.accept];
	var button2 = global.player_[inp.gp][what_player][2][action.accept];
	var slot = global.player_slot[what_player];
	var keyboard_accepted = false;
	if (keyboard_available)
	{
		var keys = [key1,key2];
		for (var index = 0; index < array_length(keys); index++)
		{
			switch (keys[index])
			{
				case noone:
				case MOUSE_BUTTON_VALUE.MOUSEB_LEFT:
				case MOUSE_BUTTON_VALUE.MOUSEB_MIDDLE:
				case MOUSE_BUTTON_VALUE.MOUSEB_RIGHT:
				case MOUSE_BUTTON_VALUE.MOUSEB_SIDE1:
				case MOUSE_BUTTON_VALUE.MOUSEB_SIDE2:
				case MOUSE_BUTTON_VALUE.MOUSEWHEEL_DOWN:
				case MOUSE_BUTTON_VALUE.MOUSEWHEEL_UP: break;
				default: keyboard_accepted = keyboard_accepted || _keyboard_button(keys[index],hold); break;
			}
		}
	}
	var non_mouse = keyboard_accepted
		|| _gamepad_button(button1,hold,slot) || _gamepad_button(button2,hold,slot)
		|| _joystick_axis(button1,slot) || _joystick_axis(button2,slot);
	var space = keyboard_available && _keyboard_button(vk_space,hold);
	return (accepted && non_mouse) || space;
}

function scr_ability_notice_draw()
{
	if (!global.ability_notice_active || global.pause || room != rm_leveleditor) return;
	var card = is_struct(ability_card_layout) ? ability_card_layout : scr_ability_notice_layout();
	var width = card.width;
	var cx = card.center_x;
	var left = card.left;
	var top = card.top;
	var height = card.height;
	var rows = card.rows;
	var row_height = card.row_height;
	draw_set_alpha(0.90);
	draw_set_color(c_black);
	draw_roundrect(left,top,left+width,top+height,false);
	draw_set_alpha(1);
	draw_set_color(c_white);
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	scr_draw_text_outlined(cx,top+55,l10n_text(global.ability_registry[global.ability_notice].name),global.default_text_size*1.35,c_black,c_lime,1);
	var row_y = top+105;
	/* Badge and instructions share the same vertical content center. */
	scr_draw_pickup_badge(id,pickup_model_time,left+72,row_y+row_height*0.5,1.3,1.3);
	for (var row = 0; row < array_length(rows); row++)
	{
		scr_ability_instruction_draw(rows[row],cx,row_y+rows[row].height*0.5);
		row_y += rows[row].height;
	}
	/* Keep normal hover/focus presentation. Step owns activation and input release. */
	draw_menu_button(card.button_left,card.button_top,l10n_text("Continue"),"ability_continue","",c_lime,1,card.button_width,noone,card.button_height);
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
	&& !gamepad_is_connected(global.player_slot[clamp(global.pause_player+1,1,global.max_players)]))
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
