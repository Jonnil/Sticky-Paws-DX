function scr_menu_navigation_with_joystick_delay()
{
	var max_navigation_speed = 50;
	var stick_moving = false;
	var stick_nonzero = false;
	for (var player_number = 1; player_number <= global.max_players; player_number++)
	{
		var port = global.player_slot[player_number];
		if (port < 0 || !scr_device_is_connected(port)) continue;
		var horizontal = scr_device_axis_value(port, gp_axislh);
		var vertical = scr_device_axis_value(port, gp_axislv);
		if (abs(horizontal) > 0.3 || abs(vertical) > 0.3) stick_moving = true;
		if (horizontal != 0 || vertical != 0) stick_nonzero = true;
	}
	var first_port = global.player_slot[1];
	var first_right_vertical = 0;
	if (first_port >= 0 && scr_device_is_connected(first_port))
	{
		first_right_vertical = scr_device_axis_value(first_port, gp_axisrv);
	}

	#region /* Menu navigation with joystick or keyboard (This code must come after all menu navigation code) */
	if (stick_moving)
	|| (key_up)
	|| (key_down)
	|| (key_left)
	|| (key_right)
	|| (keyboard_check(ord("I")))
	|| (keyboard_check(ord("K")))
	|| (abs(first_right_vertical) > 0.3)
	{
		if (menu_delay >= 1 && menu_joystick_delay == 0)
		{
			menu_joystick_delay = global.menu_navigation_speed; /* Set this variable before speeding up the navigation speed */
			global.menu_navigation_speed -= 10; /* Make the menu navigation go faster the longer you hold down a direction */
		}
	}
	#endregion /* Menu navigation with joystick or keyboard (This code must come after all menu navigation code) END */

	if (menu_joystick_delay > 0)
	{
		menu_joystick_delay--;
	}
	global.menu_navigation_speed = clamp(global.menu_navigation_speed, 10, max_navigation_speed);

	#region /* Reset back to 0 */
	if (!stick_nonzero)
	&& (!key_up)
	&& (!key_down)
	&& (!key_left)
	&& (!key_right)
	&& (!keyboard_check(ord("I")))
	&& (!keyboard_check(ord("K")))
	&& (first_right_vertical == 0)
	{
		global.menu_navigation_speed = max_navigation_speed;
		menu_joystick_delay = 0;
	}
	#endregion /* Reset back to 0 END */

}
