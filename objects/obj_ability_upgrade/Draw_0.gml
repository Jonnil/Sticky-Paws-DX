/* Another pickup may have awarded the shared ability earlier this frame. */
if (!visible || !global.play_edited_level || !instance_exists(obj_camera)
|| scr_ability_discovered(ability)) exit;
scr_draw_pickup_model(x,y,image_xscale,image_yscale);
