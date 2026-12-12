// SPDX-License-Identifier: GPL-3.0-or-later

using Gradio;
using Cast;

// Receivers quantise the volume (commonly 0.05), so a duplicate report is only
// an exact repeat. Anything smaller than a step must still count as a change:
// comparing with a step-sized tolerance would swallow a real one-tap change.
private const double CAST_VOLUME_REPEAT_EPSILON = 0.001;

private Elmish.Cmd<Gradio.Message>? stop_and_leave_background (Gradio.AppModel model,
        Gradio.Commands commands, Elmish.Cmd<Gradio.Message>? stop_cmd) {
    var release = commands.release_background ();
    var quit = model.window_hidden ? commands.quit_application () : null;
    model.window_hidden = false;
    return Gradio.Commands.chain (stop_cmd, Gradio.Commands.chain (release, quit));
}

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

private Elmish.Cmd<Gradio.Message>? update_play_station (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var play = msg as PlayStationMessage;
    if (play == null)
        return null;
    model.player.station = play.station;
    model.config.last_station_id = play.station.id;
    model.player.stream_url = play.station.url;
    model.player.playing = true;
    model.player.playback_stopped = false;
    model.player.playback_failed = false;
    model.player.stream_title = "";
    model.player.stream_bitrate = 0;
    model.player.status = _("Connecting…");
    model.player.last_notified_title = "";
    var report = play.station.is_local
        ? null
        : commands.report_click (play.station.id);
    // No notification: the first metadata tick announces the station.
    // last_notified_title is reset above so it always fires.
    if (model.player.target == PlaybackTarget.CAST &&
            model.cast.device_id != null) {
        model.config.cast_mode = true;
        model.cast.status = CastStatus.CONNECTING;
        model.cast.attached = false;
        model.cast.reconnecting = false;
        model.cast.reconnect_attempts = 0;
        model.cast.device_volume = -1.0;
        model.cast.remote_label = "";
        model.cast.pending_label = "";
        // User action wins over a pending auto-resume.
        model.cast.resume_pending = false;
        model.cast.retry_on_discovery = false;
        return Commands.chain (commands.stop_cast_metadata (),
            Commands.chain (commands.save_config (),
                Commands.chain (commands.stop (),
                    Commands.chain (commands.cast (model.cast.device_id,
                            model.cast.effective_host (), model.cast.effective_port (),
                            model.player.stream_url),
                        Commands.chain (commands.inhibit_sleep (), report)))));
    }
    model.cast.remote_label = "";
    model.cast.pending_label = "";
    return Commands.chain (commands.save_config (),
        Commands.chain (commands.play (play.station),
            Commands.chain (commands.inhibit_sleep (), report)));
}

private Elmish.Cmd<Gradio.Message>? update_toggle_play (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    // No stream yet (cast mode restored from config, nothing played this
    // session): there is nothing to LOAD, so fall through to the local path,
    // which ignores the toggle while no station is selected.
    if (model.player.target == PlaybackTarget.CAST &&
            model.cast.device_id != null && model.player.stream_url != "") {
        // Nothing can reach the receiver mid-re-attach, and tearing the cast
        // down would orphan a session that may still be playing.
        if (model.cast.reconnecting)
            return null;
        if (model.player.playing) {
            if (model.cast.attached) {
                // A live session: pause it instead of stopping and restarting.
                // The model commits to PAUSED only when the device reports it.
                return commands.pause_cast (model.cast.device_id);
            }
            model.player.playing = false;
            model.player.playback_stopped = true;
            model.player.playback_failed = false;
            model.player.stream_title = "";
            model.player.stream_bitrate = 0;
            model.player.status = "";
            model.cast.status = CastStatus.STOPPED;
            model.cast.attached = false;
            model.cast.remote_label = "";
            model.cast.pending_label = "";
            model.cast.resume_pending = false;
            model.cast.retry_on_discovery = false;
            model.cast.error = "";
            model.player.target = PlaybackTarget.LOCAL;
            model.config.cast_mode = false;
            return Commands.chain (commands.save_config (),
                Commands.chain (commands.stop_cast_metadata (),
                    Commands.chain (commands.stop_cast (model.cast.device_id,
                        model.cast.effective_host (), model.cast.effective_port ()),
                        commands.release_sleep ())));
        }
        if (model.cast.attached) {
            model.player.playing = true;
            model.player.playback_stopped = false;
            model.player.playback_failed = false;
            model.player.status = _("Connecting…");
            model.cast.status = CastStatus.CONNECTING;
            model.cast.device_volume = -1.0;
            return Commands.chain (
                commands.resume_cast (model.cast.device_id),
                commands.inhibit_sleep ());
        }
        model.player.playing = true;
        model.player.playback_stopped = false;
        model.player.playback_failed = false;
        model.player.status = _("Connecting…");
        model.cast.status = CastStatus.CONNECTING;
        model.cast.device_volume = -1.0;
        model.config.cast_mode = true;
        // User action wins over a pending auto-resume.
        model.cast.resume_pending = false;
        model.cast.retry_on_discovery = false;
        return Commands.chain (commands.save_config (),
            Commands.chain (commands.cast (model.cast.device_id,
                model.cast.effective_host (), model.cast.effective_port (),
                model.player.stream_url), commands.inhibit_sleep ()));
    }
    if (model.player.station == null)
        return null;
    model.player.playing = !model.player.playing;
    if (model.player.playing) {
        model.player.playback_stopped = false;
        model.player.playback_failed = false;
        model.player.status = _("Connecting…");
        return Commands.chain (commands.play (model.player.station),
            commands.inhibit_sleep ());
    }
    // A toggle from playing is a pause: live radio cannot buffer, so the
    // pipeline stops but MPRIS reports "Paused". STOP_PLAYBACK marks stopped.
    model.player.playback_failed = false;
    model.player.stream_title = "";
    model.player.stream_bitrate = 0;
    model.player.status = "";
    return stop_and_leave_background (model, commands,
        Commands.chain (commands.stop (), commands.release_sleep ()));
}

private Elmish.Cmd<Gradio.Message>? update_stop_playback (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    if (model.cast.reconnecting)
        return null;
    if (model.player.target == PlaybackTarget.CAST &&
            model.cast.device_id != null) {
        model.player.playing = false;
        model.player.playback_stopped = true;
        model.player.playback_failed = false;
        model.player.stream_title = "";
        model.player.stream_bitrate = 0;
        model.player.status = "";
        model.cast.status = CastStatus.STOPPED;
        model.cast.attached = false;
        model.cast.remote_label = "";
        model.cast.pending_label = "";
        model.cast.resume_pending = false;
        model.cast.retry_on_discovery = false;
        model.cast.error = "";
        model.player.target = PlaybackTarget.LOCAL;
        model.config.cast_mode = false;
        return Commands.chain (commands.save_config (),
            Commands.chain (commands.stop_cast_metadata (),
                Commands.chain (commands.stop_cast (model.cast.device_id,
                    model.cast.effective_host (), model.cast.effective_port ()),
                    commands.release_sleep ())));
    }
    model.player.playing = false;
    model.player.playback_stopped = true;
    model.player.playback_failed = false;
    model.player.stream_title = "";
    model.player.stream_bitrate = 0;
    model.player.status = "";
    return stop_and_leave_background (model, commands,
        Commands.chain (commands.stop (), commands.release_sleep ()));
}

private Elmish.Cmd<Gradio.Message>? update_player_state_changed (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var state = msg as PlayerStateChangedMessage;
    if (state == null)
        return null;
    // Local player teardown during cast must not release the cast inhibitor.
    if (model.player.target == PlaybackTarget.CAST)
        return null;
    model.player.playing = state.playing;
    if (state.playing) {
        model.player.playback_stopped = false;
        model.player.playback_failed = false;
        // Steady playback needs no status: the stop icon says it all.
        model.player.status = "";
        return commands.inhibit_sleep ();
    } else {
        model.player.stream_title = "";
        model.player.stream_bitrate = 0;
        if (!model.player.playback_failed)
            model.player.status = "";
        return commands.release_sleep ();
    }
}

private Elmish.Cmd<Gradio.Message>? update_player_metadata_changed (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var metadata = msg as PlayerMetadataChangedMessage;
    // Local player tags describe local output only: the receiver owns the title.
    if (metadata == null || !model.player.playing ||
            model.player.target != PlaybackTarget.LOCAL)
        return null;
    model.player.stream_bitrate = metadata.bitrate;
    return apply_stream_metadata (model, commands, metadata.title);
}

private Elmish.Cmd<Gradio.Message>? update_cast_metadata (Gradio.Message msg,
        Gradio.AppModel model, Gradio.Commands commands) {
    var metadata = msg as CastMetadataMessage;
    if (metadata == null || metadata.device_id != model.cast.device_id)
        return null;
    if (model.cast.reconnecting)
        return null;
    if (!model.config.cast_track_titles)
        return null;
    if (!model.player.playing || model.player.target != PlaybackTarget.CAST)
        return null;
    // A status without media.metadata never erases the shown title.
    if (metadata.title == "")
        return null;
    return apply_stream_metadata (model, commands, metadata.title);
}

// Layer 2 is optional: when enabled, a silent local pipeline reads the
// casted stream's ICY tags because the receiver exposes no metadata.
private Elmish.Cmd<Gradio.Message>? start_cast_metadata_if_enabled (
        Gradio.AppModel model, Gradio.Commands commands) {
    if (!model.config.cast_track_titles || model.player.stream_url == "" ||
            model.cast.device_id == null || model.cast.device_id == "")
        return null;
    return commands.start_cast_metadata (model.cast.device_id,
        model.player.stream_url);
}

private Elmish.Cmd<Gradio.Message>? apply_stream_metadata (Gradio.AppModel model,
        Gradio.Commands commands, string title) {
    model.player.stream_title = title;
    model.player.track_history = PlaybackLifecycle.push_track_title (
        model.player.track_history, title, PlaybackLifecycle.TRACK_HISTORY_LIMIT);
    if (model.config.notifications_enabled && model.player.station != null &&
            title != "" && title != model.player.last_notified_title) {
        model.player.last_notified_title = title;
        return commands.notify_now_playing (model.player.station.name, title);
    }
    return null;
}

private Elmish.Cmd<Gradio.Message>? update_player_error (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var error = msg as PlayerErrorMessage;
    if (error == null)
        return null;
    if (model.player.target == PlaybackTarget.CAST)
        return null;
    model.player.playing = false;
    model.player.playback_failed = true;
    model.player.playback_stopped = true;
    model.player.stream_title = "";
    model.player.stream_bitrate = 0;
    model.player.status = error.message;
    var release = commands.release_sleep ();
    var notify = model.config.notifications_enabled
        ? commands.notify_error (error.message)
        : null;
    if (model.window_hidden)
        return stop_and_leave_background (model, commands,
            Commands.chain (release, notify));
    return Commands.chain (release, notify);
}

private Elmish.Cmd<Gradio.Message>? update_player_reconnecting (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var reconnecting = msg as PlayerReconnectingMessage;
    if (reconnecting == null)
        return null;
    if (model.player.target == PlaybackTarget.CAST)
        return null;
    model.player.playing = false;
    model.player.playback_failed = false;
    model.player.stream_title = "";
    model.player.stream_bitrate = 0;
    model.player.status = reconnecting.message;
    return commands.release_sleep ();
}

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

private Elmish.Cmd<Gradio.Message>? update_sync_cast_session (
        Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    if (model.cast.device_id == null || model.cast.device_id == "" ||
            model.cast.host == "")
        return restore_last_station (model, commands);
    model.cast.remote_label = "";
    model.cast.pending_label = "";
    var probe = commands.sync_cast (model.cast.device_id, model.cast.host,
        model.cast.port);
    if (model.player.target != PlaybackTarget.CAST) {
        // Local output does not need to wait for the probe. Start the restore
        // now; a live cast session detected in parallel is shown as remote.
        return Commands.chain (restore_last_station (model, commands), probe);
    }
    return probe;
}

private Elmish.Cmd<Gradio.Message>? update_cast_session_detected (
        Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var detected = msg as CastSessionDetectedMessage;
    if (detected == null || detected.device_id != model.cast.device_id)
        return null;
    // The probe result must resolve the reconnect either way: no controllable
    // session is a real loss, an adoptable one falls through to the adoption
    // below even when the status still reads CONNECTING.
    if (model.cast.reconnecting) {
        bool adoptable = detected.content_id != "" &&
            UrlUtil.is_http_url (detected.content_id);
        if (!adoptable)
            return updateModel (new CastLostMessage (detected.device_id,
                _("Device disconnected")), model, commands);
    } else if (model.cast.attached ||
            (model.player.target == PlaybackTarget.CAST &&
             model.cast.status == CastStatus.CONNECTING)) {
        // The user started casting while the probe was in flight: never
        // replace the station that is currently connecting with an older
        // detected session.
        return null;
    }
    if (detected.content_id == "") {
        if (detected.player_state == "") {
            // Nothing is playing on the device. Do not restart what the startup
            // restore already started or the user has since stopped.
            if (model.player.playing || model.cast.attached ||
                    model.player.station != null || model.player.playback_stopped ||
                    model.player.playback_failed)
                return null;
            return restore_last_station (model, commands);
        }
        // A live session whose URL is not exposed: show it, never re-LOAD.
        model.cast.remote_label = cast_remote_label (detected);
        return null;
    }
    if (!UrlUtil.is_http_url (detected.content_id)) {
        model.cast.remote_label = cast_remote_label (detected);
        return null;
    }
    if (model.player.target != PlaybackTarget.CAST && model.player.playing) {
        // Local playback is running: report the session without hijacking it
        // or adding an unrequested station to the library.
        model.cast.remote_label = cast_remote_label (detected);
        return null;
    }
    var station = model.config.find_station_by_url (detected.content_id);
    Elmish.Cmd<Gradio.Message>? add = null;
    if (station == null) {
        station = make_cast_station (detected);
        model.config.add_station (station);
        model.library.invalidate ();
        add = commands.save_config ();
    }
    // Nothing is playing locally, so a live session on the configured device
    // is adopted even if the last output was local.
    bool same_stream = model.player.stream_url == detected.content_id;
    model.player.target = PlaybackTarget.CAST;
    model.config.cast_mode = true;
    model.player.station = station;
    model.player.stream_url = detected.content_id;
    model.config.last_station_id = station.id;
    model.player.playback_stopped = false;
    model.player.playback_failed = false;
    // The socket stays down until the adoption lands, so a re-attach must keep
    // saying so instead of dropping back to the station's secondary text.
    if (!model.cast.reconnecting)
        model.player.status = "";
    // Most receivers expose no metadata: an empty probe title never erases the
    // ICY title already shown for the same stream.
    if (detected.title != "") {
        model.player.stream_title = detected.title;
        model.player.last_notified_title = detected.title;
    } else if (!same_stream) {
        model.player.stream_title = "";
        model.player.last_notified_title = "";
    }
    model.player.stream_bitrate = 0;
    model.cast.status = CastStatus.CONNECTING;
    model.cast.error = "";
    model.cast.remote_label = "";
    // Promote to the popover label only if adoption actually fails.
    model.cast.pending_label = cast_remote_label (detected);
    model.player.playing = true;
    var adopt = commands.adopt_cast (model.cast.device_id,
        model.cast.effective_host (), model.cast.effective_port (), detected.content_id);
    return Commands.chain (add ?? commands.save_config (),
        Commands.chain (adopt, commands.inhibit_sleep ()));
}

private Elmish.Cmd<Gradio.Message>? update_cast_adopted (
        Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var adopted = msg as CastAdoptedMessage;
    if (adopted == null || adopted.device_id != model.cast.device_id)
        return null;
    model.cast.attached = true;
    // A re-attach stopped the poller, so it must be restarted even when a title
    // is already shown; a running one would not re-emit the title it remembers.
    bool reattached = model.cast.reconnecting;
    model.cast.reconnecting = false;
    model.cast.remote_label = "";
    model.cast.pending_label = "";
    model.cast.resume_pending = false;
    model.cast.retry_on_discovery = false;
    model.player.playback_stopped = false;
    model.player.playback_failed = false;
    model.cast.error = "";
    model.player.status = adopted.player_state == "PAUSED"
        ? _("Paused on cast device") : "";
    model.cast.status = cast_status_for_player_state (adopted.player_state);
    model.player.playing = adopted.player_state != "PAUSED" &&
        adopted.player_state != "IDLE";
    // A live adopted session gets the silent metadata reader right away.
    Elmish.Cmd<Gradio.Message>? metadata = null;
    if (model.player.playing) {
        var start = start_cast_metadata_if_enabled (model, commands);
        metadata = (reattached || model.player.stream_title == "")
            ? Commands.chain (commands.stop_cast_metadata (), start)
            : start;
    }
    var sleep = model.player.playing
        ? commands.inhibit_sleep () : commands.release_sleep ();
    return Commands.chain (sleep, metadata);
}

private Elmish.Cmd<Gradio.Message>? update_cast_adopt_failed (
        Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var failed = msg as CastAdoptFailedMessage;
    if (failed == null || failed.device_id != model.cast.device_id)
        return null;
    if (model.cast.reconnecting)
        return updateModel (new CastLostMessage (failed.device_id,
            _("Cast connection lost")), model, commands);
    bool was_cast = model.player.target == PlaybackTarget.CAST;
    model.cast.status = CastStatus.READY;
    model.cast.attached = false;
    if (was_cast) {
        model.player.playing = false;
        model.player.playback_stopped = true;
        model.player.status = "";
        model.player.stream_title = "";
        model.player.stream_bitrate = 0;
        model.player.last_notified_title = "";
    }
    model.cast.resume_pending = false;
    model.cast.retry_on_discovery = false;
    // The remote session cannot be controlled, so return to the local output.
    // Keep the detection label as show-only; never re-LOAD a stream that may
    // still be playing on the device.
    model.player.target = PlaybackTarget.LOCAL;
    model.config.cast_mode = false;
    if (model.cast.pending_label != "")
        model.cast.remote_label = model.cast.pending_label;
    model.cast.pending_label = "";
    return Commands.chain (commands.save_config (),
        Commands.chain (commands.stop_cast_metadata (),
            was_cast ? commands.release_sleep () : null));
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

private Elmish.Cmd<Gradio.Message>? update_set_cast_track_titles_interval (
        Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var set = msg as SetCastTrackTitlesIntervalMessage;
    if (set == null)
        return null;
    int seconds = AppConfig.normalize_track_titles_interval (set.seconds);
    if (seconds == model.config.cast_track_titles_interval)
        return null;
    model.config.cast_track_titles_interval = seconds;
    var save = commands.save_config ();
    if (model.config.cast_track_titles && model.cast.attached && model.player.playing)
        return Commands.chain (save,
            commands.set_cast_metadata_interval (seconds));
    return save;
}

private Elmish.Cmd<Gradio.Message>? update_set_cast_keep_on_quit (
        Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var set = msg as SetCastKeepOnQuitMessage;
    if (set == null || set.enabled == model.config.cast_keep_on_quit)
        return null;
    model.config.cast_keep_on_quit = set.enabled;
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_set_cast_track_titles (
        Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var set = msg as SetCastTrackTitlesMessage;
    if (set == null || set.enabled == model.config.cast_track_titles)
        return null;
    model.config.cast_track_titles = set.enabled;
    var save = commands.save_config ();
    if (!set.enabled) {
        // Do not leave the last ICY title on screen after the poller stops.
        if (model.cast.attached || model.cast_is_active ())
            model.player.stream_title = "";
        model.player.last_notified_title = "";
        return Commands.chain (save, commands.stop_cast_metadata ());
    }
    if (model.cast.attached && model.player.playing)
        return Commands.chain (save, start_cast_metadata_if_enabled (model, commands));
    return save;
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

private Elmish.Cmd<Gradio.Message>? update_discover_cast_devices (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    // Do not replace a live cast state with DISCOVERING: the results and the
    // failure path would otherwise make an audible session look inactive.
    if (model.cast_is_active () || model.cast.attached)
        return null;
    model.cast.status = CastStatus.DISCOVERING;
    model.cast.error = "";
    return commands.discover_cast ();
}

private Elmish.Cmd<Gradio.Message>? update_cast_devices_discovered (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var discovered = msg as CastDevicesDiscoveredMessage;
    if (discovered == null)
        return null;
    model.cast.devices = discovered.devices;
    if (model.cast.retry_on_discovery) {
        model.cast.retry_on_discovery = false;
        // The user switched to local playback while discovery was in flight.
        if (model.player.target != PlaybackTarget.CAST) {
            model.cast.resume_pending = false;
            return null;
        }
        CastDevice? device = null;
        foreach (var candidate in model.cast.devices) {
            if (candidate.id == model.cast.device_id) {
                device = candidate;
                break;
            }
        }
        if (device != null && model.player.stream_url != "") {
            model.cast.host = device.host;
            model.cast.port = device.port > 0 ? device.port : 8009;
            model.config.cast_host = model.cast.host;
            model.config.cast_port = model.cast.port;
            model.cast.status = CastStatus.CONNECTING;
            model.cast.error = "";
            model.cast.attached = false;
            // A fresh cast connects again, so a stale re-attach flag would keep
            // the controls inert.
            model.cast.reconnecting = false;
            model.player.playing = true;
            model.player.playback_stopped = false;
            model.player.playback_failed = false;
            model.player.status = _("Connecting…");
            return Commands.chain (commands.save_config (),
                Commands.chain (commands.cast (device.id, device.host,
                    model.cast.port, model.player.stream_url),
                    commands.inhibit_sleep ()));
        }
        model.cast.status = CastStatus.FAILED;
        model.cast.error = device != null
            ? _("Nothing is playing") : _("Cast device not found");
        model.player.playing = false;
        model.player.playback_stopped = true;
        model.player.status = model.cast.error;
        return commands.release_sleep ();
    }
    // A preserved state (PLAYING, PAUSED, BUFFERING, CONNECTING, LOST) keeps
    // its reason; only a recomputed state clears it.
    if (model.cast.status != CastStatus.PLAYING &&
            model.cast.status != CastStatus.BUFFERING &&
            model.cast.status != CastStatus.CONNECTING &&
            model.cast.status != CastStatus.PAUSED &&
            model.cast.status != CastStatus.LOST) {
        model.cast.status = model.cast.devices.length > 0
            ? CastStatus.READY : CastStatus.IDLE;
        model.cast.error = "";
    }
    // Discovery refreshes the saved address after a DHCP change.
    Elmish.Cmd<Gradio.Message>? save = null;
    int selected = CastDevice.index_of (model.cast.devices,
        model.cast.device_id ?? "");
    if (selected >= 0) {
        var device = model.cast.devices[selected];
        int port = device.port > 0 ? device.port : model.cast.port;
        bool moved = device.host != "" && device.host != model.cast.host;
        bool renamed = device.name != "" &&
            device.name != (model.cast.device_name ?? "");
        if (moved || renamed || port != model.cast.port) {
            model.cast.device_name = device.name != ""
                ? device.name : model.cast.device_name;
            model.cast.host = device.host != ""
                ? device.host : model.cast.host;
            model.cast.port = port;
            model.config.cast_device_name = model.cast.device_name ?? "";
            model.config.cast_host = model.cast.host;
            model.config.cast_port = model.cast.port;
            save = commands.save_config ();
        }
    }
    return save;
}

private Elmish.Cmd<Gradio.Message>? update_cast_discovery_failed (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var failed = msg as CastDiscoveryFailedMessage;
    if (model.cast_is_active () || model.cast.attached)
        return null;
    bool retry = model.cast.retry_on_discovery;
    model.cast.status = CastStatus.FAILED;
    model.cast.error = failed != null ? failed.error : _("Cast discovery failed");
    model.cast.retry_on_discovery = false;
    model.cast.resume_pending = false;
    // A failed auto-resume holds the inhibitor for the retry; release it now.
    if (retry)
        return commands.release_sleep ();
    return null;
}

private Elmish.Cmd<Gradio.Message>? update_select_cast_device (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var selected = msg as SelectCastDeviceMessage;
    if (selected == null)
        return null;
    // Changing the identity mid-cast would drop later loss messages from the
    // device that is actually playing.
    if (model.cast_is_active () || model.cast.attached)
        return null;
    model.cast.device_id = selected.device_id;
    model.cast.device_name = selected.device_name;
    model.cast.host = selected.device_host;
    model.cast.port = selected.device_port > 0 ? selected.device_port : 8009;
    model.cast.attached = false;
    model.cast.device_volume = -1.0;
    model.cast.remote_label = "";
    model.config.cast_device_id = model.cast.device_id;
    model.config.cast_device_name = model.cast.device_name;
    model.config.cast_host = model.cast.host;
    model.config.cast_port = model.cast.port;
    if (model.cast.status != CastStatus.PLAYING &&
            model.player.target != PlaybackTarget.CAST)
        model.cast.status = CastStatus.READY;
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_cast_to_selected (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    if (model.cast.device_id == null || model.cast.device_id == "") {
        model.cast.status = CastStatus.FAILED;
        model.cast.error = _("Select a device first");
        return null;
    }
    if (model.player.stream_url == "") {
        model.cast.status = CastStatus.FAILED;
        model.cast.error = _("Nothing is playing");
        return null;
    }
    var host = model.cast.effective_host ();
    var port = model.cast.effective_port ();
    if (host == "") {
        model.cast.status = CastStatus.FAILED;
        model.cast.error = _("Device address is unknown. Discover devices again.");
        return null;
    }
    model.player.target = PlaybackTarget.CAST;
    model.config.cast_mode = true;
    model.cast.status = CastStatus.CONNECTING;
    model.cast.reconnecting = false;
    model.cast.reconnect_attempts = 0;
    model.cast.device_volume = -1.0;
    model.cast.error = "";
    model.cast.remote_label = "";
    model.cast.pending_label = "";
    // User action wins over a pending auto-resume.
    model.cast.resume_pending = false;
    model.cast.retry_on_discovery = false;
    model.player.playing = true;
    model.player.playback_stopped = false;
    model.player.playback_failed = false;
    model.player.status = _("Connecting…");
    return Commands.chain (commands.save_config (),
        Commands.chain (commands.stop (),
            Commands.chain (commands.cast (model.cast.device_id, host, port,
                model.player.stream_url), commands.inhibit_sleep ())));
}

private Elmish.Cmd<Gradio.Message>? update_cast_started (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var started = msg as CastStartedMessage;
    if (started == null || started.device_id != model.cast.device_id)
        return null;
    model.cast.status = CastStatus.PLAYING;
    model.player.playing = true;
    model.player.status = "";
    model.cast.attached = true;
    model.cast.resume_pending = false;
    model.cast.retry_on_discovery = false;
    model.cast.reconnecting = false;
    return Commands.chain (commands.inhibit_sleep (),
        start_cast_metadata_if_enabled (model, commands));
}

private Elmish.Cmd<Gradio.Message>? update_cast_stopped (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    // A stop from an earlier session must not tear down the current one.
    var stopped = msg as CastStoppedMessage;
    if (stopped == null || stopped.device_id != model.cast.device_id)
        return null;
    bool was_cast = model.player.target == PlaybackTarget.CAST;
    bool had_cast_mode = model.config.cast_mode;
    model.cast.status = CastStatus.STOPPED;
    model.cast.attached = false;
    model.cast.reconnecting = false;
    model.cast.reconnect_attempts = 0;
    model.cast.device_volume = -1.0;
    model.cast.remote_label = "";
    model.cast.pending_label = "";
    model.cast.resume_pending = false;
    model.cast.retry_on_discovery = false;
    model.cast.error = "";
    // The stop command can complete after PlayLocal already started the local
    // player; only tear down playback when the cast was still the target.
    if (was_cast) {
        model.player.playing = false;
        model.player.playback_stopped = true;
        model.player.stream_title = "";
        model.player.stream_bitrate = 0;
        model.player.status = "";
    }
    // Stopped is a stop, not a loss: return to local output so Play starts
    // locally instead of reviving the finished cast.
    model.player.target = PlaybackTarget.LOCAL;
    model.config.cast_mode = false;
    var save = had_cast_mode ? commands.save_config () : null;
    var stop_meta = commands.stop_cast_metadata ();
    if (was_cast)
        return Commands.chain (save,
            Commands.chain (stop_meta, commands.release_sleep ()));
    return Commands.chain (save, stop_meta);
}

private Elmish.Cmd<Gradio.Message>? update_cast_failed (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    // A failure from an earlier session must not clear the current one's state.
    var failed = msg as CastFailedMessage;
    if (failed == null || failed.device_id != model.cast.device_id)
        return null;
    bool casting = model.player.target == PlaybackTarget.CAST;
    model.cast.status = CastStatus.FAILED;
    model.cast.attached = false;
    model.cast.reconnecting = false;
    model.cast.reconnect_attempts = 0;
    model.cast.device_volume = -1.0;
    model.cast.error = failed.error;
    if (casting) {
        model.player.playing = false;
        model.player.playback_stopped = true;
        model.player.stream_title = "";
        model.player.stream_bitrate = 0;
        model.player.status = "";
        model.cast.remote_label = "";
        model.cast.pending_label = "";
    }
    bool retry = model.cast.resume_pending;
    model.cast.resume_pending = false;
    Elmish.Cmd<Gradio.Message> stop_meta = commands.stop_cast_metadata ();
    if (casting && retry && model.cast.device_id != null) {
        model.cast.retry_on_discovery = true;
        model.cast.status = CastStatus.DISCOVERING;
        model.cast.error = "";
        return Commands.chain (stop_meta, commands.discover_cast ());
    }
    if (casting)
        return Commands.chain (stop_meta, commands.release_sleep ());
    return stop_meta;
}

private Elmish.Cmd<Gradio.Message>? update_cast_lost (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var lost = msg as CastLostMessage;
    if (lost == null || model.player.target != PlaybackTarget.CAST ||
            lost.device_id != model.cast.device_id)
        return null;
    model.cast.status = CastStatus.LOST;
    model.cast.attached = false;
    model.cast.reconnecting = false;
    model.cast.reconnect_attempts = 0;
    model.cast.device_volume = -1.0;
    model.cast.error = lost.error;
    // The auto-resume attempt is over: a later cast failure must not trigger
    // another discovery round.
    model.cast.resume_pending = false;
    model.cast.retry_on_discovery = false;
    if (model.config.cast_loss_action == CastLossAction.PLAY_LOCAL &&
            model.player.station != null) {
        model.player.target = PlaybackTarget.LOCAL;
        model.config.cast_mode = false;
        model.player.playing = true;
        model.player.playback_stopped = false;
        model.player.playback_failed = false;
        model.player.stream_title = "";
        model.player.stream_bitrate = 0;
        model.player.status = _("Connecting…");
        model.cast.remote_label = "";
        model.cast.pending_label = "";
        return Commands.chain (commands.stop_cast_metadata (),
            Commands.chain (commands.save_config (),
                Commands.chain (commands.play (model.player.station),
                    commands.inhibit_sleep ())));
    }
    model.player.playing = false;
    model.player.playback_stopped = true;
    model.player.playback_failed = false;
    model.player.stream_title = "";
    model.player.stream_bitrate = 0;
    model.player.status = lost.error;
    model.cast.remote_label = "";
    model.cast.pending_label = "";
    return Commands.chain (commands.stop_cast_metadata (),
        commands.release_sleep ());
}

// The sender socket dropped, but the receiver may still be playing: probe and
// re-attach instead of tearing the cast down.
private Elmish.Cmd<Gradio.Message>? update_cast_sender_lost (
        Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var lost = msg as CastSenderLostMessage;
    if (lost == null || model.player.target != PlaybackTarget.CAST ||
            lost.device_id != model.cast.device_id ||
            !(model.cast_is_active () || model.cast.attached))
        return null;
    // Count quick consecutive drops: a receiver that kills each new sender is
    // not coming back, and retrying would leave every control inert.
    var decision = model.cast.note_sender_loss (lost.at_us);
    if (decision == CastLossDecision.GIVE_UP) {
        return updateModel (new CastLostMessage (lost.device_id,
            _("Device disconnected")), model, commands);
    }
    model.player.status = _("Reconnecting…");
    // Stop the reader on the old URL: the receiver may switch streams, and the
    // poller would otherwise publish a stale title. Adoption restarts it.
    return Commands.chain (commands.stop_cast_metadata (),
        commands.sync_cast (model.cast.device_id, model.cast.effective_host (),
            model.cast.effective_port ()));
}

private Elmish.Cmd<Gradio.Message>? update_cast_volume (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var volume = msg as CastVolumeMessage;
    if (volume == null || volume.device_id != model.cast.device_id)
        return null;
    if (!(model.cast_is_active () || model.cast.attached))
        return null;
    double level = volume.volume.clamp (0.0, 1.0);
    // A duplicate report carries no new information. Everything else is the
    // receiver's truth: comparing against what we asked for would silently drop
    // a one-step change made on another sender.
    bool repeat = model.cast.attached && model.cast.device_volume >= 0.0 &&
        Math.fabs (level - model.cast.device_volume) < CAST_VOLUME_REPEAT_EPSILON &&
        Math.fabs (model.config.volume - level) < CAST_VOLUME_REPEAT_EPSILON;
    model.cast.device_volume = level;
    if (repeat)
        return null;
    model.config.volume = level;
    // Keep the local player in step, but never push it back to the receiver.
    return commands.set_volume (level);
}

private Elmish.Cmd<Gradio.Message>? update_cast_paused (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var paused = msg as CastPausedMessage;
    if (paused == null || model.player.target != PlaybackTarget.CAST ||
            paused.device_id != model.cast.device_id)
        return null;
    model.cast.attached = true;
    model.cast.reconnecting = false;
    model.cast.status = CastStatus.PAUSED;
    model.player.playing = false;
    model.player.playback_stopped = false;
    model.player.status = _("Paused on cast device");
    // A paused session ends the resume attempt: no further discovery retry.
    model.cast.resume_pending = false;
    var stop_meta = commands.stop_cast_metadata ();
    return Commands.chain (stop_meta, commands.release_sleep ());
}

private Elmish.Cmd<Gradio.Message>? update_cast_buffering (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var buffering = msg as CastBufferingMessage;
    if (buffering == null || model.player.target != PlaybackTarget.CAST ||
            buffering.device_id != model.cast.device_id)
        return null;
    model.cast.status = CastStatus.BUFFERING;
    model.cast.attached = true;
    model.cast.reconnecting = false;
    model.player.playing = true;
    model.player.playback_stopped = false;
    model.player.status = _("Buffering…");
    // The media session is live again (possibly after a pause), so keep the
    // inhibitor held and resume the metadata reader.
    model.cast.resume_pending = false;
    return Commands.chain (commands.inhibit_sleep (),
        start_cast_metadata_if_enabled (model, commands));
}

private Elmish.Cmd<Gradio.Message>? update_stop_cast (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    // Nothing reaches the receiver mid-re-attach: a teardown would orphan it.
    if (model.cast.reconnecting)
        return null;
    if (model.cast.device_id == null || model.cast.device_id == "")
        return null;
    model.player.playing = false;
    model.player.playback_stopped = true;
    model.player.playback_failed = false;
    model.player.stream_title = "";
    model.player.stream_bitrate = 0;
    model.player.status = "";
    model.cast.status = CastStatus.STOPPED;
    model.cast.attached = false;
    model.cast.remote_label = "";
    model.cast.pending_label = "";
    model.cast.resume_pending = false;
    model.cast.retry_on_discovery = false;
    model.cast.error = "";
    model.player.target = PlaybackTarget.LOCAL;
    model.config.cast_mode = false;
    return Commands.chain (commands.stop_cast_metadata (),
        Commands.chain (commands.save_config (),
            Commands.chain (commands.stop_cast (model.cast.device_id,
                model.cast.effective_host (), model.cast.effective_port ()),
                commands.release_sleep ())));
}

private Elmish.Cmd<Gradio.Message>? update_play_local (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    // Nothing reaches the receiver mid-re-attach: local playback would double up.
    if (model.cast.reconnecting)
        return null;
    var was_cast = model.player.target == PlaybackTarget.CAST;
    bool had_cast_mode = model.config.cast_mode;
    model.player.target = PlaybackTarget.LOCAL;
    model.config.cast_mode = false;
    model.cast.status = CastStatus.IDLE;
    model.cast.attached = false;
    model.cast.resume_pending = false;
    model.cast.retry_on_discovery = false;
    model.cast.remote_label = "";
    model.cast.pending_label = "";
    model.cast.error = "";
    var save = had_cast_mode ? commands.save_config () : null;
    var stop_meta = commands.stop_cast_metadata ();
    var stop_cast_cmd = was_cast && model.cast.device_id != null
        ? commands.stop_cast (model.cast.device_id, model.cast.effective_host (),
            model.cast.effective_port ()) : null;
    if (model.player.station == null)
        return Commands.chain (stop_meta, Commands.chain (save, stop_cast_cmd));
    model.player.playing = true;
    model.player.playback_stopped = false;
    model.player.playback_failed = false;
    model.player.status = _("Connecting…");
    return Commands.chain (stop_meta,
        Commands.chain (save,
            Commands.chain (stop_cast_cmd,
                Commands.chain (commands.play (model.player.station),
                    commands.inhibit_sleep ()))));
}
