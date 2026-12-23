ability = ABILITY.double_jump;
/* Runtime state is loaded by the camera, never by the editor preview. */
visible = global.play_edited_level && instance_exists(obj_camera);
if (visible && scr_ability_discovered(ability))
{
	instance_destroy();
	exit;
}
sprite_index = scr_ability_icon_sprite();
image_xscale = 1;
image_yscale = 1;
bounce_up = false;
