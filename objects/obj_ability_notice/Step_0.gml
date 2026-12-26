if (room != rm_leveleditor || !global.play_edited_level || global.ability_notice < 0)
{
	instance_destroy();
	exit;
}
if (global.pause) exit;
ability_card_layout = scr_ability_notice_layout();
ability_notice_elapsed += 1 / game_get_speed(gamespeed_fps);
if (ability_notice_elapsed >= max(5,ability_card_layout.page_count*3+1)) scr_ability_notice_close();
