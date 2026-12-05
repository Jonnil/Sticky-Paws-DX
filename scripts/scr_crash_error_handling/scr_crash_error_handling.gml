/// Windows IDE and exports share local details. Reports still use the bounded owner.
function scr_crash_error_handling()
{
    if (os_type == os_switch) return;
    exception_unhandled_handler(function(_exception)
    {
        // A failure in this terminal handler must not call it recursively.
        exception_unhandled_handler(undefined);
        var _details = "Sticky Paws needs to close. Original error details were unavailable.";
        try { _details = scr_crash_dialog_message("", _exception); }
        catch (_details_failure) { }
        try
        {
            var _frames = undefined;
            if (tlm_is_ready() && tlm_capture_allowed() && tlm_field_allowed("error.frames")
                && is_struct(_exception) && variable_struct_exists(_exception, "stacktrace"))
                _frames = scr_telemetry_safe_frames(_exception.stacktrace);
            tlm_capture_crash("unclassified", scr_telemetry_game_context(), _frames);
            tlm_shutdown();
        }
        catch (_reporter_failure)
        {
            // No recursive report or raw diagnostic fallback.
        }
        show_debug_message(_details);
        if (os_type == os_windows)
        {
            var _question = "Sticky Paws needs to close. Copy the full error details?";
            try { _question = scr_crash_dialog_message("", _exception, true); }
            catch (_summary_failure) { }
            if (show_question(_question))
            {
                try { clipboard_set_text(_details); }
                catch (_copy_failure) { show_message("The error details could not be copied."); }
            }
        }
        else show_message(_details);
        return 1; // Explicit terminal handler exit code; no later producer runs.
    });
}

/// Explicit authored mapping, queried only for a permitted crash capture.
/// Room names, arbitrary globals and custom-content labels are never serialized.
function scr_telemetry_game_context()
{
    if (!tlm_is_ready() || !tlm_capture_allowed()) return undefined;
    var _context = {};
    if (tlm_field_allowed("context.mode"))
    {
        if (room == rm_leveleditor) _context.mode = "editor";
        else if (room == rm_world) _context.mode = "play";
        else if (room == rm_title || room == rm_pause || room == rm_splash_screen)
            _context.mode = "menu";
    }
    if (tlm_field_allowed("context.content_origin")
        && (room == rm_title || room == rm_splash_screen))
        _context.content_origin = "none";
    return _context;
}

function scr_crash_dialog_message(_unused_log_path, _exception, _summary = false)
{
    var _details = "";
    var _message = "";
    var _location = "";
    if (is_string(_exception)) _details = _exception;
    else if (is_struct(_exception))
    {
        if (variable_struct_exists(_exception, "message") && is_string(_exception.message))
            _message = _exception.message;
        if (variable_struct_exists(_exception, "longMessage") && is_string(_exception.longMessage))
            _details = _exception.longMessage;
        if (_details == "" && variable_struct_exists(_exception, "message") && is_string(_exception.message))
            _details = _exception.message;
        if (variable_struct_exists(_exception, "script") && is_string(_exception.script) && _exception.script != "")
            _location = "Script: " + _exception.script;
        if (variable_struct_exists(_exception, "line") && is_real(_exception.line) && _exception.line >= 0)
            _location += "\nLine: " + string(_exception.line);
        if (_location != "") _details += "\n\n" + _location;
        if (variable_struct_exists(_exception, "stacktrace") && is_array(_exception.stacktrace))
        {
            var _stack = "";
            for (var _i = 0; _i < array_length(_exception.stacktrace); _i++)
                if (is_string(_exception.stacktrace[_i])) _stack += _exception.stacktrace[_i] + "\n";
            if (_stack != "") _details += "\n\nStack trace:\n" + _stack;
        }
    }
    if (string_trim(_details) == "") _details = "Original error details were unavailable.";
    if (_summary)
    {
        if (_message == "") _message = _details;
        _message = string_replace_all(string_replace_all(_message, "\r", " "), "\n", " ");
        if (string_length(_message) > 220) _message = string_copy(_message, 1, 217) + "...";
        if (string_length(_location) > 180) _location = string_copy(_location, 1, 177) + "...";
        return "Sticky Paws needs to close.\n\n" + _message + "\n\n" + _location
            + "\n\nCopy the full error details?\nThey may contain private information.";
    }
    return "Sticky Paws needs to close.\nVersion: v" + scr_get_build_date(true, true)
        + "\n\n" + _details + "\n\nReview these details before sharing. Nothing is sent from this screen.";
}

function scr_debug_preview_crash_message()
{
    if (os_type == os_switch) return;
    var _example = {message:"Example error", longMessage:"PREVIEW ONLY. No crash occurred. No file or request was created.\n\nExample error details.",
        script:"scr_debug_preview_crash_message", line:0, stacktrace:["scr_debug_preview_crash_message (line 0)"]};
    show_message(scr_crash_dialog_message("", _example));
}
