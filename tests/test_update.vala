// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Sergii Fesenko

using Gradio;
using Cast;

void test_defaults () {
    var model = make_model ();
    assert (model.view == ViewMode.LIBRARY);
    assert (model.player.station == null);
    assert (model.player.playing == false);
    assert (model.search.results.length == 0);
}

void test_cast_mode_restores_cast_target () {
    var config = new AppConfig ("/tmp/gradio-test-config.json");
    config.cast_mode = true;
    config.cast_device_id = "id-1";
    config.cast_device_name = "Kitchen";
    var model = new AppModel (config);
    assert (model.player.target == PlaybackTarget.CAST);
    assert (model.cast.status == CastStatus.READY);
}

void test_cast_mode_without_device_falls_back_local () {
    var config = new AppConfig ("/tmp/gradio-test-config.json");
    config.cast_mode = true;
    var model = new AppModel (config);
    assert (model.player.target == PlaybackTarget.LOCAL);
    assert (config.cast_mode == false);
}

void test_set_view () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    model.search.query = "jazz";
    model.search.results.add (make_station ("u1"));
    model.search.error = "old error";
    model.search.searching = true;
    model.details_visible = true;

    updateModel (new SetViewMessage (ViewMode.ADD_STATION), model, commands);
    assert (model.view == ViewMode.ADD_STATION);
    assert (model.search.query == "");
    assert (model.search.active == false);
    assert (model.search.results.length == 0);
    assert (model.search.error == null);
    assert (model.search.searching == false);
    assert (model.details_visible == false);

    model.details_visible = true;
    updateModel (new SetViewMessage (ViewMode.LIBRARY), model, commands);
    assert (model.view == ViewMode.LIBRARY);
    assert (model.details_visible == false);
}

void test_set_view_invalidates_in_flight () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search.generation = 1;
    model.search.searching = true;

    updateModel (new SetViewMessage (ViewMode.ADD_STATION), model, commands);
    assert (model.search.generation == 2);
    assert (model.search.searching == false);

    var results = new GLib.GenericArray<RadioStation> ();
    results.add (make_station ("u1"));
    updateModel (new SearchResultsMessage (results, 1), model, commands);
    assert (model.search.results.length == 0);
}

void test_same_view_keeps_search () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.ADD_STATION;
    model.search.query = "jazz";
    model.search.results.add (make_station ("u1"));
    model.search.generation = 5;

    updateModel (new SetViewMessage (ViewMode.ADD_STATION), model, commands);
    assert (model.search.query == "jazz");
    assert (model.search.results.length == 1);
    assert (model.search.generation == 5);
}

void test_remove_current_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);
    model.player.station = station;
    model.player.stream_url = station.url;
    model.player.state = PlaybackState.PLAYING;
    model.details_visible = true;
    model.details_station = station;

    var cmd = updateModel (new RemoveStationMessage ("u1"), model, commands);
    assert (cmd != null);
    assert (model.player.station == null);
    assert (model.player.stream_url == "");
    assert (model.player.playing == false);
    assert (model.details_visible == false);
    assert (model.details_station == null);

    Elmish.Cmd.exec<Gradio.Message> ((message) => {}, cmd);
    assert (commands.stop_calls == 1);
    assert (commands.release_sleep_calls == 1);
    assert (commands.save_calls == 1);
}

void test_restore_last_station_plays_when_enabled () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);
    model.config.last_station_id = "u1";
    model.config.resume_playback = true;

    var cmd = updateModel (new RestoreLastStationMessage (), model, commands);
    assert (cmd != null);
    assert (model.player.station == station);
    assert (model.player.playing == true);
    assert (commands.play_calls == 1);
}

void test_restore_last_station_needs_setting () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.add_station (make_station ("u1"));
    model.config.last_station_id = "u1";
    model.config.resume_playback = false;

    var cmd = updateModel (new RestoreLastStationMessage (), model, commands);
    assert (cmd == null);
    assert (model.player.station == null);
    assert (commands.play_calls == 0);
}

void test_restore_last_station_unknown_id_is_noop () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.last_station_id = "missing";
    model.config.resume_playback = true;

    var cmd = updateModel (new RestoreLastStationMessage (), model, commands);
    assert (cmd == null);
    assert (commands.play_calls == 0);
}

void test_set_resume_playback_saves () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    var cmd = updateModel (new SetResumePlaybackMessage (true), model, commands);
    assert (cmd != null);
    assert (model.config.resume_playback == true);
    assert (commands.save_calls == 1);
}

void test_show_details () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");

    updateModel (new ShowDetailsMessage (station), model, commands);
    assert (model.details_visible == true);
    assert (model.details_station == station);

    model.details_visible = false;
    model.player.station = station;
    updateModel (new ShowDetailsMessage (null), model, commands);
    assert (model.details_visible == true);
    assert (model.details_station == station);
}

void test_hide_details () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.details_visible = true;
    model.details_station = make_station ("u1");

    updateModel (new HideDetailsMessage (), model, commands);
    assert (model.details_visible == false);
}

void test_set_show_technical_info () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new SetShowTechnicalInfoMessage (true), model, commands);
    assert (model.config.show_technical_info == true);
    assert (commands.save_calls == 1);
}

void test_config_save_failed () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new ConfigSaveFailedMessage ("disk full"), model, commands);
    assert (model.status_message == "disk full");
}

void test_window_geometry_changed () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new WindowGeometryChangedMessage (1200, 800, true), model, commands);

    assert (model.config.window_width == 1200);
    assert (model.config.window_height == 800);
    assert (model.config.maximized == true);
    assert (commands.save_calls == 1);
}

void test_window_geometry_rejects_invalid_size () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new WindowGeometryChangedMessage (0, -20, false), model, commands);

    assert (model.config.window_width == 900);
    assert (model.config.window_height == 600);
    assert (commands.save_calls == 0);
}

void test_set_icon_size () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new SetIconSizeMessage (64), model, commands);
    assert (model.config.icon_size == 64);
    assert (commands.save_calls == 1);

    updateModel (new SetIconSizeMessage (77), model, commands);
    assert (model.config.icon_size == 48);
}

void test_clearing_last_filter_stops_filter_search () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.ADD_STATION;
    model.config.search_filters.country = "Ukraine";
    model.search.active = true;
    model.search.results.add (make_station ("u1"));
    model.search.searching = true;
    model.search.generation = 2;

    updateModel (new SetSearchFilterMessage (SearchFilterKind.COUNTRY, ""), model, commands);

    assert (model.config.search_filters.is_empty ());
    assert (commands.save_calls == 1);
    assert (commands.search_calls == 0);
    assert (model.search.active == false);
    assert (model.search.results.length == 0);
    assert (model.search.searching == false);
    assert (model.search.generation == 3);
}

void test_request_discover () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover.popular.add (make_station ("old"));
    model.discover.error = "old";

    var cmd = updateModel (new RequestDiscoverMessage (), model, commands);
    assert (cmd != null);
    assert (commands.discover_calls == 1);
    assert (commands.last_discover_generation == model.discover.generation);
    assert (model.discover.popular.length == 0);
    assert (model.discover.new_stations.length == 0);
    assert (model.discover.loading);
    assert (model.discover.pending == 2);
    assert (model.discover.error == null);
}

void test_close_policy_table () {
    assert (!PlaybackLifecycle.should_background_on_close (false, false));
    assert (!PlaybackLifecycle.should_background_on_close (false, true));
    assert (!PlaybackLifecycle.should_background_on_close (true, false));
    assert (PlaybackLifecycle.should_background_on_close (true, true));
}

void test_window_close_transitions () {
    var hidden = make_model ();
    var hidden_commands = new RecordingCommands ();
    hidden.config.background_playback = true;
    hidden.player.state = PlaybackState.PLAYING;
    updateModel (new WindowCloseRequestedMessage (), hidden, hidden_commands);
    assert (hidden.window_hidden);
    assert (hidden_commands.background_calls == 1);
    assert (hidden_commands.quit_calls == 0);

    var disabled = make_model ();
    var disabled_commands = new RecordingCommands ();
    disabled.player.state = PlaybackState.PLAYING;
    updateModel (new WindowCloseRequestedMessage (), disabled, disabled_commands);
    assert (!disabled.window_hidden);
    assert (disabled_commands.background_calls == 0);
    assert (disabled_commands.quit_calls == 1);

    var stopped = make_model ();
    var stopped_commands = new RecordingCommands ();
    stopped.config.background_playback = true;
    updateModel (new WindowCloseRequestedMessage (), stopped, stopped_commands);
    assert (!stopped.window_hidden);
    assert (stopped_commands.quit_calls == 1);
}

void test_window_raised_and_setting () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.window_hidden = true;

    assert (updateModel (new WindowRaisedMessage (), model, commands) == null);
    assert (!model.window_hidden);

    var cmd = updateModel (new SetBackgroundPlaybackMessage (true), model, commands);
    assert (cmd != null);
    assert (model.config.background_playback);
    assert (commands.save_calls == 1);
    updateModel (new SetBackgroundPlaybackMessage (true), model, commands);
    assert (commands.save_calls == 1);
}

void test_set_notifications_saves () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var cmd = updateModel (new SetNotificationsMessage (false), model, commands);
    assert (cmd != null);
    assert (!model.config.notifications_enabled);
    assert (commands.save_calls == 1);
}

void test_set_show_status_bar_saves () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var cmd = updateModel (new SetShowStatusBarMessage (false), model, commands);
    assert (cmd != null);
    assert (!model.config.show_status_bar);
    assert (commands.save_calls == 1);
}

void test_set_player_in_header_saves () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var cmd = updateModel (new SetPlayerInHeaderMessage (true), model, commands);
    assert (cmd != null);
    assert (model.config.player_in_header);
    assert (commands.save_calls == 1);
}

int main (string[] args) {
    Test.init (ref args);

    Test.add_func ("/update/set_notifications", test_set_notifications_saves);
    Test.add_func ("/update/set_show_status_bar", test_set_show_status_bar_saves);
    Test.add_func ("/update/set_player_in_header", test_set_player_in_header_saves);
    Test.add_func ("/update/close_policy", test_close_policy_table);
    Test.add_func ("/update/window_close_transitions", test_window_close_transitions);
    Test.add_func ("/update/window_raised_and_setting", test_window_raised_and_setting);
    Test.add_func ("/update/defaults", test_defaults);
    Test.add_func ("/update/cast_mode_restores_target", test_cast_mode_restores_cast_target);
    Test.add_func ("/update/cast_mode_without_device", test_cast_mode_without_device_falls_back_local);
    Test.add_func ("/update/set_view", test_set_view);
    Test.add_func ("/update/set_view_invalidates_in_flight", test_set_view_invalidates_in_flight);
    Test.add_func ("/update/same_view_keeps_search", test_same_view_keeps_search);
    Test.add_func ("/update/remove_current_station", test_remove_current_station);
    Test.add_func ("/update/restore_last_station", test_restore_last_station_plays_when_enabled);
    Test.add_func ("/update/restore_last_station_disabled", test_restore_last_station_needs_setting);
    Test.add_func ("/update/restore_last_station_unknown", test_restore_last_station_unknown_id_is_noop);
    Test.add_func ("/update/set_resume_playback", test_set_resume_playback_saves);
    Test.add_func ("/update/show_details", test_show_details);
    Test.add_func ("/update/hide_details", test_hide_details);
    Test.add_func ("/update/set_show_technical_info", test_set_show_technical_info);
    Test.add_func ("/update/config_save_failed", test_config_save_failed);
    Test.add_func ("/update/window_geometry", test_window_geometry_changed);
    Test.add_func ("/update/window_geometry_invalid", test_window_geometry_rejects_invalid_size);
    Test.add_func ("/update/set_icon_size", test_set_icon_size);
    Test.add_func ("/update/clear_last_filter_stops_search", test_clearing_last_filter_stops_filter_search);
    Test.add_func ("/update/request_discover", test_request_discover);

    register_player_tests ();
    register_library_tests ();
    register_cast_tests ();
    register_search_tests ();

    return Test.run ();
}
