/* Have a function for drawing the on-screen controls, for less repeatable code */
function scr_draw_show_controls_key(show_controls_name = "", gp_button = noone, gp_button2 = noone, player_key = noone, player_key2 = noone, player_show_key_x, what_player = 1, yy = show_player_controls_y[what_player], alpha = player_show_controls_alpha[what_player], gp_is_connected, get_window_height)
{
	var real_yy = yy;
	
	if (get_window_height != 0)
	{
		real_yy = get_window_height - yy;
	}
	
	var draw_text_show_controls = false;

	var show_controls_button = (gp_button != noone) ? gp_button : gp_button2;
	var show_controls_key = (player_key != noone) ? player_key : player_key2;

	if (show_controls_button != noone)
	&& (global.controls_used_for_navigation == "gamepad"
	&& gp_is_connected
	|| global.always_show_gamepad_buttons)
	{
		draw_text_show_controls = true;
		scr_draw_gamepad_buttons(show_controls_button, player_show_key_x, real_yy, 0.5, c_white, alpha, 1, 1, what_player);
	}
	else
	if (show_controls_key != noone)
	{
		draw_text_show_controls = true;
		draw_sprite_ext(spr_keyboard_keys, show_controls_key, player_show_key_x, real_yy, 0.5, 0.5, 0, c_white, alpha);
	}

	if (draw_text_show_controls)
	{
		scr_draw_text_outlined(player_show_key_x + 22, real_yy, l10n_text(show_controls_name), global.default_text_size, c_black, global.player_color[what_player], alpha);
	}
}

function scr_draw_show_controls(what_player = 1, yy = show_player_controls_y[what_player], alpha = player_show_controls_alpha[what_player], player_exist = player[what_player])
{
	/* You need to show what the controls are on the screen by default, so every new player knows how to control the game */
	/* On PC, not every new player is used to controlling a platformer on keyboard, if they don't own a gamepad */
	/* The players that knows how to control the game, should turn off the "show controls" themselves if they want to */
	/* This should hopefully give everyone the best opportunity to learn the controls */
	/* Go to "scr set default remapping player" and check that "player show controls" is set to 1 by default */

	var get_window_height = display_get_gui_height();
	var gamepad_player_is_connected = scr_device_is_connected(scr_controller_player_port(what_player));

	#region /* Set correct variables for players */
	var gp_button_dive = global.player_[inp.gp][what_player][1][action.dive];
	var gp_button2_dive = global.player_[inp.gp][what_player][2][action.dive];
	var player_key_dive = global.player_[inp.key][what_player][1][action.dive];
	var player_key2_dive = global.player_[inp.key][what_player][2][action.dive];

	var gp_button_jump = global.player_[inp.gp][what_player][1][action.jump];
	var gp_button2_jump = global.player_[inp.gp][what_player][2][action.jump];
	var player_key_jump = global.player_[inp.key][what_player][1][action.jump];
	var player_key2_jump = global.player_[inp.key][what_player][2][action.jump];

	var gp_button_accept = global.player_[inp.gp][what_player][1][action.accept];
	var gp_button2_accept = global.player_[inp.gp][what_player][2][action.accept];
	var player_key_accept = global.player_[inp.key][what_player][1][action.accept];
	var player_key2_accept = global.player_[inp.key][what_player][2][action.accept];

	var gp_button_crouch = global.player_[inp.gp][what_player][1][action.crouch];
	var gp_button2_crouch = global.player_[inp.gp][what_player][2][action.crouch];
	var player_key_crouch = global.player_[inp.key][what_player][1][action.crouch];
	var player_key2_crouch = global.player_[inp.key][what_player][2][action.crouch];

	/* If crouch buttons are not found, find crouch toggle buttons instead */
	if (gp_button_crouch == noone)
	{
		gp_button_crouch = global.player_[inp.gp][what_player][1][action.crouch_toggle];
	}
	
	if (gp_button2_crouch == noone)
	{
		gp_button2_crouch = global.player_[inp.gp][what_player][2][action.crouch_toggle];
	}
	
	if (player_key_crouch == noone)
	{
		player_key_crouch = global.player_[inp.key][what_player][1][action.crouch_toggle];
	}
	
	if (player_key2_crouch == noone)
	{
		player_key2_crouch = global.player_[inp.key][what_player][2][action.crouch_toggle];
	}

	var gp_button_run = global.player_[inp.gp][what_player][1][action.run];
	var gp_button2_run = global.player_[inp.gp][what_player][2][action.run];
	var player_key_run = global.player_[inp.key][what_player][1][action.run];
	var player_key2_run = global.player_[inp.key][what_player][2][action.run];

	/* If run buttons are not found, find run toggle buttons instead */
	if (gp_button_run == noone)
	{
		gp_button_run = global.player_[inp.gp][what_player][1][action.run_toggle];
	}
	
	if (gp_button2_run == noone)
	{
		gp_button2_run = global.player_[inp.gp][what_player][2][action.run_toggle];
	}
	
	if (player_key_run == noone)
	{
		player_key_run = global.player_[inp.key][what_player][1][action.run_toggle];
	}
	
	if (player_key2_run == noone)
	{
		player_key2_run = global.player_[inp.key][what_player][2][action.run_toggle];
	}

	var gp_button_left = global.player_[inp.gp][what_player][1][action.left];
	var gp_button2_left = global.player_[inp.gp][what_player][2][action.left];
	var player_key_left = global.player_[inp.key][what_player][1][action.left];
	var player_key2_left = global.player_[inp.key][what_player][2][action.left];

	var gp_button_right = global.player_[inp.gp][what_player][1][action.right];
	var gp_button2_right = global.player_[inp.gp][what_player][2][action.right];
	var player_key_right = global.player_[inp.key][what_player][1][action.right];
	var player_key2_right = global.player_[inp.key][what_player][2][action.right];

	var gp_button_down = global.player_[inp.gp][what_player][1][action.down];
	var gp_button2_down = global.player_[inp.gp][what_player][2][action.down];
	var player_key_down = global.player_[inp.key][what_player][1][action.down];
	var player_key2_down = global.player_[inp.key][what_player][2][action.down];

	var gp_button_up = global.player_[inp.gp][what_player][1][action.up];
	var gp_button2_up = global.player_[inp.gp][what_player][2][action.up];
	var player_key_up = global.player_[inp.key][what_player][1][action.up];
	var player_key2_up = global.player_[inp.key][what_player][2][action.up];
	#endregion /* Set correct variables for players END */

	#region /* Show Controls for Player */
	draw_set_halign(fa_left);
	draw_set_valign(fa_middle);
	if (player_exist > 0)
	{
		scr_draw_show_controls_key("Dive", gp_button_dive, gp_button2_dive, player_key_dive, player_key2_dive, player_show_dive_key_x[what_player], what_player, yy, alpha, gamepad_player_is_connected, get_window_height);
		scr_draw_show_controls_key("Jump", gp_button_jump, gp_button2_jump, player_key_jump, player_key2_jump, player_show_jump_key_x[what_player], what_player, yy, alpha, gamepad_player_is_connected, get_window_height);
		scr_draw_show_controls_key("Crouch", gp_button_crouch, gp_button2_crouch, player_key_crouch, player_key2_crouch, player_show_crouch_key_x[what_player], what_player, yy, alpha, gamepad_player_is_connected, get_window_height);
		scr_draw_show_controls_key("Run", gp_button_run, gp_button2_run, player_key_run, player_key2_run, player_show_run_key_x[what_player], what_player, yy, alpha, gamepad_player_is_connected, get_window_height);
		scr_draw_show_controls_key("Left", gp_button_left, gp_button2_left, player_key_left, player_key2_left, player_show_left_key_x[what_player], what_player, yy, alpha, gamepad_player_is_connected, get_window_height);
		scr_draw_show_controls_key("Right", gp_button_right, gp_button2_right, player_key_right, player_key2_right, player_show_right_key_x[what_player], what_player, yy, alpha, gamepad_player_is_connected, get_window_height);
		scr_draw_show_controls_key("Down", gp_button_down, gp_button2_down, player_key_down, player_key2_down, player_show_down_key_x[what_player], what_player, yy, alpha, gamepad_player_is_connected, get_window_height);
		scr_draw_show_controls_key("Up", gp_button_up, gp_button2_up, player_key_up, player_key2_up, player_show_up_key_x[what_player], what_player, yy, alpha, gamepad_player_is_connected, get_window_height);
	}
	else
	if (global.player_lives != 0
	&& can_spawn_player[what_player])
	{
		scr_draw_show_controls_key("Join Game", gp_button_accept, gp_button2_accept, player_key_accept, player_key2_accept, 32, what_player, yy, alpha, gamepad_player_is_connected, get_window_height);
	}
	#endregion /* Show Controls for Player END */

}

/* A scripted scene or door transition must finish before another player joins. */
function scr_player_join_blocked_by_scene()
{
	for (var _i = 0; _i < instance_number(obj_player); _i++)
	{
		var _scene_player = instance_find(obj_player, _i);
		if (!_scene_player.spawned_from_checkpoint && _scene_player.intro_animation != "") return true;
	}
	for (var _i = 0; _i < instance_number(obj_door); _i++)
	{
		var _door = instance_find(obj_door, _i);
		if (_door.open_door) return true;
	}
	return false;
}

/* Match the gameplay join path and only advertise configured input. */
function scr_can_player_join_level(_player)
{
	if (global.pause || global.goal_active || scr_ability_notice_blocks_players()
	|| scr_player_join_blocked_by_scene() || global.player_lives < 1 || !can_spawn_player[_player]
	|| instance_exists(player[_player]) || !instance_exists(obj_player)) return false;
	var _key1 = global.player_[inp.key][_player][1][action.accept];
	var _key2 = global.player_[inp.key][_player][2][action.accept];
	var _keyboard = (_key1 > 0 && _key1 <= 255) || (_key2 > 0 && _key2 <= 255);
	var _port = scr_controller_player_port(_player);
	var _gamepad = _port >= 0 && scr_device_is_connected(_port)
		&& (global.player_[inp.gp][_player][1][action.accept] != noone
		|| global.player_[inp.gp][_player][2][action.accept] != noone);
	return _keyboard || _gamepad;
}

/* Resolve the same primary, secondary and toggle bindings used by the single-player prompt. */
function scr_control_prompt_binding(_player, _action)
{
	var _gp = global.player_[inp.gp][_player][1][_action];
	var _gp2 = global.player_[inp.gp][_player][2][_action];
	var _key = global.player_[inp.key][_player][1][_action];
	var _key2 = global.player_[inp.key][_player][2][_action];
	var _toggle = noone;
	if (_action == action.crouch) _toggle = action.crouch_toggle;
	if (_action == action.run) _toggle = action.run_toggle;
	if (_toggle != noone)
	{
		if (_gp == noone) _gp = global.player_[inp.gp][_player][1][_toggle];
		if (_gp2 == noone) _gp2 = global.player_[inp.gp][_player][2][_toggle];
		if (_key == noone) _key = global.player_[inp.key][_player][1][_toggle];
		if (_key2 == noone) _key2 = global.player_[inp.key][_player][2][_toggle];
	}
	var _button = _gp != noone ? _gp : _gp2;
	var _keyboard = _key != noone ? _key : _key2;
	var _port = scr_controller_player_port(_player);
	var _connected = _port >= 0 && scr_device_is_connected(_port);
	var _join = _action == action.accept;
	if (_join)
	{
		_keyboard = (_key > 0 && _key <= 255) ? _key : ((_key2 > 0 && _key2 <= 255) ? _key2 : noone);
	}
	if (_button != noone && ((_join && _connected && (global.controls_used_for_navigation == "gamepad" || _keyboard == noone || global.always_show_gamepad_buttons))
	|| (!_join && ((_connected && (global.controls_used_for_navigation == "gamepad" || _keyboard == noone)) || global.always_show_gamepad_buttons))))
	{
		return { kind: inp.gp, key: _button, sprite: global.what_controller_sprites_to_use[_player] };
	}
	if (_keyboard != noone) return { kind: inp.key, key: _keyboard, sprite: spr_keyboard_keys };
	return undefined;
}

/* Use each player's colors throughout the text and show their player numbers separately. */
function scr_draw_control_prompt_text(_x, _y, _text, _scale, _players, _alpha)
{
	var _count = array_length(_players);
	if (_count == 1)
	{
		scr_draw_text_outlined(_x, _y, _text, _scale, c_black, global.player_color[_players[0]], _alpha);
		return;
	}
	if (global.draw_text_outline)
	{
		var _offset = max(1, round(_scale));
		draw_text_transformed_color(_x - _offset, _y, _text, _scale, _scale, 0, c_black, c_black, c_black, c_black, _alpha);
		draw_text_transformed_color(_x + _offset, _y, _text, _scale, _scale, 0, c_black, c_black, c_black, c_black, _alpha);
		draw_text_transformed_color(_x, _y - _offset, _text, _scale, _scale, 0, c_black, c_black, c_black, c_black, _alpha);
		draw_text_transformed_color(_x, _y + _offset, _text, _scale, _scale, 0, c_black, c_black, c_black, c_black, _alpha);
	}
	var _length = string_length(_text);
	for (var _letter = 1; _letter <= _length; _letter++)
	{
		var _char = string_char_at(_text, _letter);
		var _char_x = _x + string_width(string_copy(_text, 1, _letter - 1)) * _scale;
		var _start = (_letter - 1) * 4;
		var _c1 = global.player_color[_players[min(_count - 1, floor((_start + 0) * _count / (_length * 4)))]];
		var _c2 = global.player_color[_players[min(_count - 1, floor((_start + 1) * _count / (_length * 4)))]];
		var _c3 = global.player_color[_players[min(_count - 1, floor((_start + 2) * _count / (_length * 4)))]];
		var _c4 = global.player_color[_players[min(_count - 1, floor((_start + 3) * _count / (_length * 4)))]];
		draw_text_transformed_color(_char_x, _y, _char, _scale, _scale, 0, _c1, _c2, _c3, _c4, _alpha);
	}
}

/* Divide tall bands without changing the order of players within an action. */
function scr_control_prompt_page_number(_previous_count, _started, _count, _now)
{
	if (_previous_count != _count) _started = _now;
	return { started: _started, number: floor(max(0, _now - _started) / 4000) mod _count };
}

/* Leave most of the level visible when many distinct bindings need several rows. */
function scr_control_prompt_row_capacity(_height, _row_height, _pause)
{
	var _bottom_margin = max(22, _row_height * 0.5);
	var _capacity = max(1, floor((_height - _bottom_margin + _row_height * 0.5) / _row_height));
	if (_pause) return _capacity;
	/* Two rows allow a page heading and one action, where they fit. */
	return min(_capacity, max(2, min(4, floor(_height * 0.4 / _row_height))));
}

/* Eligible join prompts do not make those seats part of the current group. */
function scr_control_prompt_is_joined(_player, _pause)
{
	return global.player_can_play[_player] && (_pause || instance_exists(player[_player]));
}

function scr_control_prompt_show_cue(_group, _joined_players)
{
	if (_group.action_index == 8) return true;
	if (array_length(_joined_players) <= 1) return false;
	if (array_length(_group.players) != array_length(_joined_players)) return true;
	for (var _i = 0; _i < array_length(_group.players); _i++)
		if (_group.players[_i] != _joined_players[_i]) return true;
	return false;
}

function scr_control_prompt_pages(_bands, _rows_per_page)
{
	var _pages = [];
	var _page = undefined;
	for (var _b = 0; _b < array_length(_bands); _b++)
	{
		var _band = _bands[_b];
		for (var _first = 0; _first < _band.max_rows; _first += _rows_per_page)
		{
			var _rows = min(_rows_per_page, _band.max_rows - _first);
			if (is_undefined(_page) || _page.rows + _rows > _rows_per_page)
			{
				_page = { bands: [], rows: 0 };
				array_push(_pages, _page);
			}
			var _slice = { columns: [], max_rows: _rows, top: 0 };
			for (var _c = 0; _c < array_length(_band.columns); _c++)
			{
				var _column = _band.columns[_c];
				var _groups = [];
				for (var _g = _first; _g < min(_first + _rows, array_length(_column.groups)); _g++)
					array_push(_groups, _column.groups[_g]);
				if (array_length(_groups) > 0)
					array_push(_slice.columns, { action_index: _column.action_index, groups: _groups,
						x: _column.x, scale: _column.scale });
			}
			array_push(_page.bands, _slice);
			_page.rows += _rows;
		}
	}
	return _pages;
}

/* Merge matching displayed bindings per action, while keeping different keys or glyphs separate. */
function scr_draw_grouped_controls(_pause, _visible = true)
{
	/* Each drawing instance owns its transitions, so pause and gameplay do not share stale prompts. */
	if (!variable_instance_exists(self, "grouped_control_prompt_states")) grouped_control_prompt_states = [];
	if (!variable_instance_exists(self, "grouped_control_legend_states")) grouped_control_legend_states = [];
	var _motion = 1 - power(0.82, clamp(delta_time / (1000000 / 60), 0, 4));
	for (var _i = 0; _i < array_length(grouped_control_prompt_states); _i++) grouped_control_prompt_states[_i].wanted = false;
	for (var _i = 0; _i < array_length(grouped_control_legend_states); _i++) grouped_control_legend_states[_i].wanted = false;
	var _actions = [action.dive, action.jump, action.crouch, action.run, action.left, action.right, action.down, action.up, action.accept];
	var _labels = ["Dive", "Jump", "Crouch", "Run", "Left", "Right", "Down", "Up", "Join Game"];
	var _join_eligible = array_create(global.max_players + 1, false);
	if (!_pause && _visible)
	{
		for (var _p = 1; _p <= global.max_players; _p++) _join_eligible[_p] = scr_can_player_join_level(_p);
	}
	var _groups = [];
	for (var _a = 0; _a < array_length(_actions); _a++)
	{
		for (var _p = 1; _p <= global.max_players; _p++)
		{
			if (!_visible || (!_pause && global.player_show_controls[_p] == 0)) continue;
			var _can_join = _join_eligible[_p];
			if (!global.player_can_play[_p] && !_can_join) continue;
			var _alpha = _pause ? clamp(fade_in_pause_alpha, 0, 1) : clamp(player_show_controls_alpha[_p], 0, 1);
			if (_alpha <= 0.01) continue;
			var _playing = _pause || instance_exists(player[_p]);
			if (_a == 8)
			{
				if (!_can_join) continue;
			}
			else
			{
				if (!_playing || (_actions[_a] == action.run && global.player_run_toggle[_p])) continue;
			}
			var _binding = scr_control_prompt_binding(_p, _actions[_a]);
			if (is_undefined(_binding)) continue;
			var _group_index = -1;
			for (var _g = 0; _g < array_length(_groups); _g++)
			{
				var _existing = _groups[_g];
				if (_existing.action_index == _a && _existing.kind == _binding.kind
				&& _existing.key == _binding.key && _existing.sprite == _binding.sprite)
				{
					_group_index = _g;
					break;
				}
			}
			if (_group_index == -1)
			{
				_group_index = array_length(_groups);
				array_push(_groups, { action_index: _a, kind: _binding.kind, key: _binding.key,
					sprite: _binding.sprite, players: [], alphas: [], alpha: 0 });
			}
			var _group = _groups[_group_index];
			array_push(_group.players, _p);
			array_push(_group.alphas, _alpha);
			_group.alpha = max(_group.alpha, _alpha);
		}
	}

	draw_set_halign(fa_left);
	draw_set_valign(fa_middle);
	var _left = (_pause && global.character_select_in_this_menu == "level_editor" && global.search_id != "") ? 202 : 32;
	var _right = display_get_gui_width() - 16;
	var _legend_players = [];
	var _legend_alphas = [];
	var _legend_alpha = 0;
	for (var _p = 1; _p <= global.max_players; _p++)
	{
		if (!scr_control_prompt_is_joined(_p, _pause)) continue;
		var _player_alpha = 0;
		for (var _g = 0; _g < array_length(_groups); _g++)
		{
			var _group = _groups[_g];
			for (var _n = 0; _n < array_length(_group.players); _n++)
			{
				if (_group.players[_n] == _p) _player_alpha = max(_player_alpha, _group.alphas[_n]);
			}
		}
		if (_player_alpha > 0)
		{
			array_push(_legend_players, _p);
			array_push(_legend_alphas, _player_alpha);
			_legend_alpha = max(_legend_alpha, _player_alpha);
		}
	}

	/* Larger groups need readable player numbers at ordinary video resolutions. */
	var _readability = array_length(_legend_players) > 2 ? 1.25 : 1;
	var _scale = global.default_text_size * _readability;
	var _cue_scale = _scale * (_readability > 1 ? 0.95 : 0.7);
	var _icon_step = 22 * _readability;
	var _legend_width = 0;
	if (array_length(_legend_players) > 1)
	{
		_legend_width = string_width("P: ") * _cue_scale + 24;
		for (var _n = 0; _n < array_length(_legend_players); _n++)
			_legend_width += string_width((_n > 0 ? " " : "") + string(_legend_players[_n])) * _cue_scale;
	}

	/* Keep all variants of an action in one column, ordered by the first player in each group. */
	var _columns = [];
	for (var _a = 0; _a < array_length(_actions); _a++)
	{
		var _action_groups = [];
		var _column_width = 0;
		for (var _g = 0; _g < array_length(_groups); _g++)
		{
			var _group = _groups[_g];
			if (_group.action_index != _a) continue;
			array_push(_action_groups, _group);
			var _text = l10n_text(_labels[_a]);
			var _width = _icon_step + string_width(_text) * _scale + 34 * _readability;
			if (scr_control_prompt_show_cue(_group, _legend_players))
			{
				var _cue = "P";
				for (var _n = 0; _n < array_length(_group.players); _n++) _cue += (_n > 0 ? " " : "") + string(_group.players[_n]);
				_width += string_width(_cue) * _cue_scale + 4;
			}
			_column_width = max(_column_width, _width);
		}
		if (array_length(_action_groups) > 0)
			array_push(_columns, { action_index: _a, groups: _action_groups, width: _column_width });
	}

	var _available_width = max(1, _right - _left);
	var _legend_separate = array_length(_columns) > 0 && _legend_width + _columns[0].width > _available_width;
	var _bands = [];
	var _band = undefined;
	var _x = _left;
	for (var _c = 0; _c < array_length(_columns); _c++)
	{
		var _column = _columns[_c];
		_column.scale = min(1, _available_width / _column.width);
		var _placed_width = _column.width * _column.scale;
		if (is_undefined(_band) || (_x + _placed_width > _right && array_length(_band.columns) > 0))
		{
			_band = { columns: [], max_rows: 0, top: 0 };
			array_push(_bands, _band);
			_x = _left;
			if (array_length(_bands) == 1 && !_legend_separate) _x += _legend_width;
		}
		_column.x = _x;
		array_push(_band.columns, _column);
		_band.max_rows = max(_band.max_rows, array_length(_column.groups));
		_x += _placed_width;
	}

	/* The first group in every column shares the top row. Subsequent players go below it. */
	var _row_height = 42 * _readability;
	var _bottom = display_get_gui_height() - max(22, _row_height * 0.5);
	var _total_rows = 0;
	for (var _b = 0; _b < array_length(_bands); _b++) _total_rows += _bands[_b].max_rows;
	var _row_capacity = scr_control_prompt_row_capacity(display_get_gui_height(), _row_height, _pause);
	var _paged = _total_rows + (_legend_separate && _legend_width > 0 ? 1 : 0) > _row_capacity;
	var _page_number = 0;
	var _page_count = 1;
	if (_paged)
	{
		/* Reserve a heading row for the legend and page number. */
		var _pages = scr_control_prompt_pages(_bands, max(1, _row_capacity - 1));
		_page_count = array_length(_pages);
		if (!variable_instance_exists(self, "grouped_control_page_count"))
		{
			grouped_control_page_count = 1;
			grouped_control_page_started = current_time;
		}
		var _page_time = scr_control_prompt_page_number(grouped_control_page_count, grouped_control_page_started, _page_count, current_time);
		grouped_control_page_count = _page_count;
		grouped_control_page_started = _page_time.started;
		_page_number = _page_time.number;
		_bands = _pages[_page_number].bands;
		_total_rows = _pages[_page_number].rows;
		/* On a very short view, use the only row for the action itself. */
		_legend_separate = _row_capacity > 1;
		if (!_legend_separate) _legend_width = 0;
	}
	else if (variable_instance_exists(self, "grouped_control_page_count"))
	{
		grouped_control_page_count = 1;
	}
	var _controls_top = _bottom - max(0, _total_rows - 1) * _row_height;
	var _band_top = _controls_top;
	for (var _b = 0; _b < array_length(_bands); _b++)
	{
		_band = _bands[_b];
		_band.top = _band_top;
		_band_top += _band.max_rows * _row_height;
	}
	var _legend_y = _controls_top;
	if (_legend_separate && _legend_width > 0)
	{
		_legend_y = _controls_top - _row_height;
		_controls_top = _legend_y;
	}
	if (_paged && _row_capacity > 1)
	{
		var _page_y = _bottom - max(0, _total_rows - 1) * _row_height - _row_height;
		_controls_top = min(_controls_top, _page_y);
		draw_set_halign(fa_right);
		scr_draw_text_outlined(_right, _page_y, string(_page_number + 1) + "/" + string(_page_count), _cue_scale, c_black, c_white, _legend_alpha);
		draw_set_halign(fa_left);
	}
	/* Keep outgoing rows until their fade and slide finish, including their original glyphs. */
	for (var _b = 0; _b < array_length(_bands); _b++)
	{
		_band = _bands[_b];
		for (var _c = 0; _c < array_length(_band.columns); _c++)
		{
			var _column = _band.columns[_c];
			for (var _g = 0; _g < array_length(_column.groups); _g++)
			{
				var _group = _column.groups[_g];
				var _identity = string(_column.action_index) + ":" + string(_group.kind) + ":" + string(_group.key) + ":" + string(_group.sprite);
				for (var _n = 0; _n < array_length(_group.players); _n++) _identity += ":" + string(_group.players[_n]);
				var _state = undefined;
				for (var _i = 0; _i < array_length(grouped_control_prompt_states); _i++)
				{
					if (grouped_control_prompt_states[_i].identity == _identity) { _state = grouped_control_prompt_states[_i]; break; }
				}
				var _target_y = _band.top + _g * _row_height;
				if (is_undefined(_state))
				{
					_state = { identity: _identity, x: _column.x, y: display_get_gui_height() + 64, alpha: 0, scale: _column.scale };
					array_push(grouped_control_prompt_states, _state);
				}
				_state.wanted = true;
				_state.target_x = _column.x;
				_state.target_y = lerp(_target_y, max(_target_y, display_get_gui_height() + 64), 1 - _group.alpha);
				_state.target_alpha = _group.alpha;
				_state.target_scale = _column.scale;
				_state.readability = _readability;
				_state.text_scale = _scale;
				_state.cue_scale = _cue_scale;
				_state.icon_step = _icon_step;
				_state.group = _group;
				_state.text = l10n_text(_labels[_column.action_index]);
				_state.show_cue = scr_control_prompt_show_cue(_group, _legend_players);
			}
		}
	}

	if (_legend_width > 0)
	{
		var _legend_identity = "";
		for (var _n = 0; _n < array_length(_legend_players); _n++) _legend_identity += ":" + string(_legend_players[_n]);
		var _legend_state = undefined;
		for (var _i = 0; _i < array_length(grouped_control_legend_states); _i++)
		{
			if (grouped_control_legend_states[_i].identity == _legend_identity) { _legend_state = grouped_control_legend_states[_i]; break; }
		}
		if (is_undefined(_legend_state))
		{
			_legend_state = { identity: _legend_identity, x: _left, y: display_get_gui_height() + 64, alpha: 0 };
			array_push(grouped_control_legend_states, _legend_state);
		}
		_legend_state.wanted = true;
		_legend_state.target_x = _left;
		_legend_state.target_y = lerp(_legend_y, max(_legend_y, display_get_gui_height() + 64), 1 - _legend_alpha);
		_legend_state.target_alpha = _legend_alpha;
		_legend_state.scale = _cue_scale * min(1, _available_width / _legend_width);
		_legend_state.players = _legend_players;
		_legend_state.alphas = _legend_alphas;
	}

	for (var _i = array_length(grouped_control_legend_states) - 1; _i >= 0; _i--)
	{
		var _state = grouped_control_legend_states[_i];
		if (!_state.wanted) { _state.target_alpha = 0; _state.target_y = display_get_gui_height() + 64; }
		_state.x = lerp(_state.x, _state.target_x, _motion);
		_state.y = lerp(_state.y, _state.target_y, _motion);
		_state.alpha = lerp(_state.alpha, _state.target_alpha, _motion);
		if (!_state.wanted && _state.alpha < 0.01) { array_delete(grouped_control_legend_states, _i, 1); continue; }
		if (_state.alpha <= 0.001) continue;
		_controls_top = min(_controls_top, _state.y);
		var _legend_x = _state.x;
		scr_draw_text_outlined(_legend_x, _state.y, "P:", _state.scale, c_black, c_white, _state.alpha);
		_legend_x += string_width("P: ") * _state.scale;
		for (var _n = 0; _n < array_length(_state.players); _n++)
		{
			if (_n > 0) _legend_x += string_width(" ") * _state.scale;
			var _number = string(_state.players[_n]);
			scr_draw_text_outlined(_legend_x, _state.y, _number, _state.scale, c_black,
				global.player_color[_state.players[_n]], min(_state.alpha, _state.alphas[_n]));
			_legend_x += string_width(_number) * _state.scale;
		}
	}
	/* Finish fading the previous page before the next page enters the same space. */
	var _page_transition_wait = false;
	if (_paged)
	{
		for (var _i = 0; _i < array_length(grouped_control_prompt_states); _i++)
		{
			var _old_state = grouped_control_prompt_states[_i];
			if (!_old_state.wanted && _old_state.alpha >= 0.01) { _page_transition_wait = true; break; }
		}
	}
	for (var _i = array_length(grouped_control_prompt_states) - 1; _i >= 0; _i--)
	{
		var _state = grouped_control_prompt_states[_i];
		if (!_state.wanted) { _state.target_alpha = 0; _state.target_y = display_get_gui_height() + 64; }
		else if (_page_transition_wait) { _state.target_alpha = 0; _state.target_y = display_get_gui_height() + 64; }
		_state.x = lerp(_state.x, _state.target_x, _motion);
		_state.y = lerp(_state.y, _state.target_y, _motion);
		_state.alpha = lerp(_state.alpha, _state.target_alpha, _motion);
		_state.scale = lerp(_state.scale, _state.target_scale, _motion);
		if (!_state.wanted && _state.alpha < 0.01) { array_delete(grouped_control_prompt_states, _i, 1); continue; }
		if (_state.alpha <= 0.001) continue;
		_controls_top = min(_controls_top, _state.y);
		var _group = _state.group;
		if (_group.kind == inp.gp)
			scr_draw_gamepad_buttons(_group.key, _state.x, _state.y, 0.5 * _state.readability * _state.scale, c_white, _state.alpha, 1, 1, _group.players[0], _group.sprite);
		else
			draw_sprite_ext(spr_keyboard_keys, _group.key, _state.x, _state.y, 0.5 * _state.readability * _state.scale, 0.5 * _state.readability * _state.scale, 0, c_white, _state.alpha);
		var _text_scale = _state.text_scale * _state.scale;
		var _small_scale = _state.cue_scale * _state.scale;
		var _text_x = _state.x + _state.icon_step * _state.scale;
		scr_draw_control_prompt_text(_text_x, _state.y, _state.text, _text_scale, _group.players, _state.alpha);
		if (_state.show_cue)
		{
			var _cue_x = _text_x + string_width(_state.text) * _text_scale + 4 * _state.scale;
			scr_draw_text_outlined(_cue_x, _state.y, "P", _small_scale, c_black, c_white, _state.alpha);
			_cue_x += string_width("P") * _small_scale;
			for (var _n = 0; _n < array_length(_group.players); _n++)
			{
				if (_n > 0) _cue_x += string_width(" ") * _small_scale;
				var _number = string(_group.players[_n]);
				scr_draw_text_outlined(_cue_x, _state.y, _number, _small_scale, c_black,
					global.player_color[_group.players[_n]], min(_state.alpha, _group.alphas[_n]));
				_cue_x += string_width(_number) * _small_scale;
			}
		}
	}
	return _controls_top;
}
