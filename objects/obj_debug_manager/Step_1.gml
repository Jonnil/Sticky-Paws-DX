scr_device_snapshot_update();
/// @description Route the local filtering action before gameplay, editor and menu input
/* Choose ports before menu, gameplay and remapping consume this frame. */
if (os_type == os_windows && (scr_device_native_enabled() || global.local_players_experiment || (variable_global_exists("local_player_manual_router_enabled") && global.local_player_manual_router_enabled)))
{
	scr_windows_route_experimental_slots();
}
else if (os_type == os_windows && global.max_players == 4) scr_windows_route_controller_slots();

var blocked = scr_is_network_request_modal_active();
var targets = [obj_title, obj_pause, obj_leveleditor];
for (var index = 0; index < array_length(targets); index++)
{
    if (!instance_exists(targets[index])) continue;
    var target = instance_find(targets[index], 0);
    if (variable_instance_exists(target, "input_key") && target.input_key) blocked = true;
    if (variable_instance_exists(target, "input_gamepad_button") && target.input_gamepad_button) blocked = true;
    if (variable_instance_exists(target, "no_players_are_inputting_names") && !target.no_players_are_inputting_names) blocked = true;
    /* Editor fields and object property dialogs have several separate owners */
    if (targets[index] == obj_leveleditor && (target.pause || instance_exists(obj_leveleditor_modify_object_menu))) blocked = true;
}
global.texture_filtering.update(blocked);
