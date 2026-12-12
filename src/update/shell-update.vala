// SPDX-License-Identifier: GPL-3.0-or-later

using Gradio;

internal Elmish.Cmd<Gradio.Message>? update_set_view (Gradio.Message msg, Gradio.AppModel model, Gradio.SearchCommands commands) {
    var set_view = msg as SetViewMessage;
    if (set_view == null)
        return null;
    bool view_changed = set_view.view != model.view;
    model.view = set_view.view;
    if (view_changed) {
        model.search.generation++;
        if (set_view.view == ViewMode.ADD_STATION) {
            model.search.query = "";
            model.search.active = false;
            model.search.results = new GLib.GenericArray<RadioStation> ();
            model.search.error = null;
            model.search.searching = false;
            model.details_visible = false;
            if (!model.config.search_filters.is_empty ()) {
                model.search.active = true;
                model.search.searching = true;
                return commands.search ("", model.search.generation);
            }
            return begin_discover (model, commands);
        }
    }
    model.details_visible = false;
    return null;
}

internal Elmish.Cmd<Gradio.Message>? update_background_playback (Gradio.Message msg, Gradio.AppModel model, Gradio.ShellCommands commands) {
    var background = msg as SetBackgroundPlaybackMessage;
    if (background == null || background.enabled == model.config.background_playback)
        return null;
    model.config.background_playback = background.enabled;
    return commands.save_config ();
}

internal Elmish.Cmd<Gradio.Message>? update_notifications (Gradio.Message msg, Gradio.AppModel model, Gradio.ShellCommands commands) {
    var notifications = msg as SetNotificationsMessage;
    if (notifications == null || notifications.enabled == model.config.notifications_enabled)
        return null;
    model.config.notifications_enabled = notifications.enabled;
    return commands.save_config ();
}

internal Elmish.Cmd<Gradio.Message>? update_cast_loss_action (Gradio.Message msg, Gradio.AppModel model, Gradio.ShellCommands commands) {
    var action = msg as SetCastLossActionMessage;
    if (action == null || action.action == model.config.cast_loss_action)
        return null;
    model.config.cast_loss_action = action.action;
    return commands.save_config ();
}

internal Elmish.Cmd<Gradio.Message>? update_resume_playback (Gradio.Message msg, Gradio.AppModel model, Gradio.ShellCommands commands) {
    var resume = msg as SetResumePlaybackMessage;
    if (resume == null || resume.enabled == model.config.resume_playback)
        return null;
    model.config.resume_playback = resume.enabled;
    return commands.save_config ();
}

internal Elmish.Cmd<Gradio.Message>? update_show_technical_info (Gradio.Message msg, Gradio.AppModel model, Gradio.ShellCommands commands) {
    var technical = msg as SetShowTechnicalInfoMessage;
    if (technical == null)
        return null;
    model.config.show_technical_info = technical.enabled;
    return commands.save_config ();
}

internal Elmish.Cmd<Gradio.Message>? update_show_status_bar (Gradio.Message msg, Gradio.AppModel model, Gradio.ShellCommands commands) {
    var status_bar = msg as SetShowStatusBarMessage;
    if (status_bar == null || status_bar.enabled == model.config.show_status_bar)
        return null;
    model.config.show_status_bar = status_bar.enabled;
    return commands.save_config ();
}

internal Elmish.Cmd<Gradio.Message>? update_player_in_header (Gradio.Message msg, Gradio.AppModel model, Gradio.ShellCommands commands) {
    var player_in_header = msg as SetPlayerInHeaderMessage;
    if (player_in_header == null ||
            player_in_header.enabled == model.config.player_in_header)
        return null;
    model.config.player_in_header = player_in_header.enabled;
    return commands.save_config ();
}

internal Elmish.Cmd<Gradio.Message>? update_volume (Gradio.Message msg, Gradio.AppModel model, Gradio.ShellCommands commands) {
    var volume = msg as SetVolumeMessage;
    if (volume == null)
        return null;
    double clamped = volume.volume.clamp (0.0, 1.0);
    model.config.volume = clamped;
    var local = commands.set_volume (clamped);
    // Only an attached session on the cast output accepts SET_VOLUME: mid
    // re-attach the socket is gone, and while CONNECTING no media session
    // exists yet, so the level stays local until the receiver reports its own.
    if (model.player.target != PlaybackTarget.CAST || !model.cast.attached ||
            model.cast.reconnecting)
        return local;
    return Commands.chain (local, commands.set_cast_volume (clamped));
}

internal Elmish.Cmd<Gradio.Message>? update_config_save_failed (Gradio.Message msg, Gradio.AppModel model) {
    var save_error = msg as ConfigSaveFailedMessage;
    if (save_error == null)
        return null;
    model.status_message = save_error.message;
    return null;
}

internal Elmish.Cmd<Gradio.Message>? update_show_details (Gradio.Message msg, Gradio.AppModel model) {
    var show = msg as ShowDetailsMessage;
    if (show == null)
        return null;
    var station = show.station ?? model.player.station;
    model.details_station = station;
    model.details_visible = station != null;
    return null;
}

internal Elmish.Cmd<Gradio.Message>? update_hide_details (Gradio.Message msg, Gradio.AppModel model) {
    model.details_visible = false;
    return null;
}

internal Elmish.Cmd<Gradio.Message>? update_restore_last_station (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    return restore_last_station (model, commands);
}

internal Elmish.Cmd<Gradio.Message>? restore_last_station (Gradio.AppModel model,
        Gradio.Commands commands) {
    if (!model.config.resume_playback || model.config.last_station_id == "")
        return null;
    var last_station = model.config.find_station (model.config.last_station_id);
    if (last_station == null)
        return null;
    bool resume_cast = model.player.target == PlaybackTarget.CAST &&
        model.cast.device_id != null;
    var cmd = updateModel (new PlayStationMessage (last_station), model, commands);
    // Set after the update so the play cannot clear the auto-resume flag.
    if (resume_cast)
        model.cast.resume_pending = true;
    return cmd;
}

internal Elmish.Cmd<Gradio.Message>? update_window_geometry (Gradio.Message msg, Gradio.AppModel model, Gradio.ShellCommands commands) {
    var geometry = msg as WindowGeometryChangedMessage;
    if (geometry == null)
        return null;
    if (geometry.width < AppConfig.MIN_WINDOW_WIDTH ||
            geometry.width > AppConfig.MAX_WINDOW_SIZE ||
            geometry.height < AppConfig.MIN_WINDOW_HEIGHT ||
            geometry.height > AppConfig.MAX_WINDOW_SIZE)
        return null;
    model.config.window_width = geometry.width;
    model.config.window_height = geometry.height;
    model.config.maximized = geometry.maximized;
    return commands.save_config ();
}

internal Elmish.Cmd<Gradio.Message>? update_set_icon_size (Gradio.Message msg, Gradio.AppModel model, Gradio.ShellCommands commands) {
    var icon_size = msg as SetIconSizeMessage;
    if (icon_size == null)
        return null;
    int size = AppConfig.normalize_icon_size (icon_size.size);
    if (size == model.config.icon_size)
        return null;
    model.config.icon_size = size;
    return commands.save_config ();
}

internal Elmish.Cmd<Gradio.Message>? update_window_close_requested (Gradio.Message msg, Gradio.AppModel model, Gradio.ShellCommands commands) {
    if (PlaybackLifecycle.should_background_on_close (
            model.config.background_playback, model.player.playing)) {
        model.window_hidden = true;
        return commands.background_on_close ();
    }
    model.window_hidden = false;
    return commands.quit_application ();
}

internal Elmish.Cmd<Gradio.Message>? update_window_raised (Gradio.Message msg, Gradio.AppModel model) {
    model.window_hidden = false;
    return null;
}
