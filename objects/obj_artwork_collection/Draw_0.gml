draw_sprite_ext(spr_artwork_collection, image_index, x, yy, 1, 1, 0, c_white, image_alpha);
if (instance_exists(obj_player))
&& (point_distance(x, y, obj_player.x, obj_player.y) < 64)
&& (instance_nearest(x, y, obj_player).vspeed == 0)
&& (instance_nearest(x, y, obj_player).can_move)
&& (instance_nearest(x, y, obj_player).intro_animation == "")
&& (!can_navigate)
{
	what_player_navigate = clamp(instance_nearest(x, y, obj_player).player, 1, global.max_players);

	#region /* Draw Enter Gallery Key */
	var enter_binding = scr_control_prompt_binding(what_player_navigate, action.up);
	if (!is_undefined(enter_binding)) scr_ability_draw_binding(enter_binding, what_player_navigate, x, y - 64, 0.5, 1);
	#endregion /* Draw Enter Gallery Key END */

}
