function scr_get_option_description_payload()
{
	var description = string_trim(string(global.option_description));
	while (string_pos("\n\n\n", description) > 0)
		description = string_replace_all(description, "\n\n\n", "\n\n");
	var text_fill = c_white;
	var option_default = "";

	if (global.option_default == 1)
	{
		option_default = l10n_text("On by default");
		text_fill = c_lime;
	}
	else
	if (global.option_default == 0)
	{
		option_default = l10n_text("Off by default");
	}

	var option_description_text = "";

	if (description != "" && global.option_default == -2)
	{
		option_description_text = l10n_text("Default") + ": " + description;
	}
	else
	if (description != "" && option_default != "")
	{
		option_description_text = description + " - " + string(option_default);
	}
	else
	if (description != "")
	{
		option_description_text = description;
	}
	else
	{
		option_description_text = string(option_default);
	}

	var has_reset_hint = variable_instance_exists(self, "setting_reset_hint_frame")
		&& setting_reset_hint_frame == setting_reset_frame && setting_reset_hint_menu == menu;
	return {
		text : option_description_text,
		text_fill : text_fill,
		reset_hint : has_reset_hint
	};
}

function scr_get_wrapped_text_metrics(text, max_width, line_sep, scale = 1)
{
	var resolved_text = string(text);
	var wrapped_lines = [];
	var paragraph_list = string_split(resolved_text, "\n");

	if (max_width <= 0)
	{
		max_width = 1;
	}

	for (var paragraph_index = 0; paragraph_index < array_length(paragraph_list); paragraph_index++)
	{
		var paragraph_text = string_trim(string(paragraph_list[paragraph_index]));

		if (paragraph_text == "")
		{
			array_push(wrapped_lines, "");
			continue;
		}

		var word_list = string_split(paragraph_text, " ");
		var current_line = "";

		for (var word_index = 0; word_index < array_length(word_list); word_index++)
		{
			var next_word = string_trim(string(word_list[word_index]));

			if (next_word == "")
			{
				continue;
			}

			/* Wrap a long unbroken token instead of silently exceeding the panel. */
			if (string_width(next_word) * scale > max_width)
			{
				if (current_line != "") array_push(wrapped_lines, current_line);
				current_line = "";
				for (var character_index = 1; character_index <= string_length(next_word); character_index++)
				{
					var character = string_char_at(next_word, character_index);
					if (current_line != "" && string_width(current_line + character) * scale > max_width)
					{
						array_push(wrapped_lines, current_line);
						current_line = "";
					}
					current_line += character;
				}
				continue;
			}

			var candidate_line = (current_line == "")
				? next_word
				: current_line + " " + next_word;

			if (current_line != ""
			&& (string_width(candidate_line) * scale > max_width))
			{
				array_push(wrapped_lines, current_line);
				current_line = next_word;
			}
			else
			{
				current_line = candidate_line;
			}
		}

		if (current_line != "")
		{
			array_push(wrapped_lines, current_line);
		}
	}

	if (array_length(wrapped_lines) <= 0)
	{
		array_push(wrapped_lines, "");
	}

	var outline_offset = max(1, round(scale));
	var line_height = max(1, string_height("W") * scale);
	var line_gap = max(4, round(line_height * 0.2));
	var line_box_height = line_height + (outline_offset * 2);
	var widest_line_width = 1;

	for (var line_index = 0; line_index < array_length(wrapped_lines); line_index++)
	{
		widest_line_width = max(widest_line_width, min(max_width, string_width(string(wrapped_lines[line_index])) * scale));
	}

	var text_height = (array_length(wrapped_lines) * line_box_height) + (max(0, array_length(wrapped_lines) - 1) * line_gap);

	return {
		lines : wrapped_lines,
		line_count : array_length(wrapped_lines),
		line_gap : line_gap,
		line_box_height : line_box_height,
		widest_line_width : widest_line_width,
		text_height : text_height
	};
}

function scr_get_option_description_layout(gui_width = display_get_gui_width(), gui_height = display_get_gui_height())
{
	if (gui_width <= 0) gui_width = 1280;
	if (gui_height <= 0) gui_height = 720;
	var payload = scr_get_option_description_payload();
	if (payload.text == "" && !payload.reset_hint) return {visible: false, rect_top: gui_height - 20};
	var scale = global.default_text_size > 0 ? global.default_text_size * 0.9 : 0.9;
	var padding_x = 18;
	var padding_y = 10;
	var maximum_width = max(1, min(gui_width - 48, 1000 * max(0.7, scale)));
	var inner_limit = max(1, maximum_width - padding_x * 2);
	var rows = [];
	var widest = 0;
	var content_height = 0;
	var line_gap = max(4, round(string_height("W") * scale * 0.2));
	if (payload.text != "")
	{
		var body = scr_get_wrapped_text_metrics(payload.text, inner_limit, 0, scale);
		for (var index = 0; index < body.line_count; index++)
		{
			array_push(rows, {text: body.lines[index], width: string_width(body.lines[index]) * scale,
				height: body.line_box_height, glyph: false});
		}
	}
	var owner = variable_instance_exists(self, "setting_reset_input_player") ? setting_reset_input_player : 1;
	var glyph_sprite = spr_keyboard_keys;
	var gamepad_hint = global.controls_used_for_navigation == "gamepad";
	if (gamepad_hint) glyph_sprite = global.what_controller_sprites_to_use[clamp(owner, 1, global.max_players)];
	var glyph_available = sprite_exists(glyph_sprite);
	var glyph_height = max(32, round(32 * scale));
	var glyph_scale = glyph_available ? glyph_height / max(1, sprite_get_height(glyph_sprite)) : 1;
	var glyph_width = glyph_available ? sprite_get_width(glyph_sprite) * glyph_scale : 0;
	if (payload.reset_hint)
	{
		var hint_text = l10n_text("Revert to Default");
		if (!glyph_available) hint_text += ": " + (gamepad_hint ? l10n_text("Top face button") : "Delete");
		var hint = scr_get_wrapped_text_metrics(hint_text, max(1, inner_limit - glyph_width - 8), 0, scale);
		for (var index = 0; index < hint.line_count; index++)
		{
			var last_line = index == hint.line_count - 1;
			var with_glyph = last_line && glyph_available;
			array_push(rows, {text: hint.lines[index], width: string_width(hint.lines[index]) * scale + (with_glyph ? glyph_width + 8 : 0),
				height: with_glyph ? max(hint.line_box_height, glyph_height) : hint.line_box_height, glyph: with_glyph});
		}
	}
	for (var index = 0; index < array_length(rows); index++)
	{
		widest = max(widest, rows[index].width);
		content_height += rows[index].height + (index > 0 ? line_gap : 0);
	}
	var panel_width = min(maximum_width, widest + padding_x * 2 + 4);
	var bottom = gui_height - max(14, round(gui_height * 0.02));
	return {visible: true, rows: rows, scale: scale, text_fill: payload.text_fill,
		line_gap: line_gap, rect_left: (gui_width - panel_width) * 0.5,
		rect_right: (gui_width + panel_width) * 0.5, rect_bottom: bottom,
		rect_top: bottom - content_height - padding_y * 2,
		text_block_top: bottom - padding_y - content_height,
		glyph_sprite: glyph_sprite, glyph_width: glyph_width, glyph_height: glyph_height,
		glyph_scale: glyph_scale, input_owner: owner};
}

function scr_draw_option_description()
{
	var layout = scr_get_option_description_layout();
	debug_warning_bottom = layout.visible ? layout.rect_top - 12 : display_get_gui_height() - 16;
	if (layout.visible)
	{
		var old_halign = draw_get_halign();
		var old_valign = draw_get_valign();
		draw_roundrect_glossy_color_ext(layout.rect_left, layout.rect_top, layout.rect_right, layout.rect_bottom,
			min(12, (layout.rect_bottom - layout.rect_top) * 0.5), 12, c_black, c_black, false, 1);
		draw_set_halign(fa_left);
		draw_set_valign(fa_middle);
		var top = layout.text_block_top;
		for (var index = 0; index < array_length(layout.rows); index++)
		{
			var row = layout.rows[index];
			var left = (layout.rect_left + layout.rect_right - row.width) * 0.5;
			var center_y = top + row.height * 0.5;
			if (row.text != "") scr_draw_text_outlined(left, center_y, row.text, layout.scale, c_black, layout.text_fill, 1);
			if (row.glyph)
			{
				var glyph_x = left + row.width - layout.glyph_width + sprite_get_xoffset(layout.glyph_sprite) * layout.glyph_scale;
				var glyph_y = center_y - layout.glyph_height * 0.5 + sprite_get_yoffset(layout.glyph_sprite) * layout.glyph_scale;
				scr_draw_input_glyph(vk_delete, gp_face4, glyph_x, glyph_y, layout.glyph_scale, 1, layout.input_owner);
			}
			top += row.height + layout.line_gap;
		}
		draw_set_halign(old_halign);
		draw_set_valign(old_valign);
	}
	global.option_default = -1;
	global.option_description = "";
}
