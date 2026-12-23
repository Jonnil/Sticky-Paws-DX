var camera_y = camera_get_view_y(view_get_camera(view_current));
var fast_fall = (sprite_index == spr_instant_falling_block_solid)
	|| (sprite_index == spr_instant_falling_block_long_solid)
	|| (sprite_index == spr_stone_falling_block_solid)
	|| (sprite_index == spr_stone_falling_block_long_solid);
var fall_max = 60;
if (fast_fall) fall_max = 30;

if (y > camera_y + camera_get_view_height(view_get_camera(view_current)) && fall >= fall_max)
{
	if ((sprite_index == spr_wood_falling_block_solid)
	|| (sprite_index == spr_wood_falling_block_long_solid)
	|| (sprite_index == spr_stone_falling_block_solid)
	|| (sprite_index == spr_stone_falling_block_long_solid))
	{
		instance_destroy();
		exit;
	}
	x = xstart;
	y = camera_y - 32;
	respawn_timer = 60 * 3; /* 3 seconds before falling block respawns */
	gravity = 0;
	hspeed = 0;
	vspeed = 0;
	image_alpha = 0;
	fall = false;
}
