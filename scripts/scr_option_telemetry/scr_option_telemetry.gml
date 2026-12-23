/// Localized diagnostics text uses the existing loaded grid, with English-key fallback.
/// A stale downloaded pack never causes a missing-key upload just by opening privacy controls.
function scr_telemetry_text(key)
{
	var text = string(key);
	if (variable_global_exists("translations") && global.translations != 0 && ds_exists(global.translations, ds_type_map)
	&& variable_global_exists("language_local_data") && global.language_local_data != 0 && ds_exists(global.language_local_data, ds_type_grid)
	&& ds_map_exists(global.translations, key))
	{
		var row = global.translations[? key];
		var column = global.selected_language_id;
		if (column >= 0 && column < ds_grid_width(global.language_local_data))
		{
			var candidate = string(global.language_local_data[# column, row]);
			if (candidate != "") text = candidate;
			else
			{
				candidate = string(global.language_local_data[# global.language_column_start, row]);
				if (candidate != "") text = candidate;
			}
		}
	}
	// Authored English fallbacks also cover an older downloaded language pack.
	if (text == key)
	{
		switch (key)
		{
			case "Open website?": text = "Open Website?"; break;
			case "Open in browser": text = "Open in Browser"; break;
			case "Copy link": text = "Copy Link"; break;
			case "Open web policy": text = "Open Web Policy"; break;
			case "Copy policy text": text = "Copy Policy Text"; break;
			case "Crash files": text = "Crash Files"; break;
			case "Waiting files": text = "Waiting Files"; break;
			case "Debug files": text = "Debug Files"; break;
			case "Translation files": text = "Translation Files"; break;
			case "Automatic diagnostics": text = "Automatic Diagnostics"; break;
			case "Retry saving": text = "Retry Saving"; break;
			case "Keep crash reports on this device": text = "Keep Crash Reports on This Device"; break;
			case "Send crash reports automatically": text = "Send Crash Reports Automatically"; break;
			case "Report details": text = "Report Details"; break;
			case "My reports": text = "My Reports"; break;
			case "Privacy contact: contact@jonnil.games": text = "Privacy Contact: contact@jonnil.games"; break;
			case "Code details": text = "Code Details"; break;
			case "Device details": text = "Device Details"; break;
			case "Game context": text = "Game Context"; break;
			case "Performance details": text = "Performance Details"; break;
			case "Report example": text = "Report Example"; break;
			case "Open report folder": text = "Open Report Folder"; break;
			case "Discard waiting reports": text = "Discard Waiting Reports"; break;
			case "Delete saved reports": text = "Delete Saved Reports"; break;
			case "Clear delivery history": text = "Clear Delivery History"; break;
			case "Other local files": text = "Other Local Files"; break;
			case "Request removal of sent reports": text = "Request Removal of Sent Reports"; break;
			case "Remove sent reports": text = "Remove Sent Reports"; break;
			case "Saved report": text = "Saved Report"; break;
			case "Copy report text": text = "Copy Report Text"; break;
			case "Review a one-time copy": text = "Review for Sharing"; break;
			case "Confirm deletion": text = "Confirm Deletion"; break;
			case "Review one-time report": text = "Review Saved Report"; break;
			case "Send once": text = "Send Once"; break;
			case "Sending unavailable": text = "Sending Unavailable"; break;
			case "Export a copy": text = "Export a Copy"; break;
			case "Copy example": text = "Copy Example"; break;
			case "Read full description": text = "Read Full Description"; break;
			case "Code locations": text = "Code Locations"; break;
			case "Windows version": text = "Windows Version"; break;
			case "Active graphics renderer": text = "Active Graphics Renderer"; break;
			case "Graphics vendor": text = "Graphics Vendor"; break;
			case "Game area": text = "Game Area"; break;
			case "Content source": text = "Content Source"; break;
			case "Built-in room label": text = "Built-in Room Label"; break;
			case "Recent frame rate": text = "Recent Frame Rate"; break;
			case "Game memory use": text = "Game Memory Use"; break;
			case "Report format version": text = "Report Format Version"; break;
			case "Crash report type": text = "Crash Report Type"; break;
			case "Random report reference": text = "Random Report Reference"; break;
			case "Game build": text = "Game Build"; break;
			case "Build target": text = "Build Target"; break;
			case "Data notice version": text = "Data Notice Version"; break;
			case "Chosen sending route": text = "Chosen Sending Route"; break;
			case "Safe error code": text = "Safe Error Code"; break;
			case "Report text": text = "Report Text"; break;
		}
	}
	if (key == "Open Custom Character Folder" && text == "Open Custom Character Folder")
		text = "Custom Character Folder";
	return string_replace_all(text, "{br}", "\n");
}

/// Player diagnostics UI. Drawing queues deliberate actions; Step owns I/O and core calls.
function scr_telemetry_ui_init()
{
	if (variable_global_exists("telemetry_ui")) return;
	global.telemetry_ui = {
		owner : noone, action : undefined, page : "main", scroll : 0,
		rows : [], snapshot : undefined, dictionary : [], records : [], records_sequence : -1, retry_choice : undefined,
		last_reveal : "", last_viewport : 0, folders : [], focus_help : "", help_text : "", help_return : undefined, show_report_text : false,
		preview : "", preview_title : "", message : "", selected_record : "",
		manual_preview : undefined, current_record : undefined, delete_kind : "",
		policy_open : false, policy_web_confirm : false, policy_text : "", policy_scroll : 0,
		policy_max : 0, policy_read_scroll : 0, policy_controls_scroll : 0, policy_last_focus : "", policy_last_layout : "", policy_wrap_cache : array_create(16, undefined), policy_caller : undefined, last_focus : "", return_focus : "telemetry_mode"
	};
}

/// Called once before tlm_step. Never invoked from Draw.
function scr_telemetry_ui_step()
{
	scr_telemetry_ui_init();
	var u = global.telemetry_ui;
	if (!variable_global_exists("telemetry")) return;
	var previous_snapshot = u.snapshot;
	u.snapshot = tlm_snapshot();
	u.dictionary = tlm_dictionary();
	if (u.snapshot.manual_open && !u.policy_open)
	{
		var still_reviewing = instance_exists(u.owner)
			&& u.owner.in_settings && global.settings_sidebar_menu == "telemetry_settings";
		if (!still_reviewing)
		{
			tlm_manual_cancel();
			u.manual_preview = undefined;
			u.page = "main";
		}
	}
	var action_ready = !is_undefined(u.action) && instance_exists(u.action.owner);
	var entering_reports = action_ready && ((u.action.kind == "page" && tlm_member(u.action.value, ["data", "folders"]))
		|| u.action.kind == "record" || u.action.kind == "cancel_manual");
	var reports_visible = instance_exists(u.owner) && u.owner.in_settings
		&& global.settings_sidebar_menu == "telemetry_settings" && !u.policy_open
		&& tlm_member(u.page, ["data", "record", "folders"]);
	var report_state_changed = is_struct(previous_snapshot) && (previous_snapshot.local_count != u.snapshot.local_count
		|| previous_snapshot.pending_count != u.snapshot.pending_count || previous_snapshot.receipt_count != u.snapshot.receipt_count
		|| previous_snapshot.saved != u.snapshot.saved || previous_snapshot.paused != u.snapshot.paused);
	if (entering_reports || (reports_visible && (u.records_sequence != global.telemetry.sequence || report_state_changed)))
	{
		var records = tlm_list();
		var folders = scr_telemetry_ui_folders();
		var changed = array_length(records) != array_length(u.records) || array_length(folders) != array_length(u.folders);
		if (!changed)
		{
			for (var r = 0; r < array_length(records); r++)
				if (records[r].report_id != u.records[r].report_id) changed = true;
			for (var f = 0; f < array_length(folders); f++)
				if (folders[f].value != u.folders[f].value) changed = true;
		}
		if (is_struct(previous_snapshot) && (previous_snapshot.local_count != u.snapshot.local_count
			|| previous_snapshot.pending_count != u.snapshot.pending_count || previous_snapshot.receipt_count != u.snapshot.receipt_count))
			changed = true;
		u.records = records; u.folders = folders; u.records_sequence = global.telemetry.sequence;
		var selected_id = is_struct(u.current_record) ? u.current_record.report_id : u.selected_record;
		u.current_record = undefined;
		for (var r = 0; r < array_length(records); r++)
			if (records[r].report_id == selected_id) {u.current_record = records[r]; break;}
		if (u.page == "record" && is_undefined(u.current_record))
		{
			u.page = "data"; u.selected_record = ""; u.message = "This saved report is no longer available.";
			changed = true;
		}
		if (changed)
		{
			var refresh_owner = entering_reports ? u.action.owner : u.owner;
			if (instance_exists(refresh_owner)) refresh_owner.menu = "telemetry_row_0";
			u.scroll = 0; u.focus_help = ""; u.last_focus = ""; u.last_reveal = "";
		}
	}
	if (is_undefined(u.action)) return;
	var a = u.action;
	u.action = undefined;
	if (!instance_exists(a.owner)) return;
	u.owner = a.owner;
	with (a.owner)
	{
		var ui = global.telemetry_ui;
		var result = {ok:true, reason:""};
		var previous_page = ui.page;
		switch (a.kind)
		{
			case "page":
				if (ui.page == "manual" && a.value != "policy") tlm_manual_cancel();
				ui.page = a.value;
				ui.scroll = 0;
				menu = "telemetry_row_0";
				if (a.value == "details") ui.dictionary = tlm_dictionary();
				break;
			case "help":
				ui.help_return = {page:ui.page, menu:menu, scroll:ui.scroll, help:ui.focus_help, message:ui.message};
				ui.help_text = a.value; ui.page = "help"; ui.scroll = 0; menu = "telemetry_row_0";
				break;
			case "help_back":
				if (is_struct(ui.help_return))
				{
					ui.page = ui.help_return.page; menu = ui.help_return.menu; ui.scroll = ui.help_return.scroll;
					ui.focus_help = ui.help_return.help; ui.message = ui.help_return.message; ui.last_focus = menu;
				}
				break;
			case "view_text":
				ui.show_report_text = a.value;
				break;
			case "choice":
				result = tlm_apply_choice(a.key, a.value);
				if (result.ok) ui.retry_choice = undefined;
				else if (!tlm_snapshot().saved) ui.retry_choice = {key:a.key, value:a.value};
				ui.dictionary = tlm_dictionary();
				break;
			case "retry_choices":
				// Reapply the exact failed choice, never invert a toggle or restore older consent.
				var retry_choice = is_struct(ui.retry_choice) ? ui.retry_choice : {key:"enabled", value:false};
				result = tlm_apply_choice(retry_choice.key, retry_choice.value);
				ui.retry_choice = result.ok ? undefined : retry_choice;
				ui.dictionary = tlm_dictionary();
				break;
			case "preview":
				ui.preview = tlm_preview_next();
				ui.preview_title = "Report example";
				ui.page = "preview"; ui.scroll = 0; menu = "telemetry_row_0";
				break;
			case "manual":
				result = tlm_manual_begin(a.value);
				if (result.ok)
				{
					ui.selected_record = a.value;
					ui.dictionary = tlm_dictionary();
					ui.manual_preview = tlm_manual_preview();
					ui.page = "manual"; ui.scroll = 0; menu = "telemetry_row_0";
				}
				break;
			case "record":
				ui.current_record = undefined;
				for (var record_index = 0; record_index < array_length(ui.records); record_index++)
					if (ui.records[record_index].report_id == a.value) {ui.current_record = ui.records[record_index]; break;}
				ui.selected_record = is_struct(ui.current_record) ? a.value : "";
				ui.page = is_struct(ui.current_record) ? "record" : "data";
				if (is_undefined(ui.current_record)) result = {ok:false, reason:"This saved report is no longer available."};
				ui.scroll = 0; menu = "telemetry_row_0";
				break;
			case "manual_field":
				result = tlm_manual_field(a.key, false);
				ui.manual_preview = tlm_manual_preview();
				break;
			case "send":
				if (!ui.snapshot.remote_available)
				{
					result = {ok:false, reason:"Sending is unavailable in this build. You can export a local copy."};
					break;
				}
				result = tlm_manual_approve();
				if (result.ok) result = tlm_manual_send();
				ui.manual_preview = tlm_manual_preview();
				break;
			case "export":
				result = tlm_manual_approve();
				if (result.ok) result = tlm_manual_export();
				break;
			case "cancel_manual":
				tlm_manual_cancel();
				ui.manual_preview = undefined;
				ui.page = is_struct(ui.current_record) ? "record" : "data";
				ui.scroll = 0; menu = "telemetry_row_0";
				break;
			case "delete_confirm":
				ui.delete_kind = a.value;
				ui.page = "delete"; ui.scroll = 0; menu = "telemetry_row_0";
				break;
			case "delete":
				result = tlm_delete(ui.delete_kind);
				ui.records = tlm_list(); ui.folders = scr_telemetry_ui_folders(); ui.records_sequence = global.telemetry.sequence;
				ui.current_record = undefined; ui.selected_record = "";
				ui.page = "data"; ui.scroll = 0; menu = "telemetry_row_0";
				break;
			case "folder":
				if (global.enable_open_custom_folder)
				{
					var folder = ui.snapshot.data_folder;
					if (a.value == "additional_reports") folder = game_save_id + "diagnostics_v1/";
					if (a.value == "legacy_crash") folder = game_save_id + "crash_logs/";
					if (a.value == "legacy_pending") folder = game_save_id + "pending_crash_logs/";
					if (a.value == "legacy_debug") folder = game_save_id + "debug_logs/";
					if (a.value == "legacy_translation") folder = game_save_id + "translation_missing_keywords/";
					if (directory_exists(folder))
					{
						scr_open_folder(folder, scr_telemetry_text(a.value == "" ? "Crash Reports" : "Diagnostic Files"));
						result.reason = "Folder requested. If it did not open, copy its path instead.";
					}
					else result = {ok:false, reason:"This folder does not exist yet."};
				}
				else result = {ok:false, reason:"Folders cannot be opened here. You can still read your saved reports."};
				break;
			case "contact":
				result.reason = "Privacy contact: contact@jonnil.games";
				break;
			case "copy":
				var copy_text = "";
				if (a.value == "manual") copy_text = tlm_manual_preview().body;
				if (a.value == "existing" && is_struct(ui.current_record)) copy_text = ui.current_record.body;
				if (a.value == "example") copy_text = ui.preview;
				if (a.value == "policy") copy_text = ui.policy_text;
				if (a.value == "web") copy_text = global.link_to_privacy_policy;
				if (a.value == "contact") copy_text = "contact@jonnil.games";
				if (copy_text != "") { clipboard_set_text(copy_text); result.reason = "Copied. Nothing was sent."; }
				break;
			case "policy":
				ui.policy_caller = {
					menu : menu, in_settings : in_settings,
					sidebar : global.settings_sidebar_menu,
					sidebar_focus : can_navigate_settings_sidebar,
					menu_offset : menu_y_offset, menu_offset_real : menu_y_offset_real,
					ui_scroll : ui.scroll,
					information : variable_instance_exists(self, "information_menu_open") ? information_menu_open : ""
				};
				ui.policy_text = scr_telemetry_policy_load();
				ui.policy_scroll = 0; ui.policy_controls_scroll = 0; ui.policy_last_focus = "";
				ui.policy_open = true;
				ui.policy_web_confirm = false;
				menu = "telemetry_policy_policy_back";
				input_key = false;
				break;
			case "policy_back":
				if (is_struct(ui.policy_caller))
				{
					var caller = ui.policy_caller;
					menu = caller.menu;
					in_settings = caller.in_settings;
					global.settings_sidebar_menu = caller.sidebar;
					can_navigate_settings_sidebar = caller.sidebar_focus;
					menu_y_offset = caller.menu_offset;
					menu_y_offset_real = caller.menu_offset_real;
					ui.scroll = caller.ui_scroll;
					if (variable_instance_exists(self, "information_menu_open")) information_menu_open = caller.information;
				}
				ui.policy_open = false;
				break;
			case "policy_web":
				if (!scr_telemetry_policy_web_available()) break;
				ui.policy_read_scroll = ui.policy_scroll; ui.policy_scroll = 0;
				ui.policy_controls_scroll = 0;
				ui.policy_web_confirm = true;
				ui.message = "";
				menu = "telemetry_policy_policy_browser";
				break;
			case "policy_web_cancel":
				ui.policy_web_confirm = false;
				ui.policy_scroll = ui.policy_read_scroll;
				ui.policy_controls_scroll = 0;
				menu = "telemetry_policy_policy_web";
				break;
			case "policy_browser":
				if (scr_telemetry_policy_web_available())
					url_open(global.link_to_privacy_policy);
				ui.policy_web_confirm = false;
				ui.policy_scroll = ui.policy_read_scroll;
				ui.policy_controls_scroll = 0;
				menu = "telemetry_policy_policy_web";
				break;
		}
		if (ui.page != previous_page && a.kind != "help_back")
		{
			ui.focus_help = ""; ui.last_focus = ""; ui.last_reveal = "";
		}
		if ((a.kind == "choice" || a.kind == "retry_choices") && result.ok) ui.message = "";
		else if (result.reason != "") ui.message = result.reason;
		ui.snapshot = tlm_snapshot();
		menu_delay = 3;
	}
}

function scr_telemetry_ui_queue(kind, value = "", key = "")
{
	if (!variable_global_exists("telemetry_ui")) return;
	if (!is_undefined(global.telemetry_ui.action)) return;
	global.telemetry_ui.action = {owner:id, kind:kind, value:value, key:key};
}

/// The policy is read once on entry, locally, without URL validation or network work.
function scr_telemetry_policy_load()
{
	var missing = "The bundled Privacy Policy could not be read. Telemetry remains under your existing choices. You can return and keep playing.";
	if (!file_exists("privacy_policy.txt")) return missing;
	var handle = file_text_open_read("privacy_policy.txt");
	if (handle < 0) return missing;
	var content = "";
	while (!file_text_eof(handle) && string_byte_length(content) < 65536)
	{
		var line = file_text_read_string(handle);
		file_text_readln(handle);
		/* Prepared plain text also accepts the historical file's small Markdown subset. */
		while (string_pos("#", line) == 1) line = string_delete(line, 1, 1);
		line = string_replace_all(line, "**", "");
		line = string_replace_all(line, "__", "");
		content += string_trim(line) + "\n";
	}
	file_text_close(handle);
	return string_trim(content) == "" ? missing : content;
}

/// Bounded word/long-token wrapping using the current font and the same scale used to draw.
function scr_telemetry_ui_lines(text, width, scale)
{
	var output = [];
	var paragraphs = string_split(string(text), "\n");
	for (var p = 0; p < array_length(paragraphs); p++)
	{
		var source = string(paragraphs[p]);
		if (source == "") { array_push(output, ""); continue; }
		var line = "";
		var token = "";
		for (var c = 1; c <= string_length(source); c++)
		{
			var character = string_char_at(source, c);
			token += character;
			var candidate = line + token;
			if (string_width(candidate) * scale > width)
			{
				if (line != "") { array_push(output, string_trim(line)); line = ""; }
				if (string_width(token) * scale > width)
				{
					array_push(output, string_copy(token, 1, max(1, string_length(token) - 1)));
					token = character;
				}
			}
			if (character == " ") { line += token; token = ""; }
		}
		if (line + token != "") array_push(output, string_trim(line + token));
	}
	return output;
}

function scr_telemetry_ui_draw_lines(lines, xx, yy, width, scale, offset, bottom)
{
	draw_set_halign(fa_left); draw_set_valign(fa_top);
	var step_height = ceil(string_height("W") * scale) + 8;
	for (var i = 0; i < array_length(lines); i++)
	{
		var line_y = yy + i * step_height - offset;
		if (line_y >= yy && line_y + step_height <= bottom)
			scr_draw_text_outlined(xx, line_y, lines[i], scale, c_black, c_white, 1);
	}
	return step_height * array_length(lines);
}

function scr_telemetry_policy_web_available()
{
	if (!global.enable_option_for_pc || string_pos("https://", global.link_to_privacy_policy) != 1) return false;
	var available = scr_url_exists(global.link_to_privacy_policy, true);
	return !is_undefined(available) && available;
}

/// Stable action IDs keep focus on the same control when optional rows appear or vanish.
function scr_telemetry_policy_control_id(row)
{
	return "telemetry_policy_" + row.action + (row.action == "policy_scroll" ? string(row.value) : "");
}

/// Fixed slots retain reader and confirmation layout without caching scroll or focus.
function scr_telemetry_policy_lines(slot, text, width, scale)
{
	var cache = global.telemetry_ui.policy_wrap_cache;
	var entry = cache[slot];
	var font = draw_get_font();
	if (!is_struct(entry) || entry.text != text || entry.width != width || entry.scale != scale || entry.font != font)
	{
		entry = {text:text, width:width, scale:scale, font:font, lines:scr_telemetry_ui_lines(text, width, scale)};
		cache[slot] = entry;
		global.telemetry_ui.policy_wrap_cache = cache;
	}
	return entry.lines;
}

function scr_telemetry_policy_draw()
{
	var ui = global.telemetry_ui;
	if (!ui.policy_open || ui.owner != id) return;
	var ww = display_get_gui_width();
	var hh = display_get_gui_height();
	var scale = global.default_text_size;
	var rail_width = min(300, ww * 0.34);
	var rail_x = 16;
	var text_x = rail_width + 48;
	var text_width = max(80, ww - text_x - 24);
	var controls = [];
	var text = ui.policy_text;
	var title = "Privacy Policy";
	if (ui.policy_web_confirm)
	{
		var dialog_width = min(1100, ww - 32);
		rail_width = min(300, dialog_width * 0.34);
		rail_x = (ww - dialog_width) * 0.5;
		text_x = rail_x + rail_width + 32;
		text_width = max(80, dialog_width - rail_width - 32);
		title = "Open website?";
		text = scr_telemetry_text("This opens your browser. The website policy may differ from the bundled copy.") + "\n\n" + global.link_to_privacy_policy;
		if (scr_telemetry_policy_web_available())
			controls = scr_telemetry_ui_row(controls, "Open in browser", "policy_browser");
		controls = scr_telemetry_ui_row(controls, "Copy link", "copy", "web");
		controls = scr_telemetry_ui_row(controls, "Cancel", "policy_web_cancel");
	}
	else
	{
		controls = scr_telemetry_ui_row(controls, "Back", "policy_back");
		controls = scr_telemetry_ui_row(controls, "To Top", "policy_top");
		if (scr_telemetry_policy_web_available())
			controls = scr_telemetry_ui_row(controls, "Open web policy", "policy_web");
		if (global.enable_option_for_pc) controls = scr_telemetry_ui_row(controls, "Copy policy text", "copy", "policy");
		var english_only = global.language_local_data != 0 && global.language_local_data[# global.selected_language_id, 0] != "English";
		if (english_only) text = scr_telemetry_text("Text only available in English") + "\n\n" + text;
	}
	if (ui.message != "") text = scr_telemetry_text(ui.message) + "\n\n" + text;
	var title_lines = scr_telemetry_policy_lines(ui.policy_web_confirm ? 1 : 0, scr_telemetry_text(title), text_width, scale * 1.1);
	var title_height = array_length(title_lines) * (ceil(string_height("W") * scale * 1.1) + 8);
	var title_y = 12;
	var top = 24 + title_height;
	var bottom = hh - 16;
	var controls_top = 16;
	var lines = scr_telemetry_policy_lines(ui.policy_web_confirm ? 3 : 2, text, text_width, scale);
	var line_height = ceil(string_height("W") * scale) + 8;
	if (ui.policy_web_confirm)
	{
		var base_controls_height = 0;
		for (var bc = 0; bc < array_length(controls); bc++)
		{
			var label_lines = scr_telemetry_ui_join_lines(scr_telemetry_policy_lines(10 + bc, controls[bc].label, rail_width - 64, scale));
			base_controls_height += max(42, string_height(label_lines) * scale + 12) + 8;
		}
		var dialog_height = min(hh - 32, max(base_controls_height, title_height + 12 + array_length(lines) * line_height));
		controls_top = max(16, (hh - dialog_height) * 0.5);
		title_y = controls_top;
		top = title_y + title_height + 12;
		bottom = hh - controls_top;
	}
	ui.policy_max = max(0, array_length(lines) * line_height - (bottom - top));
	if (ui.policy_max > 0)
	{
		controls = scr_telemetry_ui_row(controls, "Scroll Up", "policy_scroll", -40);
		controls = scr_telemetry_ui_row(controls, "Scroll Down", "policy_scroll", 40);
	}
	var controls_height = 0;
	for (var ci = 0; ci < array_length(controls); ci++)
	{
		controls[ci].wrapped = scr_telemetry_ui_join_lines(scr_telemetry_policy_lines((ui.policy_web_confirm ? 10 : 4) + ci, controls[ci].label, rail_width - 64, scale));
		controls[ci].height = max(42, string_height(controls[ci].wrapped) * scale + 12);
		controls[ci].top = controls_height;
		controls_height += controls[ci].height + 8;
	}
	var controls_view_height = bottom - controls_top;
	var controls_max = max(0, controls_height - controls_view_height);
	var wheel = (mouse_wheel_down() ? 60 : 0) - (mouse_wheel_up() ? 60 : 0);
	if (device_mouse_x_to_gui(0) < text_x) ui.policy_controls_scroll += wheel;
	else ui.policy_scroll += wheel;
	var selected = -1;
	for (var n = 0; n < array_length(controls); n++) if (menu == scr_telemetry_policy_control_id(controls[n])) selected = n;
	if (selected < 0)
	{
		selected = ui.policy_web_confirm ? array_length(controls) - 1 : 0;
		for (var fallback = 0; fallback < array_length(controls); fallback++)
			if (controls[fallback].action == "policy_web_cancel") selected = fallback;
		menu = scr_telemetry_policy_control_id(controls[selected]);
	}
	if ((key_up || key_down) && menu_delay == 0 && menu_joystick_delay == 0)
	{
		selected = (selected + (key_down ? 1 : -1) + array_length(controls)) mod array_length(controls);
		menu = scr_telemetry_policy_control_id(controls[selected]); menu_delay = 3;
	}
	var rail_layout = string(ww) + ":" + string(hh) + ":" + string(scale) + ":" + string(ui.policy_web_confirm) + ":" + string(array_length(controls));
	if (menu != ui.policy_last_focus || rail_layout != ui.policy_last_layout)
		ui.policy_controls_scroll = clamp(ui.policy_controls_scroll, controls[selected].top + controls[selected].height - controls_view_height, controls[selected].top);
	ui.policy_last_focus = menu; ui.policy_last_layout = rail_layout;
	ui.policy_controls_scroll = clamp(ui.policy_controls_scroll, 0, controls_max);
	ui.policy_scroll = clamp(ui.policy_scroll, 0, ui.policy_max);
	draw_set_alpha(1); draw_set_color(make_color_rgb(12, 14, 20));
	draw_rectangle(0, 0, ww, hh, false);
	scr_telemetry_ui_draw_lines(title_lines, text_x, title_y, text_width, scale * 1.1, 0, top);
	scr_telemetry_ui_draw_content(lines, text_x, top, scale, top - ui.policy_scroll, bottom);
	for (var i = 0; i < array_length(controls); i++)
	{
		var row = controls[i];
		var row_id = scr_telemetry_policy_control_id(row);
		var icon = row.icon;
		if (row.action == "policy_back" || row.action == "policy_web_cancel") icon = spr_icon_back;
		if (row.action == "policy_top") icon = optional_menu_icon(spr_icon_scroll_top);
		if (row.action == "policy_scroll") icon = row.value < 0 ? optional_menu_icon(spr_icon_scroll_up) : optional_menu_icon(spr_icon_scroll_down);
		var wrapped = row.wrapped;
		var height = row.height;
		var yy = controls_top + row.top - ui.policy_controls_scroll;
		if (yy < controls_top || yy + height > bottom) continue;
		var alpha = 1;
		if (row.action == "policy_scroll" && (row.value < 0 ? ui.policy_scroll <= 0 : ui.policy_scroll >= ui.policy_max)) alpha = 0.5;
		if (draw_menu_button(rail_x, yy, wrapped, row_id, "", c_lime, alpha, rail_width, icon, height)
		|| (row.action == "policy_scroll" && menu == row_id && key_accept_hold && menu_delay == 0 && menu_joystick_delay == 0))
		{
			if (row.action == "policy_scroll") ui.policy_scroll = clamp(ui.policy_scroll + row.value, 0, ui.policy_max);
			else if (row.action == "policy_top") ui.policy_scroll = 0;
			else scr_telemetry_ui_queue(row.action, row.value, row.key);
			menu_delay = 3;
		}
	}
	if (key_back_pressed && menu_delay == 0 && menu_joystick_delay == 0)
		scr_telemetry_ui_queue(ui.policy_web_confirm ? "policy_web_cancel" : "policy_back");
	scr_menu_navigation_with_joystick_delay();
}

function scr_telemetry_ui_state(state)
{
	var label = "Unrecognized local state";
	switch (state)
	{
		case "local_only": label = "Local only"; break;
		case "pending": label = "Pending"; break;
		case "active": label = "Sending - outcome not known yet"; break;
		case "attempted_unknown": label = "Attempted - outcome unknown"; break;
		case "acknowledged": label = "Acknowledged by receiver"; break;
		case "held_rejected": label = "Rejected or held for review"; break;
		case "expired": label = "Expired locally"; break;
		case "discarded": label = "Discarded locally"; break;
		case "unindexed": label = "Unindexed local file - never eligible for automatic sending"; break;
	}
	return scr_telemetry_text(label);
}

function scr_telemetry_ui_reason(reason)
{
	var label = "Review the local state before taking another action.";
	switch (reason)
	{
		case "none": label = "No delivery attempt has been recorded."; break;
		case "clock_uncertain": label = "The local clock is uncertain. Automatic sending is held."; break;
		case "expired": label = "The managed local lifetime has ended."; break;
		case "capacity": label = "The local count or size limit was reached."; break;
		case "cleanup_failed": label = "Local removal failed. The entry remains ineligible for sending."; break;
		case "body_invalid": label = "The retained data failed validation and cannot be sent."; break;
		case "start_failed": label = "The request did not start."; break;
		case "attempt_limit": label = "The attempt limit was reached. No automatic retry is allowed."; break;
		case "acknowledged": label = "A matching receiver acknowledgement reported storage. Local deletion does not erase server copies."; break;
		case "withdrawn": label = "Permission was withdrawn. An earlier request may already have arrived."; break;
		case "ack_invalid": label = "No valid matching storage acknowledgement was received."; break;
		case "transport": label = "A network error left delivery uncertain."; break;
		case "timeout": label = "The request timed out. Delivery is uncertain."; break;
		case "http_rejected": label = "The server rejected this request. It is not acknowledged."; break;
		case "http_retryable": label = "The server did not accept the report. Any retry stays within the limits."; break;
	}
	return scr_telemetry_text(label);
}

/// Format UTC seconds without native calendar ranges or global timezone changes.
function scr_telemetry_ui_date(value)
{
	if (!is_numeric(value) || is_bool(value) || is_nan(value) || value < 1 || value > 253402300799 || floor(value) != value) return scr_telemetry_text("Unknown local time");
	var days = floor(value / 86400);
	var seconds = value mod 86400;
	// The Gregorian calendar repeats every 400 years.
	var cycles = floor(days / 146097);
	var year = 1970 + cycles * 400;
	days -= cycles * 146097;
	for (var offset = 0; offset < 400; offset++)
	{
		var leap = (year mod 4 == 0 && year mod 100 != 0) || year mod 400 == 0;
		var year_days = leap ? 366 : 365;
		if (days < year_days) break;
		days -= year_days;
		year++;
	}
	var month_days = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
	if ((year mod 4 == 0 && year mod 100 != 0) || year mod 400 == 0) month_days[1] = 29;
	var month = 1;
	for (var index = 0; index < 12; index++)
	{
		if (days < month_days[index]) break;
		days -= month_days[index];
		month++;
	}
	return string(year) + "-" + scr_telemetry_ui_two(month)
		+ "-" + scr_telemetry_ui_two(days + 1) + " "
		+ scr_telemetry_ui_two(floor(seconds / 3600)) + ":"
		+ scr_telemetry_ui_two(floor(seconds / 60) mod 60) + " UTC";
}

function scr_telemetry_ui_two(value)
{
	return (value < 10 ? "0" : "") + string(floor(value));
}

/// Only check folder existence on deliberate entry. Never parse old report bodies here.
function scr_telemetry_ui_folders()
{
	var folders = [];
	var current_folder = tlm_snapshot().data_folder;
	var definitions = [
		{label:"Additional Report Files", path:game_save_id + "diagnostics_v1/", value:"additional_reports"},
		{label:"Crash files", path:game_save_id + "crash_logs/", value:"legacy_crash"},
		{label:"Waiting files", path:game_save_id + "pending_crash_logs/", value:"legacy_pending"},
		{label:"Debug files", path:game_save_id + "debug_logs/", value:"legacy_debug"},
		{label:"Translation files", path:game_save_id + "translation_missing_keywords/", value:"legacy_translation"}
	];
	for (var i = 0; i < array_length(definitions); i++)
		if (directory_exists(definitions[i].path) && definitions[i].path != current_folder) array_push(folders, definitions[i]);
	return folders;
}

function scr_telemetry_ui_icon(action, value)
{
	switch (action)
	{
		case "policy": return optional_menu_icon(spr_icon_privacy);
		case "policy_web": case "policy_browser": return optional_menu_icon(spr_icon_web);
		case "contact": return optional_menu_icon(spr_icon_contact);
		case "copy": return value == "contact" ? optional_menu_icon(spr_icon_contact) : optional_menu_icon(spr_icon_copy);
		case "folder": return spr_icon_folder;
		case "preview": return optional_menu_icon(spr_icon_preview);
		case "record": return optional_menu_icon(spr_icon_diag_reports);
		case "manual": return optional_menu_icon(spr_icon_diag_reports);
		case "export": return optional_menu_icon(spr_icon_export);
		case "send": return spr_icon_upload;
		case "manual_field": return spr_icon_delete;
		case "delete": case "delete_confirm": return spr_icon_delete;
		case "retry_choices": return spr_icon_retry;
		case "cancel_manual": case "help_back": return spr_icon_back;
		case "page":
			switch (value)
			{
				case "main": return spr_icon_back;
				case "data": return optional_menu_icon(spr_icon_diag_reports);
				case "details": return optional_menu_icon(spr_icon_diag_details);
				case "folders": return spr_icon_folder;
				case "removal": return optional_menu_icon(spr_icon_contact);
			}
			break;
	}
	return optional_menu_icon(spr_icon_diag_details);
}

function scr_telemetry_ui_row(rows, label, row_action, value = "", key = "", help = "")
{
	var icon = scr_telemetry_ui_icon(row_action, value);
	if (label == "Back" || label == "Cancel") icon = spr_icon_back;
	array_push(rows, {label:scr_telemetry_text(label), action:row_action, value:value, key:key,
		help:scr_telemetry_text(help), checked:undefined, indent:0, icon:icon});
	return rows;
}

function scr_telemetry_ui_toggle(rows, label, checked, key, help = "", action = "choice")
{
	rows = scr_telemetry_ui_row(rows, label, action, !checked, key, help);
	rows[array_length(rows) - 1].checked = checked;
	rows[array_length(rows) - 1].option_default = -1;
	if (action == "choice")
	{
		var defaults = tlm_default_choices();
		if (variable_struct_exists(defaults.fields, key))
			rows[array_length(rows) - 1].option_default = variable_struct_get(defaults.fields, key);
		else if (variable_struct_exists(defaults, key) && is_bool(variable_struct_get(defaults, key)))
			rows[array_length(rows) - 1].option_default = variable_struct_get(defaults, key);
	}
	return rows;
}

function scr_telemetry_ui_join_lines(lines)
{
	var text = "";
	for (var i = 0; i < array_length(lines); i++) text += (i > 0 ? "\n" : "") + lines[i];
	return text;
}

function scr_option_telemetry_is_subpage()
{
	return global.settings_sidebar_menu == "telemetry_settings"
		&& variable_global_exists("telemetry_ui") && global.telemetry_ui.page != "main";
}

function scr_option_telemetry_back()
{
	var ui = global.telemetry_ui;
	if (ui.page == "manual") scr_telemetry_ui_queue("cancel_manual");
	else if (ui.page == "help") scr_telemetry_ui_queue("help_back");
	else scr_telemetry_ui_queue("page", ui.page == "delete" || ui.page == "record" || ui.page == "folders" || ui.page == "removal" ? "data" : (ui.page == "preview" ? "details" : "main"));
}

/// Options supplies input and focus. Step remains the only owner of data changes.
function scr_option_telemetry()
{
	if (global.settings_sidebar_menu != "telemetry_settings" || !variable_global_exists("telemetry_ui")) return;
	var ui = global.telemetry_ui;
	ui.owner = id;
	var s = ui.snapshot;
	if (!is_struct(s)) return;
	global.option_default = -1;
	global.option_description = "";
	menu_y_offset = 0; menu_y_offset_real = 0;
	var xx = 402;
	var width = max(120, display_get_gui_width() - xx - 32);
	var hh = display_get_gui_height();
	var scale = global.default_text_size;
	var title = "Telemetry Data";
	var intro = "";
	var rows = [];
	var body = "";
	if (ui.page == "main")
	{
		rows = scr_telemetry_ui_toggle(rows, "Automatic diagnostics", s.enabled, "enabled", "Off stops automatic recording and sending. Saved reports stay until they expire or you delete them.");
		if (!s.saved) rows = scr_telemetry_ui_row(rows, "Retry saving", "retry_choices", "", "", "Your latest choice has not been saved. Diagnostics stay paused.");
		rows = scr_telemetry_ui_toggle(rows, "Keep crash reports on this device", s.keep_local, "keep_local", "Keep crash details for up to 14 days while diagnostics are on. Nothing is sent by this choice.");
		rows = scr_telemetry_ui_toggle(rows, "Send crash reports automatically", s.auto_crash, "auto_crash", s.remote_available ? "Send future crash reports while diagnostics are on. Reports already saved are not added." : "Sending is unavailable in this build. You can still save and export reports locally.");
		rows = scr_telemetry_ui_row(rows, "Report details", "page", "details", "", "Choose optional details and read a report example. These choices do not turn diagnostics on.");
		rows = scr_telemetry_ui_row(rows, "My reports", "page", "data", "", "Read, export or delete reports saved on this device.");
		rows = scr_telemetry_ui_row(rows, "Privacy Policy", "policy", "", "", "Read the bundled policy without a connection.");
		rows = scr_telemetry_ui_row(rows, "Privacy contact: contact@jonnil.games", global.enable_option_for_pc ? "copy" : "contact", "contact", "", "Contact contact@jonnil.games for privacy questions. Select this to copy the address.");
	}
	else if (ui.page == "details")
	{
		title = "Report details";
		intro = "A report includes the game build, Windows platform, a random report reference and an error code. Optional details are below.";
		rows = scr_telemetry_ui_row(rows, "Back", "page", "main");
		for (var d = 0; d < array_length(ui.dictionary); d++)
		{
			var field = ui.dictionary[d];
			if (field.optional && field.available)
				rows = scr_telemetry_ui_toggle(rows, field.label, field.enabled, field.key, field.purpose);
		}
		rows = scr_telemetry_ui_row(rows, "Report example", "preview", "", "", "Read an invented example. It contains no captured data and has not been sent.");
		body = scr_telemetry_text("Names, account IDs, file paths and custom-content text are not added automatically. Unavailable details are left out.");
	}
	else if (ui.page == "data")
	{
		title = "My reports";
		intro = array_length(ui.records) == 0 ? "No reports are saved on this device." : "These reports are saved on this device. A delivery status does not prove that a server copy still exists.";
		if (s.folder_fallback) intro += " " + scr_telemetry_text("Your reports are still in their existing folder. Open Report Folder takes you there.");
		rows = scr_telemetry_ui_row(rows, "Back", "page", "main");
		for (var r = 0; r < array_length(ui.records); r++)
		{
			var record = ui.records[r];
			rows = scr_telemetry_ui_row(rows, scr_telemetry_text("Crash Report") + " " + string(r + 1) + " - " + scr_telemetry_ui_date(record.created_at), "record", record.report_id, "", scr_telemetry_ui_state(record.state) + ". " + scr_telemetry_ui_reason(record.reason));
		}
		if (global.enable_open_custom_folder) rows = scr_telemetry_ui_row(rows, "Open report folder", "folder");
		if (s.pending_count > 0) rows = scr_telemetry_ui_row(rows, "Discard waiting reports", "delete_confirm", "pending", "", "Stop future sending attempts. A report already sent may have reached the server.");
		if (s.local_count > 0) rows = scr_telemetry_ui_row(rows, "Delete saved reports", "delete_confirm", "local", "", "Delete local crash reports. This does not delete exports or server copies.");
		if (s.receipt_count > 0) rows = scr_telemetry_ui_row(rows, "Clear delivery history", "delete_confirm", "receipts", "", "Remove local delivery history. This does not delete server copies.");
		if (array_length(ui.folders) > 0) rows = scr_telemetry_ui_row(rows, "Other local files", "page", "folders", "", "Review other diagnostic files privately before sharing them.");
		rows = scr_telemetry_ui_row(rows, "Request removal of sent reports", "page", "removal", "", "Contact contact@jonnil.games. Local deletion does not delete server copies.");
	}
	else if (ui.page == "folders")
	{
		title = "Other local files";
		intro = "These files may contain personal information. Review them privately before sharing or deleting them.";
		rows = scr_telemetry_ui_row(rows, "Back", "page", "data");
		if (global.enable_open_custom_folder)
			for (var folder_index = 0; folder_index < array_length(ui.folders); folder_index++)
				rows = scr_telemetry_ui_row(rows, ui.folders[folder_index].label, "folder", ui.folders[folder_index].value);
	}
	else if (ui.page == "removal")
	{
		title = "Remove sent reports";
		intro = "For help removing reports already sent, contact contact@jonnil.games. Deleting local reports does not delete server copies.";
		rows = scr_telemetry_ui_row(rows, "Back", "page", "data");
		if (global.enable_option_for_pc) rows = scr_telemetry_ui_row(rows, "Copy contact@jonnil.games", "copy", "contact");
		rows = scr_telemetry_ui_row(rows, "Privacy Policy", "policy");
	}
	else if (ui.page == "record")
	{
		title = "Saved report";
		intro = "Review a copy before sharing this saved report.";
		rows = scr_telemetry_ui_row(rows, "Back", "page", "data");
		if (global.enable_option_for_pc) rows = scr_telemetry_ui_row(rows, "Copy report text", "copy", "existing");
		if (is_struct(ui.current_record))
		{
			if (ui.current_record.manual_available) rows = scr_telemetry_ui_row(rows, "Review a one-time copy", "manual", ui.current_record.report_id);
			body = scr_telemetry_ui_state(ui.current_record.state) + "\n" + scr_telemetry_ui_reason(ui.current_record.reason)
				+ "\n" + scr_telemetry_text("Recorded") + ": " + scr_telemetry_ui_date(ui.current_record.created_at)
				+ "\n" + scr_telemetry_text("Expires") + ": " + scr_telemetry_ui_date(ui.current_record.expires_at)
				+ "\n\n" + string(ui.current_record.body);
		}
	}
	else if (ui.page == "delete")
	{
		title = "Confirm deletion";
		intro = ui.delete_kind == "pending" ? "Discard waiting reports and stop future attempts? Reports already sent may have reached the server." : (ui.delete_kind == "receipts" ? "Clear local delivery history? This does not delete server copies." : "Delete saved crash reports on this device? Exports and server copies are kept.");
		rows = scr_telemetry_ui_row(rows, "Confirm", "delete");
		rows = scr_telemetry_ui_row(rows, "Cancel", "page", "data");
	}
	else if (ui.page == "manual")
	{
		title = "Review one-time report";
		intro = "This copy comes from a saved crash report. You can remove optional details before sharing it.";
		rows = scr_telemetry_ui_row(rows, "Back", "cancel_manual");
		rows = scr_telemetry_ui_row(rows, s.remote_available ? "Send once" : "Sending unavailable", "send", "", "", s.remote_available ? "Send the report shown below once." : "You can export a local copy. Sending is unavailable in this build.");
		rows = scr_telemetry_ui_row(rows, "Export a copy", "export", "", "", "Save a copy on this device. You manage exported copies yourself.");
		if (global.enable_option_for_pc) rows = scr_telemetry_ui_row(rows, "Copy report text", "copy", "manual");
		if (is_struct(ui.manual_preview))
		{
			var report = tlm_json_parse(ui.manual_preview.body);
			for (var f = 0; f < array_length(ui.dictionary); f++)
			{
				var optional = ui.dictionary[f];
				var path_parts = string_split(optional.key, ".");
				if (optional.optional && is_struct(report) && array_length(path_parts) == 2
				&& tlm_has(report, path_parts[0]) && tlm_has(variable_struct_get(report, path_parts[0]), path_parts[1]))
					rows = scr_telemetry_ui_row(rows, scr_telemetry_text("Remove") + ": " + scr_telemetry_text(optional.label), "manual_field", false, optional.key, optional.purpose);
			}
			body = scr_telemetry_text("Report text") + "\n" + ui.manual_preview.body;
		}
		rows = scr_telemetry_ui_row(rows, "Privacy Policy", "policy");
	}
	else if (ui.page == "help")
	{
		title = "Description"; intro = ""; body = ui.help_text;
		rows = scr_telemetry_ui_row(rows, "Back", "help_back");
	}
	else
	{
		title = "Report example";
		intro = "Invented example. No report was captured or sent.";
		rows = scr_telemetry_ui_row(rows, "Back", "page", "details");
		if (global.enable_option_for_pc) rows = scr_telemetry_ui_row(rows, "Copy example", "copy", "example");
		body = ui.preview;
	}

	var selected = -1;
	for (var n = 0; n < array_length(rows); n++) if (menu == "telemetry_row_" + string(n)) selected = n;
	if (ui.last_focus != menu)
	{
		if (selected >= 0) ui.message = "";
		ui.last_focus = menu;
	}
	if (selected >= 0) ui.focus_help = rows[selected].help;
	var help = ui.focus_help;
	var footer = ui.message != "" ? scr_telemetry_text(ui.message) : help;
	var footer_lines = scr_telemetry_ui_lines(footer, width, scale * 0.8);
	var small_line = ceil(string_height("W") * scale * 0.8) + 8;
	var footer_height = footer == "" ? 12 : array_length(footer_lines) * small_line + 20;
	var full_help = footer_height > max(64, hh * 0.28);
	if (full_help) footer_height = 56;
	debug_warning_bottom = hh - footer_height - 12;
	var bottom = hh - footer_height - 12;
	var status = !s.saved ? "Choices not saved. Diagnostics are paused." : (s.paused ? "Diagnostics are paused." : (s.enabled && !s.keep_local && !(s.auto_crash && s.remote_available) ? "Choose where to keep or send crash reports." : ""));
	var header_lines = scr_telemetry_ui_lines(scr_telemetry_text(title), width, scale * 1.1);
	var title_height = array_length(header_lines) * (ceil(string_height("W") * scale * 1.1) + 8);
	var status_lines = status == "" ? [] : scr_telemetry_ui_lines(scr_telemetry_text(status), width, scale * 0.8);
	var top = 24 + title_height + array_length(status_lines) * small_line + 16;
	var content = 0;
	var intro_lines = intro == "" ? [] : scr_telemetry_ui_lines(scr_telemetry_text(intro), width - 16, scale * 0.8);
	var intro_height = intro == "" ? 0 : array_length(intro_lines) * small_line + 16;
	content += intro_height;
	for (var q = 0; q < array_length(rows); q++)
	{
		rows[q].top = content;
		rows[q].lines = scr_telemetry_ui_lines(rows[q].label, max(1, width - rows[q].indent - (is_undefined(rows[q].checked) ? 72 : 100)), scale);
		rows[q].height = max(42, string_height(scr_telemetry_ui_join_lines(rows[q].lines)) * scale + 12);
		content += rows[q].height + 8;
	}
	var body_top = content + 12;
	var body_lines = scr_telemetry_ui_lines(body, width - 16, scale);
	var line_height = ceil(string_height("W") * scale) + 8;
	if (body != "") content = body_top + array_length(body_lines) * line_height + 8;
	var needs_scroll = content > bottom - top;
	if (needs_scroll) bottom -= 100;
	var scroll_max = max(0, content - (bottom - top));
	var navigation_count = array_length(rows) + (needs_scroll ? 2 : 0) + (full_help ? 1 : 0);
	if (!can_navigate_settings_sidebar)
	{
		for (var ni = 0; ni < navigation_count; ni++) if (menu == "telemetry_row_" + string(ni)) selected = ni;
		if (selected < 0 || selected >= navigation_count) { selected = 0; menu = "telemetry_row_0"; }
		if ((key_up || key_down) && menu_delay == 0 && menu_joystick_delay == 0)
		{
			selected = (selected + (key_down ? 1 : -1) + navigation_count) mod navigation_count;
			menu = "telemetry_row_" + string(selected); menu_delay = 3;
			if (selected < array_length(rows))
				ui.scroll = clamp(ui.scroll, rows[selected].top + rows[selected].height - (bottom - top), rows[selected].top);
		}
		if (mouse_wheel_up()) ui.scroll -= 60;
		if (mouse_wheel_down()) ui.scroll += 60;
	}
	var reveal_key = string(ui.page) + ":" + string(menu);
	if (!can_navigate_settings_sidebar && selected >= 0 && selected < array_length(rows)
	&& (ui.last_reveal != reveal_key || ui.last_viewport != bottom - top))
		ui.scroll = clamp(ui.scroll, rows[selected].top + rows[selected].height - (bottom - top), rows[selected].top);
	ui.last_reveal = reveal_key; ui.last_viewport = bottom - top;
	ui.scroll = clamp(ui.scroll, 0, scroll_max);
	draw_set_alpha(1); draw_set_color(make_color_rgb(12, 14, 20));
	draw_rectangle(xx - 16, 0, display_get_gui_width(), hh, false);
	scr_telemetry_ui_draw_lines(header_lines, xx, 16, width, scale * 1.1, 0, top);
	draw_set_halign(fa_left); draw_set_valign(fa_top);
	scr_telemetry_ui_draw_lines(status_lines, xx, 20 + title_height, width, scale * 0.8, 0, top);
	scr_telemetry_ui_draw_content(intro_lines, xx + 8, top, scale * 0.8, top - ui.scroll, bottom);
	ui.rows = rows;
	for (var draw_row = 0; draw_row < array_length(rows); draw_row++)
	{
		var row = rows[draw_row];
		var yy = top + row.top - ui.scroll;
		if (yy >= top && yy + row.height <= bottom)
		{
			var row_id = "telemetry_row_" + string(draw_row);
			var row_text = scr_telemetry_ui_join_lines(row.lines);
			if (!is_undefined(row.checked))
			{
				var next_value = draw_menu_checkmark(xx + row.indent, yy, row_text, row_id, row.checked, row.option_default, row.help, false, width - row.indent - 44, row.height);
				if (next_value != row.checked)
				{
					scr_telemetry_ui_queue(row.action, next_value, row.key);
					menu_delay = 3;
				}
			}
			else if (draw_menu_button(xx, yy, row_text, row_id, "", c_lime, 1, width, row.icon, row.height))
			{
				scr_telemetry_ui_queue(row.action, row.value, row.key); menu_delay = 3;
			}
		}
	}
	if (body != "") scr_telemetry_ui_draw_content(body_lines, xx + 8, top, scale, top + body_top - ui.scroll, bottom);
	if (needs_scroll)
	{
		var scroll_y = bottom + 8;
		var up_id = "telemetry_row_" + string(array_length(rows));
		var down_id = "telemetry_row_" + string(array_length(rows) + 1);
		if (draw_menu_button(xx, scroll_y, scr_telemetry_text("Scroll Up"), up_id, "", c_lime, ui.scroll > 0 ? 1 : 0.5, width, optional_menu_icon(spr_icon_scroll_up))
		|| (menu == up_id && key_accept_hold && menu_delay == 0 && menu_joystick_delay == 0))
		{ ui.scroll = max(0, ui.scroll - 40); menu_delay = 3; }
		if (draw_menu_button(xx, scroll_y + 48, scr_telemetry_text("Scroll Down"), down_id, "", c_lime, ui.scroll < scroll_max ? 1 : 0.5, width, optional_menu_icon(spr_icon_scroll_down))
		|| (menu == down_id && key_accept_hold && menu_delay == 0 && menu_joystick_delay == 0))
		{ ui.scroll = min(scroll_max, ui.scroll + 40); menu_delay = 3; }
	}
	if (full_help)
	{
		var help_id = "telemetry_row_" + string(array_length(rows) + (needs_scroll ? 2 : 0));
		if (draw_menu_button(xx, hh - 52, scr_telemetry_text("Read full description"), help_id, "", c_lime, 1, width, optional_menu_icon(spr_icon_diag_details)))
			scr_telemetry_ui_queue("help", footer);
	}
	else if (footer != "")
		scr_telemetry_ui_draw_lines(footer_lines, xx, hh - footer_height, width, scale * 0.8, 0, hh - 8);
}

/// A shared clip window, rather than a moving text origin, keeps every line reachable.
function scr_telemetry_ui_draw_content(lines, xx, clip_top, scale, text_top, bottom)
{
	draw_set_halign(fa_left); draw_set_valign(fa_top);
	var step_height = ceil(string_height("W") * scale) + 8;
	for (var i = 0; i < array_length(lines); i++)
	{
		var yy = text_top + i * step_height;
		if (yy >= clip_top && yy + step_height <= bottom)
			scr_draw_text_outlined(xx, yy, lines[i], scale, c_black, c_white, 1);
	}
}
