// SPDX-License-Identifier: GPL-3.0-or-later

using Gradio;
using Cast;

// Receivers quantise the volume (commonly 0.05), so a duplicate report is only
// an exact repeat. Anything smaller than a step must still count as a change:
// comparing with a step-sized tolerance would swallow a real one-tap change.
private const double CAST_VOLUME_REPEAT_EPSILON = 0.001;

public Elmish.Cmd<Gradio.Message>? updateModel (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var command = update_model (msg, model, commands);
    model.library.ensure_order (model.config);
    return command;
}

private Elmish.Cmd<Gradio.Message>? update_model (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    switch (msg.kind) {
        case MessageKind.SET_VIEW:
            return update_set_view (msg, model, commands);
        case MessageKind.SEARCH_REQUESTED:
            return update_search_requested (msg, model, commands);
        case MessageKind.SEARCH_RESULTS:
            return update_search_results (msg, model, commands);
        case MessageKind.SEARCH_FAILED:
            return update_search_failed (msg, model, commands);
        case MessageKind.ADD_STATION:
            return update_add_station (msg, model, commands);
        case MessageKind.REMOVE_STATION:
            return update_remove_station (msg, model, commands);
        case MessageKind.MOVE_STATION:
            return update_move_station (msg, model, commands);
        case MessageKind.VOTE_STATION:
            return update_vote_station (msg, model, commands);
        case MessageKind.VOTE_SUCCEEDED:
            return update_vote_succeeded (msg, model);
        case MessageKind.VOTE_FAILED:
            return update_vote_failed (msg, model);
        case MessageKind.STOP_PLAYBACK:
            return update_stop_playback (msg, model, commands);
        case MessageKind.SET_BACKGROUND_PLAYBACK:
            return update_background_playback (msg, model, commands);
        case MessageKind.WINDOW_CLOSE_REQUESTED:
            return update_window_close_requested (msg, model, commands);
        case MessageKind.WINDOW_RAISED:
            return update_window_raised (msg, model, commands);
        case MessageKind.SET_NOTIFICATIONS:
            return update_notifications (msg, model, commands);
        case MessageKind.SET_CAST_LOSS_ACTION:
            return update_cast_loss_action (msg, model, commands);
        case MessageKind.IMPORT_STATIONS:
            return update_import_stations (msg, model, commands);
        case MessageKind.STATIONS_IMPORTED:
            return update_stations_imported (msg, model, commands);
        case MessageKind.IMPORT_FAILED:
            return update_import_failed (msg, model);
        case MessageKind.EXPORT_STATIONS:
            return update_export_stations (msg, model, commands);
        case MessageKind.EXPORT_SUCCEEDED:
            return update_export_succeeded (msg, model);
        case MessageKind.EXPORT_FAILED:
            return update_export_failed (msg, model);
        case MessageKind.EXPORT_PLAYLIST:
            return update_export_playlist (msg, model, commands);
        case MessageKind.SET_RESUME_PLAYBACK:
            return update_resume_playback (msg, model, commands);
        case MessageKind.RESTORE_LAST_STATION:
            return update_restore_last_station (msg, model, commands);
        case MessageKind.REQUEST_FILTER_OPTIONS:
            return update_request_filter_options (msg, model, commands);
        case MessageKind.FILTER_OPTIONS_LOADED:
            return update_filter_options (msg, model, commands);
        case MessageKind.ADD_LOCAL_STATION:
            return update_add_local_station (msg, model, commands);
        case MessageKind.UPDATE_LOCAL_STATION:
            return update_update_local_station (msg, model, commands);
        case MessageKind.OPEN_STATION_EDITOR:
            return update_open_station_editor (msg, model);
        case MessageKind.CLOSE_STATION_EDITOR:
            return update_close_station_editor (msg, model);
        case MessageKind.SET_LIBRARY_SORT:
            return update_set_library_sort (msg, model, commands);
        case MessageKind.REFRESH_LIBRARY:
            return update_refresh_library (msg, model, commands);
        case MessageKind.LIBRARY_REFRESHED:
            return update_library_refreshed (msg, model, commands);
        case MessageKind.PLAY_STATION:
            return update_play_station (msg, model, commands);
        case MessageKind.TOGGLE_PLAY:
            return update_toggle_play (msg, model, commands);
        case MessageKind.PLAYER_STATE_CHANGED:
            return update_player_state_changed (msg, model, commands);
        case MessageKind.PLAYER_METADATA_CHANGED:
            return update_player_metadata_changed (msg, model, commands);
        case MessageKind.PLAYER_ERROR:
            return update_player_error (msg, model, commands);
        case MessageKind.PLAYER_RECONNECTING:
            return update_player_reconnecting (msg, model, commands);
        case MessageKind.SHOW_DETAILS:
            return update_show_details (msg, model, commands);
        case MessageKind.HIDE_DETAILS:
            return update_hide_details (msg, model, commands);
        case MessageKind.SET_VOLUME:
            return update_volume (msg, model, commands);
        case MessageKind.SET_SHOW_TECHNICAL_INFO:
            return update_show_technical_info (msg, model, commands);
        case MessageKind.SET_SHOW_STATUS_BAR:
            return update_show_status_bar (msg, model, commands);
        case MessageKind.SET_PLAYER_IN_HEADER:
            return update_player_in_header (msg, model, commands);
        case MessageKind.CONFIG_SAVE_FAILED:
            return update_config_save_failed (msg, model, commands);
        case MessageKind.REQUEST_FAVICONS:
            return update_request_favicons (msg, model, commands);
        case MessageKind.FAVICON_LOADED:
            return update_favicon_loaded (msg, model);
        case MessageKind.FAVICON_DISCOVERED:
            return update_favicon_discovered (msg, model, commands);
        case MessageKind.CLEAR_FAVICON_CACHE:
            return update_clear_favicon_cache (msg, model, commands);
        case MessageKind.WINDOW_GEOMETRY_CHANGED:
            return update_window_geometry (msg, model, commands);
        case MessageKind.SET_ICON_SIZE:
            return update_set_icon_size (msg, model, commands);
        case MessageKind.SET_SEARCH_SORT_MODE:
            return update_set_search_sort_mode (msg, model, commands);
        case MessageKind.SET_SEARCH_FILTER:
            return update_set_search_filter (msg, model, commands);
        case MessageKind.REQUEST_DISCOVER:
            return update_request_discover (msg, model, commands);
        case MessageKind.DISCOVER_RESULTS:
            return update_discover_results (msg, model, commands);
        case MessageKind.DISCOVER_FAILED:
            return update_discover_failed (msg, model, commands);
        case MessageKind.DISCOVER_SERVER:
            return update_discover_server (msg, model, commands);
        case MessageKind.SERVER_DISCOVERED:
            return update_server_discovered (msg, model, commands);
        case MessageKind.SERVER_DISCOVERY_FAILED:
            return update_server_discovery_failed (msg, model, commands);
        case MessageKind.DISCOVER_CAST_DEVICES:
            return update_discover_cast_devices (msg, model, commands);
        case MessageKind.CAST_DEVICES_DISCOVERED:
            return update_cast_devices_discovered (msg, model, commands);
        case MessageKind.CAST_DISCOVERY_FAILED:
            return update_cast_discovery_failed (msg, model, commands);
        case MessageKind.SELECT_CAST_DEVICE:
            return update_select_cast_device (msg, model, commands);
        case MessageKind.CAST_TO_SELECTED:
            return update_cast_to_selected (msg, model, commands);
        case MessageKind.CAST_STARTED:
            return update_cast_started (msg, model, commands);
        case MessageKind.CAST_STOPPED:
            return update_cast_stopped (msg, model, commands);
        case MessageKind.CAST_FAILED:
            return update_cast_failed (msg, model, commands);
        case MessageKind.CAST_LOST:
            return update_cast_lost (msg, model, commands);
        case MessageKind.CAST_SENDER_LOST:
            return update_cast_sender_lost (msg, model, commands);
        case MessageKind.CAST_VOLUME:
            return update_cast_volume (msg, model, commands);
        case MessageKind.CAST_PAUSED:
            return update_cast_paused (msg, model, commands);
        case MessageKind.CAST_BUFFERING:
            return update_cast_buffering (msg, model, commands);
        case MessageKind.STOP_CAST:
            return update_stop_cast (msg, model, commands);
        case MessageKind.PLAY_LOCAL:
            return update_play_local (msg, model, commands);
        case MessageKind.SYNC_CAST_SESSION:
            return update_sync_cast_session (msg, model, commands);
        case MessageKind.CAST_SESSION_DETECTED:
            return update_cast_session_detected (msg, model, commands);
        case MessageKind.CAST_ADOPTED:
            return update_cast_adopted (msg, model, commands);
        case MessageKind.CAST_ADOPT_FAILED:
            return update_cast_adopt_failed (msg, model, commands);
        case MessageKind.CAST_METADATA:
            return update_cast_metadata (msg, model, commands);
        case MessageKind.SET_CAST_KEEP_ON_QUIT:
            return update_set_cast_keep_on_quit (msg, model, commands);
        case MessageKind.SET_CAST_TRACK_TITLES:
            return update_set_cast_track_titles (msg, model, commands);
        case MessageKind.SET_CAST_TRACK_TITLES_INTERVAL:
            return update_set_cast_track_titles_interval (msg, model, commands);
    }

    // No default: valac warns if a MessageKind has no case. The assertion
    // still catches an impossible unknown kind at runtime.
    assert_not_reached ();
}

private Elmish.Cmd<Gradio.Message>? update_set_view (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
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

private Elmish.Cmd<Gradio.Message>? update_background_playback (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var background = msg as SetBackgroundPlaybackMessage;
    if (background == null || background.enabled == model.config.background_playback)
        return null;
    model.config.background_playback = background.enabled;
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_notifications (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var notifications = msg as SetNotificationsMessage;
    if (notifications == null || notifications.enabled == model.config.notifications_enabled)
        return null;
    model.config.notifications_enabled = notifications.enabled;
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_cast_loss_action (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var action = msg as SetCastLossActionMessage;
    if (action == null || action.action == model.config.cast_loss_action)
        return null;
    model.config.cast_loss_action = action.action;
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_resume_playback (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var resume = msg as SetResumePlaybackMessage;
    if (resume == null || resume.enabled == model.config.resume_playback)
        return null;
    model.config.resume_playback = resume.enabled;
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_show_technical_info (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var technical = msg as SetShowTechnicalInfoMessage;
    if (technical == null)
        return null;
    model.config.show_technical_info = technical.enabled;
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_show_status_bar (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var status_bar = msg as SetShowStatusBarMessage;
    if (status_bar == null || status_bar.enabled == model.config.show_status_bar)
        return null;
    model.config.show_status_bar = status_bar.enabled;
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_player_in_header (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var player_in_header = msg as SetPlayerInHeaderMessage;
    if (player_in_header == null ||
            player_in_header.enabled == model.config.player_in_header)
        return null;
    model.config.player_in_header = player_in_header.enabled;
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_volume (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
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

private Elmish.Cmd<Gradio.Message>? update_config_save_failed (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var save_error = msg as ConfigSaveFailedMessage;
    if (save_error == null)
        return null;
    model.status_message = save_error.message;
    return null;
}

// Layer 2 is optional: when enabled, a silent local pipeline reads the
// casted stream's ICY tags because the receiver exposes no metadata.
private Elmish.Cmd<Gradio.Message>? update_show_details (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var show = msg as ShowDetailsMessage;
    if (show == null)
        return null;
    var station = show.station ?? model.player.station;
    model.details_station = station;
    model.details_visible = station != null;
    return null;
}

private Elmish.Cmd<Gradio.Message>? update_hide_details (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    model.details_visible = false;
    return null;
}

private Elmish.Cmd<Gradio.Message>? update_restore_last_station (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    return restore_last_station (model, commands);
}

private Elmish.Cmd<Gradio.Message>? restore_last_station (Gradio.AppModel model,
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

private CastStatus cast_status_for_player_state (string state) {
    switch (state) {
        case "PAUSED":
            return CastStatus.PAUSED;
        case "BUFFERING":
            return CastStatus.BUFFERING;
        default:
            return CastStatus.PLAYING;
    }
}

private RadioStation make_cast_station (CastSessionDetectedMessage detected) {
    var station = new RadioStation ();
    station.id = RadioStation.new_local_id ();
    station.name = detected.title != "" ? detected.title
        : station_name_for_url (detected.content_id);
    station.url = detected.content_id;
    station.original_url = detected.content_id;
    station.is_local = true;
    return station;
}

private string station_name_for_url (string url) {
    try {
        var uri = Uri.parse (url, UriFlags.NONE);
        if (uri != null) {
            var host = uri.get_host ();
            var path = uri.get_path ();
            if (host != "")
                return path == "" || path == "/" ? host : host + path;
        }
    } catch (GLib.Error e) {
    }
    return url;
}

private string cast_remote_label (CastSessionDetectedMessage detected) {
    var app = detected.app_name != "" ? detected.app_name : _("cast device");
    if (detected.title != "")
        return _("%s is casting: %s").printf (app, detected.title);
    if (detected.player_state == "PAUSED")
        return _("%s is casting (paused)").printf (app);
    return _("%s is casting").printf (app);
}

private Elmish.Cmd<Gradio.Message>? update_window_geometry (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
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

private Elmish.Cmd<Gradio.Message>? update_set_icon_size (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var icon_size = msg as SetIconSizeMessage;
    if (icon_size == null)
        return null;
    int size = AppConfig.normalize_icon_size (icon_size.size);
    if (size == model.config.icon_size)
        return null;
    model.config.icon_size = size;
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_window_close_requested (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    if (PlaybackLifecycle.should_background_on_close (
            model.config.background_playback, model.player.playing)) {
        model.window_hidden = true;
        return commands.background_on_close ();
    }
    model.window_hidden = false;
    return commands.quit_application ();
}

private Elmish.Cmd<Gradio.Message>? update_window_raised (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    model.window_hidden = false;
    return null;
}

// The sender socket dropped, but the receiver may still be playing: probe and
// re-attach instead of tearing the cast down.
