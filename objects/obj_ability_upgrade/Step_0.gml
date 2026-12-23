visible = global.play_edited_level && instance_exists(obj_camera);
if (!visible) exit;
/* Possession is shared and independent of each player's enabled preference. */
if (scr_ability_discovered(ability))
{
	instance_destroy();
	exit;
}
if (global.pause || global.goal_active) exit;
if (bounce_up)
{
	gravity = 0.35;
	if (vspeed >= 0 && place_meeting(x,y+max(1,vspeed),obj_wall))
	{
		vspeed = 0;
		gravity = 0;
		bounce_up = false;
	}
}
var collector = collision_rectangle(x-18,y-18,x+18,y+18,obj_player,false,true);
if (instance_exists(collector) && !collector.die)
{
	if (scr_ability_award(ability,collector.player)) scr_audio_play(snd_1up,volume_source.sound);
	instance_destroy();
}
