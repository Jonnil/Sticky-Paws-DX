if (is_struct(pickup_model)) scr_pickup_model_free(pickup_model);
if (global.ability_notice_owner == id)
{
	global.ability_notice_active = false;
	global.ability_notice_owner = noone;
}
