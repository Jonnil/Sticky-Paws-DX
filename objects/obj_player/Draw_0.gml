if (image_alpha <= 0) exit; /* Exit early if image alpha is zero or less */

/* Define commonly used variables */
var draw_alpha = image_alpha * collision_mask_alpha;
var draw_blend = image_blend;
var draw_x = xx;
var draw_y = yy;
var view_x = camera_get_view_x(view_get_camera(view_current));
var view_width = camera_get_view_width(view_get_camera(view_current));
var view_y = camera_get_view_y(view_get_camera(view_current));
var view_height = camera_get_view_height(view_get_camera(view_current));
var view_bottom_y = view_y + view_height;
var draw_arrow_outside_view_y = view_y + 32;
var heart_alpha = image_alpha * 0.3;
var capture_mode_hides_ui = scr_capture_mode_is_active();

#region /* Draw things underneath the player */

#region /* Heart above head */
if (have_heart_balloon)
{
	draw_set_alpha(image_alpha);
	draw_line_width_color(xx, yy, xx_heart, yy_heart, 6, c_black, c_black);
	draw_line_width_color(xx, yy, xx_heart, yy_heart, 3, c_white, c_white);
	
	if (taken_damage % 2 == 0)
	{
		heart_alpha = image_alpha;
	}
	
	draw_set_alpha(heart_alpha);
	draw_sprite_ext(spr_heart, 0, xx_heart, yy_heart, 1, 1, point_direction(xx_heart, yy_heart, xx, yy) + 90, c_white, heart_alpha);
	draw_set_alpha(1); /* Make sure to reset "draw set alpha" to 1 after using it */
}
#endregion /* Heart above head END */

#region /* Draw holding items in hands underneath the player sprite */
if (hold_item_in_hands = "enemy_bowlingball")
{
	draw_sprite_ext(global.resource_pack_sprite_bowlingball, 0, xx + hold_item_in_hands_x, yy, draw_xscale * 1 * sign(image_xscale), draw_yscale * 1, 0, c_white, draw_alpha);
	draw_sprite_ext(global.resource_pack_sprite_bowlingball_shine, 0, xx + hold_item_in_hands_x, yy, draw_xscale * 1, draw_yscale * 1, 0, c_white, draw_alpha);
	draw_sprite_ext(global.resource_pack_sprite_enemy_bowlingball_stomped, 0, xx + hold_item_in_hands_x, yy, draw_xscale * 1 * sign(image_xscale), draw_yscale * 1, 0, c_white, draw_alpha);
}
#endregion /* Draw holding items in hands underneath the player sprite END */

#region /* Off-screen player indicator */
/* Prefer a horizontal edge when the player is beyond two edges at once. */
var outside_view_side = 0;
if (x < view_x) outside_view_side = 1;
else if (x > view_x + view_width) outside_view_side = 2;
else if (y < view_y) outside_view_side = 3;
else if (y > view_bottom_y && y < room_height) outside_view_side = 4;
if (outside_view_side != 0)
{
	draw_arrow_outside_view_side = outside_view_side;
	draw_arrow_outside_view_alpha = lerp(draw_arrow_outside_view_alpha, 1, 0.3);
}
else
{
	draw_arrow_outside_view_alpha = lerp(draw_arrow_outside_view_alpha, 0, 0.3);
}

/* Each seat has its own row so nearby players do not cover one another. */
if (!capture_mode_hides_ui && draw_arrow_outside_view_alpha > 0.01
&& (draw_arrow_outside_view_side == 1 || draw_arrow_outside_view_side == 2))
{
	var indicator_top_inset = min(24, view_height * 0.1);
	var indicator_bottom_inset = min(64, view_height * 0.24); /* Leave room for the bottom HUD. */
	var indicator_row_height = max(1, (view_height - indicator_top_inset - indicator_bottom_inset) / max(1, global.max_players));
	var indicator_radius = min(14, indicator_row_height * 0.42);
	var indicator_y = view_y + indicator_top_inset + indicator_row_height * (player - 0.5);
	var indicator_left = draw_arrow_outside_view_side == 1;
	var indicator_x = indicator_left ? view_x + 16 + indicator_radius : view_x + view_width - 16 - indicator_radius;
	var indicator_edge_x = indicator_left ? view_x + 2 : view_x + view_width - 2;
	var indicator_arrow_x = indicator_left ? indicator_x - indicator_radius : indicator_x + indicator_radius;
	draw_set_alpha(draw_arrow_outside_view_alpha);
	draw_set_color(c_black);
	draw_arrow(indicator_arrow_x, indicator_y, indicator_edge_x, indicator_y, 14);
	draw_set_color(c_white);
	draw_arrow(indicator_arrow_x, indicator_y, indicator_edge_x, indicator_y, 8);
	draw_circle_color(indicator_x, indicator_y, indicator_radius, c_black, c_black, false);
	draw_circle_color(indicator_x, indicator_y, indicator_radius, global.player_color[player], global.player_color[player], true);
	var indicator_previous_halign = draw_get_halign();
	var indicator_previous_valign = draw_get_valign();
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	var indicator_text = "P" + string(player);
	var indicator_text_scale = min(global.default_text_size * 0.75, (indicator_radius * 1.6) / max(1, string_height(indicator_text)), (indicator_radius * 1.6) / max(1, string_width(indicator_text)));
	draw_set_alpha(1);
	scr_draw_text_outlined(indicator_x, indicator_y, indicator_text, indicator_text_scale, c_black, global.player_color[player], draw_arrow_outside_view_alpha);
	draw_set_halign(indicator_previous_halign);
	draw_set_valign(indicator_previous_valign);
	draw_set_color(c_white);
}
#endregion /* Off-screen player indicator END */

#region /* Vertical indicator positions */
var draw_arrow_outside_view_x = x;
var draw_arrow_vertical_scale = 1;
var vertical_indicator_row_width = max(1, (view_width - 32) / max(1, global.max_players));
if (global.playergame >= 2 && (draw_arrow_outside_view_side == 3 || draw_arrow_outside_view_side == 4))
{
	/* Give every seat a stable position when several players leave at the same edge. */
	draw_arrow_vertical_scale = min(1, vertical_indicator_row_width / 50);
	draw_arrow_outside_view_x = view_x + 16 + vertical_indicator_row_width * (player - 0.5);
}
#endregion /* Vertical indicator positions END */

#region /* Draw arrow when player is outside top view */
if (!capture_mode_hides_ui
&& draw_arrow_outside_view_alpha > 0.01)
&& draw_arrow_outside_view_side == 3
{
	draw_arrow_outside_view_y = view_y + 32 * draw_arrow_vertical_scale;
	draw_set_alpha(draw_arrow_outside_view_alpha);
	draw_set_color(c_black);
	draw_arrow(draw_arrow_outside_view_x, view_y + 16 * draw_arrow_vertical_scale, draw_arrow_outside_view_x, view_y - 2, 30 * draw_arrow_vertical_scale);
	draw_set_color(c_white);
	draw_arrow(draw_arrow_outside_view_x, view_y + 16 * draw_arrow_vertical_scale, draw_arrow_outside_view_x, view_y, 20 * draw_arrow_vertical_scale);
	draw_circle_color(draw_arrow_outside_view_x, draw_arrow_outside_view_y, 24 * draw_arrow_vertical_scale, c_black, c_black, true);
	draw_circle_color(draw_arrow_outside_view_x, draw_arrow_outside_view_y, 22 * draw_arrow_vertical_scale, c_white, c_white, true);
	draw_set_alpha(1);
}
#endregion /* Draw arrow when player is outside top view END */

#region /* Draw arrow when player is outside bottom view */
if (!capture_mode_hides_ui
&& draw_arrow_outside_view_alpha > 0.01)
&& draw_arrow_outside_view_side == 4
{
	draw_arrow_outside_view_y = view_bottom_y - 32 * draw_arrow_vertical_scale;
	draw_set_alpha(draw_arrow_outside_view_alpha);
	draw_set_color(c_black);
	draw_arrow(draw_arrow_outside_view_x, view_bottom_y - 16 * draw_arrow_vertical_scale, draw_arrow_outside_view_x, view_bottom_y + 2, 30 * draw_arrow_vertical_scale);
	draw_set_color(c_white);
	draw_arrow(draw_arrow_outside_view_x, view_bottom_y - 16 * draw_arrow_vertical_scale, draw_arrow_outside_view_x, view_bottom_y, 20 * draw_arrow_vertical_scale);
	draw_circle_color(draw_arrow_outside_view_x, draw_arrow_outside_view_y, 24 * draw_arrow_vertical_scale, c_black, c_black, true);
	draw_circle_color(draw_arrow_outside_view_x, draw_arrow_outside_view_y, 22 * draw_arrow_vertical_scale, c_white, c_white, true);
	draw_set_alpha(1);
}
#endregion /* Draw arrow when player is outside bottom view END */

#endregion /* Draw things underneath the player END */

#region /* Draw Self */

#region /* Draw intro animation sprites (cutscene) if intro is playing */
if (intro_animation != ""
&& intro_animation_sprite > 0)
{
	sprite_index = intro_animation_sprite;
}
#endregion /* Draw intro animation sprites (cutscene) if intro is playing END */

#region /* Make it obvious if you take damage */
if (taken_damage == 199
&& !die
&& hp >= 1)
{
	scr_audio_play(snd_lose, volume_source.sound); /* Play a sound effect when you get hit */
	scr_audio_play(voice_damage, volume_source.voice); /* Play a voice effect when you get hit */
}
if (taken_damage >= taken_damage_freezetime)
{
	dive = false;
	gravity = 0;
	hspeed = 0;
	vspeed = 0;
	speed = 0;

	scr_select_first_valid_sprite(sprite_die, sprite_idle, sprite_walk);

	if (image_index > image_number - 1)
	{
		image_speed = 0;
	}
	else
	{
		image_speed = 0.5;
	}
}
#endregion /* Make it obvious if you take damage END */

#region /* Red blink timer */
red_blink_timer++;
if (red_blink_timer > 30)
{
	red_blink_timer = 0;
}
if (midair_jumps_left == 0 && number_of_jumps > 1)
{
	double_jump_depleted_blink++;
	if (double_jump_depleted_blink > 20)
	{
		double_jump_depleted_blink = 0;
	}
}
else
{
	double_jump_depleted_blink = 0;
}
#endregion /* Red blink timer END */

#region /* Blink red when only having 1 HP left and no heart balloon */
draw_x = xx;
draw_y = yy;
draw_blend = image_blend;
draw_alpha = 0.5;

if (red_blink_timer > 25)
&& (!have_heart_balloon)
&& (hp <= 1)
&& (max_hp >= 2)
&& (invincible_timer == 0)
{
	draw_x = xx + random_range(- 8, + 8);
	draw_y = yy + random_range(- 8, + 8);
	draw_blend = c_red;
	draw_alpha = image_alpha * collision_mask_alpha;
}
else
if (taken_damage%2 == 0)
{
	draw_x = xx;
	draw_y = yy;
	draw_blend = image_blend;
	draw_alpha = image_alpha * collision_mask_alpha;
}
#endregion /* Blink red when only having 1 HP left and no heart balloon END */

#region /* Invincible */
if (invincible_timer >= 2)
{
	invincible_blinking++;
	
	if (invincible_blinking > 21)
	{
		invincible_blinking = 0;
	}
	
	if (invincible_blinking%20 == 0)
	{
		draw_x = xx;
		draw_y = yy;
		draw_blend = c_black;
		draw_alpha = image_alpha * collision_mask_alpha;
	}
	else
	{
		if (invincible_timer > 80)
		{
			invincible_blend = make_color_hsv((current_time * 0.1) mod 255, 127, 255);
		}
		else
		{
			invincible_blend = image_blend;
		}
		
		draw_x = xx;
		draw_y = yy;
		draw_blend = invincible_blend;
		draw_alpha = image_alpha * collision_mask_alpha;
	}
}
if (invincible_timer >= 1)
{
	if (floor(random(10)) == 0)
	{
		effect_create_depth(depth - 1, 
			ef_star,
			x + random_range(- 50, + 50),
			y + random_range(- 50, + 50),
			0,
			saturated_player_color
		);
	}
}
#endregion /* Invincible END */

if (sprite_exists(sprite_index))
{
	if (!capture_mode_hides_ui
	&& draw_arrow_outside_view_alpha > 0
	&& (draw_arrow_outside_view_side == 3 || draw_arrow_outside_view_side == 4))
	{
		draw_sprite_ext(sprite_index, image_index, draw_arrow_outside_view_x, draw_arrow_outside_view_y, draw_xscale * default_xscale * 0.5 * draw_arrow_vertical_scale * sign(image_xscale), draw_yscale * default_yscale * 0.5 * draw_arrow_vertical_scale, angle, draw_blend, draw_arrow_outside_view_alpha);
		if (global.playergame >= 2)
		{
			var vertical_previous_halign = draw_get_halign();
			var vertical_previous_valign = draw_get_valign();
			draw_set_halign(fa_center);
			draw_set_valign(fa_middle);
			var vertical_text = "P" + string(player);
			var vertical_text_scale = min(global.default_text_size * 0.75 * draw_arrow_vertical_scale, vertical_indicator_row_width * 0.8 / max(1, string_width(vertical_text)));
			var vertical_label_y = draw_arrow_outside_view_y + (draw_arrow_outside_view_side == 3 ? 32 : -32) * draw_arrow_vertical_scale;
			scr_draw_text_outlined(draw_arrow_outside_view_x, vertical_label_y, vertical_text, vertical_text_scale, c_black, global.player_color[player], draw_arrow_outside_view_alpha);
			draw_set_halign(vertical_previous_halign);
			draw_set_valign(vertical_previous_valign);
		}
	}
	/* Actually draw player sprite with correct attributes */
	draw_sprite_ext(sprite_index, image_index, draw_x, draw_y, draw_xscale * default_xscale * sign(image_xscale), draw_yscale * default_yscale, angle, draw_blend, draw_alpha);
}
#endregion /* Draw Self END */

#region /* Draw things on top of the player */

#region /* Draw Collision Mask */
if (global.show_collision_mask
&& !capture_mode_hides_ui)
{
	if (crouch && sprite_mask_crouch > 0)
	{
		draw_sprite_ext(sprite_mask_crouch, 0, x, y, image_xscale, 1, 0, c_white, 0.9);
	}
	else
	if (sprite_mask > 0)
	{
		draw_sprite_ext(sprite_mask, 0, x, y, image_xscale, 1, 0, c_white, 0.9);
	}
	draw_rectangle_color(x - 2, y, x + 2, y, c_red, c_red, c_red, c_red, false);
	draw_rectangle_color(x, y - 2, x, y + 2, c_red, c_red, c_red, c_red, false);
	collision_mask_alpha = lerp(collision_mask_alpha, 0.5, 0.01);

	draw_set_halign(fa_center);
	draw_set_valign(fa_bottom);
	scr_draw_text_outlined(x, bbox_top - 32,
	l10n_text("X Offset") + ": " + string(sprite_xoffset) + "\n" +
	l10n_text("Y Offset") + ": " + string(sprite_yoffset) + "\n",
	global.default_text_size * 0.5, c_black, c_white, 1);
}
else
{
	collision_mask_alpha = lerp(collision_mask_alpha, 1, 0.01);
}
#endregion /* Draw Collision Mask END */

#region /* Turnaround Effect */
if (effect_turnaround_subimg < 10)
{
	if (!climb && !horizontal_rope_climb)
	{
		draw_sprite_ext(spr_effect_turnaround, effect_turnaround_subimg, xx, yy, image_xscale, 1, angle, c_white, 0.5);
	}
	effect_turnaround_subimg++;
}
#endregion /* Turnaround Effect END */

#region /* Running Sparks Effect */
if (effect_speedspark_subimg < 4 && hold_item_in_hands == "")
{
	if (on_ground && !climb && !horizontal_rope_climb)
	{
		draw_sprite_ext(spr_speedspark, effect_speedspark_subimg, xx, bbox_bottom, image_xscale, 1, 0, c_white, 0.5);
	}
	effect_speedspark_subimg += 0.5;
}
#endregion /* Running Sparks Effect END */

#region /* Don't make it look like the player is teleporting when the player teleports */
if (smooth_teleport < 1)
{
	xx = lerp(xx, x, smooth_teleport);
	yy = lerp(yy, y, smooth_teleport);
	smooth_teleport += 0.1;
}
else
if (stomp_spin || spring)
{
	xx = lerp(xx, x, 0.4);
	yy = lerp(yy, y, 0.4);
}
else
{
	xx = lerp(xx, x, 1);
	yy = lerp(yy, y, 1);
}
#endregion /* Don't make it look like the player is teleporting when the player teleports END */

#region /* Homing Attack */
if (allow_homing_attack)
{

	#region /* Homing Enemy */
	if (!on_ground)
	&& (!stick_to_wall)
	&& (!climb)
	&& (!horizontal_rope_climb)
	&& (instance_exists(obj_enemy))
	&& (!collision_line(x, y, instance_nearest(x, y, obj_enemy).x, instance_nearest(x, y, obj_enemy).y, obj_wall, false, true))
	&& (!collision_line(x + 1, y + 1, instance_nearest(x, y, obj_enemy).x + 1, instance_nearest(x, y, obj_enemy).y + 1, obj_wall, false, true))
	&& (distance_to_object(obj_enemy) < homing_attack_distance)
	&& (instance_nearest(x, y, obj_enemy).bbox_bottom > y)
	&& (!instance_nearest(x, y, obj_enemy).die)
	{
		aim_index++;
		if (!capture_mode_hides_ui)
		{
			draw_sprite_ext(spr_aim, aim_index, instance_nearest(x, y, obj_enemy).x, instance_nearest(x, y, obj_enemy).y, 1, 1, 0, c_white, 1);
		}
	}
	#endregion /* Homing Enemy END */

	else

	#region /* Homing Spring */
	if (!on_ground)
	&& (!stick_to_wall)
	&& (!climb)
	&& (!horizontal_rope_climb)
	&& (instance_exists(obj_spring))
	&& (!collision_line(x, y, instance_nearest(x, y, obj_spring).x, instance_nearest(x, y, obj_spring).y, obj_wall, false, true))
	&& (!collision_line(x + 1, y + 1, instance_nearest(x, y, obj_spring).x + 1, instance_nearest(x, y, obj_spring).y + 1, obj_wall, false, true))
	&& (distance_to_object(obj_spring) < homing_attack_distance)
	&& (instance_nearest(x, y, obj_spring).bbox_bottom > y)
	{
		aim_index++;
		if (!capture_mode_hides_ui)
		{
			draw_sprite_ext(spr_aim, aim_index, instance_nearest(x, y, obj_spring).x, instance_nearest(x, y, obj_spring).y, 1, 1, 0, c_white, 1);
		}
	}
	#endregion /* Homing Spring END */

	else
	{
		aim_index = 0;
	}
}
#endregion /* Homing Attack END */

#region /* Display Player Number and Name */
if (global.playergame >= 2
&& global.player_labels_mode != 2
&& !capture_mode_hides_ui)
{
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	
	var player_name_text = string(global.player_name[player]);
	
	if (global.player_labels_mode == 1 || global.player_name[player] == "")
	{
		player_name_text = "P" + string(player);
	}
	
	scr_draw_text_outlined(x, y - 64, string(player_name_text), global.default_text_size, c_black, global.player_color[player], 1);
}
#endregion /* Display Player Number and Name END */

#region /* If player has more hp, show that */
if (global.assist_enable
&& !capture_mode_hides_ui)
&& (hp > 0
&& !global.assist_above_1_hp
|| hp > 0)
{
	if (max_hp == 2
	&& sprite_panting == noone) /* If there is only max 2 hp and there is no panting sprite, display HP */
	|| (max_hp >= 3) /* If there is more than max 3 hp, always display HP */
	{
		draw_set_halign(fa_center);
		draw_set_valign(fa_middle);
		scr_draw_text_outlined(x, bbox_top - 32, "HP: " + string(hp) + "/" + string(max_hp), global.default_text_size, c_white, c_black, 1);
	}
}
#endregion /* If player has more hp, show that END */

#region /* If player enters goal, and have managed to not get defeated once, show achievement above players head so that it's noticable */
if (!capture_mode_hides_ui
&& global.player_has_entered_goal
&& global.lives_until_assist == 0)
{
	var zero_defeats_sprite = spr_icon_zero_defeats;
	var zero_defeats_text = l10n_text("Zero Defeats");
	var zero_defeats_x = xx - 64;
	
	if (global.zero_hits)
	{
		zero_defeats_sprite = spr_icon_zero_hits;
		zero_defeats_text = l10n_text("Zero Hits");
	}
	
	draw_sprite_ext(zero_defeats_sprite, 0, zero_defeats_x, bbox_top - 64, 1, 1, 0, c_white, 1);
	draw_set_halign(fa_left);
	draw_set_valign(fa_middle);
	scr_draw_text_outlined(zero_defeats_x + 20, bbox_top - 64, zero_defeats_text, global.default_text_size, c_black, c_white, 1);
}
#endregion /* If player enters goal, and have managed to not get defeated once, show achievement above players head so that it's noticable END */

#endregion /* Draw things on top of the player END */
