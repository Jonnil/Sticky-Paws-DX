/* Preserve an authored start unless it overlaps an earlier player. */
function scr_player_join_spawn_is_crowded()
{
	mask_index = sprite_exists(sprite_mask) ? sprite_mask : spr_player_stand;
	for (var _index = 0; _index < instance_number(obj_player); _index++)
	{
		var _other = instance_find(obj_player, _index);
		if (_other == id || _other.player >= player) continue;
		/* Leave the same visible spacing used by the placement search. Earlier
		   players may not have their character masks yet. */
		if ((abs(_other.x - x) < 64 && abs(_other.y - y) < 96) || place_meeting(x, y, _other)) return true;
	}
	return false;
}

/* Ability upgrades use a fixed collection rectangle rather than their sprite mask. */
function scr_player_join_spawn_near_pickup()
{
	for (var _index = 0; _index < instance_number(obj_ability_upgrade); _index++)
	{
		var _pickup = instance_find(obj_ability_upgrade, _index);
		if (_pickup.x + 18 >= bbox_left && _pickup.x - 18 <= bbox_right
		&& _pickup.y + 18 >= bbox_top && _pickup.y - 18 <= bbox_bottom) return true;
	}
	return place_meeting(x, y, obj_basic_collectible) || place_meeting(x, y, obj_big_collectible)
		|| place_meeting(x, y, obj_key_fragment) || place_meeting(x, y, obj_extra_life_pickup)
		|| place_meeting(x, y, obj_hp_pickup);
}

/* Check the entire collision mask along the path, including thin walls. */
function scr_player_join_spawn_path_clear(_from_x, _from_y, _to_x, _to_y)
{
	var _steps = ceil(max(abs(_to_x - _from_x), abs(_to_y - _from_y)));
	for (var _step = 0; _step <= _steps; _step++)
	{
		var _fraction = _steps > 0 ? _step / _steps : 0;
		if (place_meeting(_from_x + (_to_x - _from_x) * _fraction, _from_y + (_to_y - _from_y) * _fraction, obj_wall)) return false;
	}
	return true;
}

/// @function scr_player_find_join_spawn()
/* Move a newly added player only when a nearby supported position is clear. */
function scr_player_find_join_spawn()
{
	var _start_x = x;
	var _start_y = y;
	var _right = room_width;
	var _bottom = room_height;
	if (instance_exists(obj_level_width) && obj_level_width.x > 0) _right = min(_right, obj_level_width.x);
	if (instance_exists(obj_level_height) && obj_level_height.y > 0) _bottom = min(_bottom, obj_level_height.y);
	mask_index = sprite_exists(sprite_mask) ? sprite_mask : spr_player_stand;

	/* Prefer the same height before searching uneven floors up to 64 pixels away. */
	for (var _height = 0; _height <= 64; _height++)
	{
		for (var _vertical = -1; _vertical <= 1; _vertical += 2)
		{
			if (_height == 0 && _vertical == 1) continue;
			for (var _ring = 2; _ring <= 32; _ring++)
			{
				for (var _side = -1; _side <= 1; _side += 2)
				{
					x = _start_x + _ring * 16 * _side;
					y = _start_y + _height * _vertical;
					if (bbox_left < 0 || bbox_top < 0 || bbox_right >= _right || bbox_bottom >= _bottom) continue;
					/* Reject empty air before checking hazards and other players. */
					if (!place_meeting(x, y + 1, obj_wall) && !place_meeting(x, y + 1, obj_semisolid_platform)) continue;
					if (place_meeting(x, y, obj_wall) || place_meeting(x, y, obj_lava) || place_meeting(x, y, obj_enemy)) continue;
					if (place_meeting(x, y + 1, obj_spikes) || place_meeting(x, y + 1, obj_spikes_emerge) || place_meeting(x, y + 1, obj_lava)) continue;
					if (collision_line(_start_x, _start_y, x, y, obj_wall, false, true) != noone) continue;
					if (scr_player_join_spawn_near_pickup()) continue;

					var _occupied = false;
					for (var _index = 0; _index < instance_number(obj_player); _index++)
					{
						var _other = instance_find(obj_player, _index);
						if (_other == id) continue;
						/* Other newly created characters may not have their masks yet. */
						if ((abs(_other.x - x) < max(64, bbox_right - bbox_left + 32)
						&& abs(_other.y - y) < max(96, bbox_bottom - bbox_top + 32))
						|| place_meeting(x, y, _other))
						{
							_occupied = true;
							break;
						}
					}
					if (!_occupied && scr_player_join_spawn_path_clear(_start_x, _start_y, x, y)) return true;
				}
			}
		}
	}

	/* A cramped, airborne or hazardous start may have no suitable nearby floor. */
	x = _start_x;
	y = _start_y;
	show_debug_message("[Multiplayer] No clear supported join position for player " + string(player) + "; keeping the original start.");
	return false;
}
