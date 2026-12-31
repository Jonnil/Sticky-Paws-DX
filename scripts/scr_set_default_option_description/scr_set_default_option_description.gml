function scr_set_default_dropdown_description(menu_index = "", option_description = "", authored_default = undefined)
{
	if (!variable_instance_exists(self, "dropdown_default_descriptions")
	|| !is_struct(dropdown_default_descriptions))
	{
		dropdown_default_descriptions = {};
	}

	variable_struct_set(dropdown_default_descriptions, string(menu_index), string(option_description));
	if (!variable_instance_exists(self, "dropdown_default_values")) dropdown_default_values = {};
	variable_struct_set(dropdown_default_values, string(menu_index), authored_default);

	if (menu == menu_index)
	{
		global.option_default = -2;
		if (option_description != "")
		{
			global.option_description = option_description;
		}
		else
		{
			global.option_description = "";
		}
	}
}

function scr_get_default_dropdown_description(menu_index = "")
{
	if (variable_instance_exists(self, "dropdown_default_descriptions")
	&& is_struct(dropdown_default_descriptions)
	&& variable_struct_exists(dropdown_default_descriptions, string(menu_index)))
	{
		return string(variable_struct_get(dropdown_default_descriptions, string(menu_index)));
	}

	return "";
}

function scr_set_default_option_description(menu_index = "", default_option = "", option_description = "")
{
	if (menu == menu_index)
	{
		global.option_default = -2;
		global.option_description = string(default_option);

		if (option_description != "")
		{
			global.option_description += " - " + string(option_description);
		}
	}
}

/* Reset is an in-row action. Callers retain ownership of applying the value. */
function scr_menu_setting_reset(x_position, y_position, menu_index, current_value, authored_default, available = true, context_key = "", shortcut_available = true, allow_open_dropdown = false)
{
	var reset_scope = scr_menu_setting_reset_scope();
	if (!variable_instance_exists(self, "setting_reset_frame")) setting_reset_frame = 0;
	if (!variable_instance_exists(self, "setting_reset_rects_frame")
	|| setting_reset_rects_frame != setting_reset_frame || setting_reset_rects_scope != reset_scope)
	{
		setting_reset_rects = [];
		setting_reset_rects_frame = setting_reset_frame;
		setting_reset_rects_scope = reset_scope;
	}
	setting_reset_rects_time = current_time;
	setting_reset_rects_menu = menu;
	if (is_undefined(authored_default)) return false;
	var popup_open = variable_instance_exists(self, "open_dropdown") && open_dropdown;
	var input_available = available
		&& (!variable_instance_exists(self, "input_key") || !input_key)
		&& (!variable_instance_exists(self, "can_remap_key") || !can_remap_key)
		&& (!scr_window_focus_options_available() || window_has_focus())
		&& !scr_block_menu_input_for_network_request();
	var pointer_available = input_available && !popup_open && (!scr_window_focus_options_available() || window_has_focus());
	var keyboard_available = input_available && (!popup_open || allow_open_dropdown && menu == menu_index);
	var reset_style = scr_menu_setting_reset_style();
	var using_mouse = global.controls_used_for_navigation == "mouse";
	var pointer_x = device_mouse_x_to_gui(0);
	var pointer_y = device_mouse_y_to_gui(0);
	var hovered = reset_style != 2 && pointer_available && using_mouse
		&& pointer_x >= x_position && pointer_x < x_position + 32
		&& pointer_y >= y_position && pointer_y < y_position + 32;
	var focused = menu == menu_index && shortcut_available
		&& (!variable_instance_exists(self, "can_navigate_settings_sidebar") || !can_navigate_settings_sidebar);
	var resolved_context = context_key;
	if (resolved_context == "")
	{
		resolved_context = reset_scope + ":" + string(menu_index);
	}
	if (focused)
	{
		setting_reset_shortcut_context = resolved_context;
		setting_reset_shortcut_menu = menu_index;
		setting_reset_shortcut_time = current_time;
		setting_reset_shortcut_scope = reset_scope;
		setting_reset_shortcut_allow_popup = allow_open_dropdown;
		setting_reset_shortcut_enabled = current_value != authored_default && keyboard_available;
	}
	if (variable_global_exists("menu_setting_reset_tooltip_request")
	&& is_struct(global.menu_setting_reset_tooltip_request)
	&& global.menu_setting_reset_tooltip_request.owner_id == id
	&& global.menu_setting_reset_tooltip_request.context == resolved_context)
		global.menu_setting_reset_tooltip_request = undefined;
	if (current_value == authored_default) return false;
	if (reset_style != 2 && pointer_available)
	{
		array_push(setting_reset_rects, {
			x: x_position, y: y_position, menu_index: menu_index, context: resolved_context
		});
	}
	if (hovered || focused && keyboard_available)
	{
		setting_reset_hint_menu = menu_index;
		setting_reset_hint_time = current_time;
		setting_reset_hint_frame = setting_reset_frame;
	}

	if (reset_style != 2)
	{
		var old_alpha = draw_get_alpha();
		var outline = make_color_rgb(0, 0, 64);
		var fill = hovered ? c_lime : make_color_rgb(255, 192, 255);
		var visual_left = x_position + (reset_style == 1 ? 6 : 0);
		var visual_right = x_position + (reset_style == 1 ? 26 : 32);
		var radius = reset_style == 1 ? 4 : 6;
		/* Match the opaque menu artwork. Input availability never changes its alpha. */
		draw_set_alpha(1);
		draw_roundrect_color_ext(visual_left, y_position, visual_right, y_position + 32, radius, radius, outline, outline, false);
		draw_roundrect_color_ext(visual_left + 2, y_position + 2, visual_right - 2, y_position + 30,
			radius - 2, radius - 2, fill, fill, false);
		/* Reuse the game's curved return icon at its native half-size. */
		draw_sprite_ext(spr_icon_back, 0, x_position + 16, y_position + 16, 0.5, 0.5, 0, c_white, 1);
		draw_set_alpha(old_alpha);
	}
	if (hovered)
	{
		global.menu_setting_reset_tooltip_request = {
			owner_id: id, frame: setting_reset_frame, scope: reset_scope, context: resolved_context,
			x: x_position, y: y_position, font: draw_get_font()
		};
	}

	var requested = variable_instance_exists(self, "setting_reset_requested") && setting_reset_requested
		&& setting_reset_requested_frame == setting_reset_frame && setting_reset_requested_scope == reset_scope
		&& setting_reset_requested_menu == menu_index
		&& setting_reset_requested_context == resolved_context;
	var pointer_request = requested && setting_reset_requested_mouse;
	if (pointer_request)
	{
		/* Only this pre-consumed click may pass its own three-frame delay. */
		requested = pointer_available && menu == menu_index && hovered
			&& setting_reset_requested_x == x_position && setting_reset_requested_y == y_position
			&& menu_delay >= 0 && menu_delay <= 3 && menu_joystick_delay >= 0 && menu_joystick_delay <= 3;
	}
	else
	{
		requested = requested && keyboard_available && focused && menu_delay == 0 && menu_joystick_delay == 0;
	}
	if (!requested) return false;
	setting_reset_requested = false;
	global.menu_setting_reset_tooltip_request = undefined;
	menu = menu_index;
	setting_reset_rects_menu = menu;
	can_navigate_settings_sidebar = false;
	key_accept_pressed = false;
	key_accept_hold = false;
	key_accept_released = false;
	key_back_pressed = false;
	key_up = false;
	key_down = false;
	key_left = false;
	key_right = false;
	menu_delay = 3;
	menu_joystick_delay = 3;
	return true;
}

function scr_menu_setting_reset_did_apply()
{
	/* Save after the owner has assigned its value, never before a returned value. */
	menu_setting_reset_dirty = true;
}

function scr_menu_setting_reset_input(what_player)
{
	setting_reset_requested = false;
	setting_reset_requested_mouse = false;
	var reset_scope = scr_menu_setting_reset_scope();
	var modal_open = (variable_instance_exists(self, "input_key") && input_key)
		|| (variable_instance_exists(self, "can_remap_key") && can_remap_key)
		|| (scr_window_focus_options_available() && !window_has_focus())
		|| scr_block_menu_input_for_network_request();
	if (modal_open) return;
	var popup_open = variable_instance_exists(self, "open_dropdown") && open_dropdown;
	if (!popup_open && scr_menu_setting_reset_style() != 2 && (!scr_window_focus_options_available() || window_has_focus())
	&& global.controls_used_for_navigation == "mouse" && mouse_check_button_released(mb_left)
	&& variable_instance_exists(self, "setting_reset_rects_time")
	&& current_time - setting_reset_rects_time >= 0 && current_time - setting_reset_rects_time <= 250
	&& setting_reset_rects_scope == reset_scope && setting_reset_rects_menu == menu
	&& variable_instance_exists(self, "menu_delay") && variable_instance_exists(self, "menu_joystick_delay")
	&& menu_delay == 0 && menu_joystick_delay == 0)
	{
		var pointer_x = device_mouse_x_to_gui(0);
		var pointer_y = device_mouse_y_to_gui(0);
		for (var index = array_length(setting_reset_rects) - 1; index >= 0; index--)
		{
			var target = setting_reset_rects[index];
			if (pointer_x < target.x || pointer_x >= target.x + 32
			|| pointer_y < target.y || pointer_y >= target.y + 32) continue;
			setting_reset_requested = true;
			setting_reset_requested_mouse = true;
			setting_reset_requested_frame = setting_reset_frame;
			setting_reset_requested_scope = reset_scope;
			setting_reset_requested_menu = target.menu_index;
			setting_reset_requested_context = target.context;
			setting_reset_requested_x = target.x;
			setting_reset_requested_y = target.y;
			menu = target.menu_index;
			can_navigate_settings_sidebar = false;
			/* Guard legacy raw mouse-release handlers before Draw applies the reset. */
			menu_delay = 3;
			menu_joystick_delay = 3;
			break;
		}
	}
	if (setting_reset_requested)
	{
		key_accept_pressed = false;
		key_accept_hold = false;
		key_accept_released = false;
		key_back_pressed = false;
		key_up = false;
		key_down = false;
		key_left = false;
		key_right = false;
		return;
	}
	var upgrade_settings = room == rm_pause && variable_instance_exists(self,"ability_selected_player")
		&& (menu == "ability_toggle" || menu == "ability_input");
	if ((!variable_instance_exists(self, "in_settings") || !in_settings) && !upgrade_settings) return;
	if (!variable_instance_exists(self, "input_key") || !variable_instance_exists(self, "open_dropdown")) return;
	if (input_key || scr_block_menu_input_for_network_request()) return;
	if (variable_instance_exists(self, "can_navigate_settings_sidebar") && can_navigate_settings_sidebar) return;
	if (!variable_instance_exists(self, "setting_reset_shortcut_menu")
	|| setting_reset_shortcut_menu != menu || !setting_reset_shortcut_enabled
	|| setting_reset_shortcut_scope != reset_scope
	|| current_time - setting_reset_shortcut_time > 250) return;
	if (popup_open && !setting_reset_shortcut_allow_popup) return;
	var slot = global.player_slot[what_player];
	var reset_pressed = keyboard_check_pressed(vk_delete);
	if (slot >= 0 && scr_device_is_connected(slot))
		reset_pressed = reset_pressed || scr_device_button_check_pressed(slot, gp_face4);
	if (!reset_pressed) return;
	setting_reset_requested = true;
	setting_reset_requested_frame = setting_reset_frame;
	setting_reset_requested_scope = reset_scope;
	setting_reset_requested_menu = menu;
	setting_reset_requested_context = setting_reset_shortcut_context;
	/* Prevent a remapped reset key from also accepting, backing out or moving. */
	key_accept_pressed = false;
	key_accept_hold = false;
	key_accept_released = false;
	key_back_pressed = false;
	key_up = false;
	key_down = false;
	key_left = false;
	key_right = false;
}

function scr_menu_setting_reset_scope()
{
	var settings_open = variable_instance_exists(self, "in_settings") && in_settings;
	var category = variable_global_exists("settings_sidebar_menu") ? string(global.settings_sidebar_menu) : "";
	var scope = string(room) + ":" + string(settings_open) + ":" + category;
	if (variable_instance_exists(self, "remapping_player") && is_numeric(remapping_player)
	&& remapping_player >= 0 && remapping_player < global.max_players)
	{
		scope += ":" + string(remapping_player) + ":" + string(global.player_profile[remapping_player + 1]);
	}
	if (!settings_open && variable_instance_exists(self,"ability_selected_player"))
		scope += ":ability_player:" + string(ability_selected_player);
	return scope;
}

function scr_menu_setting_reset_style()
{
	var style = variable_global_exists("reset_button_style") ? global.reset_button_style : 0;
	return is_numeric(style) && !is_bool(style) && (style == 0 || style == 1 || style == 2) ? style : 0;
}

/* Draw once after popup content, using the instance that registered the hover. */
function scr_menu_setting_reset_draw_tooltip()
{
	if (!variable_global_exists("menu_setting_reset_tooltip_request")
	|| !is_struct(global.menu_setting_reset_tooltip_request)) return;
	var tooltip = global.menu_setting_reset_tooltip_request;
	global.menu_setting_reset_tooltip_request = undefined;
	var tooltip_owner = tooltip.owner_id;
	if (!instance_exists(tooltip_owner)) return;
	with (tooltip_owner)
	{
		if (global.controls_used_for_navigation != "mouse" || (scr_window_focus_options_available() && !window_has_focus())
		|| scr_menu_setting_reset_style() == 2 || setting_reset_frame != tooltip.frame
		|| scr_menu_setting_reset_scope() != tooltip.scope
		|| (variable_instance_exists(self, "input_key") && input_key)
		|| (variable_instance_exists(self, "can_remap_key") && can_remap_key)
		|| (variable_instance_exists(self, "open_dropdown") && open_dropdown)
		|| scr_block_menu_input_for_network_request()) return;
		var pointer_x = device_mouse_x_to_gui(0);
		var pointer_y = device_mouse_y_to_gui(0);
		if (pointer_x < tooltip.x || pointer_x >= tooltip.x + 32
		|| pointer_y < tooltip.y || pointer_y >= tooltip.y + 32) return;
		var previous_font = draw_get_font();
		var previous_halign = draw_get_halign();
		var previous_valign = draw_get_valign();
		var previous_alpha = draw_get_alpha();
		draw_set_font(tooltip.font);
		var margin = 12;
		var padding_x = 12;
		var padding_y = 8;
		var text_scale = global.default_text_size * 0.75;
		var max_width = max(1, min(420, display_get_gui_width() - 2 * (margin + padding_x)));
		var metrics = scr_get_wrapped_text_metrics(l10n_text("Revert to Default"), max_width, 0, text_scale);
		var panel_width = metrics.widest_line_width + padding_x * 2;
		var panel_height = metrics.text_height + padding_y * 2;
		var left = clamp(pointer_x + 16, margin, max(margin, display_get_gui_width() - margin - panel_width));
		var top = pointer_y + 20;
		if (top + panel_height > display_get_gui_height() - margin) top = pointer_y - 12 - panel_height;
		top = clamp(top, margin, max(margin, display_get_gui_height() - margin - panel_height));
		var radius = min(12, panel_width * 0.5, panel_height * 0.5);
		draw_set_alpha(1);
		draw_roundrect_glossy_color_ext(left, top, left + panel_width, top + panel_height,
			radius, radius, c_black, c_black, false, 1);
		draw_set_halign(fa_left);
		draw_set_valign(fa_middle);
		for (var line_index = 0; line_index < array_length(metrics.lines); line_index++)
		{
			var yy = top + padding_y + metrics.line_box_height * 0.5
				+ line_index * (metrics.line_box_height + metrics.line_gap);
			scr_draw_text_outlined(left + padding_x, yy, metrics.lines[line_index], text_scale, c_black, c_white, 1);
		}
		draw_set_font(previous_font);
		draw_set_halign(previous_halign);
		draw_set_valign(previous_valign);
		draw_set_alpha(previous_alpha);
	}
}

function scr_menu_checkmark_reset_apply(menu_index, value)
{
	/* Older checkbox callers ignore the return and apply their toggle later. */
	switch (menu_index)
	{
		case "fullscreen_mode_title": window_set_fullscreen(value); scr_config_save(); return;
		case "fullscreen_mode":
		case "fullscreen": window_set_fullscreen(value); return;
		case "interpolate": global.texture_filtering.apply(value); return;
		case "show_prompt_when_changing_controller":
			if (global.settings_sidebar_menu == "controller_settings") global.show_prompt_when_changing_to_gamepad = value;
			else global.show_prompt_when_changing_to_keyboard_and_mouse = value;
			return;
		case "up_is_also_jump": global.player_up_is_also_jump[remapping_player + 1] = value; scr_save_player_control_profile(remapping_player + 1, global.settings_sidebar_menu == "controller_settings" ? inp.gp : inp.key); return;
		case "double_jump_uses_jump_key": global.player_double_jump_uses_jump_key[remapping_player + 1] = value; scr_save_player_control_profile(remapping_player + 1, global.settings_sidebar_menu == "controller_settings" ? inp.gp : inp.key); return;
		case "down_is_also_crouch": global.player_down_is_also_crouch[remapping_player + 1] = value; scr_save_player_control_profile(remapping_player + 1, global.settings_sidebar_menu == "controller_settings" ? inp.gp : inp.key); return;
		case "double_tap_to_run": global.player_double_tap_to_run[remapping_player + 1] = value; scr_save_player_control_profile(remapping_player + 1, global.settings_sidebar_menu == "controller_settings" ? inp.gp : inp.key); return;
		case "always_run": global.player_run_toggle[remapping_player + 1] = value; scr_save_player_control_profile(remapping_player + 1, global.settings_sidebar_menu == "controller_settings" ? inp.gp : inp.key); return;
		case "double_tap_to_dive": global.player_double_tap_to_dive[remapping_player + 1] = value; scr_save_player_control_profile(remapping_player + 1, global.settings_sidebar_menu == "controller_settings" ? inp.gp : inp.key); return;
		case "cancel_dive_by_jump_or_dive": global.player_cancel_dive_by_jump_or_dive[remapping_player + 1] = value; scr_save_player_control_profile(remapping_player + 1, global.settings_sidebar_menu == "controller_settings" ? inp.gp : inp.key); return;
		case "cancel_dive_by_pressing_opposite_direction": global.player_cancel_dive_by_opposite_direction[remapping_player + 1] = value; scr_save_player_control_profile(remapping_player + 1, global.settings_sidebar_menu == "controller_settings" ? inp.gp : inp.key); return;
		case "down_and_jump_to_groundpound": global.player_down_and_jump_to_groundpound[remapping_player + 1] = value; scr_save_player_control_profile(remapping_player + 1, global.settings_sidebar_menu == "controller_settings" ? inp.gp : inp.key); return;
		case "always_show_gamepad_buttons": global.always_show_gamepad_buttons = value; return;
		case "character_select_show_all_slots": global.character_select_show_all_slots = value; return;
		case "multiplayer_playtest_overlay": global.multiplayer_playtest_overlay = value; return;
		case "experimental_eight_players": global.experimental_eight_player_setting = value; return;
		case "gameinput_requested": global.gameinput_requested = value; return;
		case "can_load_custom_level_assets": global.can_load_custom_level_assets = value; return;
		case "show_collision_mask": global.show_collision_mask = value; return;
		case "enable_transitions": global.enable_transitions = value; return;
		case "reset_level_zoom_on_return": global.reset_level_zoom_on_return = value; return;
		case "reset_world_zoom_on_return": global.reset_world_zoom_on_return = value; return;
		case "draw_text_outline": global.draw_text_outline = value; return;
		case "make_every_tileset_into_default_tileset": global.make_every_tileset_into_default_tileset = value; return;
		case "rain": global.effect_rain = value; return;
		case "snow": global.effect_snow = value; return;
		case "wind": global.effect_wind = value; return;
		case "enable_time_countdown": global.enable_time_countdown = value; return;
		case "show_new_items_notification_level_editor": global.show_new_items_notification = value; return;
		case "enable_level_length_target": global.enable_level_length_target = value; return;
		case "can_save_length_variable": global.can_save_length_variable = value; return;
		case "enable_background_layer1": global.enable_background_layer1 = value; return;
		case "enable_background_layer2": global.enable_background_layer2 = value; return;
		case "enable_background_layer3": global.enable_background_layer3 = value; return;
		case "enable_background_layer4": global.enable_background_layer4 = value; return;
		case "enable_foreground_layer1": global.enable_foreground_layer1 = value; return;
		case "enable_foreground_layer_1_5": global.enable_foreground_layer_1_5 = value; return;
		case "enable_foreground_layer2": global.enable_foreground_layer2 = value; return;
		case "enable_foreground_layer_secret": global.enable_foreground_layer_secret = value; return;
		case "custom_background1_clamped":
			custom_background1_clamped = value;
			return;
		case "custom_background1_clamp_autoscale":
			custom_background1_clamp_autoscale = value;
			return;
		case "custom_background1_htiled":
			custom_background1_htiled = value;
			if (layer_exists("Background_1")) layer_background_htiled(layer_background_get_id(layer_get_id("Background_1")), value);
			return;
		case "custom_background1_vtiled":
			custom_background1_vtiled = value;
			if (layer_exists("Background_1")) layer_background_vtiled(layer_background_get_id(layer_get_id("Background_1")), value);
			return;
		case "custom_background2_clamped":
			custom_background2_clamped = value;
			return;
		case "custom_background2_clamp_autoscale":
			custom_background2_clamp_autoscale = value;
			return;
		case "custom_background2_htiled":
			custom_background2_htiled = value;
			if (layer_exists("Background_2")) layer_background_htiled(layer_background_get_id(layer_get_id("Background_2")), value);
			return;
		case "custom_background2_vtiled":
			custom_background2_vtiled = value;
			if (layer_exists("Background_2")) layer_background_vtiled(layer_background_get_id(layer_get_id("Background_2")), value);
			return;
		case "custom_background3_clamped":
			custom_background3_clamped = value;
			return;
		case "custom_background3_clamp_autoscale":
			custom_background3_clamp_autoscale = value;
			return;
		case "custom_background3_htiled":
			custom_background3_htiled = value;
			if (layer_exists("Background_3")) layer_background_htiled(layer_background_get_id(layer_get_id("Background_3")), value);
			return;
		case "custom_background3_vtiled":
			custom_background3_vtiled = value;
			if (layer_exists("Background_3")) layer_background_vtiled(layer_background_get_id(layer_get_id("Background_3")), value);
			return;
		case "custom_background4_clamped":
			custom_background4_clamped = value;
			return;
		case "custom_background4_clamp_autoscale":
			custom_background4_clamp_autoscale = value;
			return;
		case "custom_background4_htiled":
			custom_background4_htiled = value;
			if (layer_exists("Background_4")) layer_background_htiled(layer_background_get_id(layer_get_id("Background_4")), value);
			return;
		case "custom_background4_vtiled":
			custom_background4_vtiled = value;
			if (layer_exists("Background_4")) layer_background_vtiled(layer_background_get_id(layer_get_id("Background_4")), value);
			return;
	}
}
