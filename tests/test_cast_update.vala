// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Sergii Fesenko

using Gradio;
using Cast;

class CastRecordingCommands : Gradio.Commands {
    private Elmish.Cmd<Gradio.Message> dummy () {
        return new Elmish.Cmd<Gradio.Message> ((dispatch) => {});
    }

    public int discover_cast_calls = 0;
    public int cast_calls = 0;
    public int stop_cast_calls = 0;
    public int sync_cast_calls = 0;
    public int adopt_cast_calls = 0;
    public int pause_cast_calls = 0;
    public int resume_cast_calls = 0;
    public int set_cast_volume_calls = 0;
    public double last_cast_volume = 0.0;
    public int set_volume_calls = 0;
    public double last_volume = -1.0;
    public int start_cast_metadata_calls = 0;
    public int stop_cast_metadata_calls = 0;
    public int play_calls = 0;
    public int stop_calls = 0;
    public int save_calls = 0;
    public int inhibit_sleep_calls = 0;
    public int release_sleep_calls = 0;
    public string last_cast_device = "";
    public string last_cast_host = "";
    public int last_cast_port = 0;
    public string last_cast_url = "";
    public string last_sync_host = "";
    public int last_sync_port = 0;
    public string last_adopt_url = "";
    public string last_metadata_device = "";
    public string last_metadata_url = "";

    public override Elmish.Cmd<Gradio.Message>? discover_cast () {
        discover_cast_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? cast (string device_id, string host,
            int port, string url) {
        cast_calls++;
        last_cast_device = device_id;
        last_cast_host = host;
        last_cast_port = port;
        last_cast_url = url;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? stop_cast (string device_id, string host,
            int port) {
        stop_cast_calls++;
        last_cast_device = device_id;
        last_cast_host = host;
        last_cast_port = port;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? sync_cast (string device_id,
            string host, int port) {
        sync_cast_calls++;
        last_cast_device = device_id;
        last_sync_host = host;
        last_sync_port = port;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? adopt_cast (string device_id,
            string host, int port, string url) {
        adopt_cast_calls++;
        last_cast_device = device_id;
        last_sync_host = host;
        last_sync_port = port;
        last_adopt_url = url;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? pause_cast (string device_id) {
        pause_cast_calls++;
        last_cast_device = device_id;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? resume_cast (string device_id) {
        resume_cast_calls++;
        last_cast_device = device_id;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? start_cast_metadata (
            string device_id, string url) {
        start_cast_metadata_calls++;
        last_metadata_device = device_id;
        last_metadata_url = url;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? stop_cast_metadata () {
        stop_cast_metadata_calls++;
        return dummy ();
    }

    public int set_cast_metadata_interval_calls = 0;
    public int last_metadata_interval = 0;

    public override Elmish.Cmd<Gradio.Message>? set_cast_metadata_interval (
            int seconds) {
        set_cast_metadata_interval_calls++;
        last_metadata_interval = seconds;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? set_cast_volume (double volume) {
        set_cast_volume_calls++;
        last_cast_volume = volume;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? set_volume (double volume) {
        set_volume_calls++;
        last_volume = volume;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? play (RadioStation station) {
        play_calls++;
        return null;
    }

    public override Elmish.Cmd<Gradio.Message>? stop () {
        stop_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? save_config () {
        save_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? inhibit_sleep () {
        inhibit_sleep_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? release_sleep () {
        release_sleep_calls++;
        return dummy ();
    }
}

private CastDevice make_cast_device (string id, string name) {
    return new CastDevice (id, name, "127.0.0.1", 8009, "Google Home");
}

void test_cast_discover_starts_command () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    var cmd = updateModel (new DiscoverCastDevicesMessage (), model, commands);
    assert (cmd != null);
    assert (commands.discover_cast_calls == 1);
    assert (model.cast.status == CastStatus.DISCOVERING);
    assert (model.cast.error == "");
}

void test_cast_devices_discovered () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    var devices = new CastDevice[] { make_cast_device ("id-1", "Kitchen") };
    updateModel (new CastDevicesDiscoveredMessage (devices), model, commands);
    assert (model.cast.devices.length == 1);
    assert (model.cast.devices[0].id == "id-1");
    assert (model.cast.status == CastStatus.READY);
}

void test_cast_devices_discovered_preserves_playing () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    var devices = new CastDevice[] { make_cast_device ("id-1", "Kitchen") };
    model.player.target = PlaybackTarget.CAST;
    model.cast.status = CastStatus.PLAYING;
    updateModel (new CastDevicesDiscoveredMessage (devices), model, commands);
    assert (model.cast.devices.length == 1);
    assert (model.cast.status == CastStatus.PLAYING);
}

void test_cast_devices_discovered_refreshes_selected_address () {
    // A DHCP change only shows up in discovery.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.host = "10.0.0.1";
    model.config.cast_host = "10.0.0.1";
    var devices = new CastDevice[] {
        new CastDevice ("id-1", "Kitchen", "10.0.0.2", 8010, "Google Home")
    };
    var cmd = updateModel (new CastDevicesDiscoveredMessage (devices), model,
        commands);
    assert (cmd != null);
    assert (model.cast.host == "10.0.0.2");
    assert (model.cast.port == 8010);
    assert (model.config.cast_host == "10.0.0.2");
    assert (model.config.cast_port == 8010);
    assert (commands.save_calls == 1);
}

void test_cast_discovery_failed () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    updateModel (new CastDiscoveryFailedMessage ("no devices"), model, commands);
    assert (model.cast.status == CastStatus.FAILED);
    assert (model.cast.error == "no devices");
}

void test_select_cast_device () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.device_volume = 0.5;
    updateModel (new SelectCastDeviceMessage ("id-1", "Kitchen", "127.0.0.1", 8009),
        model, commands);
    assert (model.cast.device_id == "id-1");
    assert (model.cast.device_name == "Kitchen");
    assert (model.cast.status == CastStatus.READY);
    assert (model.cast.device_volume == -1.0);
}

void test_cast_to_selected_starts_command () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.device_id = "id-1";
    model.cast.host = "127.0.0.1";
    model.player.stream_url = "https://example.test/stream";
    model.cast.device_volume = 0.5;
    var cmd = updateModel (new CastToSelectedMessage (), model, commands);
    assert (cmd != null);
    assert (commands.cast_calls == 1);
    assert (commands.last_cast_device == "id-1");
    assert (commands.last_cast_url == "https://example.test/stream");
    assert (model.player.target == PlaybackTarget.CAST);
    assert (model.cast.status == CastStatus.CONNECTING);
    assert (model.cast.device_volume == -1.0);
    assert (model.config.cast_mode);
    assert (model.cast.remote_label == "");
    assert (model.cast.pending_label == "");
    assert (commands.save_calls >= 1);
    assert (commands.inhibit_sleep_calls == 1);
}

void test_cast_to_selected_clears_pending_auto_resume () {
    // A user cast cancels the startup resume retry.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.stream_url = "https://example.test/stream";
    model.cast.resume_pending = true;
    model.cast.retry_on_discovery = true;
    updateModel (new CastToSelectedMessage (), model, commands);
    assert (commands.cast_calls == 1);
    assert (!model.cast.resume_pending);
    assert (!model.cast.retry_on_discovery);
}

void test_cast_to_selected_requires_device () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.stream_url = "https://example.test/stream";
    var cmd = updateModel (new CastToSelectedMessage (), model, commands);
    assert (cmd == null);
    assert (commands.cast_calls == 0);
    assert (model.cast.status == CastStatus.FAILED);
}

void test_cast_to_selected_requires_stream () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.device_id = "id-1";
    model.cast.host = "127.0.0.1";
    var cmd = updateModel (new CastToSelectedMessage (), model, commands);
    assert (cmd == null);
    assert (commands.cast_calls == 0);
    assert (model.cast.status == CastStatus.FAILED);
}

void test_cast_started_marks_playing () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.device_id = "id-1";
    model.player.target = PlaybackTarget.CAST;
    updateModel (new CastStartedMessage ("id-1"), model, commands);
    assert (model.cast.status == CastStatus.PLAYING);
    assert (model.player.playing);
}

void test_cast_started_inhibits_sleep () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.device_id = "id-1";
    model.player.target = PlaybackTarget.CAST;
    var cmd = updateModel (new CastStartedMessage ("id-1"), model, commands);
    assert (cmd != null);
    assert (commands.inhibit_sleep_calls == 1);
}

void test_local_player_state_ignored_while_casting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.target = PlaybackTarget.CAST;
    model.player.state = PlaybackState.PLAYING;
    var cmd = updateModel (new PlayerStateChangedMessage (false), model, commands);
    assert (cmd == null);
    assert (model.player.playing);
    assert (commands.release_sleep_calls == 0);
}

void test_cast_failed_releases_sleep () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.target = PlaybackTarget.CAST;
    model.cast.device_id = "id-1";
    var cmd = updateModel (new CastFailedMessage ("id-1", "boom"), model, commands);
    assert (cmd != null);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_volume_controls_receiver_while_casting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = true;
    updateModel (new SetVolumeMessage (0.4), model, commands);
    assert (model.config.volume == 0.4);
    assert (commands.set_cast_volume_calls == 1);
    assert (commands.last_cast_volume == 0.4);
    model.player.target = PlaybackTarget.LOCAL;
    updateModel (new SetVolumeMessage (0.6), model, commands);
    assert (commands.set_cast_volume_calls == 1);
}

void test_cast_volume_connecting_stays_local () {
    // No media session exists while CONNECTING: SET_VOLUME cannot reach the
    // receiver, so the level must stay local.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.CONNECTING;
    model.cast.attached = false;
    updateModel (new SetVolumeMessage (0.4), model, commands);
    assert (commands.set_cast_volume_calls == 0);
    assert (commands.set_volume_calls == 1);
    assert (model.config.volume == 0.4);
}

void test_cast_volume_adopted_after_reattach () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = true;
    model.cast.device_volume = 0.8;
    model.config.volume = 0.8;
    updateModel (new CastSenderLostMessage ("id-1", 1000000), model, commands);
    // The remembered level is cleared on the drop.
    assert (model.cast.device_volume == -1.0);
    // The attached session reports the same level the model already holds.
    // Without the reset this would be dropped as a duplicate report.
    model.cast.attached = true;
    updateModel (new CastVolumeMessage ("id-1", 0.8), model, commands);
    assert (commands.set_volume_calls == 1);
    assert (Math.fabs (model.config.volume - 0.8) < 0.001);
}

void test_cast_volume_detached_report_not_duplicate () {
    // While detached the previous report is not authority: the receiver's
    // level is news even when it equals the last report and the model.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = false;
    model.cast.device_volume = 0.8;
    model.config.volume = 0.8;
    updateModel (new CastVolumeMessage ("id-1", 0.8), model, commands);
    assert (commands.set_volume_calls == 1);
}

void test_cast_volume_ignored_after_loss () {
    // WAIT keeps model.player.target = CAST after a loss, but no session exists:
    // a stale receiver report must not overwrite the local volume.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.LOST;
    model.cast.attached = false;
    model.config.volume = 0.3;
    updateModel (new CastVolumeMessage ("id-1", 0.9), model, commands);
    assert (Math.fabs (model.config.volume - 0.3) < 0.001);
    assert (commands.set_volume_calls == 0);
    assert (commands.set_cast_volume_calls == 0);
}

void test_cast_failed_while_local_keeps_playback () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.target = PlaybackTarget.LOCAL;
    model.cast.device_id = "id-1";
    model.player.state = PlaybackState.PLAYING;
    model.player.stream_title = "Local stream";
    model.player.stream_bitrate = 128;
    model.player.status = "Playing";
    updateModel (new CastFailedMessage ("id-1", "boom"), model, commands);
    assert (model.cast.status == CastStatus.FAILED);
    assert (model.cast.error == "boom");
    assert (model.player.playing);
    assert (!model.player.playback_stopped);
    assert (model.player.stream_title == "Local stream");
    assert (model.player.stream_bitrate == 128);
    assert (model.player.status == "Playing");
}

void test_cast_failed_keeps_cast_target () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.target = PlaybackTarget.CAST;
    model.cast.device_id = "id-1";
    model.cast.device_volume = 0.5;
    updateModel (new CastFailedMessage ("id-1", "boom"), model, commands);
    assert (model.cast.status == CastStatus.FAILED);
    assert (model.cast.error == "boom");
    assert (model.player.target == PlaybackTarget.CAST);
    assert (!model.player.playing);
    assert (model.cast.device_volume == -1.0);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_failed_autoresume_discovers () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.target = PlaybackTarget.CAST;
    model.cast.device_id = "id-1";
    model.cast.resume_pending = true;
    var cmd = updateModel (new CastFailedMessage ("id-1", "boom"), model, commands);
    assert (cmd != null);
    assert (commands.discover_cast_calls == 1);
    assert (model.cast.retry_on_discovery);
    assert (!model.cast.resume_pending);
    assert (model.cast.status == CastStatus.DISCOVERING);
    assert (model.cast.error == "");
    assert (model.player.target == PlaybackTarget.CAST);
}

void test_cast_devices_discovered_retries_cast () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.target = PlaybackTarget.CAST;
    model.cast.device_id = "id-1";
    model.cast.host = "old-host";
    model.player.stream_url = "https://example.test/stream";
    model.cast.retry_on_discovery = true;
    var devices = new CastDevice[] { make_cast_device ("id-1", "Kitchen") };
    var cmd = updateModel (new CastDevicesDiscoveredMessage (devices), model, commands);
    assert (cmd != null);
    assert (!model.cast.retry_on_discovery);
    assert (commands.cast_calls == 1);
    assert (commands.last_cast_host == "127.0.0.1");
    assert (model.cast.host == "127.0.0.1");
    assert (model.config.cast_host == "127.0.0.1");
    assert (model.cast.status == CastStatus.CONNECTING);
    // The retry starts playback again: the receiver may already be playing, so
    // the model must not stay in the "stopped" state `update_cast_failed`
    // left behind.
    assert (model.player.playing);
    assert (!model.player.playback_stopped);
    assert (commands.save_calls >= 1);
    assert (commands.inhibit_sleep_calls == 1);
}

void test_cast_rediscovery_clears_reconnecting () {
    // The discovery retry starts a fresh cast, so the socket is connected
    // again: leaving the re-attach flag set would keep the controls inert.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.DISCOVERING;
    model.cast.reconnecting = true;
    model.cast.retry_on_discovery = true;
    model.player.stream_url = "https://example.test/stream";
    updateModel (new CastDevicesDiscoveredMessage (
        new CastDevice[] { make_cast_device ("id-1", "Kitchen") }), model,
        commands);
    assert (commands.cast_calls == 1);
    assert (!model.cast.reconnecting);
}

void test_cast_devices_discovered_not_found_stops () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.target = PlaybackTarget.CAST;
    model.cast.device_id = "id-1";
    model.cast.retry_on_discovery = true;
    var devices = new CastDevice[] {};
    updateModel (new CastDevicesDiscoveredMessage (devices), model, commands);
    assert (!model.cast.retry_on_discovery);
    assert (model.cast.status == CastStatus.FAILED);
    assert (!model.player.playing);
    assert (model.player.target == PlaybackTarget.CAST);
    assert (commands.cast_calls == 0);
    assert (commands.release_sleep_calls == 1);
}

void test_restore_last_station_in_cast_mode_resumes_cast () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);
    model.config.last_station_id = "u1";
    model.config.resume_playback = true;
    model.config.cast_mode = true;
    model.player.target = PlaybackTarget.CAST;
    model.cast.device_id = "id-1";
    model.cast.host = "127.0.0.1";
    updateModel (new RestoreLastStationMessage (), model, commands);
    assert (model.cast.resume_pending);
    assert (commands.cast_calls == 1);
}

void test_stop_cast_returns_command () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.device_id = "id-1";
    model.cast.host = "127.0.0.1";
    model.config.cast_mode = true;
    var cmd = updateModel (new StopCastMessage (), model, commands);
    assert (cmd != null);
    assert (commands.stop_cast_calls == 1);
    assert (commands.last_cast_device == "id-1");
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (!model.config.cast_mode);
    assert (commands.save_calls >= 1);
}

void test_stop_cast_clears_playing_state () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.device_id = "id-1";
    model.cast.host = "127.0.0.1";
    model.player.station = make_station ("u1");
    model.player.target = PlaybackTarget.CAST;
    model.cast.status = CastStatus.PLAYING;
    model.player.state = PlaybackState.PLAYING;
    model.player.stream_title = "Title";
    model.player.stream_bitrate = 128;
    model.player.status = "";
    updateModel (new StopCastMessage (), model, commands);
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (!model.player.playing);
    assert (model.player.playback_stopped);
    assert (model.cast.status == CastStatus.STOPPED);
    assert (model.player.stream_title == "");
    assert (model.player.stream_bitrate == 0);
    assert (commands.release_sleep_calls == 1);
}

void test_play_local_switches_target () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.target = PlaybackTarget.CAST;
    model.cast.device_id = "id-1";
    model.cast.host = "127.0.0.1";
    model.player.station = make_station ("u1");
    model.config.cast_mode = true;
    var cmd = updateModel (new PlayLocalMessage (), model, commands);
    assert (cmd != null);
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (model.cast.status == CastStatus.IDLE);
    assert (!model.config.cast_mode);
    assert (commands.stop_cast_calls == 1);
    assert (commands.play_calls == 1);
    assert (commands.save_calls >= 1);
}

void test_play_station_sets_stream_url () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    updateModel (new PlayStationMessage (make_station ("u1")), model, commands);
    assert (model.player.stream_url == "https://example.test/u1");
}

void test_play_station_cast_target_uses_cast_command () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.target = PlaybackTarget.CAST;
    model.cast.device_id = "id-1";
    model.cast.host = "127.0.0.1";
    var cmd = updateModel (new PlayStationMessage (make_station ("u1")), model, commands);
    assert (cmd != null);
    assert (commands.cast_calls == 1);
    assert (commands.play_calls == 0);
    assert (model.player.playing);
    assert (model.player.stream_url == "https://example.test/u1");
}

void test_play_station_cast_clears_pending_auto_resume () {
    // A click cancels the in-flight resume retry.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.resume_pending = true;
    model.cast.retry_on_discovery = true;
    updateModel (new PlayStationMessage (make_station ("u1")), model, commands);
    assert (commands.cast_calls == 1);
    assert (!model.cast.resume_pending);
    assert (!model.cast.retry_on_discovery);
}

void test_stop_playback_cast_target_stops_cast () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.target = PlaybackTarget.CAST;
    model.cast.device_id = "id-1";
    model.cast.host = "127.0.0.1";
    model.player.state = PlaybackState.PLAYING;
    model.config.cast_mode = true;
    var cmd = updateModel (new StopPlaybackMessage (), model, commands);
    assert (cmd != null);
    assert (commands.stop_cast_calls == 1);
    assert (commands.stop_calls == 0);
    assert (!model.player.playing);
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (!model.config.cast_mode);
    assert (commands.save_calls >= 1);
    assert (commands.release_sleep_calls == 1);
}

void test_stop_playback_ignored_while_reconnecting () {
    // StopPlayback is the MPRIS/header stop: it cannot reach the device either.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.target = PlaybackTarget.CAST;
    model.cast.device_id = "id-1";
    model.cast.host = "127.0.0.1";
    model.player.state = PlaybackState.PLAYING;
    model.cast.reconnecting = true;
    updateModel (new StopPlaybackMessage (), model, commands);
    assert (model.cast.reconnecting);
    assert (model.player.target == PlaybackTarget.CAST);
    assert (model.player.playing);
    assert (commands.stop_cast_calls == 0);
}

void test_cast_stopped_returns_local () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.target = PlaybackTarget.CAST;
    model.cast.device_id = "id-1";
    model.player.state = PlaybackState.PLAYING;
    model.config.cast_mode = true;
    model.cast.remote_label = "Kitchen is casting";
    model.cast.device_volume = 0.5;
    updateModel (new CastStoppedMessage ("id-1"), model, commands);
    assert (model.cast.status == CastStatus.STOPPED);
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (!model.player.playing);
    assert (!model.config.cast_mode);
    assert (model.cast.remote_label == "");
    assert (model.cast.device_volume == -1.0);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_stopped_after_play_local_keeps_playing () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    var station = make_station ("s1");
    model.config.add_station (station);
    model.player.station = station;
    model.player.stream_url = "https://example.test/s1";
    model.player.state = PlaybackState.PLAYING;
    // PlayLocal starts the local player, then the cast stop arrives.
    updateModel (new PlayLocalMessage (), model, commands);
    updateModel (new CastStoppedMessage ("id-1"), model, commands);
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (model.player.playing);
    assert (!model.player.playback_stopped);
}

void test_cast_stopped_then_toggle_plays_locally () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.target = PlaybackTarget.CAST;
    model.cast.device_id = "id-1";
    model.cast.host = "127.0.0.1";
    model.player.station = make_station ("s1");
    model.player.stream_url = "https://example.test/stream";
    model.config.cast_mode = true;
    updateModel (new CastStoppedMessage ("id-1"), model, commands);
    updateModel (new TogglePlayMessage (), model, commands);
    assert (commands.cast_calls == 0);
    assert (commands.play_calls == 1);
    assert (model.player.target == PlaybackTarget.LOCAL);
}

void test_stop_playback_then_play_plays_locally () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.target = PlaybackTarget.CAST;
    model.cast.device_id = "id-1";
    model.cast.host = "127.0.0.1";
    model.player.stream_url = "https://example.test/stream";
    model.player.station = make_station ("s1");
    model.player.state = PlaybackState.PLAYING;
    updateModel (new StopPlaybackMessage (), model, commands);
    updateModel (new CastStoppedMessage ("id-1"), model, commands);
    assert (model.player.target == PlaybackTarget.LOCAL);
    updateModel (new TogglePlayMessage (), model, commands);
    assert (commands.cast_calls == 0);
    assert (commands.play_calls == 1);
    assert (model.player.target == PlaybackTarget.LOCAL);
}

void test_set_cast_loss_action_saves_config () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    updateModel (new SetCastLossActionMessage (CastLossAction.PLAY_LOCAL),
        model, commands);
    assert (model.config.cast_loss_action == CastLossAction.PLAY_LOCAL);
    assert (commands.save_calls == 1);
}

void test_cast_lost_wait_stops_playback () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.station = make_station ("u1");
    model.player.stream_url = "https://example.test/u1";
    model.cast.device_id = "id-1";
    model.player.target = PlaybackTarget.CAST;
    model.cast.status = CastStatus.PLAYING;
    model.player.state = PlaybackState.PLAYING;
    model.cast.device_volume = 0.5;
    var cmd = updateModel (new CastLostMessage ("id-1", "lost"), model, commands);
    assert (cmd != null);
    assert (model.cast.status == CastStatus.LOST);
    assert (model.player.target == PlaybackTarget.CAST);
    assert (!model.player.playing);
    assert (model.player.playback_stopped);
    assert (model.cast.device_volume == -1.0);
    assert (commands.play_calls == 0);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_lost_play_local_resumes_here () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.station = make_station ("u1");
    model.player.stream_url = "https://example.test/u1";
    model.cast.device_id = "id-1";
    model.player.target = PlaybackTarget.CAST;
    model.cast.status = CastStatus.PLAYING;
    model.player.state = PlaybackState.PLAYING;
    model.config.cast_loss_action = CastLossAction.PLAY_LOCAL;
    model.config.cast_mode = true;
    updateModel (new CastLostMessage ("id-1", "lost"), model, commands);
    assert (model.cast.status == CastStatus.LOST);
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (!model.config.cast_mode);
    assert (model.player.playing);
    assert (!model.player.playback_stopped);
    assert (commands.play_calls == 1);
    assert (commands.release_sleep_calls == 0);
    assert (commands.inhibit_sleep_calls == 1);
}

void test_cast_lost_play_local_without_station_stops () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.device_id = "id-1";
    model.player.target = PlaybackTarget.CAST;
    model.cast.status = CastStatus.PLAYING;
    model.player.state = PlaybackState.PLAYING;
    model.config.cast_loss_action = CastLossAction.PLAY_LOCAL;
    updateModel (new CastLostMessage ("id-1", "lost"), model, commands);
    assert (!model.player.playing);
    assert (model.player.playback_stopped);
    assert (commands.play_calls == 0);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_paused_marks_paused () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.device_id = "id-1";
    model.player.target = PlaybackTarget.CAST;
    model.cast.status = CastStatus.PLAYING;
    model.player.state = PlaybackState.PLAYING;
    model.cast.resume_pending = true;
    updateModel (new CastPausedMessage ("id-1"), model, commands);
    assert (model.cast.status == CastStatus.PAUSED);
    assert (!model.player.playing);
    assert (!model.player.playback_stopped);
    // A paused session ends the resume attempt.
    assert (!model.cast.resume_pending);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_buffering_marks_buffering () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.device_id = "id-1";
    model.player.target = PlaybackTarget.CAST;
    model.cast.status = CastStatus.PLAYING;
    model.player.state = PlaybackState.PLAYING;
    updateModel (new CastBufferingMessage ("id-1"), model, commands);
    assert (model.cast.status == CastStatus.BUFFERING);
    assert (model.cast.attached);
    assert (model.player.playing);
    assert (!model.player.playback_stopped);
    assert (commands.inhibit_sleep_calls == 1);
}

void test_cast_toggle_without_stream_ignored () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.target = PlaybackTarget.CAST;
    model.cast.device_id = "id-1";
    model.cast.host = "127.0.0.1";
    var cmd = updateModel (new TogglePlayMessage (), model, commands);
    assert (cmd == null);
    assert (commands.cast_calls == 0);
    assert (model.cast.status != CastStatus.CONNECTING);
}

void test_cast_devices_discovered_preserves_lost_error () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.status = CastStatus.LOST;
    model.cast.error = "gone";
    updateModel (new CastDevicesDiscoveredMessage (new CastDevice[] {}), model,
        commands);
    assert (model.cast.status == CastStatus.LOST);
    assert (model.cast.error == "gone");
}

void test_cast_lost_clears_resume_pending () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.device_id = "id-1";
    model.player.target = PlaybackTarget.CAST;
    model.cast.resume_pending = true;
    updateModel (new CastLostMessage ("id-1", "lost"), model, commands);
    assert (!model.cast.resume_pending);
}

void test_cast_buffering_clears_resume_pending () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.device_id = "id-1";
    model.player.target = PlaybackTarget.CAST;
    model.cast.resume_pending = true;
    updateModel (new CastBufferingMessage ("id-1"), model, commands);
    assert (!model.cast.resume_pending);
}

void test_cast_paused_ignores_other_device () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.device_id = "id-1";
    model.player.target = PlaybackTarget.CAST;
    model.cast.status = CastStatus.PLAYING;
    model.player.state = PlaybackState.PLAYING;
    updateModel (new CastPausedMessage ("id-2"), model, commands);
    assert (model.cast.status == CastStatus.PLAYING);
    assert (model.player.playing);
    assert (commands.release_sleep_calls == 0);
}

void test_cast_lost_ignores_other_device () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.player.station = make_station ("u1");
    model.cast.device_id = "id-1";
    model.player.target = PlaybackTarget.CAST;
    model.cast.status = CastStatus.PLAYING;
    model.player.state = PlaybackState.PLAYING;
    updateModel (new CastLostMessage ("id-2", "lost"), model, commands);
    assert (model.cast.status == CastStatus.PLAYING);
    assert (model.player.playing);
    assert (commands.release_sleep_calls == 0);
}

void test_cast_devices_discovered_preserves_paused () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    var devices = new CastDevice[] { make_cast_device ("id-1", "Kitchen") };
    model.cast.status = CastStatus.PAUSED;
    updateModel (new CastDevicesDiscoveredMessage (devices), model, commands);
    assert (model.cast.status == CastStatus.PAUSED);
}

void test_cast_active_only_for_live_states () {
    var model = make_model ();
    assert (!model.cast_is_active ());
    model.player.target = PlaybackTarget.CAST;
    model.cast.status = CastStatus.IDLE;
    assert (!model.cast_is_active ());
    model.cast.status = CastStatus.READY;
    assert (!model.cast_is_active ());
    model.cast.status = CastStatus.CONNECTING;
    assert (model.cast_is_active ());
    model.cast.status = CastStatus.PLAYING;
    assert (model.cast_is_active ());
    model.cast.status = CastStatus.BUFFERING;
    assert (model.cast_is_active ());
    model.cast.status = CastStatus.PAUSED;
    assert (model.cast_is_active ());
    model.cast.status = CastStatus.STOPPED;
    assert (!model.cast_is_active ());
    model.cast.status = CastStatus.FAILED;
    assert (!model.cast_is_active ());
    model.cast.status = CastStatus.LOST;
    assert (!model.cast_is_active ());
}

void prepare_cast_model (Gradio.AppModel model) {
    model.cast.device_id = "id-1";
    model.cast.device_name = "Kitchen";
    model.cast.host = "127.0.0.1";
    model.cast.port = 8009;
    model.player.target = PlaybackTarget.CAST;
    model.cast.status = CastStatus.READY;
    model.config.cast_mode = true;
}

void test_cast_sync_starts_probe () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    updateModel (new SyncCastSessionMessage (), model, commands);
    assert (commands.sync_cast_calls == 1);
    assert (commands.last_sync_host == "127.0.0.1");
    assert (commands.last_sync_port == 8009);
    assert (commands.play_calls == 0);
    assert (commands.cast_calls == 0);
}

void test_cast_sync_restores_local_immediately () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.target = PlaybackTarget.LOCAL;
    model.config.cast_mode = false;
    model.config.resume_playback = true;
    model.config.add_station (make_station ("s1"));
    model.config.last_station_id = "s1";
    updateModel (new SyncCastSessionMessage (), model, commands);
    assert (commands.sync_cast_calls == 1);
    assert (commands.play_calls == 1);
    assert (commands.cast_calls == 0);
    // The probe's "no session" result must not restart the local stream.
    updateModel (new CastSessionDetectedMessage ("id-1", "", "", "", ""),
        model, commands);
    assert (commands.play_calls == 1);
    assert (commands.cast_calls == 0);
}

void test_cast_detected_no_session_after_stop_does_not_restore () {
    // A probe resolving after a stop must not restart playback.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.target = PlaybackTarget.LOCAL;
    model.config.cast_mode = false;
    model.config.resume_playback = true;
    var station = make_station ("s1");
    model.config.add_station (station);
    model.config.last_station_id = "s1";
    model.player.station = station;
    model.player.stream_url = station.url;
    model.player.state = PlaybackState.STOPPED;
    updateModel (new CastSessionDetectedMessage ("id-1", "", "", "", ""),
        model, commands);
    assert (commands.play_calls == 0);
    assert (commands.cast_calls == 0);
    assert (!model.player.playing);
}

void test_cast_detected_no_session_after_pause_does_not_restore () {
    // A paused stream must not be restarted by the probe.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.target = PlaybackTarget.LOCAL;
    model.config.cast_mode = false;
    model.config.resume_playback = true;
    var station = make_station ("s1");
    model.config.add_station (station);
    model.config.last_station_id = "s1";
    model.player.station = station;
    model.player.stream_url = station.url;
    model.player.state = PlaybackState.PAUSED;
    updateModel (new CastSessionDetectedMessage ("id-1", "", "", "", ""),
        model, commands);
    assert (commands.play_calls == 0);
    assert (commands.cast_calls == 0);
}

void test_cast_detected_adopts_known_station () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    var station = make_station ("s1");
    model.config.add_station (station);
    var msg = new CastSessionDetectedMessage ("id-1", station.url, "PLAYING", "",
        "Default Media Receiver");
    updateModel (msg, model, commands);
    assert (commands.adopt_cast_calls == 1);
    assert (commands.last_adopt_url == station.url);
    assert (model.player.station != null && model.player.station.id == "s1");
    assert (model.player.stream_url == station.url);
    assert (model.player.playing);
    assert (model.cast.status == CastStatus.CONNECTING);
    assert (model.cast.remote_label == "");
}

void test_cast_detected_adds_missing_station () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    var msg = new CastSessionDetectedMessage ("id-1",
        "https://example.test/new", "PLAYING", "New Station", "");
    updateModel (msg, model, commands);
    assert (model.config.stations.length == 1);
    assert (model.config.stations.get (0).url == "https://example.test/new");
    assert (model.config.stations.get (0).name == "New Station");
    assert (model.config.stations.get (0).is_local);
    assert (commands.adopt_cast_calls == 1);
    assert (model.player.station == model.config.stations.get (0));
}

void test_cast_detected_adopts_when_not_casting_yet () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    // Last output was local playback, but nothing is playing at startup.
    model.config.cast_mode = false;
    model.player.target = PlaybackTarget.LOCAL;
    model.player.state = PlaybackState.PAUSED;
    var msg = new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "Live Station", "");
    updateModel (msg, model, commands);
    assert (commands.adopt_cast_calls == 1);
    assert (commands.last_adopt_url == "https://example.test/live");
    assert (model.config.cast_mode);
    assert (model.player.target == PlaybackTarget.CAST);
    assert (model.player.playing);
    assert (model.cast.remote_label == "");
    assert (model.config.stations.length == 1);
}

void test_cast_detected_show_only_while_playing_locally () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.config.cast_mode = false;
    model.player.target = PlaybackTarget.LOCAL;
    model.player.state = PlaybackState.PLAYING;
    var msg = new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "Live Station", "");
    updateModel (msg, model, commands);
    assert (commands.adopt_cast_calls == 0);
    assert (model.cast.remote_label != "");
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (!model.config.cast_mode);
    // A show-only detection must not add a station to the library.
    assert (model.config.stations.length == 0);
}

void test_cast_adopt_failed_without_restore_clears_playing () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.config.cast_mode = false;
    model.player.target = PlaybackTarget.LOCAL;
    var detected = new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "Live Station", "");
    updateModel (detected, model, commands);
    updateModel (new CastAdoptFailedMessage ("id-1"), model, commands);
    assert (!model.player.playing);
    assert (model.player.playback_stopped);
    assert (model.cast.status == CastStatus.READY);
    assert (!model.cast.attached);
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (!model.config.cast_mode);
    // A detected session must never be re-loaded just because adoption failed.
    assert (commands.cast_calls == 0);
    assert (model.cast.remote_label != "");
}

void test_cast_detected_live_without_url_shows_only () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    var msg = new CastSessionDetectedMessage ("id-1", "", "PLAYING",
        "Live Track", "YouTube");
    updateModel (msg, model, commands);
    assert (commands.cast_calls == 0);
    assert (commands.adopt_cast_calls == 0);
    assert (model.cast.remote_label != "");
    assert (!model.player.playing);
}

void test_cast_detected_seeds_stream_title () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    var msg = new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "First Track", "");
    updateModel (msg, model, commands);
    assert (model.player.stream_title == "First Track");
    assert (model.player.last_notified_title == "First Track");
}

void test_cast_metadata_updates_title () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.state = PlaybackState.PLAYING;
    model.cast.attached = true;
    model.player.station = make_station ("u1");
    updateModel (new CastMetadataMessage ("id-1", "Track A"), model, commands);
    assert (model.player.stream_title == "Track A");
    assert (model.player.track_history.length == 1);
    updateModel (new CastMetadataMessage ("id-1", "Track B"), model, commands);
    assert (model.player.stream_title == "Track B");
    assert (model.player.track_history.length == 2);
    updateModel (new CastMetadataMessage ("id-2", "Track C"), model, commands);
    assert (model.player.stream_title == "Track B");
}

void test_cast_metadata_empty_keeps_title () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.state = PlaybackState.PLAYING;
    model.cast.attached = true;
    model.player.station = make_station ("u1");
    updateModel (new CastMetadataMessage ("id-1", "Track A"), model, commands);
    // A MEDIA_STATUS without media.metadata carries no title: it must not
    // erase the one that is already shown.
    updateModel (new CastMetadataMessage ("id-1", ""), model, commands);
    assert (model.player.stream_title == "Track A");
    assert (model.player.track_history.length == 1);
}

void test_cast_started_starts_track_metadata () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.stream_url = "https://example.test/live";
    updateModel (new CastStartedMessage ("id-1"), model, commands);
    assert (commands.start_cast_metadata_calls == 1);
    assert (commands.last_metadata_device == "id-1");
    assert (commands.last_metadata_url == "https://example.test/live");
}

void test_cast_started_respects_track_titles_setting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.config.cast_track_titles = false;
    model.player.stream_url = "https://example.test/live";
    updateModel (new CastStartedMessage ("id-1"), model, commands);
    assert (commands.start_cast_metadata_calls == 0);
}

void test_cast_adopted_starts_track_metadata () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.stream_url = "https://example.test/live";
    updateModel (new CastAdoptedMessage ("id-1", "PLAYING"), model, commands);
    assert (commands.start_cast_metadata_calls == 1);
}

void test_cast_paused_stops_track_metadata () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.state = PlaybackState.PLAYING;
    model.cast.attached = true;
    model.player.stream_url = "https://example.test/live";
    updateModel (new CastPausedMessage ("id-1"), model, commands);
    assert (commands.stop_cast_metadata_calls == 1);
}

void test_cast_lost_stops_track_metadata () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.state = PlaybackState.PLAYING;
    model.player.stream_url = "https://example.test/live";
    updateModel (new CastLostMessage ("id-1", "lost"), model, commands);
    assert (commands.stop_cast_metadata_calls == 1);
}

void test_cast_metadata_ignored_when_titles_disabled () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.config.cast_track_titles = false;
    model.player.state = PlaybackState.PLAYING;
    model.cast.attached = true;
    model.player.station = make_station ("u1");
    updateModel (new CastMetadataMessage ("id-1", "Track A"), model, commands);
    assert (model.player.stream_title == "");
}

void test_set_cast_track_titles_disabled_stops_metadata () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.state = PlaybackState.PLAYING;
    model.cast.attached = true;
    model.player.stream_url = "https://example.test/live";
    model.player.stream_title = "Song";
    model.player.last_notified_title = "Song";
    updateModel (new SetCastTrackTitlesMessage (false), model, commands);
    assert (!model.config.cast_track_titles);
    assert (commands.save_calls == 1);
    assert (commands.stop_cast_metadata_calls == 1);
    assert (model.player.stream_title == "");
    assert (model.player.last_notified_title == "");
}

void test_set_cast_track_titles_enabled_starts_metadata () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.config.cast_track_titles = false;
    model.player.state = PlaybackState.PLAYING;
    model.cast.attached = true;
    model.player.stream_url = "https://example.test/live";
    updateModel (new SetCastTrackTitlesMessage (true), model, commands);
    assert (model.config.cast_track_titles);
    assert (commands.start_cast_metadata_calls == 1);
}

void test_set_cast_track_titles_interval_applies () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.state = PlaybackState.PLAYING;
    model.cast.attached = true;
    model.player.stream_url = "https://example.test/live";
    updateModel (new SetCastTrackTitlesIntervalMessage (30), model, commands);
    assert (model.config.cast_track_titles_interval == 30);
    assert (commands.save_calls == 1);
    assert (commands.set_cast_metadata_interval_calls == 1);
    assert (commands.last_metadata_interval == 30);
}

void test_set_cast_track_titles_interval_idle_saves () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    updateModel (new SetCastTrackTitlesIntervalMessage (30), model, commands);
    assert (model.config.cast_track_titles_interval == 30);
    assert (commands.save_calls == 1);
    assert (commands.set_cast_metadata_interval_calls == 0);
}

void test_set_cast_track_titles_interval_normalizes () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.config.cast_track_titles_interval = 30;
    updateModel (new SetCastTrackTitlesIntervalMessage (7), model, commands);
    assert (model.config.cast_track_titles_interval == 20);
    assert (commands.save_calls == 1);
}

void test_set_cast_track_titles_interval_same_is_noop () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    updateModel (new SetCastTrackTitlesIntervalMessage (20), model, commands);
    assert (commands.save_calls == 0);
    assert (commands.set_cast_metadata_interval_calls == 0);
}

void test_cast_detected_show_only_without_url () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    var msg = new CastSessionDetectedMessage ("id-1", "youtube:video:abc",
        "PLAYING", "Video", "YouTube");
    updateModel (msg, model, commands);
    assert (commands.adopt_cast_calls == 0);
    assert (model.config.stations.length == 0);
    assert (model.cast.remote_label != "");
    assert (!model.player.playing);
}

void test_cast_detected_no_session_restores () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.config.resume_playback = true;
    model.config.add_station (make_station ("s1"));
    model.config.last_station_id = "s1";
    var msg = new CastSessionDetectedMessage ("id-1", "", "", "", "");
    updateModel (msg, model, commands);
    assert (commands.cast_calls == 1);
    assert (commands.last_cast_url == "https://example.test/s1");
    assert (model.cast.resume_pending);
}

void test_cast_adopted_marks_playing () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.device_id = "id-1";
    model.player.target = PlaybackTarget.CAST;
    updateModel (new CastAdoptedMessage ("id-1", "PLAYING"), model, commands);
    assert (model.cast.status == CastStatus.PLAYING);
    assert (model.player.playing);
    assert (model.cast.attached);
    assert (commands.inhibit_sleep_calls == 1);
}

void test_cast_adopted_marks_paused () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.device_id = "id-1";
    model.player.target = PlaybackTarget.CAST;
    updateModel (new CastAdoptedMessage ("id-1", "PAUSED"), model, commands);
    assert (model.cast.status == CastStatus.PAUSED);
    assert (!model.player.playing);
    assert (model.cast.attached);
}

void test_cast_toggle_pauses_attached () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.attached = true;
    model.cast.status = CastStatus.PLAYING;
    model.player.stream_url = "https://example.test/s1";
    model.player.state = PlaybackState.PLAYING;
    updateModel (new TogglePlayMessage (), model, commands);
    assert (commands.pause_cast_calls == 1);
    assert (commands.stop_cast_calls == 0);
    // The model waits for the device to confirm the pause.
    assert (model.cast.status == CastStatus.PLAYING);
    assert (model.player.playing);
    updateModel (new CastPausedMessage ("id-1"), model, commands);
    assert (model.cast.status == CastStatus.PAUSED);
    assert (!model.player.playing);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_toggle_stop_not_attached_returns_local () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.attached = false;
    model.player.stream_url = "https://example.test/s1";
    model.player.state = PlaybackState.PLAYING;
    updateModel (new TogglePlayMessage (), model, commands);
    assert (commands.stop_cast_calls == 1);
    assert (commands.pause_cast_calls == 0);
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (!model.config.cast_mode);
    assert (commands.save_calls >= 1);
}

void test_cast_toggle_resumes_attached () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.attached = true;
    model.cast.device_volume = 0.5;
    model.player.stream_url = "https://example.test/s1";
    model.player.state = PlaybackState.PAUSED;
    updateModel (new TogglePlayMessage (), model, commands);
    assert (commands.resume_cast_calls == 1);
    assert (commands.cast_calls == 0);
    assert (model.player.playing);
    assert (model.cast.status == CastStatus.CONNECTING);
    assert (model.cast.device_volume == -1.0);
}

void test_cast_lost_clears_attached () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.attached = true;
    updateModel (new CastLostMessage ("id-1", "lost"), model, commands);
    assert (!model.cast.attached);
    assert (!model.player.playing);
}

void test_cast_adopt_failed_does_not_restart_stream () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.config.resume_playback = true;
    model.config.add_station (make_station ("s1"));
    model.config.last_station_id = "s1";
    model.player.stream_title = "Remote track";
    updateModel (new CastAdoptFailedMessage ("id-1"), model, commands);
    // Re-loading the last station would restart the stream that is still
    // playing on the device; keep it show-only instead.
    assert (commands.cast_calls == 0);
    assert (model.cast.status == CastStatus.READY);
    assert (!model.player.playing);
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (!model.config.cast_mode);
    assert (model.player.stream_title == "");
    assert (commands.stop_cast_metadata_calls == 1);
}

void test_cast_paused_first_status_attaches () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.attached = false;
    updateModel (new CastPausedMessage ("id-1"), model, commands);
    assert (model.cast.status == CastStatus.PAUSED);
    assert (model.cast.attached);
    assert (!model.player.playing);
    // The device owns its level: attaching never overwrites it with ours.
    assert (commands.set_cast_volume_calls == 0);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_started_keeps_receiver_volume () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.CONNECTING;
    model.config.volume = 0.2;
    updateModel (new CastStartedMessage ("id-1"), model, commands);
    assert (commands.set_cast_volume_calls == 0);
    assert (model.config.volume == 0.2);
}

void test_cast_adopted_keeps_receiver_volume () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.config.volume = 0.2;
    updateModel (new CastAdoptedMessage ("id-1", "PLAYING"), model, commands);
    assert (commands.set_cast_volume_calls == 0);
    assert (model.config.volume == 0.2);
}

void test_cast_adopted_clears_reconnecting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.CONNECTING;
    model.cast.reconnecting = true;
    model.config.cast_track_titles = true;
    model.player.stream_url = "https://example.test/live";
    updateModel (new CastAdoptedMessage ("id-1", "PLAYING"), model, commands);
    assert (!model.cast.reconnecting);
    assert (model.cast.attached);
    // The reader is restarted: a re-attach stopped it.
    assert (commands.stop_cast_metadata_calls == 1);
    assert (commands.start_cast_metadata_calls == 1);
}

void test_cast_to_selected_clears_reconnecting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.reconnecting = true;
    model.player.stream_url = "https://example.test/live";
    updateModel (new CastToSelectedMessage (), model, commands);
    assert (!model.cast.reconnecting);
    assert (model.cast.status == CastStatus.CONNECTING);
    assert (commands.cast_calls == 1);
}

void test_cast_volume_adopted_while_detached () {
    // The receiver owns the level even when the sender is detached: its
    // RECEIVER_STATUS volume is adopted without a live attachment.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = false;
    model.config.volume = 0.4;
    updateModel (new CastVolumeMessage ("id-1", 0.6), model, commands);
    assert (model.config.volume == 0.6);
    assert (commands.set_volume_calls == 1);
    assert (commands.set_cast_volume_calls == 0);
}

void test_cast_volume_syncs_from_device () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = true;
    model.config.volume = 0.2;
    updateModel (new CastVolumeMessage ("id-1", 0.55), model, commands);
    assert (model.config.volume == 0.55);
    assert (commands.set_cast_volume_calls == 0);
    assert (commands.set_volume_calls == 1);
    // The local player must follow the adopted level, not just the model.
    assert (commands.last_volume == 0.55);
}

void test_cast_volume_repeat_report_ignored () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = true;
    model.config.volume = 0.5;
    // The receiver's quantised level wins: the model follows the device.
    updateModel (new CastVolumeMessage ("id-1", 0.52), model, commands);
    assert (Math.fabs (model.config.volume - 0.52) < 0.001);
    assert (commands.set_volume_calls == 1);
    // Re-reporting the same level is not a change.
    updateModel (new CastVolumeMessage ("id-1", 0.52), model, commands);
    assert (commands.set_volume_calls == 1);
}

void test_cast_volume_one_step_remote_change_adopted () {
    // A single tap on another sender moves the level by one quantisation step.
    // Comparing against our own requested level used to swallow it.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = true;
    model.cast.device_volume = 0.45;
    model.config.volume = 0.45;
    updateModel (new CastVolumeMessage ("id-1", 0.50), model, commands);
    assert (Math.fabs (model.config.volume - 0.50) < 0.001);
    assert (commands.set_volume_calls == 1);
    assert (commands.set_cast_volume_calls == 0);
}

void test_cast_volume_adopts_beyond_echo_step () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = true;
    model.config.volume = 0.5;
    updateModel (new CastVolumeMessage ("id-1", 0.56), model, commands);
    assert (model.config.volume == 0.56);
    assert (commands.set_volume_calls == 1);
    assert (commands.set_cast_volume_calls == 0);
}

void test_cast_volume_ignored_while_local () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.target = PlaybackTarget.LOCAL;
    model.cast.status = CastStatus.IDLE;
    model.config.volume = 0.3;
    updateModel (new CastVolumeMessage ("id-1", 0.9), model, commands);
    assert (model.config.volume == 0.3);
}

void test_play_station_clears_reconnecting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = true;
    model.cast.device_volume = 0.5;
    model.cast.reconnecting = true;
    updateModel (new PlayStationMessage (make_station ("s1")), model, commands);
    assert (!model.cast.reconnecting);
    assert (model.cast.status == CastStatus.CONNECTING);
    assert (model.cast.device_volume == -1.0);
    assert (commands.cast_calls == 1);
}

void test_toggle_play_restarts_cast_when_not_reconnecting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = false;
    model.player.state = PlaybackState.PAUSED;
    model.cast.reconnecting = false;
    model.cast.device_volume = 0.5;
    model.player.stream_url = "https://example.test/live";
    updateModel (new TogglePlayMessage (), model, commands);
    assert (!model.cast.reconnecting);
    assert (model.cast.status == CastStatus.CONNECTING);
    assert (model.cast.device_volume == -1.0);
    assert (commands.cast_calls == 1);
}

void test_cast_reconnecting_cleared_by_lifecycle_messages () {
    assert_reconnecting_cleared (new CastStartedMessage ("id-1"));
    assert_reconnecting_cleared (new CastPausedMessage ("id-1"));
    assert_reconnecting_cleared (new CastBufferingMessage ("id-1"));
    assert_reconnecting_cleared (new CastLostMessage ("id-1", "lost"));
    assert_reconnecting_cleared (new CastStoppedMessage ("id-1"));
    assert_reconnecting_cleared (new CastFailedMessage ("id-1", "failed"));
    // StopCast is ignored while the socket is down (see below), so it is not
    // part of this set.
}

void test_cast_lifecycle_ignored_for_other_device () {
    // A lifecycle message for another device must not touch this cast's state.
    assert_lifecycle_ignored_for_other_device (new CastStartedMessage ("id-2"));
    assert_lifecycle_ignored_for_other_device (new CastBufferingMessage ("id-2"));
    assert_lifecycle_ignored_for_other_device (new CastPausedMessage ("id-2"));
    assert_lifecycle_ignored_for_other_device (new CastStoppedMessage ("id-2"));
    assert_lifecycle_ignored_for_other_device (new CastFailedMessage ("id-2",
        "failed"));
}

void assert_lifecycle_ignored_for_other_device (Gradio.Message message) {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = false;
    model.cast.reconnecting = true;
    updateModel (message, model, commands);
    assert (model.cast.reconnecting);
    assert (!model.cast.attached);
    assert (model.cast.status == CastStatus.PLAYING);
}

void assert_reconnecting_cleared (Gradio.Message message) {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = true;
    model.cast.reconnecting = true;
    updateModel (message, model, commands);
    assert (!model.cast.reconnecting);
}

void test_toggle_play_ignored_while_reconnecting () {
    // The socket is gone, so neither PAUSE nor STOP can reach the device:
    // tearing the cast down would orphan a session that is still playing.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = false;
    model.cast.reconnecting = true;
    model.player.state = PlaybackState.PLAYING;
    updateModel (new TogglePlayMessage (), model, commands);
    assert (model.cast.reconnecting);
    assert (model.player.target == PlaybackTarget.CAST);
    assert (model.cast.status == CastStatus.PLAYING);
    assert (model.player.playing);
    assert (commands.stop_cast_calls == 0);
    assert (commands.pause_cast_calls == 0);
}

void test_cast_commands_ignored_while_reconnecting () {
    // Stop, Play on this computer and Stop casting must not tear down a cast
    // they cannot reach: the receiver would keep playing.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = false;
    model.cast.reconnecting = true;
    model.player.state = PlaybackState.PLAYING;
    model.player.stream_url = "https://example.test/live";
    updateModel (new StopPlaybackMessage (), model, commands);
    updateModel (new PlayLocalMessage (), model, commands);
    updateModel (new StopCastMessage (), model, commands);
    assert (model.cast.reconnecting);
    assert (model.player.target == PlaybackTarget.CAST);
    assert (model.player.playing);
    assert (commands.stop_cast_calls == 0);
    assert (commands.play_calls == 0);
    assert (commands.stop_calls == 0);
}

void test_cast_commands_work_after_reconnect () {
    // Once the re-attach resolves the same commands must work again.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.CONNECTING;
    model.cast.attached = false;
    model.cast.reconnecting = true;
    model.player.state = PlaybackState.PLAYING;
    model.player.stream_url = "https://example.test/live";
    updateModel (new CastAdoptedMessage ("id-1", "PLAYING"), model, commands);
    assert (!model.cast.reconnecting);
    updateModel (new StopCastMessage (), model, commands);
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (commands.stop_cast_calls == 1);
}

void test_cast_reconnect_adopts_while_connecting () {
    // The re-attach must resolve even when the status still reads CONNECTING,
    // otherwise the flag wedges the UI on "Reconnecting…".
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.CONNECTING;
    model.player.state = PlaybackState.PLAYING;
    model.cast.reconnecting = true;
    updateModel (new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "", "Default Media Receiver"),
        model, commands);
    assert (commands.adopt_cast_calls == 1);
    assert (model.cast.status == CastStatus.CONNECTING);
}

void test_cast_sender_lost_ignored_for_other_device () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = true;
    updateModel (new CastSenderLostMessage ("id-2", 0), model, commands);
    assert (commands.sync_cast_calls == 0);
    assert (!model.cast.reconnecting);
}

void test_cast_volume_ignored_for_other_device () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = true;
    model.config.volume = 0.2;
    updateModel (new CastVolumeMessage ("id-2", 0.9), model, commands);
    assert (model.config.volume == 0.2);
    assert (commands.set_volume_calls == 0);
    assert (commands.set_cast_volume_calls == 0);
}

void test_cast_sender_lost_reattaches () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = true;
    model.player.state = PlaybackState.PLAYING;
    model.cast.device_volume = 0.5;
    var cmd = updateModel (new CastSenderLostMessage ("id-1", 0), model, commands);
    assert (cmd != null);
    assert (commands.sync_cast_calls == 1);
    // The old poller must not keep publishing titles for the previous stream.
    assert (commands.stop_cast_metadata_calls == 1);
    assert (model.cast.status == CastStatus.PLAYING);
    assert (!model.cast.attached);
    assert (model.cast.reconnecting);
    assert (model.cast.device_volume == -1.0);
    assert (model.player.playing);
    assert (model.player.status == _("Reconnecting…"));
}

void test_cast_sender_lost_ignored_while_local () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.target = PlaybackTarget.LOCAL;
    model.cast.status = CastStatus.IDLE;
    updateModel (new CastSenderLostMessage ("id-1", 0), model, commands);
    assert (commands.sync_cast_calls == 0);
    assert (!model.cast.reconnecting);
}

void test_cast_sender_lost_caps_reconnects () {
    // A receiver that drops the sender again right after every attach is not
    // recovering: retrying forever would keep every cast control inert.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    int64 now = 1000000000;
    for (int i = 0; i < 3; i++) {
        // Each attempt reached a live session again before it dropped.
        model.cast.attached = true;
        model.cast.status = CastStatus.PLAYING;
        updateModel (new CastSenderLostMessage ("id-1", now + i), model,
            commands);
    }
    assert (commands.sync_cast_calls == 3);
    assert (model.cast.reconnecting);
    model.cast.attached = true;
    model.cast.status = CastStatus.PLAYING;
    updateModel (new CastSenderLostMessage ("id-1", now + 3), model, commands);
    // Past the cap the cast is reported lost, so the controls work again.
    assert (commands.sync_cast_calls == 3);
    assert (!model.cast.reconnecting);
    assert (model.cast.status == CastStatus.LOST);
    assert (model.player.status == _("Device disconnected"));
}

void test_cast_sender_lost_quiet_period_resets_streak () {
    // Drops far apart are separate incidents, not a flapping loop: a cast that
    // survives for a while must not accumulate its way to a reported loss.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    int64 now = 1000000000;
    for (int i = 0; i < 3; i++) {
        model.cast.attached = true;
        model.cast.status = CastStatus.PLAYING;
        updateModel (new CastSenderLostMessage ("id-1", now + i), model,
            commands);
    }
    model.cast.reconnect_last_us = now - 300 * 1000000L;
    model.cast.attached = true;
    model.cast.status = CastStatus.PLAYING;
    updateModel (new CastSenderLostMessage ("id-1", now + 3), model, commands);
    assert (commands.sync_cast_calls == 4);
    assert (model.cast.reconnecting);
    assert (model.cast.status == CastStatus.PLAYING);
}

void test_cast_volume_not_sent_while_reconnecting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = false;
    model.cast.reconnecting = true;
    model.config.volume = 0.4;
    updateModel (new SetVolumeMessage (0.7), model, commands);
    assert (model.config.volume == 0.7);
    assert (commands.set_volume_calls == 1);
    assert (commands.set_cast_volume_calls == 0);
}

void test_play_local_ignored_while_reconnecting () {
    // Local playback would double up with a receiver that is still streaming.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = true;
    model.cast.reconnecting = true;
    updateModel (new PlayLocalMessage (), model, commands);
    assert (model.cast.reconnecting);
    assert (model.cast.attached);
    assert (model.player.target == PlaybackTarget.CAST);
}

void test_cast_reconnect_without_session_reports_lost () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.player.state = PlaybackState.PLAYING;
    model.cast.reconnecting = true;
    updateModel (new CastSessionDetectedMessage ("id-1", "", "", "", ""),
        model, commands);
    assert (!model.cast.reconnecting);
    assert (model.cast.status == CastStatus.LOST);
    assert (!model.player.playing);
    assert (model.player.status == _("Device disconnected"));
}

void test_cast_reconnect_adopt_failure_reports_lost () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.player.state = PlaybackState.PLAYING;
    model.cast.reconnecting = true;
    updateModel (new CastAdoptFailedMessage ("id-1"), model, commands);
    assert (!model.cast.reconnecting);
    assert (model.cast.status == CastStatus.LOST);
    assert (model.player.target == PlaybackTarget.CAST);
}

void test_cast_reconnect_reattaches_live_session () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.player.state = PlaybackState.PLAYING;
    model.cast.reconnecting = true;
    updateModel (new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "Live", "Default Media Receiver"),
        model, commands);
    assert (commands.adopt_cast_calls == 1);
    assert (commands.last_adopt_url == "https://example.test/live");
    assert (model.player.target == PlaybackTarget.CAST);
}

void test_cast_reconnect_keeps_reconnecting_status () {
    // Between the probe resolving and the adoption completing the socket is
    // still down: the player must keep telling the user it is reconnecting.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.player.stream_url = "https://example.test/live";
    model.player.state = PlaybackState.PLAYING;
    model.cast.reconnecting = true;
    model.player.status = _("Reconnecting…");
    updateModel (new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "", "Default Media Receiver"),
        model, commands);
    assert (commands.adopt_cast_calls == 1);
    assert (model.player.status == _("Reconnecting…"));
}

void test_cast_reattach_keeps_title_when_probe_has_none () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.player.stream_url = "https://example.test/live";
    model.player.stream_title = "Creed - One Last Breath";
    model.player.last_notified_title = "Creed - One Last Breath";
    model.player.state = PlaybackState.PLAYING;
    model.cast.reconnecting = true;
    updateModel (new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "", "Default Media Receiver"),
        model, commands);
    // The receiver exposes no metadata, so the probe's title is empty: the ICY
    // title already shown must survive the re-attach.
    assert (model.player.stream_title == "Creed - One Last Breath");
    assert (model.player.last_notified_title == "Creed - One Last Breath");
}

void test_cast_adopt_clears_title_for_another_stream () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.player.stream_url = "https://example.test/live";
    model.player.stream_title = "Old title";
    model.player.state = PlaybackState.PLAYING;
    model.cast.reconnecting = true;
    updateModel (new CastSessionDetectedMessage ("id-1",
        "https://example.test/other", "PLAYING", "", "Default Media Receiver"),
        model, commands);
    assert (model.player.stream_title == "");
    assert (model.player.last_notified_title == "");
}

void test_local_metadata_ignored_while_casting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.state = PlaybackState.PLAYING;
    model.player.stream_title = "Cast title";
    updateModel (new PlayerMetadataChangedMessage ("Local title", 192),
        model, commands);
    assert (model.player.stream_title == "Cast title");
}

void test_cast_adopt_restarts_metadata_without_title () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.stream_url = "https://example.test/live";
    model.player.stream_title = "";
    updateModel (new CastAdoptedMessage ("id-1", "PLAYING"), model, commands);
    assert (commands.stop_cast_metadata_calls == 1);
    assert (commands.start_cast_metadata_calls == 1);
}

void test_cast_adopt_keeps_metadata_with_title () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.stream_url = "https://example.test/live";
    model.player.stream_title = "Creed - One Last Breath";
    updateModel (new CastAdoptedMessage ("id-1", "PLAYING"), model, commands);
    assert (commands.stop_cast_metadata_calls == 0);
    assert (commands.start_cast_metadata_calls == 1);
}

void test_cast_adopt_after_reconnect_restarts_metadata () {
    // The re-attach stopped the poller: with a title already shown it must
    // still restart, otherwise the new stream never gets titles.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.stream_url = "https://example.test/live";
    model.player.stream_title = "Creed - One Last Breath";
    model.cast.reconnecting = true;
    updateModel (new CastAdoptedMessage ("id-1", "PLAYING"), model, commands);
    assert (commands.stop_cast_metadata_calls == 1);
    assert (commands.start_cast_metadata_calls == 1);
}

void test_select_cast_device_after_loss_keeps_lost () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.LOST;
    model.cast.error = "Device disconnected";
    updateModel (new SelectCastDeviceMessage ("id-1", "Kitchen", "127.0.0.1",
        8009), model, commands);
    assert (model.cast.status == CastStatus.LOST);
    assert (model.cast.error == "Device disconnected");
}

void test_play_station_clears_remote_label () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast.remote_label = "Kitchen is casting";
    model.cast.pending_label = "Kitchen is casting";
    model.player.target = PlaybackTarget.LOCAL;
    updateModel (new PlayStationMessage (make_station ("s1")), model, commands);
    assert (model.cast.remote_label == "");
    assert (model.cast.pending_label == "");
}

void test_set_cast_keep_on_quit () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    updateModel (new SetCastKeepOnQuitMessage (false), model, commands);
    assert (!model.config.cast_keep_on_quit);
    assert (commands.save_calls == 1);
}

void test_cast_retry_after_play_local_does_not_cast () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    var station = make_station ("s1");
    model.config.add_station (station);
    model.config.last_station_id = "s1";
    model.player.station = station;
    model.player.stream_url = "https://example.test/s1";
    model.player.state = PlaybackState.PLAYING;
    model.cast.retry_on_discovery = true;
    model.cast.resume_pending = true;
    updateModel (new PlayLocalMessage (), model, commands);
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (!model.cast.retry_on_discovery);
    assert (!model.cast.resume_pending);
    updateModel (new CastDevicesDiscoveredMessage (
        new CastDevice[] { make_cast_device ("id-1", "Kitchen") }), model,
        commands);
    assert (commands.cast_calls == 0);
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (model.player.playing);
}

void test_cast_remove_current_station_ignored_while_reconnecting () {
    // The receiver cannot be told to stop, so removing the casted station would
    // leave it playing a station the app no longer has.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    var station = make_station ("s1");
    model.config.add_station (station);
    model.player.station = station;
    model.player.state = PlaybackState.PLAYING;
    model.cast.retry_on_discovery = true;
    model.cast.resume_pending = true;
    model.cast.attached = true;
    model.cast.reconnecting = true;
    updateModel (new RemoveStationMessage ("s1"), model, commands);
    assert (model.player.station == station);
    assert (model.config.stations.length == 1);
    assert (model.player.target == PlaybackTarget.CAST);
    assert (model.cast.reconnecting);
    assert (model.cast.retry_on_discovery);
    assert (model.cast.resume_pending);
    assert (commands.stop_cast_calls == 0);
    // A click that changes nothing must say why, not silently do nothing.
    assert (model.status_message == _("Waiting for the cast to reconnect"));
}

void test_cast_remove_current_station_clears_retry () {
    // Without a re-attach the casted station is removed and the cast stops.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    var station = make_station ("s1");
    model.config.add_station (station);
    model.player.station = station;
    model.player.state = PlaybackState.PLAYING;
    model.cast.retry_on_discovery = true;
    model.cast.resume_pending = true;
    model.cast.attached = true;
    updateModel (new RemoveStationMessage ("s1"), model, commands);
    assert (model.player.station == null);
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (!model.cast.retry_on_discovery);
    assert (!model.cast.resume_pending);
    assert (!model.cast.attached);
}

void test_cast_remove_other_station_while_reconnecting () {
    // A station that is not casting is removed normally.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    var casted = make_station ("s1");
    var other = make_station ("s2");
    model.config.add_station (casted);
    model.config.add_station (other);
    model.player.station = casted;
    model.cast.reconnecting = true;
    updateModel (new RemoveStationMessage ("s2"), model, commands);
    assert (model.player.station == casted);
    assert (model.config.stations.length == 1);
    assert (model.cast.reconnecting);
}

void test_cast_detected_while_connecting_is_ignored () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    var station = make_station ("s1");
    model.config.add_station (station);
    model.player.station = station;
    model.player.stream_url = "https://example.test/s1";
    model.cast.status = CastStatus.CONNECTING;
    model.player.state = PlaybackState.PLAYING;
    updateModel (new CastSessionDetectedMessage ("id-1",
        "https://example.test/other", "PLAYING", "Other", "Default"), model,
        commands);
    assert (commands.adopt_cast_calls == 0);
    assert (model.player.station == station);
    assert (model.player.stream_url == "https://example.test/s1");
}

void test_cast_discover_ignored_while_playing () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.PLAYING;
    model.cast.attached = true;
    model.player.state = PlaybackState.PLAYING;
    updateModel (new DiscoverCastDevicesMessage (), model, commands);
    assert (commands.discover_cast_calls == 0);
    assert (model.cast.status == CastStatus.PLAYING);
    updateModel (new CastDiscoveryFailedMessage ("boom"), model, commands);
    assert (model.cast.status == CastStatus.PLAYING);
    assert (model.cast.error == "");
    updateModel (new SelectCastDeviceMessage ("id-2", "Bedroom",
        "127.0.0.2", 8009), model, commands);
    assert (model.cast.device_id == "id-1");
}

void test_cast_adopt_failed_releases_sleep () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.player.state = PlaybackState.PLAYING;
    model.cast.status = CastStatus.CONNECTING;
    updateModel (new CastAdoptFailedMessage ("id-1"), model, commands);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_discovery_failed_releases_retry_sleep () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast.status = CastStatus.DISCOVERING;
    model.cast.retry_on_discovery = true;
    updateModel (new CastDiscoveryFailedMessage ("no devices"), model, commands);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_adopted_paused_releases_sleep () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    updateModel (new CastAdoptedMessage ("id-1", "PAUSED"), model, commands);
    assert (!model.player.playing);
    assert (commands.inhibit_sleep_calls == 0);
    assert (commands.release_sleep_calls == 1);
}

void register_cast_tests () {
    Test.add_func ("/update/cast/set_loss_action", test_set_cast_loss_action_saves_config);
    Test.add_func ("/update/cast/lost_wait", test_cast_lost_wait_stops_playback);
    Test.add_func ("/update/cast/lost_play_local", test_cast_lost_play_local_resumes_here);
    Test.add_func ("/update/cast/lost_play_local_without_station", test_cast_lost_play_local_without_station_stops);
    Test.add_func ("/update/cast/paused", test_cast_paused_marks_paused);
    Test.add_func ("/update/cast/buffering", test_cast_buffering_marks_buffering);
    Test.add_func ("/update/cast/toggle_without_stream", test_cast_toggle_without_stream_ignored);
    Test.add_func ("/update/cast/discovered_preserves_lost_error", test_cast_devices_discovered_preserves_lost_error);
    Test.add_func ("/update/cast/lost_clears_resume_pending", test_cast_lost_clears_resume_pending);
    Test.add_func ("/update/cast/buffering_clears_resume_pending", test_cast_buffering_clears_resume_pending);
    Test.add_func ("/update/cast/paused_ignores_other_device", test_cast_paused_ignores_other_device);
    Test.add_func ("/update/cast/lost_ignores_other_device", test_cast_lost_ignores_other_device);
    Test.add_func ("/update/cast/discovered_preserves_paused", test_cast_devices_discovered_preserves_paused);
    Test.add_func ("/update/cast/is_active", test_cast_active_only_for_live_states);
    Test.add_func ("/update/cast/sync_starts_probe", test_cast_sync_starts_probe);
    Test.add_func ("/update/cast/sync_restores_local", test_cast_sync_restores_local_immediately);
    Test.add_func ("/update/cast/detected_no_session_after_stop", test_cast_detected_no_session_after_stop_does_not_restore);
    Test.add_func ("/update/cast/detected_no_session_after_pause", test_cast_detected_no_session_after_pause_does_not_restore);
    Test.add_func ("/update/cast/detected_adopts_known_station", test_cast_detected_adopts_known_station);
    Test.add_func ("/update/cast/detected_adds_missing_station", test_cast_detected_adds_missing_station);
    Test.add_func ("/update/cast/detected_adopts_when_not_casting_yet", test_cast_detected_adopts_when_not_casting_yet);
    Test.add_func ("/update/cast/detected_show_only_while_playing_locally", test_cast_detected_show_only_while_playing_locally);
    Test.add_func ("/update/cast/detected_live_without_url_shows_only", test_cast_detected_live_without_url_shows_only);
    Test.add_func ("/update/cast/detected_seeds_stream_title", test_cast_detected_seeds_stream_title);
    Test.add_func ("/update/cast/metadata_updates_title", test_cast_metadata_updates_title);
    Test.add_func ("/update/cast/metadata_empty_keeps_title", test_cast_metadata_empty_keeps_title);
    Test.add_func ("/update/cast/started_starts_track_metadata", test_cast_started_starts_track_metadata);
    Test.add_func ("/update/cast/started_respects_track_titles_setting", test_cast_started_respects_track_titles_setting);
    Test.add_func ("/update/cast/adopted_starts_track_metadata", test_cast_adopted_starts_track_metadata);
    Test.add_func ("/update/cast/paused_stops_track_metadata", test_cast_paused_stops_track_metadata);
    Test.add_func ("/update/cast/lost_stops_track_metadata", test_cast_lost_stops_track_metadata);
    Test.add_func ("/update/cast/metadata_ignored_when_titles_disabled", test_cast_metadata_ignored_when_titles_disabled);
    Test.add_func ("/update/cast/set_track_titles_disabled_stops_metadata", test_set_cast_track_titles_disabled_stops_metadata);
    Test.add_func ("/update/cast/set_track_titles_enabled_starts_metadata", test_set_cast_track_titles_enabled_starts_metadata);
    Test.add_func ("/update/cast/set_track_titles_interval_applies", test_set_cast_track_titles_interval_applies);
    Test.add_func ("/update/cast/set_track_titles_interval_idle_saves", test_set_cast_track_titles_interval_idle_saves);
    Test.add_func ("/update/cast/set_track_titles_interval_normalizes", test_set_cast_track_titles_interval_normalizes);
    Test.add_func ("/update/cast/set_track_titles_interval_same_is_noop", test_set_cast_track_titles_interval_same_is_noop);
    Test.add_func ("/update/cast/adopt_failed_without_restore_clears_playing", test_cast_adopt_failed_without_restore_clears_playing);
    Test.add_func ("/update/cast/detected_show_only_without_url", test_cast_detected_show_only_without_url);
    Test.add_func ("/update/cast/detected_no_session_restores", test_cast_detected_no_session_restores);
    Test.add_func ("/update/cast/adopted_marks_playing", test_cast_adopted_marks_playing);
    Test.add_func ("/update/cast/adopted_marks_paused", test_cast_adopted_marks_paused);
    Test.add_func ("/update/cast/toggle_pauses_attached", test_cast_toggle_pauses_attached);
    Test.add_func ("/update/cast/toggle_stop_not_attached", test_cast_toggle_stop_not_attached_returns_local);
    Test.add_func ("/update/cast/toggle_resumes_attached", test_cast_toggle_resumes_attached);
    Test.add_func ("/update/cast/lost_clears_attached", test_cast_lost_clears_attached);
    Test.add_func ("/update/cast/adopt_failed_does_not_restart_stream", test_cast_adopt_failed_does_not_restart_stream);
    Test.add_func ("/update/cast/paused_first_status_attaches", test_cast_paused_first_status_attaches);
    Test.add_func ("/update/cast/play_station_clears_remote_label", test_play_station_clears_remote_label);
    Test.add_func ("/update/cast/set_keep_on_quit", test_set_cast_keep_on_quit);
    Test.add_func ("/update/cast/retry_after_play_local", test_cast_retry_after_play_local_does_not_cast);
    Test.add_func ("/update/cast/remove_current_station_ignored_while_reconnecting", test_cast_remove_current_station_ignored_while_reconnecting);
    Test.add_func ("/update/cast/remove_other_station_while_reconnecting", test_cast_remove_other_station_while_reconnecting);
    Test.add_func ("/update/cast/remove_current_station_clears_retry", test_cast_remove_current_station_clears_retry);
    Test.add_func ("/update/cast/detected_while_connecting", test_cast_detected_while_connecting_is_ignored);
    Test.add_func ("/update/cast/discover_ignored_while_playing", test_cast_discover_ignored_while_playing);
    Test.add_func ("/update/cast/adopt_failed_releases_sleep", test_cast_adopt_failed_releases_sleep);
    Test.add_func ("/update/cast/discovery_failed_releases_sleep", test_cast_discovery_failed_releases_retry_sleep);
    Test.add_func ("/update/cast/adopted_paused_releases_sleep", test_cast_adopted_paused_releases_sleep);
    Test.add_func ("/update/cast/discover", test_cast_discover_starts_command);
    Test.add_func ("/update/cast/discovered", test_cast_devices_discovered);
    Test.add_func ("/update/cast/discovered_preserves_playing", test_cast_devices_discovered_preserves_playing);
    Test.add_func ("/update/cast/discovered_refreshes_address", test_cast_devices_discovered_refreshes_selected_address);
    Test.add_func ("/update/cast/discovery_failed", test_cast_discovery_failed);
    Test.add_func ("/update/cast/select", test_select_cast_device);
    Test.add_func ("/update/cast/to_selected", test_cast_to_selected_starts_command);
    Test.add_func ("/update/cast/to_selected_clears_pending", test_cast_to_selected_clears_pending_auto_resume);
    Test.add_func ("/update/cast/to_selected_no_device", test_cast_to_selected_requires_device);
    Test.add_func ("/update/cast/to_selected_no_stream", test_cast_to_selected_requires_stream);
    Test.add_func ("/update/cast/started", test_cast_started_marks_playing);
    Test.add_func ("/update/cast/started_inhibits_sleep", test_cast_started_inhibits_sleep);
    Test.add_func ("/update/cast/local_state_ignored", test_local_player_state_ignored_while_casting);
    Test.add_func ("/update/cast/failed_releases_sleep", test_cast_failed_releases_sleep);
    Test.add_func ("/update/cast/failed", test_cast_failed_keeps_cast_target);
    Test.add_func ("/update/cast/failed_while_local", test_cast_failed_while_local_keeps_playback);
    Test.add_func ("/update/cast/volume_while_casting", test_cast_volume_controls_receiver_while_casting);
    Test.add_func ("/update/cast/volume_connecting_stays_local", test_cast_volume_connecting_stays_local);
    Test.add_func ("/update/cast/volume_adopted_after_reattach", test_cast_volume_adopted_after_reattach);
    Test.add_func ("/update/cast/volume_detached_report_not_duplicate", test_cast_volume_detached_report_not_duplicate);
    Test.add_func ("/update/cast/volume_ignored_after_loss", test_cast_volume_ignored_after_loss);
    Test.add_func ("/update/cast/started_keeps_volume", test_cast_started_keeps_receiver_volume);
    Test.add_func ("/update/cast/adopted_keeps_volume", test_cast_adopted_keeps_receiver_volume);
    Test.add_func ("/update/cast/adopted_clears_reconnecting", test_cast_adopted_clears_reconnecting);
    Test.add_func ("/update/cast/to_selected_clears_reconnecting", test_cast_to_selected_clears_reconnecting);
    Test.add_func ("/update/cast/volume_adopted_while_detached", test_cast_volume_adopted_while_detached);
    Test.add_func ("/update/cast/volume_syncs_from_device", test_cast_volume_syncs_from_device);
    Test.add_func ("/update/cast/volume_repeat_report_ignored", test_cast_volume_repeat_report_ignored);
    Test.add_func ("/update/cast/volume_one_step_remote_change_adopted", test_cast_volume_one_step_remote_change_adopted);
    Test.add_func ("/update/cast/volume_adopts_beyond_echo_step", test_cast_volume_adopts_beyond_echo_step);
    Test.add_func ("/update/cast/volume_ignored_while_local", test_cast_volume_ignored_while_local);
    Test.add_func ("/update/cast/volume_not_sent_while_reconnecting", test_cast_volume_not_sent_while_reconnecting);
    Test.add_func ("/update/cast/play_local_ignored_while_reconnecting", test_play_local_ignored_while_reconnecting);
    Test.add_func ("/update/cast/play_station_clears_reconnecting", test_play_station_clears_reconnecting);
    Test.add_func ("/update/cast/toggle_play_restarts_cast_when_not_reconnecting", test_toggle_play_restarts_cast_when_not_reconnecting);
    Test.add_func ("/update/cast/toggle_play_ignored_while_reconnecting", test_toggle_play_ignored_while_reconnecting);
    Test.add_func ("/update/cast/commands_ignored_while_reconnecting", test_cast_commands_ignored_while_reconnecting);
    Test.add_func ("/update/cast/commands_work_after_reconnect", test_cast_commands_work_after_reconnect);
    Test.add_func ("/update/cast/reconnect_adopts_while_connecting", test_cast_reconnect_adopts_while_connecting);
    Test.add_func ("/update/cast/reconnecting_cleared_by_lifecycle_messages", test_cast_reconnecting_cleared_by_lifecycle_messages);
    Test.add_func ("/update/cast/lifecycle_ignored_for_other_device", test_cast_lifecycle_ignored_for_other_device);
    Test.add_func ("/update/cast/sender_lost_reattaches", test_cast_sender_lost_reattaches);
    Test.add_func ("/update/cast/sender_lost_ignored_while_local", test_cast_sender_lost_ignored_while_local);
    Test.add_func ("/update/cast/sender_lost_caps_reconnects", test_cast_sender_lost_caps_reconnects);
    Test.add_func ("/update/cast/sender_lost_quiet_period_resets_streak", test_cast_sender_lost_quiet_period_resets_streak);
    Test.add_func ("/update/cast/sender_lost_ignored_for_other_device", test_cast_sender_lost_ignored_for_other_device);
    Test.add_func ("/update/cast/volume_ignored_for_other_device", test_cast_volume_ignored_for_other_device);
    Test.add_func ("/update/cast/reconnect_without_session_reports_lost", test_cast_reconnect_without_session_reports_lost);
    Test.add_func ("/update/cast/reconnect_adopt_failure_reports_lost", test_cast_reconnect_adopt_failure_reports_lost);
    Test.add_func ("/update/cast/reconnect_reattaches_live_session", test_cast_reconnect_reattaches_live_session);
    Test.add_func ("/update/cast/reconnect_keeps_reconnecting_status", test_cast_reconnect_keeps_reconnecting_status);
    Test.add_func ("/update/cast/reattach_keeps_title_without_probe_title", test_cast_reattach_keeps_title_when_probe_has_none);
    Test.add_func ("/update/cast/adopt_clears_title_for_another_stream", test_cast_adopt_clears_title_for_another_stream);
    Test.add_func ("/update/player_metadata_ignored_while_casting", test_local_metadata_ignored_while_casting);
    Test.add_func ("/update/cast/adopt_restarts_metadata_without_title", test_cast_adopt_restarts_metadata_without_title);
    Test.add_func ("/update/cast/adopt_keeps_metadata_with_title", test_cast_adopt_keeps_metadata_with_title);
    Test.add_func ("/update/cast/adopt_after_reconnect_restarts_metadata", test_cast_adopt_after_reconnect_restarts_metadata);
    Test.add_func ("/update/cast/select_after_loss_keeps_lost", test_select_cast_device_after_loss_keeps_lost);
    Test.add_func ("/update/cast/failed_autoresume_discovers", test_cast_failed_autoresume_discovers);
    Test.add_func ("/update/cast/rediscovered_retries", test_cast_devices_discovered_retries_cast);
    Test.add_func ("/update/cast/rediscovered_clears_reconnecting", test_cast_rediscovery_clears_reconnecting);
    Test.add_func ("/update/cast/rediscovered_not_found", test_cast_devices_discovered_not_found_stops);
    Test.add_func ("/update/cast/restore_in_cast_mode", test_restore_last_station_in_cast_mode_resumes_cast);
    Test.add_func ("/update/cast/stopped_returns_local", test_cast_stopped_returns_local);
    Test.add_func ("/update/cast/stopped_after_play_local", test_cast_stopped_after_play_local_keeps_playing);
    Test.add_func ("/update/cast/stopped_then_toggle_local", test_cast_stopped_then_toggle_plays_locally);
    Test.add_func ("/update/cast/stop_playback_then_play_local", test_stop_playback_then_play_plays_locally);
    Test.add_func ("/update/cast/stop", test_stop_cast_returns_command);
    Test.add_func ("/update/cast/stop_clears_playing_state", test_stop_cast_clears_playing_state);
    Test.add_func ("/update/cast/play_local", test_play_local_switches_target);
    Test.add_func ("/update/cast/play_station_sets_url", test_play_station_sets_stream_url);
    Test.add_func ("/update/cast/play_station_cast", test_play_station_cast_target_uses_cast_command);
    Test.add_func ("/update/cast/play_station_cast_clears_pending", test_play_station_cast_clears_pending_auto_resume);
    Test.add_func ("/update/cast/stop_playback_cast", test_stop_playback_cast_target_stops_cast);
    Test.add_func ("/update/cast/stop_playback_ignored_while_reconnecting", test_stop_playback_ignored_while_reconnecting);
}
