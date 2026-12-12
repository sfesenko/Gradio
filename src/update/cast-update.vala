// SPDX-License-Identifier: GPL-3.0-or-later

using Cast;
using Gradio;

// Receivers quantise the volume (commonly 0.05), so a duplicate report is only
// an exact repeat. Anything smaller than a step must still count as a change:
// comparing with a step-sized tolerance would swallow a real one-tap change.
private const double CAST_VOLUME_REPEAT_EPSILON = 0.001;

internal Elmish.Cmd<Gradio.Message>? update_cast_metadata (Gradio.Message msg,
        Gradio.AppModel model, Gradio.PlayerCommands commands) {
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
internal Elmish.Cmd<Gradio.Message>? start_cast_metadata_if_enabled (
        Gradio.AppModel model, Gradio.CastCommands commands) {
    if (!model.config.cast_track_titles || model.player.stream_url == "" ||
            model.cast.device_id == null || model.cast.device_id == "")
        return null;
    return commands.start_cast_metadata (model.cast.device_id,
        model.player.stream_url);
}

internal Elmish.Cmd<Gradio.Message>? update_sync_cast_session (
        Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    if (model.cast.device_id == null || model.cast.device_id == "" ||
            model.cast.host == "")
        return restore_last_station (model, commands);
    model.cast.remote_label = "";
    model.cast.pending_label = "";
    var probe = commands.sync_cast (model.cast.device_id, model.cast.host,
        model.cast.port);
    if (model.player.target != PlaybackTarget.CAST) {
        // Local output need not wait for the probe: start the restore now; a
        // live cast session detected in parallel is shown as remote.
        return Commands.chain (restore_last_station (model, commands), probe);
    }
    return probe;
}

internal Elmish.Cmd<Gradio.Message>? update_cast_session_detected (
        Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var detected = msg as CastSessionDetectedMessage;
    if (detected == null || detected.device_id != model.cast.device_id)
        return null;
    // The probe result must resolve the reconnect either way: no controllable
    // session is a real loss; an adoptable one falls through to the adoption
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
    model.player.mark_playing ();
    var adopt = commands.adopt_cast (model.cast.device_id,
        model.cast.effective_host (), model.cast.effective_port (), detected.content_id);
    return Commands.chain (add ?? commands.save_config (),
        Commands.chain (adopt, commands.inhibit_sleep ()));
}

internal Elmish.Cmd<Gradio.Message>? update_cast_adopted (
        Gradio.Message msg, Gradio.AppModel model, Gradio.CastCommands commands) {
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
    model.cast.error = "";
    model.player.status = adopted.player_state == "PAUSED"
        ? _("Paused on cast device") : "";
    model.cast.status = cast_status_for_player_state (adopted.player_state);
    if (adopted.player_state != "PAUSED" &&
            adopted.player_state != "IDLE")
        model.player.mark_playing ();
    else
        model.player.mark_paused ();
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

internal Elmish.Cmd<Gradio.Message>? update_cast_adopt_failed (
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
        model.player.mark_stopped ();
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

internal Elmish.Cmd<Gradio.Message>? update_set_cast_track_titles_interval (
        Gradio.Message msg, Gradio.AppModel model, Gradio.CastCommands commands) {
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

internal Elmish.Cmd<Gradio.Message>? update_set_cast_keep_on_quit (
        Gradio.Message msg, Gradio.AppModel model, Gradio.CastCommands commands) {
    var set = msg as SetCastKeepOnQuitMessage;
    if (set == null || set.enabled == model.config.cast_keep_on_quit)
        return null;
    model.config.cast_keep_on_quit = set.enabled;
    return commands.save_config ();
}

internal Elmish.Cmd<Gradio.Message>? update_set_cast_track_titles (
        Gradio.Message msg, Gradio.AppModel model, Gradio.CastCommands commands) {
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

internal Elmish.Cmd<Gradio.Message>? update_discover_cast_devices (Gradio.Message msg, Gradio.AppModel model, Gradio.CastCommands commands) {
    // Do not replace a live cast state with DISCOVERING: the results and the
    // failure path would otherwise make an audible session look inactive.
    if (model.cast_is_active () || model.cast.attached)
        return null;
    model.cast.status = CastStatus.DISCOVERING;
    model.cast.error = "";
    return commands.discover_cast ();
}

internal Elmish.Cmd<Gradio.Message>? update_cast_devices_discovered (Gradio.Message msg, Gradio.AppModel model, Gradio.CastCommands commands) {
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
            model.player.mark_playing ();
            model.player.status = _("Connecting…");
            return Commands.chain (commands.save_config (),
                Commands.chain (commands.cast (device.id, device.host,
                    model.cast.port, model.player.stream_url),
                    commands.inhibit_sleep ()));
        }
        model.cast.status = CastStatus.FAILED;
        model.cast.error = device != null
            ? _("Nothing is playing") : _("Cast device not found");
        model.player.mark_stopped ();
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

internal Elmish.Cmd<Gradio.Message>? update_cast_discovery_failed (Gradio.Message msg, Gradio.AppModel model, Gradio.CastCommands commands) {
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

internal Elmish.Cmd<Gradio.Message>? update_select_cast_device (Gradio.Message msg, Gradio.AppModel model, Gradio.CastCommands commands) {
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

internal Elmish.Cmd<Gradio.Message>? update_cast_to_selected (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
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
    model.player.mark_playing ();
    model.player.status = _("Connecting…");
    return Commands.chain (commands.save_config (),
        Commands.chain (commands.stop (),
            Commands.chain (commands.cast (model.cast.device_id, host, port,
                model.player.stream_url), commands.inhibit_sleep ())));
}

internal Elmish.Cmd<Gradio.Message>? update_cast_started (Gradio.Message msg, Gradio.AppModel model, Gradio.CastCommands commands) {
    var started = msg as CastStartedMessage;
    if (started == null || started.device_id != model.cast.device_id)
        return null;
    model.cast.status = CastStatus.PLAYING;
    model.player.mark_playing ();
    model.player.status = "";
    model.cast.attached = true;
    model.cast.resume_pending = false;
    model.cast.retry_on_discovery = false;
    model.cast.reconnecting = false;
    return Commands.chain (commands.inhibit_sleep (),
        start_cast_metadata_if_enabled (model, commands));
}

internal Elmish.Cmd<Gradio.Message>? update_cast_stopped (Gradio.Message msg, Gradio.AppModel model, Gradio.CastCommands commands) {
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
        model.player.mark_stopped ();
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

internal Elmish.Cmd<Gradio.Message>? update_cast_failed (Gradio.Message msg, Gradio.AppModel model, Gradio.CastCommands commands) {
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
        model.player.mark_stopped ();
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

internal Elmish.Cmd<Gradio.Message>? update_cast_lost (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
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
        model.player.mark_playing ();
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
    model.player.mark_stopped ();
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
internal Elmish.Cmd<Gradio.Message>? update_cast_sender_lost (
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

internal Elmish.Cmd<Gradio.Message>? update_cast_volume (Gradio.Message msg, Gradio.AppModel model, Gradio.CastCommands commands) {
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

internal Elmish.Cmd<Gradio.Message>? update_cast_paused (Gradio.Message msg, Gradio.AppModel model, Gradio.CastCommands commands) {
    var paused = msg as CastPausedMessage;
    if (paused == null || model.player.target != PlaybackTarget.CAST ||
            paused.device_id != model.cast.device_id)
        return null;
    model.cast.attached = true;
    model.cast.reconnecting = false;
    model.cast.status = CastStatus.PAUSED;
    model.player.mark_paused ();
    model.player.status = _("Paused on cast device");
    // A paused session ends the resume attempt: no further discovery retry.
    model.cast.resume_pending = false;
    var stop_meta = commands.stop_cast_metadata ();
    return Commands.chain (stop_meta, commands.release_sleep ());
}

internal Elmish.Cmd<Gradio.Message>? update_cast_buffering (Gradio.Message msg, Gradio.AppModel model, Gradio.CastCommands commands) {
    var buffering = msg as CastBufferingMessage;
    if (buffering == null || model.player.target != PlaybackTarget.CAST ||
            buffering.device_id != model.cast.device_id)
        return null;
    model.cast.status = CastStatus.BUFFERING;
    model.cast.attached = true;
    model.cast.reconnecting = false;
    model.player.mark_playing ();
    model.player.status = _("Buffering…");
    // The media session is live again (possibly after a pause), so keep the
    // inhibitor held and resume the metadata reader.
    model.cast.resume_pending = false;
    return Commands.chain (commands.inhibit_sleep (),
        start_cast_metadata_if_enabled (model, commands));
}

internal Elmish.Cmd<Gradio.Message>? update_stop_cast (Gradio.Message msg, Gradio.AppModel model, Gradio.CastCommands commands) {
    // Nothing reaches the receiver mid-re-attach: a teardown would orphan it.
    if (model.cast.reconnecting)
        return null;
    if (model.cast.device_id == null || model.cast.device_id == "")
        return null;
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
    return Commands.chain (commands.stop_cast_metadata (),
        Commands.chain (commands.save_config (),
            Commands.chain (commands.stop_cast (model.cast.device_id,
                model.cast.effective_host (), model.cast.effective_port ()),
                commands.release_sleep ())));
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
