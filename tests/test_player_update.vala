// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Sergii Fesenko

using Gradio;

void test_player_error_notifies () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    var cmd = updateModel (new PlayerErrorMessage ("boom"), model, commands);
    assert (cmd != null);
    assert (commands.notify_calls == 1);
    assert (commands.last_notification == "boom");
}

void test_player_status_and_app_feedback_stay_separate () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    model.status_message = "keep me";
    updateModel (new PlayerStateChangedMessage (true), model, commands);
    assert (model.player.status == "");
    assert (model.status_message == "keep me");

    model.player.status = "keep me too";
    updateModel (new ExportSucceededMessage ("/tmp/out.json", 3), model, commands);
    assert (model.status_message == "Exported 3 stations");
    assert (model.player.status == "keep me too");
}

void test_play_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");

    var cmd = updateModel (new PlayStationMessage (station), model, commands);
    assert (cmd != null);
    assert (model.player.station == station);
    assert (model.player.playing == true);
    assert (model.player.status == "Connecting…");
    assert (commands.play_calls == 1);
    assert (model.config.last_station_id == "u1");
    assert (commands.save_calls == 1);
}

void test_play_remote_reports_click () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");

    var cmd = updateModel (new PlayStationMessage (station), model, commands);
    assert (cmd != null);
    assert (model.player.playing);
    assert (commands.play_calls == 1);
    assert (commands.report_click_calls == 1);
    assert (commands.last_report_click_id == "u1");
}

void test_play_local_does_not_report_click () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("local-u1");
    station.is_local = true;

    var cmd = updateModel (new PlayStationMessage (station), model, commands);
    assert (cmd != null);
    assert (model.player.playing);
    assert (commands.play_calls == 1);
    assert (commands.report_click_calls == 0);
}

void test_toggle_play () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    assert (updateModel (new TogglePlayMessage (), model, commands) == null);
    assert (commands.play_calls == 0);
    assert (commands.stop_calls == 0);

    model.player.station = make_station ("u1");
    updateModel (new TogglePlayMessage (), model, commands);
    assert (model.player.playing == true);
    assert (commands.play_calls == 1);

    updateModel (new TogglePlayMessage (), model, commands);
    assert (model.player.playing == false);
    assert (commands.stop_calls == 1);
}

void test_toggle_pause_is_not_a_stop () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.player.station = make_station ("u1");
    model.player.state = PlaybackState.PLAYING;

    updateModel (new TogglePlayMessage (), model, commands);
    assert (model.player.playing == false);
    assert (model.player.playback_stopped == false);

    updateModel (new StopPlaybackMessage (), model, commands);
    assert (model.player.playback_stopped == true);
}

void test_player_state () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new PlayerStateChangedMessage (true), model, commands);
    assert (model.player.playing == true);
    assert (model.player.status == "");

    updateModel (new PlayerStateChangedMessage (false), model, commands);
    assert (model.player.playing == false);
    assert (model.player.status == "");
}

void test_player_metadata () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.player.state = PlaybackState.PLAYING;

    updateModel (new PlayerMetadataChangedMessage ("Track", 192), model, commands);
    assert (model.player.stream_title == "Track");
    assert (model.player.stream_bitrate == 192);
}

void test_player_error () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.player.state = PlaybackState.PLAYING;
    model.player.stream_title = "Track";
    model.player.stream_bitrate = 192;

    updateModel (new PlayerErrorMessage ("boom"), model, commands);
    assert (model.player.playing == false);
    assert (model.player.status == "boom");
    assert (model.player.stream_title == "");
    assert (model.player.stream_bitrate == 0);
}

void test_error_survives_stopped_state () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.player.state = PlaybackState.PLAYING;

    updateModel (new PlayerErrorMessage ("boom"), model, commands);
    updateModel (new PlayerStateChangedMessage (false), model, commands);
    assert (model.player.playing == false);
    assert (model.player.status == "boom");
}

void test_play_clears_error_state () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.player.state = PlaybackState.PLAYING;
    updateModel (new PlayerErrorMessage ("boom"), model, commands);

    updateModel (new PlayStationMessage (make_station ("u1")), model, commands);
    updateModel (new PlayerStateChangedMessage (false), model, commands);
    assert (model.player.status == "");
}

void test_stop_clears_metadata () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.player.station = make_station ("u1");
    model.player.state = PlaybackState.PLAYING;
    model.player.stream_title = "Track";
    model.player.stream_bitrate = 192;

    updateModel (new TogglePlayMessage (), model, commands);
    assert (model.player.playing == false);
    assert (model.player.stream_title == "");
    assert (model.player.stream_bitrate == 0);
}

void test_set_volume_clamps () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new SetVolumeMessage (-0.5), model, commands);
    assert (model.config.volume == 0.0);
    assert (commands.last_volume == 0.0);

    updateModel (new SetVolumeMessage (1.5), model, commands);
    assert (model.config.volume == 1.0);
    assert (commands.last_volume == 1.0);
    assert (commands.set_volume_calls == 2);
}

void test_stop_hidden_vs_visible () {
    var hidden = make_model ();
    var hidden_commands = new RecordingCommands ();
    hidden.player.state = PlaybackState.PLAYING;
    hidden.window_hidden = true;
    updateModel (new StopPlaybackMessage (), hidden, hidden_commands);
    assert (hidden_commands.stop_calls == 1);
    assert (hidden_commands.release_background_calls == 1);
    assert (hidden_commands.quit_calls == 1);
    assert (!hidden.window_hidden);

    var visible = make_model ();
    var visible_commands = new RecordingCommands ();
    visible.player.state = PlaybackState.PLAYING;
    updateModel (new StopPlaybackMessage (), visible, visible_commands);
    assert (visible_commands.release_background_calls == 1);
    assert (visible_commands.quit_calls == 0);

    var toggled = make_model ();
    var toggled_commands = new RecordingCommands ();
    toggled.player.station = make_station ("u1");
    toggled.player.state = PlaybackState.PLAYING;
    toggled.window_hidden = true;
    updateModel (new TogglePlayMessage (), toggled, toggled_commands);
    assert (!toggled.player.playing);
    assert (toggled_commands.stop_calls == 1);
    assert (toggled_commands.release_background_calls == 1);
    assert (toggled_commands.quit_calls == 1);
}

void test_sleep_transitions () {
    var play = make_model ();
    var play_commands = new RecordingCommands ();
    updateModel (new PlayStationMessage (make_station ("u1")), play, play_commands);
    assert (play_commands.inhibit_sleep_calls == 1);

    var stop = make_model ();
    var stop_commands = new RecordingCommands ();
    stop.player.state = PlaybackState.PLAYING;
    updateModel (new StopPlaybackMessage (), stop, stop_commands);
    assert (stop_commands.release_sleep_calls == 1);

    var toggle = make_model ();
    var toggle_commands = new RecordingCommands ();
    toggle.player.station = make_station ("u1");
    toggle.player.state = PlaybackState.PLAYING;
    updateModel (new TogglePlayMessage (), toggle, toggle_commands);
    assert (toggle_commands.release_sleep_calls == 1);
}

void test_player_error_releases_sleep () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.player.state = PlaybackState.PLAYING;
    updateModel (new PlayerErrorMessage ("boom"), model, commands);
    assert (commands.release_sleep_calls == 1);
}

void test_player_error_hidden_leaves_background () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.player.state = PlaybackState.PLAYING;
    model.window_hidden = true;
    updateModel (new PlayerErrorMessage ("boom"), model, commands);
    assert (commands.release_sleep_calls == 1);
    assert (commands.release_background_calls == 1);
    assert (commands.quit_calls == 1);
    assert (!model.window_hidden);
}

void test_player_reconnecting_is_not_an_error () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.player.state = PlaybackState.PLAYING;
    model.window_hidden = true;

    updateModel (new PlayerReconnectingMessage ("Reconnecting…"), model, commands);

    assert (!model.player.playing);
    assert (!model.player.playback_failed);
    assert (model.player.status == "Reconnecting…");
    assert (commands.notify_calls == 0);
    assert (commands.release_sleep_calls == 1);
    assert (commands.release_background_calls == 0);
    assert (commands.quit_calls == 0);
    assert (model.window_hidden);
}

void test_sleep_release_without_acquire () {
    var inhibitor = new Gradio.SleepInhibitor ();
    inhibitor.release ();
    assert (!inhibitor.active);
}

void test_sleep_acquire_returns_real_descriptor () {
    var inhibitor = new Gradio.SleepInhibitor ();
    inhibitor.timeout_msec = 500;
    if (!inhibitor.acquire ()) {
        Test.skip ("system bus or login1 inhibitor unavailable");
        return;
    }
    assert (inhibitor.active);
    assert (inhibitor.handle > 2);
    inhibitor.release ();
    assert (!inhibitor.active);
}

void test_now_playing_dedupes_and_resets () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    updateModel (new PlayStationMessage (make_station ("u1")), model, commands);
    // Switching stations is not a track change: stay quiet until metadata arrives.
    assert (commands.now_playing_calls == 0);
    assert (model.player.last_notified_title == "");

    updateModel (new PlayerMetadataChangedMessage ("Track", 192), model, commands);
    assert (commands.now_playing_calls == 1);
    assert (commands.last_now_playing_title == "Track");
    updateModel (new PlayerMetadataChangedMessage ("Track", 192), model, commands);
    assert (commands.now_playing_calls == 1);
    updateModel (new PlayerMetadataChangedMessage ("Next", 192), model, commands);
    assert (commands.now_playing_calls == 2);
    assert (commands.last_now_playing_title == "Next");

    // A later station switch resets dedupe so its first track notifies again.
    updateModel (new PlayStationMessage (make_station ("u2")), model, commands);
    updateModel (new PlayerMetadataChangedMessage ("Track", 192), model, commands);
    assert (commands.now_playing_calls == 3);
}

void test_disabled_notifications_suppress_all () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.notifications_enabled = false;
    model.player.state = PlaybackState.PLAYING;

    updateModel (new PlayStationMessage (make_station ("u1")), model, commands);
    updateModel (new PlayerMetadataChangedMessage ("Track", 192), model, commands);
    updateModel (new PlayerErrorMessage ("boom"), model, commands);
    assert (commands.now_playing_calls == 0);
    assert (commands.notify_calls == 0);
}

void test_track_history_helper () {
    string[] history = {};
    history = PlaybackLifecycle.push_track_title (history, "A", 10);
    history = PlaybackLifecycle.push_track_title (history, "B", 10);
    history = PlaybackLifecycle.push_track_title (history, "B", 10);
    assert (history.length == 2 && history[0] == "B" && history[1] == "A");

    for (int i = 0; i < 12; i++)
        history = PlaybackLifecycle.push_track_title (history, "Track %d".printf (i), 10);
    assert (history.length == 10);
    assert (history[0] == "Track 11");
    assert (history[9] == "Track 2");

    history = PlaybackLifecycle.push_track_title (history, "   ", 10);
    assert (history.length == 10);
}

void test_metadata_and_station_change_update_history () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    updateModel (new PlayStationMessage (make_station ("u1")), model, commands);
    updateModel (new PlayerMetadataChangedMessage ("First", 192), model, commands);
    updateModel (new PlayerMetadataChangedMessage ("First", 192), model, commands);
    assert (model.player.track_history.length == 1);

    updateModel (new PlayStationMessage (make_station ("u2")), model, commands);
    updateModel (new PlayerMetadataChangedMessage ("Second", 192), model, commands);
    assert (model.player.track_history.length == 2);
    assert (model.player.track_history[0] == "Second");
    assert (model.player.track_history[1] == "First");
}

void test_player_state_toggles_sleep () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new PlayerStateChangedMessage (true), model, commands);
    assert (commands.inhibit_sleep_calls == 1);

    updateModel (new PlayerStateChangedMessage (false), model, commands);
    assert (commands.release_sleep_calls == 1);
}

void test_metadata_after_stop_is_ignored () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.player.station = make_station ("u1");
    model.player.state = PlaybackState.PLAYING;
    updateModel (new StopPlaybackMessage (), model, commands);

    updateModel (new PlayerMetadataChangedMessage ("Ghost", 192), model, commands);
    assert (model.player.stream_title == "");
    assert (model.player.stream_bitrate == 0);
    assert (model.player.track_history.length == 0);
    assert (commands.now_playing_calls == 0);
}

void test_sleep_inhibitor_bounded_timeout () {
    var inhibitor = new Gradio.SleepInhibitor ();
    assert (inhibitor.timeout_msec > 0);
    assert (inhibitor.timeout_msec <= 5000);
}

void test_sleep_acquire_async_returns_real_descriptor () {
    var inhibitor = new Gradio.SleepInhibitor ();
    inhibitor.timeout_msec = 500;
    var loop = new GLib.MainLoop ();
    bool acquired = false;
    inhibitor.acquire_async.begin (null, (obj, res) => {
        acquired = inhibitor.acquire_async.end (res);
        loop.quit ();
    });
    loop.run ();
    if (!acquired) {
        Test.skip ("system bus or login1 inhibitor unavailable");
        return;
    }
    assert (inhibitor.active);
    assert (inhibitor.handle > 2);
    inhibitor.release ();
    assert (!inhibitor.active);
}

void test_pipeline_stop_message_preserves_stopped_and_failed () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    updateModel (new PlayStationMessage (station), model, commands);
    updateModel (new StopPlaybackMessage (), model, commands);
    assert (model.player.state == PlaybackState.STOPPED);
    updateModel (new PlayerStateChangedMessage (false), model, commands);
    assert (model.player.state == PlaybackState.STOPPED);
    assert (model.player.playback_stopped);

    updateModel (new PlayStationMessage (station), model, commands);
    updateModel (new PlayerErrorMessage ("boom"), model, commands);
    assert (model.player.state == PlaybackState.FAILED);
    updateModel (new PlayerStateChangedMessage (false), model, commands);
    assert (model.player.state == PlaybackState.FAILED);
    assert (model.player.playback_failed);
}

void register_player_tests () {
    Test.add_func ("/update/pipeline_stop_preserves_stopped_and_failed", test_pipeline_stop_message_preserves_stopped_and_failed);
    Test.add_func ("/update/player_state_sleep", test_player_state_toggles_sleep);
    Test.add_func ("/update/metadata_after_stop_ignored", test_metadata_after_stop_is_ignored);
    Test.add_func ("/update/sleep_inhibitor_bounded_timeout", test_sleep_inhibitor_bounded_timeout);
    Test.add_func ("/update/track_history_helper", test_track_history_helper);
    Test.add_func ("/update/track_history_model", test_metadata_and_station_change_update_history);
    Test.add_func ("/update/now_playing_dedupes", test_now_playing_dedupes_and_resets);
    Test.add_func ("/update/notifications_disabled", test_disabled_notifications_suppress_all);
    Test.add_func ("/update/sleep_transitions", test_sleep_transitions);
    Test.add_func ("/update/player_error_releases_sleep", test_player_error_releases_sleep);
    Test.add_func ("/update/player_error_hidden_leaves_background", test_player_error_hidden_leaves_background);
    Test.add_func ("/update/player_reconnecting", test_player_reconnecting_is_not_an_error);
    Test.add_func ("/update/sleep_release_without_acquire", test_sleep_release_without_acquire);
    Test.add_func ("/update/sleep_acquire_real_descriptor", test_sleep_acquire_returns_real_descriptor);
    Test.add_func ("/update/sleep_acquire_async_real_descriptor", test_sleep_acquire_async_returns_real_descriptor);
    Test.add_func ("/update/stop_hidden_vs_visible", test_stop_hidden_vs_visible);
    Test.add_func ("/update/player_error_notifies", test_player_error_notifies);
    Test.add_func ("/update/player_status_split", test_player_status_and_app_feedback_stay_separate);
    Test.add_func ("/update/play_station", test_play_station);
    Test.add_func ("/update/play_remote_reports_click", test_play_remote_reports_click);
    Test.add_func ("/update/play_local_does_not_report_click", test_play_local_does_not_report_click);
    Test.add_func ("/update/toggle_play", test_toggle_play);
    Test.add_func ("/update/toggle_pause_not_stop", test_toggle_pause_is_not_a_stop);
    Test.add_func ("/update/player_state", test_player_state);
    Test.add_func ("/update/player_metadata", test_player_metadata);
    Test.add_func ("/update/player_error", test_player_error);
    Test.add_func ("/update/error_survives_stopped_state", test_error_survives_stopped_state);
    Test.add_func ("/update/play_clears_error_state", test_play_clears_error_state);
    Test.add_func ("/update/stop_clears_metadata", test_stop_clears_metadata);
    Test.add_func ("/update/set_volume_clamps", test_set_volume_clamps);
}
