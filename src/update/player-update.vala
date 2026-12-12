// SPDX-License-Identifier: GPL-3.0-or-later

using Gradio;

internal Elmish.Cmd<Gradio.Message>? stop_and_leave_background (Gradio.AppModel model,
        Gradio.Commands commands, Elmish.Cmd<Gradio.Message>? stop_cmd) {
    var release = commands.release_background ();
    var quit = model.window_hidden ? commands.quit_application () : null;
    model.window_hidden = false;
    return Gradio.Commands.chain (stop_cmd, Gradio.Commands.chain (release, quit));
}

internal Elmish.Cmd<Gradio.Message>? update_play_station (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var play = msg as PlayStationMessage;
    if (play == null)
        return null;
    model.player.station = play.station;
    model.config.last_station_id = play.station.id;
    model.player.stream_url = play.station.url;
    model.player.mark_playing ();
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

internal Elmish.Cmd<Gradio.Message>? update_toggle_play (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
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
            model.player.mark_stopped ();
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
            model.player.mark_playing ();
            model.player.status = _("Connecting…");
            model.cast.status = CastStatus.CONNECTING;
            model.cast.device_volume = -1.0;
            return Commands.chain (
                commands.resume_cast (model.cast.device_id),
                commands.inhibit_sleep ());
        }
        model.player.mark_playing ();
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
    if (model.player.playing) {
        // A toggle from playing is a pause: live radio cannot buffer, so the
        // pipeline stops but MPRIS reports "Paused". STOP_PLAYBACK marks stopped.
        model.player.mark_paused ();
        model.player.stream_title = "";
        model.player.stream_bitrate = 0;
        model.player.status = "";
        return stop_and_leave_background (model, commands,
            Commands.chain (commands.stop (), commands.release_sleep ()));
    }
    model.player.mark_playing ();
    model.player.status = _("Connecting…");
    return Commands.chain (commands.play (model.player.station),
        commands.inhibit_sleep ());
}

internal Elmish.Cmd<Gradio.Message>? update_stop_playback (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    if (model.cast.reconnecting)
        return null;
    if (model.player.target == PlaybackTarget.CAST &&
            model.cast.device_id != null) {
        model.player.mark_stopped ();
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
    model.player.mark_stopped ();
    model.player.stream_title = "";
    model.player.stream_bitrate = 0;
    model.player.status = "";
    return stop_and_leave_background (model, commands,
        Commands.chain (commands.stop (), commands.release_sleep ()));
}

internal Elmish.Cmd<Gradio.Message>? update_player_state_changed (Gradio.Message msg, Gradio.AppModel model, Gradio.PlayerCommands commands) {
    var state = msg as PlayerStateChangedMessage;
    if (state == null)
        return null;
    // Local player teardown during cast must not release the cast inhibitor.
    if (model.player.target == PlaybackTarget.CAST)
        return null;
    if (state.playing) {
        model.player.mark_playing ();
        // Steady playback needs no status: the stop icon says it all.
        model.player.status = "";
        return commands.inhibit_sleep ();
    } else {
        model.player.note_pipeline_stopped ();
        model.player.stream_title = "";
        model.player.stream_bitrate = 0;
        if (!model.player.playback_failed)
            model.player.status = "";
        return commands.release_sleep ();
    }
}

internal Elmish.Cmd<Gradio.Message>? update_player_metadata_changed (Gradio.Message msg, Gradio.AppModel model, Gradio.PlayerCommands commands) {
    var metadata = msg as PlayerMetadataChangedMessage;
    // Local player tags describe local output only: the receiver owns the title.
    if (metadata == null || !model.player.playing ||
            model.player.target != PlaybackTarget.LOCAL)
        return null;
    model.player.stream_bitrate = metadata.bitrate;
    return apply_stream_metadata (model, commands, metadata.title);
}

internal Elmish.Cmd<Gradio.Message>? apply_stream_metadata (Gradio.AppModel model,
        Gradio.PlayerCommands commands, string title) {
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

internal Elmish.Cmd<Gradio.Message>? update_player_error (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var error = msg as PlayerErrorMessage;
    if (error == null)
        return null;
    if (model.player.target == PlaybackTarget.CAST)
        return null;
    model.player.mark_failed ();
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

internal Elmish.Cmd<Gradio.Message>? update_player_reconnecting (Gradio.Message msg, Gradio.AppModel model, Gradio.PlayerCommands commands) {
    var reconnecting = msg as PlayerReconnectingMessage;
    if (reconnecting == null)
        return null;
    if (model.player.target == PlaybackTarget.CAST)
        return null;
    model.player.mark_reconnecting ();
    model.player.stream_title = "";
    model.player.stream_bitrate = 0;
    model.player.status = reconnecting.message;
    return commands.release_sleep ();
}

internal Elmish.Cmd<Gradio.Message>? update_play_local (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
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
    model.player.mark_playing ();
    model.player.status = _("Connecting…");
    return Commands.chain (stop_meta,
        Commands.chain (save,
            Commands.chain (stop_cast_cmd,
                Commands.chain (commands.play (model.player.station),
                    commands.inhibit_sleep ()))));
}
