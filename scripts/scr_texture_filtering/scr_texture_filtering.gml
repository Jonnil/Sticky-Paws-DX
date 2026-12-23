/// @description Local presentation preference and one shared shortcut owner
function scr_texture_filtering(save_preference) constructor
{
    key = ord("F");
    modifiers = 5; /* Control = 1, Alt = 2, Shift = 4 */
    save_callback = save_preference;
    save_error = "";
    save_due = 0;
    dirty = false;
    armed = false;
    needs_neutral = true;
    claimed = false;
    release_pending = false;
    feedback = "";
    feedback_until = 0;

    modifier_state = function()
    {
        return ((keyboard_check(vk_control) || keyboard_check_pressed(vk_control) || keyboard_check_released(vk_control)) ? 1 : 0)
            | ((keyboard_check(vk_alt) || keyboard_check_pressed(vk_alt) || keyboard_check_released(vk_alt)) ? 2 : 0) | ((keyboard_check(vk_shift) || keyboard_check_pressed(vk_shift) || keyboard_check_released(vk_shift)) ? 4 : 0);
    }

    binding_allowed = function(candidate_key, candidate_modifiers)
    {
        /* These chords are routed before plain F/G in all three games. Other
        game/browser actions retain their bindings instead of being overwritten */
        return candidate_modifiers == 5 && (candidate_key == ord("F") || candidate_key == ord("G"));
    }

    binding_label = function()
    {
        return "Ctrl+Shift+" + chr(key);
    }

    save = function()
    {
        dirty = true;
        if (save_callback())
        {
            dirty = false;
            save_error = "";
        }
        else
        {
            save_error = "Could not save this setting. Retrying.";
            save_due = current_time + 5000;
        }
    }

    apply = function(value, persist = true, announce = false)
    {
        global.interpolate = value ? true : false;
        var supported = os_browser == browser_not_a_browser || webgl_enabled != 0;
        if (supported) gpu_set_texfilter(global.interpolate);
        if (announce)
        {
            feedback = supported ? "Interpolation: " + (global.interpolate ? "On" : "Off") : "Interpolation needs WebGL.";
            feedback_until = current_time + 1800;
        }
        show_debug_message("Texture filtering: preference=" + string(global.interpolate)
            + " gpu=" + string(gpu_get_texfilter()));
        if (persist) save();
    }

    read_open_ini = function(section)
    {
        var saved_key = ini_read_real(section, "filter_key", ord("F"));
        var saved_modifiers = ini_read_real(section, "filter_modifiers", 5);
        if (binding_allowed(saved_key, saved_modifiers))
        {
            key = saved_key;
            modifiers = saved_modifiers;
        }
        apply(ini_read_real(section, "interpolate", 1) != 0, false);
    }

    write_open_ini = function(section)
    {
        ini_write_real(section, "interpolate", global.interpolate ? 1 : 0);
        ini_write_real(section, "filter_key", key);
        ini_write_real(section, "filter_modifiers", modifiers);
    }

    set_binding_index = function(value)
    {
        var next_key = value == 1 ? ord("G") : ord("F");
        if (key == next_key && modifiers == 5) return;
        key = next_key;
        modifiers = 5;
        armed = false;
        needs_neutral = true;
        claimed = false;
        release_pending = false;
        save();
    }

    reset_binding = function()
    {
        set_binding_index(0);
    }

    neutral = function()
    {
        return !keyboard_check(vk_anykey) && !mouse_check_button(mb_left);
    }

    update = function(blocked)
    {
        if (dirty && current_time >= save_due) save();
        var focus_supported = os_type == os_windows || os_type == os_macosx
            || os_browser != browser_not_a_browser || os_type == os_gxgames;
        if ((focus_supported && !window_has_focus()) || os_is_paused())
        {
            armed = false;
            needs_neutral = true;
            claimed = false;
            release_pending = false;
            return;
        }
        /* The prior Step consumed the release. A new press in this Step can
        be deliberate, so finish the old claim before dispatching that edge */
        if (release_pending)
        {
            claimed = false;
            release_pending = false;
            if (!needs_neutral) armed = true;
        }
        if (claimed)
        {
            /* Keep ownership during the actual release frame. */
            if (!keyboard_check(key)) release_pending = true;
            return;
        }
        if (blocked)
        {
            armed = false;
            needs_neutral = true;
            return;
        }
        if (!armed)
        {
            if (neutral()) { armed = true; needs_neutral = false; }
            return;
        }
        if (keyboard_check_pressed(key) && modifier_state() == modifiers)
        {
            claimed = true;
            armed = false;
            apply(!global.interpolate, true, true);
        }
    }

    text = function(xx, yy, value, width, size = 18)
    {
        var scale = size / max(1, string_height("A"));
        draw_text_ext_transformed(xx, yy, value, -1, width / scale, scale, scale, 0);
    }

    draw = function()
    {
        var old_colour = draw_get_colour();
        var old_alpha = draw_get_alpha();
        var old_halign = draw_get_halign();
        var old_valign = draw_get_valign();
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
        draw_set_alpha(1);
        if (current_time < feedback_until || save_error != "")
        {
            draw_set_colour(c_black);
            draw_rectangle(12, display_get_gui_height() - 54, 490, display_get_gui_height() - 12, false);
            draw_set_colour(c_white);
            text(24, display_get_gui_height() - 44, save_error != "" ? save_error : feedback, 450);
        }
        draw_set_colour(old_colour);
        draw_set_alpha(old_alpha);
        draw_set_halign(old_halign);
        draw_set_valign(old_valign);
    }

    apply(true, false);
}

/// @description Do not mutate keyboard state when a more specific action owns input
function scr_texture_filtering_blocks_input()
{
    return variable_global_exists("texture_filtering")
        && global.texture_filtering.claimed;
}

/// @description Filtering shortcuts never open a separate input modal
function scr_texture_filtering_blocks_modal()
{
    return false;
}

/// @description Consume only the chord's keyboard keys while other players keep control
function scr_texture_filtering_blocks_key(key_code)
{
    if (scr_texture_filtering_blocks_modal()) return true;
    if (!variable_global_exists("texture_filtering") || !global.texture_filtering.claimed) return false;
    return key_code == global.texture_filtering.key;
}

/// @description Save only this local preference and action binding
function scr_texture_filtering_save()
{
    try
    {
        scr_save_ini_open(game_save_id + "save_file/config.ini");
        global.texture_filtering.write_open_ini("config");
        ini_close();
        switch_save_data_commit();
        return true;
    }
    catch(error)
    {
        try { ini_close(); } catch(close_error) {}
        return false;
    }
}
