// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Sergii Fesenko

using Gradio;
using Cast;

class RecordingCommands : Gradio.Commands {
    public int search_calls = 0;
    public int play_calls = 0;
    public int stop_calls = 0;
    public int set_volume_calls = 0;
    public int save_calls = 0;
    public int favicon_calls = 0;
    public int clear_favicon_calls = 0;
    public int vote_calls = 0;
    public int notify_calls = 0;
    public int import_calls = 0;
    public int export_calls = 0;
    public string last_import_path = "";
    public string last_export_path = "";
    public int last_export_count = 0;
    public int playlist_calls = 0;
    public string last_playlist_path = "";
    public int last_playlist_count = 0;
    public int filter_option_calls = 0;
    public int refresh_calls = 0;
    public int last_refresh_count = 0;
    public int discover_server_calls = 0;
    public int discover_calls = 0;
    public uint last_discover_generation = 0;
    public int report_click_calls = 0;
    public string last_report_click_id = "";
    public string last_vote_id = "";
    public string last_notification = "";
    public string last_query = "";
    public uint last_generation = 0;
    public double last_volume = -1;
    public GLib.GenericArray<RadioStation> last_favicon_stations = new GLib.GenericArray<RadioStation> ();
    public int background_calls = 0;
    public int quit_calls = 0;
    public int release_background_calls = 0;
    public int inhibit_sleep_calls = 0;
    public int release_sleep_calls = 0;
    public int now_playing_calls = 0;
    public string last_now_playing_station = "";
    public string last_now_playing_title = "";

    private Elmish.Cmd<Gradio.Message> dummy () {
        return new Elmish.Cmd<Gradio.Message> ((dispatch) => {});
    }

    public override Elmish.Cmd<Gradio.Message>? search (string query, uint generation) {
        search_calls++;
        last_query = query;
        last_generation = generation;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? play (RadioStation station) {
        play_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? stop () {
        stop_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? set_volume (double volume) {
        set_volume_calls++;
        last_volume = volume;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? save_config () {
        save_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? load_favicons (GLib.GenericArray<RadioStation> stations) {
        favicon_calls++;
        last_favicon_stations = new GLib.GenericArray<RadioStation> ();
        for (uint i = 0; i < stations.length; i++)
            last_favicon_stations.add (stations.get (i));
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? clear_favicon_cache () {
        clear_favicon_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? vote (string station_id) {
        vote_calls++;
        last_vote_id = station_id;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? notify_error (string message) {
        notify_calls++;
        last_notification = message;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? import_stations (string path) {
        import_calls++;
        last_import_path = path;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? export_stations (GLib.GenericArray<RadioStation> stations, string path) {
        export_calls++;
        last_export_path = path;
        last_export_count = (int) stations.length;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? export_playlist (GLib.GenericArray<RadioStation> stations, string path) {
        playlist_calls++;
        last_playlist_path = path;
        last_playlist_count = (int) stations.length;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? load_filter_options () {
        filter_option_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? refresh_library (GLib.GenericArray<RadioStation> stations) {
        refresh_calls++;
        last_refresh_count = (int) stations.length;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? discover_server () {
        discover_server_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? discover (uint generation) {
        discover_calls++;
        last_discover_generation = generation;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? report_click (string station_id) {
        report_click_calls++;
        last_report_click_id = station_id;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? background_on_close () {
        background_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? quit_application () {
        quit_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? release_background () {
        release_background_calls++;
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

    public override Elmish.Cmd<Gradio.Message>? notify_now_playing (string station_name, string title) {
        now_playing_calls++;
        last_now_playing_station = station_name;
        last_now_playing_title = title;
        return dummy ();
    }
}

AppModel make_model () {
    return new AppModel (new AppConfig ("/tmp/gradio-test-config.json"));
}

RadioStation make_station (string id) {
    var station = new RadioStation ();
    station.id = id;
    station.name = id;
    station.url = "https://example.test/" + id;
    station.favicon = "https://example.test/" + id + ".png";
    return station;
}

void test_defaults () {
    var model = make_model ();
    assert (model.view == ViewMode.LIBRARY);
    assert (model.current_station == null);
    assert (model.playing == false);
    assert (model.search_results.length == 0);
}

void test_cast_mode_restores_cast_target () {
    var config = new AppConfig ("/tmp/gradio-test-config.json");
    config.cast_mode = true;
    config.cast_device_id = "id-1";
    config.cast_device_name = "Kitchen";
    var model = new AppModel (config);
    assert (model.playback_target == PlaybackTarget.CAST);
    assert (model.cast_status == CastStatus.READY);
}

void test_cast_mode_without_device_falls_back_local () {
    var config = new AppConfig ("/tmp/gradio-test-config.json");
    config.cast_mode = true;
    var model = new AppModel (config);
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (config.cast_mode == false);
}

void test_set_view () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    model.search_query = "jazz";
    model.search_results.add (make_station ("u1"));
    model.search_error = "old error";
    model.searching = true;
    model.details_visible = true;

    updateModel (new SetViewMessage (ViewMode.ADD_STATION), model, commands);
    assert (model.view == ViewMode.ADD_STATION);
    assert (model.search_query == "");
    assert (model.search_active == false);
    assert (model.search_results.length == 0);
    assert (model.search_error == null);
    assert (model.searching == false);
    assert (model.details_visible == false);

    model.details_visible = true;
    updateModel (new SetViewMessage (ViewMode.LIBRARY), model, commands);
    assert (model.view == ViewMode.LIBRARY);
    assert (model.details_visible == false);
}

void test_search_requested_empty () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search_results.add (make_station ("u1"));
    model.searching = true;

    var cmd = updateModel (new SearchRequestedMessage ("   "), model, commands);
    assert (cmd != null);
    assert (model.search_results.length == 0);
    assert (model.searching == false);
    assert (model.search_active == false);
    assert (commands.search_calls == 0);
    assert (commands.discover_calls == 1);
    assert (commands.last_discover_generation == model.discover_generation);
    assert (model.discover_loading);
    assert (model.discover_pending == 2);
}

void test_search_requested_empty_keeps_loaded_discover () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover_popular.add (make_station ("u1"));

    var cmd = updateModel (new SearchRequestedMessage (""), model, commands);
    assert (cmd == null);
    assert (commands.discover_calls == 0);
    assert (model.discover_popular.length == 1);
}

void test_search_requested_blank_with_filter_browses () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.search_filters.country = "Ukraine";
    model.search_generation = 3;

    var cmd = updateModel (new SearchRequestedMessage ("   "), model, commands);

    assert (cmd != null);
    assert (model.search_active == true);
    assert (model.searching == true);
    assert (model.search_generation == 4);
    assert (commands.search_calls == 1);
    assert (commands.last_query == "");
    assert (commands.last_generation == 4);
}

void test_search_clear_invalidates_in_flight () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search_generation = 1;
    model.searching = true;

    updateModel (new SearchRequestedMessage (""), model, commands);
    assert (model.search_generation == 2);
    assert (model.searching == false);

    var results = new GLib.GenericArray<RadioStation> ();
    results.add (make_station ("u1"));
    updateModel (new SearchResultsMessage (results, 1), model, commands);
    assert (model.search_results.length == 0);

    updateModel (new SearchFailedMessage ("late", 1), model, commands);
    assert (model.search_error == null);
}

void test_set_view_invalidates_in_flight () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search_generation = 1;
    model.searching = true;

    updateModel (new SetViewMessage (ViewMode.ADD_STATION), model, commands);
    assert (model.search_generation == 2);
    assert (model.searching == false);

    var results = new GLib.GenericArray<RadioStation> ();
    results.add (make_station ("u1"));
    updateModel (new SearchResultsMessage (results, 1), model, commands);
    assert (model.search_results.length == 0);
}

void test_same_view_keeps_search () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.ADD_STATION;
    model.search_query = "jazz";
    model.search_results.add (make_station ("u1"));
    model.search_generation = 5;

    updateModel (new SetViewMessage (ViewMode.ADD_STATION), model, commands);
    assert (model.search_query == "jazz");
    assert (model.search_results.length == 1);
    assert (model.search_generation == 5);
}

void test_search_requested () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    var cmd = updateModel (new SearchRequestedMessage ("  jazz  "), model, commands);
    assert (cmd != null);
    assert (model.searching == true);
    assert (model.search_query == "jazz");
    assert (model.search_generation == 1);
    assert (commands.search_calls == 1);
    assert (commands.last_query == "jazz");
    assert (commands.last_generation == 1);
}

void test_search_results_current () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search_generation = 3;
    model.searching = true;
    model.search_error = "old";

    var results = new GLib.GenericArray<RadioStation> ();
    results.add (make_station ("u1"));
    updateModel (new SearchResultsMessage (results, 3), model, commands);

    assert (model.search_results.length == 1);
    assert (model.searching == false);
    assert (model.search_error == null);
}

void test_search_results_stale () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search_generation = 3;
    model.searching = true;

    var results = new GLib.GenericArray<RadioStation> ();
    results.add (make_station ("u1"));
    updateModel (new SearchResultsMessage (results, 2), model, commands);

    assert (model.search_results.length == 0);
    assert (model.searching == true);
}

void test_search_failed () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search_generation = 2;
    model.searching = true;

    updateModel (new SearchFailedMessage ("offline", 2), model, commands);
    assert (model.search_error == "offline");
    assert (model.searching == false);

    updateModel (new SearchFailedMessage ("stale", 1), model, commands);
    assert (model.search_error == "offline");
}

void test_add_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    var cmd = updateModel (new AddStationMessage (make_station ("u1")), model, commands);
    assert (cmd != null);
    assert (model.config.stations.length == 1);
    assert (model.status_message == "Added u1");
    assert (commands.save_calls == 1);
}

void test_add_duplicate () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.add_station (make_station ("u1"));

    var cmd = updateModel (new AddStationMessage (make_station ("u1")), model, commands);
    assert (cmd == null);
    assert (model.config.stations.length == 1);
    assert (model.status_message == "Already in library");
    assert (commands.save_calls == 0);
}

void test_remove_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.add_station (make_station ("u1"));

    var cmd = updateModel (new RemoveStationMessage ("u1"), model, commands);
    assert (cmd != null);
    assert (model.config.stations.length == 0);
    assert (commands.save_calls == 1);
}

void test_move_station_reorders_and_saves () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.add_station (make_station ("a"));
    model.config.add_station (make_station ("b"));
    model.config.add_station (make_station ("c"));

    updateModel (new MoveStationMessage ("a", "c", true), model, commands);

    assert (model.config.stations.get (0).id == "b");
    assert (model.config.stations.get (1).id == "c");
    assert (model.config.stations.get (2).id == "a");
    assert (commands.save_calls == 1);
}

void test_move_station_noop_does_not_save () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.add_station (make_station ("a"));
    model.config.add_station (make_station ("b"));

    updateModel (new MoveStationMessage ("a", "missing", true), model, commands);

    assert (model.config.stations.get (0).id == "a");
    assert (commands.save_calls == 0);
}

void test_move_station_descending_drop_end_to_end () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.add_station (make_station ("a"));
    model.config.add_station (make_station ("b"));
    model.config.add_station (make_station ("c"));

    // The visible custom order is descending (c, b, a). Dropping c after a
    // in that view means "before a" in the ascending stored order.
    bool after = StationSort.drop_after_in_stored_order (true, true);
    assert (!after);

    var cmd = updateModel (new MoveStationMessage ("c", "a", after), model, commands);

    assert (cmd != null);
    assert (commands.save_calls == 1);
    assert (model.config.stations.get (0).id == "c");
    assert (model.config.stations.get (1).id == "a");
    assert (model.config.stations.get (2).id == "b");
    assert (StationSort.sort_library (model.config.stations,
        LibrarySortMode.CUSTOM, true).get (0).id == "b");
}

void test_library_order_tracks_library_and_sort () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var a = make_station ("a");
    a.name = "Alpha";
    var b = make_station ("b");
    b.name = "Beta";
    var c = make_station ("c");
    c.name = "Charlie";

    updateModel (new AddStationMessage (b), model, commands);
    updateModel (new AddStationMessage (c), model, commands);
    updateModel (new AddStationMessage (a), model, commands);

    // Custom order follows config.stations.
    assert (model.library_order.get (0).id == "b");
    assert (model.library_order.get (1).id == "c");
    assert (model.library_order.get (2).id == "a");

    // Unrelated messages reuse the cached order.
    updateModel (new SetVolumeMessage (0.5), model, commands);
    assert (model.library_order.get (0).id == "b");

    updateModel (new SetLibrarySortMessage (LibrarySortMode.NAME, false), model, commands);
    assert (model.library_order.get (0).id == "a");
    assert (model.library_order.get (1).id == "b");
    assert (model.library_order.get (2).id == "c");

    updateModel (new SetLibrarySortMessage (LibrarySortMode.NAME, true), model, commands);
    assert (model.library_order.get (0).id == "c");

    updateModel (new SetLibrarySortMessage (LibrarySortMode.CUSTOM, false), model, commands);
    updateModel (new MoveStationMessage ("a", "c", false), model, commands);
    assert (model.library_order.get (0).id == "b");
    assert (model.library_order.get (1).id == "a");
    assert (model.library_order.get (2).id == "c");
}

void test_library_order_updates_after_local_edit () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var local = make_station ("local-1");
    local.name = "Zulu";
    local.is_local = true;
    updateModel (new AddLocalStationMessage (local), model, commands);
    updateModel (new SetLibrarySortMessage (LibrarySortMode.NAME, false), model, commands);

    var edited = model.config.stations.get (0).copy ();
    edited.name = "Alpha";
    updateModel (new UpdateLocalStationMessage (edited), model, commands);

    assert (model.library_order.get (0).name == "Alpha");
}

void test_vote_starts_command () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.add_station (make_station ("u1"));

    var cmd = updateModel (new VoteStationMessage ("u1"), model, commands);
    assert (cmd != null);
    assert (commands.vote_calls == 1);
    assert (commands.last_vote_id == "u1");
    assert (model.votes_pending.contains ("u1"));
    assert (!model.voted_ids.contains ("u1"));
}

void test_vote_unknown_station_is_ignored () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    var cmd = updateModel (new VoteStationMessage ("missing"), model, commands);
    assert (cmd == null);
    assert (commands.vote_calls == 0);
}

void test_vote_duplicate_is_ignored () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.add_station (make_station ("u1"));
    model.voted_ids.set ("u1", true);

    var cmd = updateModel (new VoteStationMessage ("u1"), model, commands);
    assert (cmd == null);
    assert (commands.vote_calls == 0);
}

void test_vote_success_marks_voted_and_updates_count () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    station.votes = 3;
    model.config.add_station (station);
    model.votes_pending.set ("u1", true);

    var updated = make_station ("u1");
    updated.votes = 4;
    var cmd = updateModel (new VoteSucceededMessage ("u1", updated), model, commands);

    assert (cmd == null);
    assert (model.voted_ids.contains ("u1"));
    assert (!model.votes_pending.contains ("u1"));
    assert (station.votes == 4);
    assert (model.status_message == "Thanks for voting");
}

void test_vote_success_without_station_increments_count () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    station.votes = 3;
    model.config.add_station (station);
    model.votes_pending.set ("u1", true);

    updateModel (new VoteSucceededMessage ("u1", null), model, commands);
    assert (station.votes == 4);
}

void test_vote_failure_reports_and_clears_pending () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.add_station (make_station ("u1"));
    model.votes_pending.set ("u1", true);

    updateModel (new VoteFailedMessage ("u1", "try later"), model, commands);
    assert (!model.votes_pending.contains ("u1"));
    assert (!model.voted_ids.contains ("u1"));
    assert (model.status_message == "try later");
}

void test_player_error_notifies () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    var cmd = updateModel (new PlayerErrorMessage ("boom"), model, commands);
    assert (cmd != null);
    assert (commands.notify_calls == 1);
    assert (commands.last_notification == "boom");
}

void test_import_stations_starts_command () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    var cmd = updateModel (new ImportStationsMessage ("/tmp/stations.json"), model, commands);
    assert (cmd != null);
    assert (commands.import_calls == 1);
    assert (commands.last_import_path == "/tmp/stations.json");
}

void test_import_success_merges_and_saves () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.add_station (make_station ("u1"));

    var incoming = new GLib.GenericArray<RadioStation> ();
    incoming.add (make_station ("u1"));
    incoming.add (make_station ("u2"));

    var cmd = updateModel (new StationsImportedMessage (incoming), model, commands);
    assert (cmd != null);
    assert (model.config.stations.length == 2);
    assert (model.status_message == "Imported 1 station, skipped 1");
    assert (commands.save_calls == 1);
}

void test_import_failure_reports_status () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new ImportFailedMessage ("bad file"), model, commands);
    assert (model.status_message == "bad file");
    assert (commands.save_calls == 0);
}

void test_export_starts_command () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.add_station (make_station ("u1"));
    model.config.add_station (make_station ("u2"));

    var cmd = updateModel (new ExportStationsMessage ("/tmp/out.json"), model, commands);
    assert (cmd != null);
    assert (commands.export_calls == 1);
    assert (commands.last_export_path == "/tmp/out.json");
    assert (commands.last_export_count == 2);
}

void test_export_success_reports_status () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new ExportSucceededMessage ("/tmp/out.json", 3), model, commands);
    assert (model.status_message == "Exported 3 stations");
}

void test_player_status_and_app_feedback_stay_separate () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    model.status_message = "keep me";
    updateModel (new PlayerStateChangedMessage (true), model, commands);
    assert (model.player_status == "");
    assert (model.status_message == "keep me");

    model.player_status = "keep me too";
    updateModel (new ExportSucceededMessage ("/tmp/out.json", 3), model, commands);
    assert (model.status_message == "Exported 3 stations");
    assert (model.player_status == "keep me too");
}

void test_export_failure_reports_status () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new ExportFailedMessage ("disk full"), model, commands);
    assert (model.status_message == "disk full");
}

void test_remove_current_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);
    model.current_station = station;
    model.current_stream_url = station.url;
    model.playing = true;
    model.details_visible = true;
    model.details_station = station;

    var cmd = updateModel (new RemoveStationMessage ("u1"), model, commands);
    assert (cmd != null);
    assert (model.current_station == null);
    assert (model.current_stream_url == "");
    assert (model.playing == false);
    assert (model.details_visible == false);
    assert (model.details_station == null);

    Elmish.Cmd.exec<Gradio.Message> ((message) => {}, cmd);
    assert (commands.stop_calls == 1);
    assert (commands.release_sleep_calls == 1);
    assert (commands.save_calls == 1);
}

void test_play_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");

    var cmd = updateModel (new PlayStationMessage (station), model, commands);
    assert (cmd != null);
    assert (model.current_station == station);
    assert (model.playing == true);
    assert (model.player_status == "Connecting…");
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
    assert (model.playing);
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
    assert (model.playing);
    assert (commands.play_calls == 1);
    assert (commands.report_click_calls == 0);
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
    assert (model.current_station == station);
    assert (model.playing == true);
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
    assert (model.current_station == null);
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

void test_remove_current_station_clears_last_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.add_station (make_station ("u1"));
    model.config.last_station_id = "u1";

    updateModel (new RemoveStationMessage ("u1"), model, commands);
    assert (model.config.last_station_id == "");
}

void test_export_playlist_starts_command () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.add_station (make_station ("u1"));
    model.config.add_station (make_station ("u2"));

    var cmd = updateModel (new ExportPlaylistMessage ("/tmp/out.m3u"), model, commands);
    assert (cmd != null);
    assert (commands.playlist_calls == 1);
    assert (commands.last_playlist_path == "/tmp/out.m3u");
    assert (commands.last_playlist_count == 2);
}

void test_request_filter_options_starts_command () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    var cmd = updateModel (new RequestFilterOptionsMessage (), model, commands);
    assert (cmd != null);
    assert (commands.filter_option_calls == 1);
}

void test_filter_options_loaded_sets_names () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new FilterOptionsLoadedMessage (SearchFilterKind.COUNTRY,
        { "Germany", "France" }), model, commands);
    updateModel (new FilterOptionsLoadedMessage (SearchFilterKind.LANGUAGE,
        { "german" }), model, commands);
    updateModel (new FilterOptionsLoadedMessage (SearchFilterKind.TAG,
        { "jazz" }), model, commands);

    assert (model.filter_options (SearchFilterKind.COUNTRY).length == 2);
    assert (model.filter_options (SearchFilterKind.COUNTRY)[0] == "Germany");
    assert (model.filter_options (SearchFilterKind.LANGUAGE)[0] == "german");
    assert (model.filter_options (SearchFilterKind.TAG)[0] == "jazz");
    assert (model.filter_options (SearchFilterKind.STATE).length == 0);
}

void test_toggle_play () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    assert (updateModel (new TogglePlayMessage (), model, commands) == null);
    assert (commands.play_calls == 0);
    assert (commands.stop_calls == 0);

    model.current_station = make_station ("u1");
    updateModel (new TogglePlayMessage (), model, commands);
    assert (model.playing == true);
    assert (commands.play_calls == 1);

    updateModel (new TogglePlayMessage (), model, commands);
    assert (model.playing == false);
    assert (commands.stop_calls == 1);
}

void test_toggle_pause_is_not_a_stop () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.current_station = make_station ("u1");
    model.playing = true;

    updateModel (new TogglePlayMessage (), model, commands);
    assert (model.playing == false);
    assert (model.playback_stopped == false);

    updateModel (new StopPlaybackMessage (), model, commands);
    assert (model.playback_stopped == true);
}

void test_player_state () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new PlayerStateChangedMessage (true), model, commands);
    assert (model.playing == true);
    assert (model.player_status == "");

    updateModel (new PlayerStateChangedMessage (false), model, commands);
    assert (model.playing == false);
    assert (model.player_status == "");
}

void test_player_metadata () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.playing = true;

    updateModel (new PlayerMetadataChangedMessage ("Track", 192), model, commands);
    assert (model.stream_title == "Track");
    assert (model.stream_bitrate == 192);
}

void test_player_error () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.playing = true;
    model.stream_title = "Track";
    model.stream_bitrate = 192;

    updateModel (new PlayerErrorMessage ("boom"), model, commands);
    assert (model.playing == false);
    assert (model.player_status == "boom");
    assert (model.stream_title == "");
    assert (model.stream_bitrate == 0);
}

void test_error_survives_stopped_state () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.playing = true;

    updateModel (new PlayerErrorMessage ("boom"), model, commands);
    updateModel (new PlayerStateChangedMessage (false), model, commands);
    assert (model.playing == false);
    assert (model.player_status == "boom");
}

void test_play_clears_error_state () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.playing = true;
    updateModel (new PlayerErrorMessage ("boom"), model, commands);

    updateModel (new PlayStationMessage (make_station ("u1")), model, commands);
    updateModel (new PlayerStateChangedMessage (false), model, commands);
    assert (model.player_status == "");
}

void test_stop_clears_metadata () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.current_station = make_station ("u1");
    model.playing = true;
    model.stream_title = "Track";
    model.stream_bitrate = 192;

    updateModel (new TogglePlayMessage (), model, commands);
    assert (model.playing == false);
    assert (model.stream_title == "");
    assert (model.stream_bitrate == 0);
}

void test_show_details () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");

    updateModel (new ShowDetailsMessage (station), model, commands);
    assert (model.details_visible == true);
    assert (model.details_station == station);

    model.details_visible = false;
    model.current_station = station;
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

void test_request_favicons_loads_library_and_results () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var library = make_station ("lib");
    var found = make_station ("found");
    model.config.add_station (library);
    model.search_results.add (found);

    updateModel (new RequestFaviconsMessage (), model, commands);

    assert (commands.favicon_calls == 1);
    assert (commands.last_favicon_stations.length == 2);
    assert (commands.last_favicon_stations.get (0) == library);
    assert (commands.last_favicon_stations.get (1) == found);
}

void test_favicon_loaded_stores_for_known_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);

    updateModel (new FaviconLoadedMessage ("u1", station.favicon, "/cache/u1.png"), model, commands);

    assert (model.favicon_for (station) == "/cache/u1.png");
}

void test_favicon_loaded_rejects_stale_url () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);

    updateModel (new FaviconLoadedMessage ("u1", "https://old.test/u1", "/cache/u1.png"), model, commands);

    assert (model.favicons.size () == 0);
    assert (model.favicon_for (station) == null);
}

void test_favicon_loaded_stores_for_discover_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("d1");
    model.discover_popular.add (station);

    updateModel (new FaviconLoadedMessage ("d1", station.favicon, "/cache/d1.png"), model, commands);

    assert (model.favicon_for (station) == "/cache/d1.png");
}

void test_favicon_loaded_ignores_unknown_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new FaviconLoadedMessage ("missing", "https://example.test/x", "/cache/x.png"),
        model, commands);

    assert (model.favicons.size () == 0);
}

void test_favicon_failure_uses_fallback () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);

    updateModel (new FaviconLoadedMessage ("u1", station.favicon, ""), model, commands);

    assert (model.favicon_for (station) == null);
}

void test_favicon_loaded_ignores_station_without_favicon () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    station.favicon = "";
    model.config.add_station (station);

    updateModel (new FaviconLoadedMessage ("u1", "https://example.test/x.png", "/cache/x.png"),
        model, commands);

    assert (model.favicons.size () == 0);
    assert (model.favicon_for (station) == null);
}

void test_favicon_stale_source_is_not_rendered () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);

    updateModel (new FaviconLoadedMessage ("u1", station.favicon, "/cache/u1.png"), model, commands);
    station.favicon = "https://example.test/changed.png";

    assert (model.favicon_for (station) == null);
}

void test_clear_favicon_cache () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);
    model.favicons.set ("u1", "/cache/u1.png");
    model.favicon_sources.set ("u1", station.favicon);

    updateModel (new ClearFaviconCacheMessage (), model, commands);

    assert (model.favicons.size () == 0);
    assert (model.favicon_sources.size () == 0);
    assert (commands.clear_favicon_calls == 1);
    assert (commands.favicon_calls == 1);
    assert (model.status_message == "Favicon cache cleared");
}

void test_search_results_request_favicons () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("found");
    model.search_generation = 7;

    var results = new GLib.GenericArray<RadioStation> ();
    results.add (station);
    updateModel (new SearchResultsMessage (results, 7), model, commands);

    assert (commands.favicon_calls == 1);
    assert (commands.last_favicon_stations.length == 1);
    assert (commands.last_favicon_stations.get (0) == station);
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

void test_set_search_sort_mode_saves_without_search () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search_query = "jazz";
    model.search_generation = 4;

    updateModel (new SetSearchSortModeMessage (SearchSortMode.VOTES), model, commands);

    assert (model.config.search_sort == SearchSortMode.VOTES);
    assert (commands.save_calls == 1);
    assert (commands.search_calls == 0);
    assert (model.search_generation == 4);
}

void test_set_search_filter_reruns_search () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.ADD_STATION;
    model.search_query = "jazz";
    model.search_generation = 2;

    updateModel (new SetSearchFilterMessage (SearchFilterKind.COUNTRY, "Germany"), model, commands);

    assert (model.config.search_filters.country == "Germany");
    assert (commands.save_calls == 1);
    assert (commands.search_calls == 1);
    assert (model.search_generation == 3);
}

void test_set_search_filter_without_query_searches_all () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.ADD_STATION;
    model.search_generation = 2;

    updateModel (new SetSearchFilterMessage (SearchFilterKind.TAG, "jazz"), model, commands);

    assert (model.config.search_filters.tag == "jazz");
    assert (commands.save_calls == 1);
    assert (commands.search_calls == 1);
    assert (commands.last_query == "");
    assert (model.search_active == true);
    assert (model.search_generation == 3);
}

void test_set_search_filter_outside_add_view_only_saves () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.LIBRARY;

    updateModel (new SetSearchFilterMessage (SearchFilterKind.COUNTRY, "Germany"), model, commands);

    assert (model.config.search_filters.country == "Germany");
    assert (commands.save_calls == 1);
    assert (commands.search_calls == 0);
    assert (model.search_active == false);
}

void test_clearing_last_filter_stops_filter_search () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.ADD_STATION;
    model.config.search_filters.country = "Ukraine";
    model.search_active = true;
    model.search_results.add (make_station ("u1"));
    model.searching = true;
    model.search_generation = 2;

    updateModel (new SetSearchFilterMessage (SearchFilterKind.COUNTRY, ""), model, commands);

    assert (model.config.search_filters.is_empty ());
    assert (commands.save_calls == 1);
    assert (commands.search_calls == 0);
    assert (model.search_active == false);
    assert (model.search_results.length == 0);
    assert (model.searching == false);
    assert (model.search_generation == 3);
}

void test_set_search_sort_filter_only_saves () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.search_filters.country = "Ukraine";
    model.search_active = true;
    model.search_generation = 4;

    updateModel (new SetSearchSortModeMessage (SearchSortMode.CLICKS), model, commands);

    assert (commands.save_calls == 1);
    assert (commands.search_calls == 0);
    assert (model.search_generation == 4);
}

void test_favicon_discovered_sets_empty_source () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    station.favicon = "";
    model.config.add_station (station);

    updateModel (new FaviconDiscoveredMessage ("u1", "https://example.test/favicon.ico"),
        model, commands);

    assert (station.favicon == "https://example.test/favicon.ico");
    assert (commands.save_calls == 1);
}

void test_favicon_discovered_keeps_existing_source () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);

    updateModel (new FaviconDiscoveredMessage ("u1", "https://example.test/favicon.ico"),
        model, commands);

    assert (station.favicon == "https://example.test/u1.png");
    assert (commands.save_calls == 0);
}

void test_favicon_discovered_ignores_search_only_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("found");
    station.favicon = "";
    model.search_results.add (station);

    updateModel (new FaviconDiscoveredMessage ("found", "https://example.test/favicon.ico"),
        model, commands);

    assert (station.favicon == "");
    assert (commands.save_calls == 0);
}

void test_add_local_station_assigns_id_and_saves () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = new RadioStation ();
    station.name = "Local Jazz";
    station.url = "https://example.test/jazz";

    var cmd = updateModel (new AddLocalStationMessage (station), model, commands);

    assert (cmd != null);
    assert (model.config.stations.length == 1);
    var added = model.config.stations.get (0);
    assert (added.id.has_prefix ("local-"));
    assert (added.is_local == true);
    assert (added.name == "Local Jazz");
    assert (commands.save_calls == 1);
}

void test_add_local_station_rejects_invalid () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = new RadioStation ();
    station.name = "Local Jazz";
    station.url = "not a url";

    var cmd = updateModel (new AddLocalStationMessage (station), model, commands);

    assert (cmd == null);
    assert (model.config.stations.length == 0);
    assert (model.status_message.contains ("URL"));
}

void test_add_local_station_rejects_duplicate_url () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var existing = make_station ("u1");
    existing.url = "https://example.test/jazz";
    model.config.add_station (existing);

    var station = new RadioStation ();
    station.name = "Local Jazz";
    station.url = existing.url;

    var cmd = updateModel (new AddLocalStationMessage (station), model, commands);
    assert (cmd == null);
    assert (model.config.stations.length == 1);
}

void test_update_local_station_copies_fields () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var existing = new RadioStation ();
    existing.id = "local-1";
    existing.is_local = true;
    existing.name = "Old";
    existing.url = "https://example.test/old";
    existing.codec = "MP3";
    existing.bitrate = 128;
    model.config.add_station (existing);

    var edited = existing.copy ();
    edited.name = "New";
    edited.url = "https://example.test/new";
    edited.codec = "";
    edited.bitrate = 0;

    var cmd = updateModel (new UpdateLocalStationMessage (edited), model, commands);
    assert (cmd != null);
    assert (existing.name == "New");
    assert (existing.url == "https://example.test/new");
    assert (existing.id == "local-1");
    assert (existing.codec == "MP3");
    assert (existing.bitrate == 128);
    assert (existing.original_url == "https://example.test/new");
    assert (commands.save_calls == 1);
}

void test_update_local_station_repairs_original_url () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var existing = new RadioStation ();
    existing.id = "local-1";
    existing.is_local = true;
    existing.name = "Jazz";
    existing.url = "https://example.test/current";
    existing.original_url = "https://example.test/stale";
    model.config.add_station (existing);

    var edited = existing.copy ();
    var cmd = updateModel (new UpdateLocalStationMessage (edited), model, commands);

    assert (cmd != null);
    // The editor sends the URL it displays; when it is unchanged, a stale
    // original_url must still be repaired to match it.
    assert (existing.original_url == existing.url);
    assert (commands.save_calls == 1);
}

void test_update_remote_station_is_rejected () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var remote = make_station ("u1");
    model.config.add_station (remote);

    var edited = remote.copy ();
    edited.name = "Changed";

    var cmd = updateModel (new UpdateLocalStationMessage (edited), model, commands);
    assert (cmd == null);
    assert (remote.name == "u1");
    assert (commands.save_calls == 0);
}

void test_open_station_editor_sets_state () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    station.is_local = true;
    model.config.add_station (station);

    var cmd = updateModel (new OpenStationEditorMessage (station), model, commands);

    assert (cmd == null);
    assert (model.editor_open);
    assert (model.editor_station == station);
}

void test_open_station_editor_resolves_the_config_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    station.is_local = true;
    model.config.add_station (station);
    var stale = station.copy ();
    stale.name = "Stale";

    var cmd = updateModel (new OpenStationEditorMessage (stale), model, commands);

    assert (cmd == null);
    assert (model.editor_open);
    // The dialog must edit the object that save_config will persist, not a
    // detached copy that could overwrite newer edits.
    assert (model.editor_station == station);
    assert (model.editor_station.name == "u1");
}

void test_open_station_editor_rejects_station_missing_from_config () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    station.is_local = true;

    var cmd = updateModel (new OpenStationEditorMessage (station), model, commands);

    assert (cmd == null);
    assert (!model.editor_open);
    assert (model.editor_station == null);
}

void test_open_station_editor_rejects_remote () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);

    var cmd = updateModel (new OpenStationEditorMessage (station), model, commands);

    assert (cmd == null);
    assert (!model.editor_open);
    assert (model.editor_station == null);
}

void test_open_station_editor_for_new_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    var cmd = updateModel (new OpenStationEditorMessage (null), model, commands);

    assert (cmd == null);
    assert (model.editor_open);
    assert (model.editor_station == null);
}

void test_open_station_editor_ignores_second_open () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var first = make_station ("u1");
    first.is_local = true;
    var second = make_station ("u2");
    second.is_local = true;
    model.config.add_station (first);
    model.config.add_station (second);

    updateModel (new OpenStationEditorMessage (first), model, commands);
    var cmd = updateModel (new OpenStationEditorMessage (second), model, commands);

    assert (cmd == null);
    assert (model.editor_open);
    assert (model.editor_station == first);
}

void test_close_station_editor_clears_state () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.editor_open = true;
    model.editor_station = make_station ("u1");

    var cmd = updateModel (new CloseStationEditorMessage (), model, commands);

    assert (cmd == null);
    assert (!model.editor_open);
    assert (model.editor_station == null);
}

void test_remove_station_closes_editor () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    station.is_local = true;
    model.config.add_station (station);
    model.editor_open = true;
    model.editor_station = station;

    updateModel (new RemoveStationMessage ("u1"), model, commands);

    assert (!model.editor_open);
    assert (model.editor_station == null);
}

void test_remove_other_station_keeps_editor_open () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var removed = make_station ("u1");
    removed.is_local = true;
    var edited = make_station ("u2");
    edited.is_local = true;
    model.config.add_station (removed);
    model.config.add_station (edited);
    model.editor_open = true;
    model.editor_station = edited;

    updateModel (new RemoveStationMessage ("u1"), model, commands);

    assert (model.editor_open);
    assert (model.editor_station == edited);
}

void test_set_library_sort_saves () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    var cmd = updateModel (new SetLibrarySortMessage (LibrarySortMode.NAME, true),
        model, commands);
    assert (cmd != null);
    assert (model.config.library_sort == LibrarySortMode.NAME);
    assert (model.config.library_sort_descending == true);
    assert (commands.save_calls == 1);
}

void test_refresh_library_starts_command () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var remote = make_station ("u1");
    model.config.add_station (remote);
    var local = new RadioStation ();
    local.id = "local-1";
    local.is_local = true;
    model.config.add_station (local);

    var cmd = updateModel (new RefreshLibraryMessage (), model, commands);
    assert (cmd != null);
    assert (commands.refresh_calls == 1);
    assert (commands.last_refresh_count == 1);
}

void test_library_refreshed_updates_remote_and_marks_missing () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var remote = make_station ("u1");
    remote.name = "Old";
    model.config.add_station (remote);
    var gone = make_station ("u2");
    model.config.add_station (gone);
    var local = new RadioStation ();
    local.id = "local-1";
    local.is_local = true;
    local.name = "Local";
    model.config.add_station (local);

    var updated = make_station ("u1");
    updated.name = "New";
    var changed = new GLib.GenericArray<RadioStation> ();
    changed.add (updated);

    var cmd = updateModel (new LibraryRefreshedMessage (changed, { "u2" }), model, commands);
    assert (cmd != null);
    assert (remote.name == "New");
    assert (remote.orphaned == false);
    assert (gone.orphaned == true);
    assert (local.name == "Local");
    assert (local.orphaned == false);
    assert (commands.save_calls == 1);
    assert (commands.favicon_calls == 1);
}

void test_add_local_station_trims_fields () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = new RadioStation ();
    station.name = "  Local Jazz  ";
    station.url = "  https://example.test/jazz  ";

    var cmd = updateModel (new AddLocalStationMessage (station), model, commands);
    assert (cmd != null);
    var added = model.config.stations.get (0);
    assert (added.name == "Local Jazz");
    assert (added.url == "https://example.test/jazz");
    assert (added.original_url == "https://example.test/jazz");
}

void test_add_remote_duplicate_url_of_local_is_rejected () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var local = new RadioStation ();
    local.id = "local-1";
    local.is_local = true;
    local.name = "Local Jazz";
    local.url = "https://example.test/jazz";
    model.config.add_station (local);

    var remote = make_station ("u1");
    remote.url = "https://example.test/jazz";

    var cmd = updateModel (new AddStationMessage (remote), model, commands);
    assert (cmd == null);
    assert (model.config.stations.length == 1);
    assert (model.status_message.contains ("Already"));
}

void test_vote_local_station_is_rejected () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var local = new RadioStation ();
    local.id = "local-1";
    local.is_local = true;
    local.name = "Local";
    local.url = "https://example.test/local";
    model.config.add_station (local);

    var cmd = updateModel (new VoteStationMessage ("local-1"), model, commands);
    assert (cmd == null);
    assert (commands.vote_calls == 0);
    assert (model.votes_pending.size () == 0);
}

void test_discover_server_request () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.server_ready = true;
    model.server_error = "old";

    var cmd = updateModel (new DiscoverServerMessage (), model, commands);
    assert (cmd != null);
    assert (!model.server_ready);
    assert (model.server_error == null);
    assert (commands.discover_server_calls == 1);
}

void test_server_discovered () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.server_error = "old";

    updateModel (new ServerDiscoveredMessage ("https://radio.test/json"), model, commands);
    assert (model.server_ready);
    assert (model.server_error == null);
}

void test_server_discovery_failed () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.server_ready = true;

    updateModel (new ServerDiscoveryFailedMessage ("offline"), model, commands);
    assert (!model.server_ready);
    assert (model.server_error == "offline");
    assert (model.status_message != "" && model.status_message != "old");
}

void test_request_discover () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover_popular.add (make_station ("old"));
    model.discover_error = "old";

    var cmd = updateModel (new RequestDiscoverMessage (), model, commands);
    assert (cmd != null);
    assert (commands.discover_calls == 1);
    assert (commands.last_discover_generation == model.discover_generation);
    assert (model.discover_popular.length == 0);
    assert (model.discover_new.length == 0);
    assert (model.discover_loading);
    assert (model.discover_pending == 2);
    assert (model.discover_error == null);
}

void test_discover_results_popular () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover_generation = 5;
    model.discover_pending = 2;
    model.discover_loading = true;
    var stations = new GLib.GenericArray<RadioStation> ();
    stations.add (make_station ("u1"));

    var cmd = updateModel (new DiscoverResultsMessage (
        DiscoverMode.POPULAR, stations, 5), model, commands);
    assert (cmd != null);
    assert (model.discover_popular.length == 1);
    assert (model.discover_new.length == 0);
    assert (model.discover_pending == 1);
    assert (model.discover_loading);
    assert (commands.favicon_calls == 1);
}

void test_discover_results_new () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover_generation = 5;
    model.discover_pending = 1;
    model.discover_loading = true;
    var stations = new GLib.GenericArray<RadioStation> ();
    stations.add (make_station ("u2"));

    var cmd = updateModel (new DiscoverResultsMessage (
        DiscoverMode.NEW, stations, 5), model, commands);
    assert (cmd != null);
    assert (model.discover_popular.length == 0);
    assert (model.discover_new.length == 1);
    assert (model.discover_pending == 0);
    assert (!model.discover_loading);
}

void test_discover_results_stale_generation () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover_generation = 5;
    model.discover_pending = 2;
    model.discover_loading = true;
    var stations = new GLib.GenericArray<RadioStation> ();
    stations.add (make_station ("u1"));

    updateModel (new DiscoverResultsMessage (
        DiscoverMode.POPULAR, stations, 4), model, commands);
    assert (model.discover_popular.length == 0);
    assert (model.discover_pending == 2);
    assert (model.discover_loading);
    assert (commands.favicon_calls == 0);
}

void test_discover_failure () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover_generation = 5;
    model.discover_pending = 2;
    model.discover_loading = true;

    updateModel (new DiscoverFailedMessage (DiscoverMode.POPULAR, "down", 5), model, commands);
    assert (model.discover_error == "down");
    assert (model.discover_pending == 1);
    assert (model.discover_loading);

    updateModel (new DiscoverFailedMessage (DiscoverMode.NEW, "down too", 5), model, commands);
    assert (model.discover_pending == 0);
    assert (!model.discover_loading);
}

void test_discover_failure_stale_generation () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover_generation = 5;
    model.discover_pending = 2;
    model.discover_loading = true;

    updateModel (new DiscoverFailedMessage (DiscoverMode.POPULAR, "late", 4), model, commands);
    assert (model.discover_error == null);
    assert (model.discover_pending == 2);
    assert (model.discover_loading);
}

void test_discover_partial_failure_keeps_results () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover_generation = 5;
    model.discover_pending = 2;
    model.discover_loading = true;

    updateModel (new DiscoverFailedMessage (DiscoverMode.POPULAR, "down", 5), model, commands);
    var stations = new GLib.GenericArray<RadioStation> ();
    stations.add (make_station ("u1"));
    updateModel (new DiscoverResultsMessage (DiscoverMode.NEW, stations, 5), model, commands);

    assert (model.discover_error == "down");
    assert (model.discover_has_results ());
    assert (!model.discover_should_show_error ());
    assert (!model.discover_loading);
}

void test_discover_show_error_when_empty () {
    var model = make_model ();
    model.discover_error = "down";
    assert (!model.discover_has_results ());
    assert (model.discover_should_show_error ());
}

void test_server_discovered_retries_failed_search () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search_active = true;
    model.search_query = "jazz";
    model.search_error = "offline";
    model.search_generation = 3;

    var cmd = updateModel (new ServerDiscoveredMessage ("https://radio.test/json"),
        model, commands);
    assert (cmd != null);
    assert (commands.search_calls == 1);
    assert (commands.last_query == "jazz");
    assert (model.search_generation == 4);
    assert (model.searching);
    assert (model.search_error == null);
}

void test_server_discovered_retries_discover () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.ADD_STATION;
    model.discover_error = "offline";

    var cmd = updateModel (new ServerDiscoveredMessage ("https://radio.test/json"),
        model, commands);
    assert (cmd != null);
    assert (commands.discover_calls == 1);
    assert (model.discover_loading);
    assert (model.discover_pending == 2);
}

void test_server_discovered_restarts_pending_discover () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.ADD_STATION;
    model.discover_loading = true;
    model.discover_pending = 2;
    model.discover_generation = 7;

    var cmd = updateModel (new ServerDiscoveredMessage ("https://radio.test/json"),
        model, commands);
    assert (cmd != null);
    assert (commands.discover_calls == 1);
    assert (model.discover_generation == 8);
    assert (model.discover_loading);
    assert (model.discover_pending == 2);
}

void test_server_discovered_restarts_pending_search () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search_active = true;
    model.search_query = "jazz";
    model.searching = true;
    model.search_generation = 3;

    var cmd = updateModel (new ServerDiscoveredMessage ("https://radio.test/json"),
        model, commands);
    assert (cmd != null);
    assert (commands.search_calls == 1);
    assert (model.search_generation == 4);
    assert (model.searching);
}

void test_set_view_add_requests_discover_when_filters_empty () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    var cmd = updateModel (new SetViewMessage (ViewMode.ADD_STATION), model, commands);
    assert (cmd != null);
    assert (model.view == ViewMode.ADD_STATION);
    assert (commands.discover_calls == 1);
    assert (commands.search_calls == 0);
    assert (model.discover_loading);
    assert (model.discover_pending == 2);
}

void test_set_view_add_searches_when_filters_present () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.search_filters.country = "Ukraine";

    var cmd = updateModel (new SetViewMessage (ViewMode.ADD_STATION), model, commands);
    assert (cmd != null);
    assert (commands.discover_calls == 0);
    assert (commands.search_calls == 1);
    assert (commands.last_query == "");
    assert (model.search_active);
    assert (model.searching);
}

void test_clearing_filters_requests_discover_when_empty () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.ADD_STATION;
    model.config.search_filters.country = "Ukraine";
    model.search_active = true;

    var cmd = updateModel (new SetSearchFilterMessage (SearchFilterKind.COUNTRY, ""),
        model, commands);
    assert (cmd != null);
    assert (commands.save_calls == 1);
    assert (commands.search_calls == 0);
    assert (commands.discover_calls == 1);
    assert (!model.search_active);
    assert (model.discover_loading);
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
    hidden.playing = true;
    updateModel (new WindowCloseRequestedMessage (), hidden, hidden_commands);
    assert (hidden.window_hidden);
    assert (hidden_commands.background_calls == 1);
    assert (hidden_commands.quit_calls == 0);

    var disabled = make_model ();
    var disabled_commands = new RecordingCommands ();
    disabled.playing = true;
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

void test_stop_hidden_vs_visible () {
    var hidden = make_model ();
    var hidden_commands = new RecordingCommands ();
    hidden.playing = true;
    hidden.window_hidden = true;
    updateModel (new StopPlaybackMessage (), hidden, hidden_commands);
    assert (hidden_commands.stop_calls == 1);
    assert (hidden_commands.release_background_calls == 1);
    assert (hidden_commands.quit_calls == 1);
    assert (!hidden.window_hidden);

    var visible = make_model ();
    var visible_commands = new RecordingCommands ();
    visible.playing = true;
    updateModel (new StopPlaybackMessage (), visible, visible_commands);
    assert (visible_commands.release_background_calls == 1);
    assert (visible_commands.quit_calls == 0);

    var toggled = make_model ();
    var toggled_commands = new RecordingCommands ();
    toggled.current_station = make_station ("u1");
    toggled.playing = true;
    toggled.window_hidden = true;
    updateModel (new TogglePlayMessage (), toggled, toggled_commands);
    assert (!toggled.playing);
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
    stop.playing = true;
    updateModel (new StopPlaybackMessage (), stop, stop_commands);
    assert (stop_commands.release_sleep_calls == 1);

    var toggle = make_model ();
    var toggle_commands = new RecordingCommands ();
    toggle.current_station = make_station ("u1");
    toggle.playing = true;
    updateModel (new TogglePlayMessage (), toggle, toggle_commands);
    assert (toggle_commands.release_sleep_calls == 1);
}

void test_player_error_releases_sleep () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.playing = true;
    updateModel (new PlayerErrorMessage ("boom"), model, commands);
    assert (commands.release_sleep_calls == 1);
}

void test_player_error_hidden_leaves_background () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.playing = true;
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
    model.playing = true;
    model.window_hidden = true;

    updateModel (new PlayerReconnectingMessage ("Reconnecting…"), model, commands);

    assert (!model.playing);
    assert (!model.playback_failed);
    assert (model.player_status == "Reconnecting…");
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
    assert (model.last_notified_title == "");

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
    model.playing = true;

    updateModel (new PlayStationMessage (make_station ("u1")), model, commands);
    updateModel (new PlayerMetadataChangedMessage ("Track", 192), model, commands);
    updateModel (new PlayerErrorMessage ("boom"), model, commands);
    assert (commands.now_playing_calls == 0);
    assert (commands.notify_calls == 0);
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
    assert (model.track_history.length == 1);

    updateModel (new PlayStationMessage (make_station ("u2")), model, commands);
    updateModel (new PlayerMetadataChangedMessage ("Second", 192), model, commands);
    assert (model.track_history.length == 2);
    assert (model.track_history[0] == "Second");
    assert (model.track_history[1] == "First");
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
    model.current_station = make_station ("u1");
    model.playing = true;
    updateModel (new StopPlaybackMessage (), model, commands);

    updateModel (new PlayerMetadataChangedMessage ("Ghost", 192), model, commands);
    assert (model.stream_title == "");
    assert (model.stream_bitrate == 0);
    assert (model.track_history.length == 0);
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

int main (string[] args) {
    Test.init (ref args);

    Test.add_func ("/update/player_state_sleep", test_player_state_toggles_sleep);
    Test.add_func ("/update/metadata_after_stop_ignored", test_metadata_after_stop_is_ignored);
    Test.add_func ("/update/sleep_inhibitor_bounded_timeout", test_sleep_inhibitor_bounded_timeout);
    Test.add_func ("/update/track_history_helper", test_track_history_helper);
    Test.add_func ("/update/track_history_model", test_metadata_and_station_change_update_history);
    Test.add_func ("/update/now_playing_dedupes", test_now_playing_dedupes_and_resets);
    Test.add_func ("/update/notifications_disabled", test_disabled_notifications_suppress_all);
    Test.add_func ("/update/set_notifications", test_set_notifications_saves);
    Test.add_func ("/update/set_show_status_bar", test_set_show_status_bar_saves);
    Test.add_func ("/update/set_player_in_header", test_set_player_in_header_saves);
    Test.add_func ("/update/sleep_transitions", test_sleep_transitions);
    Test.add_func ("/update/player_error_releases_sleep", test_player_error_releases_sleep);
    Test.add_func ("/update/player_error_hidden_leaves_background", test_player_error_hidden_leaves_background);
    Test.add_func ("/update/player_reconnecting", test_player_reconnecting_is_not_an_error);
    Test.add_func ("/update/sleep_release_without_acquire", test_sleep_release_without_acquire);
    Test.add_func ("/update/sleep_acquire_real_descriptor", test_sleep_acquire_returns_real_descriptor);
    Test.add_func ("/update/sleep_acquire_async_real_descriptor", test_sleep_acquire_async_returns_real_descriptor);
    Test.add_func ("/update/close_policy", test_close_policy_table);
    Test.add_func ("/update/window_close_transitions", test_window_close_transitions);
    Test.add_func ("/update/window_raised_and_setting", test_window_raised_and_setting);
    Test.add_func ("/update/stop_hidden_vs_visible", test_stop_hidden_vs_visible);
    Test.add_func ("/update/defaults", test_defaults);
    Test.add_func ("/update/cast_mode_restores_target", test_cast_mode_restores_cast_target);
    Test.add_func ("/update/cast_mode_without_device", test_cast_mode_without_device_falls_back_local);
    Test.add_func ("/update/set_view", test_set_view);
    Test.add_func ("/update/search_requested_empty", test_search_requested_empty);
    Test.add_func ("/update/search_requested_blank_with_filter", test_search_requested_blank_with_filter_browses);
    Test.add_func ("/update/search_clear_invalidates_in_flight", test_search_clear_invalidates_in_flight);
    Test.add_func ("/update/set_view_invalidates_in_flight", test_set_view_invalidates_in_flight);
    Test.add_func ("/update/same_view_keeps_search", test_same_view_keeps_search);
    Test.add_func ("/update/search_requested", test_search_requested);
    Test.add_func ("/update/search_results_current", test_search_results_current);
    Test.add_func ("/update/search_results_stale", test_search_results_stale);
    Test.add_func ("/update/search_failed", test_search_failed);
    Test.add_func ("/update/add_station", test_add_station);
    Test.add_func ("/update/add_duplicate", test_add_duplicate);
    Test.add_func ("/update/remove_station", test_remove_station);
    Test.add_func ("/update/move_station", test_move_station_reorders_and_saves);
    Test.add_func ("/update/move_station_noop", test_move_station_noop_does_not_save);
    Test.add_func ("/update/move_station_descending",
        test_move_station_descending_drop_end_to_end);
    Test.add_func ("/update/library_order_tracks", test_library_order_tracks_library_and_sort);
    Test.add_func ("/update/library_order_local_edit", test_library_order_updates_after_local_edit);
    Test.add_func ("/update/vote_starts_command", test_vote_starts_command);
    Test.add_func ("/update/vote_unknown_station", test_vote_unknown_station_is_ignored);
    Test.add_func ("/update/vote_duplicate", test_vote_duplicate_is_ignored);
    Test.add_func ("/update/vote_success", test_vote_success_marks_voted_and_updates_count);
    Test.add_func ("/update/vote_success_no_station", test_vote_success_without_station_increments_count);
    Test.add_func ("/update/vote_failure", test_vote_failure_reports_and_clears_pending);
    Test.add_func ("/update/player_error_notifies", test_player_error_notifies);
    Test.add_func ("/update/remove_current_station", test_remove_current_station);
    Test.add_func ("/update/import_starts_command", test_import_stations_starts_command);
    Test.add_func ("/update/import_success", test_import_success_merges_and_saves);
    Test.add_func ("/update/import_failure", test_import_failure_reports_status);
    Test.add_func ("/update/export_starts_command", test_export_starts_command);
    Test.add_func ("/update/export_success", test_export_success_reports_status);
    Test.add_func ("/update/player_status_split", test_player_status_and_app_feedback_stay_separate);
    Test.add_func ("/update/export_failure", test_export_failure_reports_status);
    Test.add_func ("/update/play_station", test_play_station);
    Test.add_func ("/update/play_remote_reports_click", test_play_remote_reports_click);
    Test.add_func ("/update/play_local_does_not_report_click", test_play_local_does_not_report_click);
    Test.add_func ("/update/restore_last_station", test_restore_last_station_plays_when_enabled);
    Test.add_func ("/update/restore_last_station_disabled", test_restore_last_station_needs_setting);
    Test.add_func ("/update/restore_last_station_unknown", test_restore_last_station_unknown_id_is_noop);
    Test.add_func ("/update/set_resume_playback", test_set_resume_playback_saves);
    Test.add_func ("/update/remove_clears_last_station", test_remove_current_station_clears_last_station);
    Test.add_func ("/update/export_playlist", test_export_playlist_starts_command);
    Test.add_func ("/update/request_filter_options", test_request_filter_options_starts_command);
    Test.add_func ("/update/filter_options_loaded", test_filter_options_loaded_sets_names);
    Test.add_func ("/update/toggle_play", test_toggle_play);
    Test.add_func ("/update/toggle_pause_not_stop", test_toggle_pause_is_not_a_stop);
    Test.add_func ("/update/player_state", test_player_state);
    Test.add_func ("/update/player_metadata", test_player_metadata);
    Test.add_func ("/update/player_error", test_player_error);
    Test.add_func ("/update/error_survives_stopped_state", test_error_survives_stopped_state);
    Test.add_func ("/update/play_clears_error_state", test_play_clears_error_state);
    Test.add_func ("/update/stop_clears_metadata", test_stop_clears_metadata);
    Test.add_func ("/update/show_details", test_show_details);
    Test.add_func ("/update/hide_details", test_hide_details);
    Test.add_func ("/update/set_volume_clamps", test_set_volume_clamps);
    Test.add_func ("/update/set_show_technical_info", test_set_show_technical_info);
    Test.add_func ("/update/config_save_failed", test_config_save_failed);
    Test.add_func ("/update/request_favicons", test_request_favicons_loads_library_and_results);
    Test.add_func ("/update/favicon_loaded", test_favicon_loaded_stores_for_known_station);
    Test.add_func ("/update/favicon_stale_url", test_favicon_loaded_rejects_stale_url);
    Test.add_func ("/update/favicon_discover_station", test_favicon_loaded_stores_for_discover_station);
    Test.add_func ("/update/favicon_unknown_station", test_favicon_loaded_ignores_unknown_station);
    Test.add_func ("/update/favicon_failure", test_favicon_failure_uses_fallback);
    Test.add_func ("/update/favicon_no_source", test_favicon_loaded_ignores_station_without_favicon);
    Test.add_func ("/update/favicon_discovered", test_favicon_discovered_sets_empty_source);
    Test.add_func ("/update/favicon_discovered_keeps_existing", test_favicon_discovered_keeps_existing_source);
    Test.add_func ("/update/favicon_discovered_search_only", test_favicon_discovered_ignores_search_only_station);
    Test.add_func ("/update/favicon_stale_source", test_favicon_stale_source_is_not_rendered);
    Test.add_func ("/update/clear_favicon_cache", test_clear_favicon_cache);
    Test.add_func ("/update/search_results_request_favicons", test_search_results_request_favicons);
    Test.add_func ("/update/window_geometry", test_window_geometry_changed);
    Test.add_func ("/update/window_geometry_invalid", test_window_geometry_rejects_invalid_size);
    Test.add_func ("/update/set_icon_size", test_set_icon_size);
    Test.add_func ("/update/set_search_sort_mode", test_set_search_sort_mode_saves_without_search);
    Test.add_func ("/update/set_search_filter", test_set_search_filter_reruns_search);
    Test.add_func ("/update/set_search_filter_no_query", test_set_search_filter_without_query_searches_all);
    Test.add_func ("/update/set_search_filter_outside_add", test_set_search_filter_outside_add_view_only_saves);
    Test.add_func ("/update/clear_last_filter_stops_search", test_clearing_last_filter_stops_filter_search);
    Test.add_func ("/update/set_search_sort_filter_only", test_set_search_sort_filter_only_saves);
    Test.add_func ("/update/add_local_station", test_add_local_station_assigns_id_and_saves);
    Test.add_func ("/update/add_local_station_invalid", test_add_local_station_rejects_invalid);
    Test.add_func ("/update/add_local_station_duplicate", test_add_local_station_rejects_duplicate_url);
    Test.add_func ("/update/update_local_station", test_update_local_station_copies_fields);
    Test.add_func ("/update/update_local_station_original_url",
        test_update_local_station_repairs_original_url);
    Test.add_func ("/update/update_remote_station_rejected", test_update_remote_station_is_rejected);
    Test.add_func ("/update/open_station_editor", test_open_station_editor_sets_state);
    Test.add_func ("/update/open_station_editor_config_station",
        test_open_station_editor_resolves_the_config_station);
    Test.add_func ("/update/open_station_editor_missing_rejected",
        test_open_station_editor_rejects_station_missing_from_config);
    Test.add_func ("/update/open_station_editor_remote_rejected",
        test_open_station_editor_rejects_remote);
    Test.add_func ("/update/open_station_editor_new", test_open_station_editor_for_new_station);
    Test.add_func ("/update/open_station_editor_second_open", test_open_station_editor_ignores_second_open);
    Test.add_func ("/update/close_station_editor", test_close_station_editor_clears_state);
    Test.add_func ("/update/remove_station_closes_editor", test_remove_station_closes_editor);
    Test.add_func ("/update/remove_other_station_keeps_editor",
        test_remove_other_station_keeps_editor_open);
    Test.add_func ("/update/set_library_sort", test_set_library_sort_saves);
    Test.add_func ("/update/refresh_library", test_refresh_library_starts_command);
    Test.add_func ("/update/library_refreshed", test_library_refreshed_updates_remote_and_marks_missing);
    Test.add_func ("/update/add_local_station_trims", test_add_local_station_trims_fields);
    Test.add_func ("/update/add_remote_duplicate_local_url", test_add_remote_duplicate_url_of_local_is_rejected);
    Test.add_func ("/update/vote_local_rejected", test_vote_local_station_is_rejected);
    Test.add_func ("/update/discover_server_request", test_discover_server_request);
    Test.add_func ("/update/server_discovered", test_server_discovered);
    Test.add_func ("/update/server_discovery_failed", test_server_discovery_failed);
    Test.add_func ("/update/search_empty_keeps_discover", test_search_requested_empty_keeps_loaded_discover);
    Test.add_func ("/update/request_discover", test_request_discover);
    Test.add_func ("/update/discover_results_popular", test_discover_results_popular);
    Test.add_func ("/update/discover_results_new", test_discover_results_new);
    Test.add_func ("/update/discover_results_stale", test_discover_results_stale_generation);
    Test.add_func ("/update/discover_failure", test_discover_failure);
    Test.add_func ("/update/discover_failure_stale", test_discover_failure_stale_generation);
    Test.add_func ("/update/discover_partial_failure", test_discover_partial_failure_keeps_results);
    Test.add_func ("/update/discover_error_when_empty", test_discover_show_error_when_empty);
    Test.add_func ("/update/server_discovered_retries_search", test_server_discovered_retries_failed_search);
    Test.add_func ("/update/server_discovered_retries_discover", test_server_discovered_retries_discover);
    Test.add_func ("/update/server_discovered_restarts_discover", test_server_discovered_restarts_pending_discover);
    Test.add_func ("/update/server_discovered_restarts_search", test_server_discovered_restarts_pending_search);
    Test.add_func ("/update/set_view_add_discover", test_set_view_add_requests_discover_when_filters_empty);
    Test.add_func ("/update/set_view_add_search", test_set_view_add_searches_when_filters_present);
    Test.add_func ("/update/clear_filters_discover", test_clearing_filters_requests_discover_when_empty);

    register_cast_tests ();

    return Test.run ();
}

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
    assert (model.cast_status == CastStatus.DISCOVERING);
    assert (model.cast_error == "");
}

void test_cast_devices_discovered () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    var devices = new CastDevice[] { make_cast_device ("id-1", "Kitchen") };
    updateModel (new CastDevicesDiscoveredMessage (devices), model, commands);
    assert (model.cast_devices.length == 1);
    assert (model.cast_devices[0].id == "id-1");
    assert (model.cast_status == CastStatus.READY);
}

void test_cast_devices_discovered_preserves_playing () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    var devices = new CastDevice[] { make_cast_device ("id-1", "Kitchen") };
    model.playback_target = PlaybackTarget.CAST;
    model.cast_status = CastStatus.PLAYING;
    updateModel (new CastDevicesDiscoveredMessage (devices), model, commands);
    assert (model.cast_devices.length == 1);
    assert (model.cast_status == CastStatus.PLAYING);
}

void test_cast_devices_discovered_refreshes_selected_address () {
    // A DHCP change only shows up in discovery.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_device_host = "10.0.0.1";
    model.config.cast_host = "10.0.0.1";
    var devices = new CastDevice[] {
        new CastDevice ("id-1", "Kitchen", "10.0.0.2", 8010, "Google Home")
    };
    var cmd = updateModel (new CastDevicesDiscoveredMessage (devices), model,
        commands);
    assert (cmd != null);
    assert (model.cast_device_host == "10.0.0.2");
    assert (model.cast_port == 8010);
    assert (model.config.cast_host == "10.0.0.2");
    assert (model.config.cast_port == 8010);
    assert (commands.save_calls == 1);
}

void test_cast_discovery_failed () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    updateModel (new CastDiscoveryFailedMessage ("no devices"), model, commands);
    assert (model.cast_status == CastStatus.FAILED);
    assert (model.cast_error == "no devices");
}

void test_select_cast_device () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_device_volume = 0.5;
    updateModel (new SelectCastDeviceMessage ("id-1", "Kitchen", "127.0.0.1", 8009),
        model, commands);
    assert (model.cast_device_id == "id-1");
    assert (model.cast_device_name == "Kitchen");
    assert (model.cast_status == CastStatus.READY);
    assert (model.cast_device_volume == -1.0);
}

void test_cast_to_selected_starts_command () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_device_id = "id-1";
    model.cast_device_host = "127.0.0.1";
    model.current_stream_url = "https://example.test/stream";
    model.cast_device_volume = 0.5;
    var cmd = updateModel (new CastToSelectedMessage (), model, commands);
    assert (cmd != null);
    assert (commands.cast_calls == 1);
    assert (commands.last_cast_device == "id-1");
    assert (commands.last_cast_url == "https://example.test/stream");
    assert (model.playback_target == PlaybackTarget.CAST);
    assert (model.cast_status == CastStatus.CONNECTING);
    assert (model.cast_device_volume == -1.0);
    assert (model.config.cast_mode);
    assert (model.cast_remote_label == "");
    assert (model.cast_pending_label == "");
    assert (commands.save_calls >= 1);
    assert (commands.inhibit_sleep_calls == 1);
}

void test_cast_to_selected_clears_pending_auto_resume () {
    // A user cast cancels the startup resume retry.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.current_stream_url = "https://example.test/stream";
    model.cast_resume_pending = true;
    model.cast_retry_on_discovery = true;
    updateModel (new CastToSelectedMessage (), model, commands);
    assert (commands.cast_calls == 1);
    assert (!model.cast_resume_pending);
    assert (!model.cast_retry_on_discovery);
}

void test_cast_to_selected_requires_device () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.current_stream_url = "https://example.test/stream";
    var cmd = updateModel (new CastToSelectedMessage (), model, commands);
    assert (cmd == null);
    assert (commands.cast_calls == 0);
    assert (model.cast_status == CastStatus.FAILED);
}

void test_cast_to_selected_requires_stream () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_device_id = "id-1";
    model.cast_device_host = "127.0.0.1";
    var cmd = updateModel (new CastToSelectedMessage (), model, commands);
    assert (cmd == null);
    assert (commands.cast_calls == 0);
    assert (model.cast_status == CastStatus.FAILED);
}

void test_cast_started_marks_playing () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_device_id = "id-1";
    model.playback_target = PlaybackTarget.CAST;
    updateModel (new CastStartedMessage ("id-1"), model, commands);
    assert (model.cast_status == CastStatus.PLAYING);
    assert (model.playing);
}

void test_cast_started_inhibits_sleep () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_device_id = "id-1";
    model.playback_target = PlaybackTarget.CAST;
    var cmd = updateModel (new CastStartedMessage ("id-1"), model, commands);
    assert (cmd != null);
    assert (commands.inhibit_sleep_calls == 1);
}

void test_local_player_state_ignored_while_casting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.playback_target = PlaybackTarget.CAST;
    model.playing = true;
    var cmd = updateModel (new PlayerStateChangedMessage (false), model, commands);
    assert (cmd == null);
    assert (model.playing);
    assert (commands.release_sleep_calls == 0);
}

void test_cast_failed_releases_sleep () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.playback_target = PlaybackTarget.CAST;
    model.cast_device_id = "id-1";
    var cmd = updateModel (new CastFailedMessage ("id-1", "boom"), model, commands);
    assert (cmd != null);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_volume_controls_receiver_while_casting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = true;
    updateModel (new SetVolumeMessage (0.4), model, commands);
    assert (model.config.volume == 0.4);
    assert (commands.set_cast_volume_calls == 1);
    assert (commands.last_cast_volume == 0.4);
    model.playback_target = PlaybackTarget.LOCAL;
    updateModel (new SetVolumeMessage (0.6), model, commands);
    assert (commands.set_cast_volume_calls == 1);
}

void test_cast_volume_connecting_stays_local () {
    // No media session exists while CONNECTING: SET_VOLUME cannot reach the
    // receiver, so the level must stay local.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.CONNECTING;
    model.cast_attached = false;
    updateModel (new SetVolumeMessage (0.4), model, commands);
    assert (commands.set_cast_volume_calls == 0);
    assert (commands.set_volume_calls == 1);
    assert (model.config.volume == 0.4);
}

void test_cast_volume_adopted_after_reattach () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = true;
    model.cast_device_volume = 0.8;
    model.config.volume = 0.8;
    updateModel (new CastSenderLostMessage ("id-1", 1000000), model, commands);
    // The remembered level is cleared on the drop.
    assert (model.cast_device_volume == -1.0);
    // The attached session reports the same level the model already holds.
    // Without the reset this would be dropped as a duplicate report.
    model.cast_attached = true;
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
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = false;
    model.cast_device_volume = 0.8;
    model.config.volume = 0.8;
    updateModel (new CastVolumeMessage ("id-1", 0.8), model, commands);
    assert (commands.set_volume_calls == 1);
}

void test_cast_volume_ignored_after_loss () {
    // WAIT keeps playback_target = CAST after a loss, but no session exists:
    // a stale receiver report must not overwrite the local volume.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.LOST;
    model.cast_attached = false;
    model.config.volume = 0.3;
    updateModel (new CastVolumeMessage ("id-1", 0.9), model, commands);
    assert (Math.fabs (model.config.volume - 0.3) < 0.001);
    assert (commands.set_volume_calls == 0);
    assert (commands.set_cast_volume_calls == 0);
}

void test_cast_failed_while_local_keeps_playback () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.playback_target = PlaybackTarget.LOCAL;
    model.cast_device_id = "id-1";
    model.playing = true;
    model.playback_stopped = false;
    model.stream_title = "Local stream";
    model.stream_bitrate = 128;
    model.player_status = "Playing";
    updateModel (new CastFailedMessage ("id-1", "boom"), model, commands);
    assert (model.cast_status == CastStatus.FAILED);
    assert (model.cast_error == "boom");
    assert (model.playing);
    assert (!model.playback_stopped);
    assert (model.stream_title == "Local stream");
    assert (model.stream_bitrate == 128);
    assert (model.player_status == "Playing");
}

void test_cast_failed_keeps_cast_target () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.playback_target = PlaybackTarget.CAST;
    model.cast_device_id = "id-1";
    model.cast_device_volume = 0.5;
    updateModel (new CastFailedMessage ("id-1", "boom"), model, commands);
    assert (model.cast_status == CastStatus.FAILED);
    assert (model.cast_error == "boom");
    assert (model.playback_target == PlaybackTarget.CAST);
    assert (!model.playing);
    assert (model.cast_device_volume == -1.0);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_failed_autoresume_discovers () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.playback_target = PlaybackTarget.CAST;
    model.cast_device_id = "id-1";
    model.cast_resume_pending = true;
    var cmd = updateModel (new CastFailedMessage ("id-1", "boom"), model, commands);
    assert (cmd != null);
    assert (commands.discover_cast_calls == 1);
    assert (model.cast_retry_on_discovery);
    assert (!model.cast_resume_pending);
    assert (model.cast_status == CastStatus.DISCOVERING);
    assert (model.cast_error == "");
    assert (model.playback_target == PlaybackTarget.CAST);
}

void test_cast_devices_discovered_retries_cast () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.playback_target = PlaybackTarget.CAST;
    model.cast_device_id = "id-1";
    model.cast_device_host = "old-host";
    model.current_stream_url = "https://example.test/stream";
    model.cast_retry_on_discovery = true;
    var devices = new CastDevice[] { make_cast_device ("id-1", "Kitchen") };
    var cmd = updateModel (new CastDevicesDiscoveredMessage (devices), model, commands);
    assert (cmd != null);
    assert (!model.cast_retry_on_discovery);
    assert (commands.cast_calls == 1);
    assert (commands.last_cast_host == "127.0.0.1");
    assert (model.cast_device_host == "127.0.0.1");
    assert (model.config.cast_host == "127.0.0.1");
    assert (model.cast_status == CastStatus.CONNECTING);
    // The retry starts playback again: the receiver may already be playing, so
    // the model must not stay in the "stopped" state `update_cast_failed`
    // left behind.
    assert (model.playing);
    assert (!model.playback_stopped);
    assert (commands.save_calls >= 1);
    assert (commands.inhibit_sleep_calls == 1);
}

void test_cast_rediscovery_clears_reconnecting () {
    // The discovery retry starts a fresh cast, so the socket is connected
    // again: leaving the re-attach flag set would keep the controls inert.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.DISCOVERING;
    model.cast_reconnecting = true;
    model.cast_retry_on_discovery = true;
    model.current_stream_url = "https://example.test/stream";
    updateModel (new CastDevicesDiscoveredMessage (
        new CastDevice[] { make_cast_device ("id-1", "Kitchen") }), model,
        commands);
    assert (commands.cast_calls == 1);
    assert (!model.cast_reconnecting);
}

void test_cast_devices_discovered_not_found_stops () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.playback_target = PlaybackTarget.CAST;
    model.cast_device_id = "id-1";
    model.cast_retry_on_discovery = true;
    var devices = new CastDevice[] {};
    updateModel (new CastDevicesDiscoveredMessage (devices), model, commands);
    assert (!model.cast_retry_on_discovery);
    assert (model.cast_status == CastStatus.FAILED);
    assert (!model.playing);
    assert (model.playback_target == PlaybackTarget.CAST);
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
    model.playback_target = PlaybackTarget.CAST;
    model.cast_device_id = "id-1";
    model.cast_device_host = "127.0.0.1";
    updateModel (new RestoreLastStationMessage (), model, commands);
    assert (model.cast_resume_pending);
    assert (commands.cast_calls == 1);
}

void test_stop_cast_returns_command () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_device_id = "id-1";
    model.cast_device_host = "127.0.0.1";
    model.config.cast_mode = true;
    var cmd = updateModel (new StopCastMessage (), model, commands);
    assert (cmd != null);
    assert (commands.stop_cast_calls == 1);
    assert (commands.last_cast_device == "id-1");
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (!model.config.cast_mode);
    assert (commands.save_calls >= 1);
}

void test_stop_cast_clears_playing_state () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_device_id = "id-1";
    model.cast_device_host = "127.0.0.1";
    model.current_station = make_station ("u1");
    model.playback_target = PlaybackTarget.CAST;
    model.cast_status = CastStatus.PLAYING;
    model.playing = true;
    model.stream_title = "Title";
    model.stream_bitrate = 128;
    model.player_status = "";
    updateModel (new StopCastMessage (), model, commands);
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (!model.playing);
    assert (model.playback_stopped);
    assert (model.cast_status == CastStatus.STOPPED);
    assert (model.stream_title == "");
    assert (model.stream_bitrate == 0);
    assert (commands.release_sleep_calls == 1);
}

void test_play_local_switches_target () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.playback_target = PlaybackTarget.CAST;
    model.cast_device_id = "id-1";
    model.cast_device_host = "127.0.0.1";
    model.current_station = make_station ("u1");
    model.config.cast_mode = true;
    var cmd = updateModel (new PlayLocalMessage (), model, commands);
    assert (cmd != null);
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (model.cast_status == CastStatus.IDLE);
    assert (!model.config.cast_mode);
    assert (commands.stop_cast_calls == 1);
    assert (commands.play_calls == 1);
    assert (commands.save_calls >= 1);
}

void test_play_station_sets_stream_url () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    updateModel (new PlayStationMessage (make_station ("u1")), model, commands);
    assert (model.current_stream_url == "https://example.test/u1");
}

void test_play_station_cast_target_uses_cast_command () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.playback_target = PlaybackTarget.CAST;
    model.cast_device_id = "id-1";
    model.cast_device_host = "127.0.0.1";
    var cmd = updateModel (new PlayStationMessage (make_station ("u1")), model, commands);
    assert (cmd != null);
    assert (commands.cast_calls == 1);
    assert (commands.play_calls == 0);
    assert (model.playing);
    assert (model.current_stream_url == "https://example.test/u1");
}

void test_play_station_cast_clears_pending_auto_resume () {
    // A click cancels the in-flight resume retry.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_resume_pending = true;
    model.cast_retry_on_discovery = true;
    updateModel (new PlayStationMessage (make_station ("u1")), model, commands);
    assert (commands.cast_calls == 1);
    assert (!model.cast_resume_pending);
    assert (!model.cast_retry_on_discovery);
}

void test_stop_playback_cast_target_stops_cast () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.playback_target = PlaybackTarget.CAST;
    model.cast_device_id = "id-1";
    model.cast_device_host = "127.0.0.1";
    model.playing = true;
    model.config.cast_mode = true;
    var cmd = updateModel (new StopPlaybackMessage (), model, commands);
    assert (cmd != null);
    assert (commands.stop_cast_calls == 1);
    assert (commands.stop_calls == 0);
    assert (!model.playing);
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (!model.config.cast_mode);
    assert (commands.save_calls >= 1);
    assert (commands.release_sleep_calls == 1);
}

void test_stop_playback_ignored_while_reconnecting () {
    // StopPlayback is the MPRIS/header stop: it cannot reach the device either.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.playback_target = PlaybackTarget.CAST;
    model.cast_device_id = "id-1";
    model.cast_device_host = "127.0.0.1";
    model.playing = true;
    model.cast_reconnecting = true;
    updateModel (new StopPlaybackMessage (), model, commands);
    assert (model.cast_reconnecting);
    assert (model.playback_target == PlaybackTarget.CAST);
    assert (model.playing);
    assert (commands.stop_cast_calls == 0);
}

void test_cast_stopped_returns_local () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.playback_target = PlaybackTarget.CAST;
    model.cast_device_id = "id-1";
    model.playing = true;
    model.config.cast_mode = true;
    model.cast_remote_label = "Kitchen is casting";
    model.cast_device_volume = 0.5;
    updateModel (new CastStoppedMessage ("id-1"), model, commands);
    assert (model.cast_status == CastStatus.STOPPED);
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (!model.playing);
    assert (!model.config.cast_mode);
    assert (model.cast_remote_label == "");
    assert (model.cast_device_volume == -1.0);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_stopped_after_play_local_keeps_playing () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    var station = make_station ("s1");
    model.config.add_station (station);
    model.current_station = station;
    model.current_stream_url = "https://example.test/s1";
    model.playing = true;
    // PlayLocal starts the local player, then the cast stop arrives.
    updateModel (new PlayLocalMessage (), model, commands);
    updateModel (new CastStoppedMessage ("id-1"), model, commands);
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (model.playing);
    assert (!model.playback_stopped);
}

void test_cast_stopped_then_toggle_plays_locally () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.playback_target = PlaybackTarget.CAST;
    model.cast_device_id = "id-1";
    model.cast_device_host = "127.0.0.1";
    model.current_station = make_station ("s1");
    model.current_stream_url = "https://example.test/stream";
    model.config.cast_mode = true;
    updateModel (new CastStoppedMessage ("id-1"), model, commands);
    updateModel (new TogglePlayMessage (), model, commands);
    assert (commands.cast_calls == 0);
    assert (commands.play_calls == 1);
    assert (model.playback_target == PlaybackTarget.LOCAL);
}

void test_stop_playback_then_play_plays_locally () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.playback_target = PlaybackTarget.CAST;
    model.cast_device_id = "id-1";
    model.cast_device_host = "127.0.0.1";
    model.current_stream_url = "https://example.test/stream";
    model.current_station = make_station ("s1");
    model.playing = true;
    updateModel (new StopPlaybackMessage (), model, commands);
    updateModel (new CastStoppedMessage ("id-1"), model, commands);
    assert (model.playback_target == PlaybackTarget.LOCAL);
    updateModel (new TogglePlayMessage (), model, commands);
    assert (commands.cast_calls == 0);
    assert (commands.play_calls == 1);
    assert (model.playback_target == PlaybackTarget.LOCAL);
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
    model.current_station = make_station ("u1");
    model.current_stream_url = "https://example.test/u1";
    model.cast_device_id = "id-1";
    model.playback_target = PlaybackTarget.CAST;
    model.cast_status = CastStatus.PLAYING;
    model.playing = true;
    model.cast_device_volume = 0.5;
    var cmd = updateModel (new CastLostMessage ("id-1", "lost"), model, commands);
    assert (cmd != null);
    assert (model.cast_status == CastStatus.LOST);
    assert (model.playback_target == PlaybackTarget.CAST);
    assert (!model.playing);
    assert (model.playback_stopped);
    assert (model.cast_device_volume == -1.0);
    assert (commands.play_calls == 0);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_lost_play_local_resumes_here () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.current_station = make_station ("u1");
    model.current_stream_url = "https://example.test/u1";
    model.cast_device_id = "id-1";
    model.playback_target = PlaybackTarget.CAST;
    model.cast_status = CastStatus.PLAYING;
    model.playing = true;
    model.config.cast_loss_action = CastLossAction.PLAY_LOCAL;
    model.config.cast_mode = true;
    updateModel (new CastLostMessage ("id-1", "lost"), model, commands);
    assert (model.cast_status == CastStatus.LOST);
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (!model.config.cast_mode);
    assert (model.playing);
    assert (!model.playback_stopped);
    assert (commands.play_calls == 1);
    assert (commands.release_sleep_calls == 0);
    assert (commands.inhibit_sleep_calls == 1);
}

void test_cast_lost_play_local_without_station_stops () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_device_id = "id-1";
    model.playback_target = PlaybackTarget.CAST;
    model.cast_status = CastStatus.PLAYING;
    model.playing = true;
    model.config.cast_loss_action = CastLossAction.PLAY_LOCAL;
    updateModel (new CastLostMessage ("id-1", "lost"), model, commands);
    assert (!model.playing);
    assert (model.playback_stopped);
    assert (commands.play_calls == 0);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_paused_marks_paused () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_device_id = "id-1";
    model.playback_target = PlaybackTarget.CAST;
    model.cast_status = CastStatus.PLAYING;
    model.playing = true;
    model.cast_resume_pending = true;
    updateModel (new CastPausedMessage ("id-1"), model, commands);
    assert (model.cast_status == CastStatus.PAUSED);
    assert (!model.playing);
    assert (!model.playback_stopped);
    // A paused session ends the resume attempt.
    assert (!model.cast_resume_pending);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_buffering_marks_buffering () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_device_id = "id-1";
    model.playback_target = PlaybackTarget.CAST;
    model.cast_status = CastStatus.PLAYING;
    model.playing = true;
    updateModel (new CastBufferingMessage ("id-1"), model, commands);
    assert (model.cast_status == CastStatus.BUFFERING);
    assert (model.cast_attached);
    assert (model.playing);
    assert (!model.playback_stopped);
    assert (commands.inhibit_sleep_calls == 1);
}

void test_cast_toggle_without_stream_ignored () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.playback_target = PlaybackTarget.CAST;
    model.cast_device_id = "id-1";
    model.cast_device_host = "127.0.0.1";
    var cmd = updateModel (new TogglePlayMessage (), model, commands);
    assert (cmd == null);
    assert (commands.cast_calls == 0);
    assert (model.cast_status != CastStatus.CONNECTING);
}

void test_cast_devices_discovered_preserves_lost_error () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_status = CastStatus.LOST;
    model.cast_error = "gone";
    updateModel (new CastDevicesDiscoveredMessage (new CastDevice[] {}), model,
        commands);
    assert (model.cast_status == CastStatus.LOST);
    assert (model.cast_error == "gone");
}

void test_cast_lost_clears_resume_pending () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_device_id = "id-1";
    model.playback_target = PlaybackTarget.CAST;
    model.cast_resume_pending = true;
    updateModel (new CastLostMessage ("id-1", "lost"), model, commands);
    assert (!model.cast_resume_pending);
}

void test_cast_buffering_clears_resume_pending () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_device_id = "id-1";
    model.playback_target = PlaybackTarget.CAST;
    model.cast_resume_pending = true;
    updateModel (new CastBufferingMessage ("id-1"), model, commands);
    assert (!model.cast_resume_pending);
}

void test_cast_paused_ignores_other_device () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_device_id = "id-1";
    model.playback_target = PlaybackTarget.CAST;
    model.cast_status = CastStatus.PLAYING;
    model.playing = true;
    updateModel (new CastPausedMessage ("id-2"), model, commands);
    assert (model.cast_status == CastStatus.PLAYING);
    assert (model.playing);
    assert (commands.release_sleep_calls == 0);
}

void test_cast_lost_ignores_other_device () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.current_station = make_station ("u1");
    model.cast_device_id = "id-1";
    model.playback_target = PlaybackTarget.CAST;
    model.cast_status = CastStatus.PLAYING;
    model.playing = true;
    updateModel (new CastLostMessage ("id-2", "lost"), model, commands);
    assert (model.cast_status == CastStatus.PLAYING);
    assert (model.playing);
    assert (commands.release_sleep_calls == 0);
}

void test_cast_devices_discovered_preserves_paused () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    var devices = new CastDevice[] { make_cast_device ("id-1", "Kitchen") };
    model.cast_status = CastStatus.PAUSED;
    updateModel (new CastDevicesDiscoveredMessage (devices), model, commands);
    assert (model.cast_status == CastStatus.PAUSED);
}

void test_cast_active_only_for_live_states () {
    var model = make_model ();
    assert (!model.cast_is_active ());
    model.playback_target = PlaybackTarget.CAST;
    model.cast_status = CastStatus.IDLE;
    assert (!model.cast_is_active ());
    model.cast_status = CastStatus.READY;
    assert (!model.cast_is_active ());
    model.cast_status = CastStatus.CONNECTING;
    assert (model.cast_is_active ());
    model.cast_status = CastStatus.PLAYING;
    assert (model.cast_is_active ());
    model.cast_status = CastStatus.BUFFERING;
    assert (model.cast_is_active ());
    model.cast_status = CastStatus.PAUSED;
    assert (model.cast_is_active ());
    model.cast_status = CastStatus.STOPPED;
    assert (!model.cast_is_active ());
    model.cast_status = CastStatus.FAILED;
    assert (!model.cast_is_active ());
    model.cast_status = CastStatus.LOST;
    assert (!model.cast_is_active ());
}

void prepare_cast_model (Gradio.AppModel model) {
    model.cast_device_id = "id-1";
    model.cast_device_name = "Kitchen";
    model.cast_device_host = "127.0.0.1";
    model.cast_port = 8009;
    model.playback_target = PlaybackTarget.CAST;
    model.cast_status = CastStatus.READY;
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
    model.playback_target = PlaybackTarget.LOCAL;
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
    model.playback_target = PlaybackTarget.LOCAL;
    model.config.cast_mode = false;
    model.config.resume_playback = true;
    var station = make_station ("s1");
    model.config.add_station (station);
    model.config.last_station_id = "s1";
    model.current_station = station;
    model.current_stream_url = station.url;
    model.playback_stopped = true;
    updateModel (new CastSessionDetectedMessage ("id-1", "", "", "", ""),
        model, commands);
    assert (commands.play_calls == 0);
    assert (commands.cast_calls == 0);
    assert (!model.playing);
}

void test_cast_detected_no_session_after_pause_does_not_restore () {
    // A paused stream must not be restarted by the probe.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.playback_target = PlaybackTarget.LOCAL;
    model.config.cast_mode = false;
    model.config.resume_playback = true;
    var station = make_station ("s1");
    model.config.add_station (station);
    model.config.last_station_id = "s1";
    model.current_station = station;
    model.current_stream_url = station.url;
    model.playing = false;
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
    assert (model.current_station != null && model.current_station.id == "s1");
    assert (model.current_stream_url == station.url);
    assert (model.playing);
    assert (model.cast_status == CastStatus.CONNECTING);
    assert (model.cast_remote_label == "");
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
    assert (model.current_station == model.config.stations.get (0));
}

void test_cast_detected_adopts_when_not_casting_yet () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    // Last output was local playback, but nothing is playing at startup.
    model.config.cast_mode = false;
    model.playback_target = PlaybackTarget.LOCAL;
    model.playing = false;
    var msg = new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "Live Station", "");
    updateModel (msg, model, commands);
    assert (commands.adopt_cast_calls == 1);
    assert (commands.last_adopt_url == "https://example.test/live");
    assert (model.config.cast_mode);
    assert (model.playback_target == PlaybackTarget.CAST);
    assert (model.playing);
    assert (model.cast_remote_label == "");
    assert (model.config.stations.length == 1);
}

void test_cast_detected_show_only_while_playing_locally () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.config.cast_mode = false;
    model.playback_target = PlaybackTarget.LOCAL;
    model.playing = true;
    var msg = new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "Live Station", "");
    updateModel (msg, model, commands);
    assert (commands.adopt_cast_calls == 0);
    assert (model.cast_remote_label != "");
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (!model.config.cast_mode);
    // A show-only detection must not add a station to the library.
    assert (model.config.stations.length == 0);
}

void test_cast_adopt_failed_without_restore_clears_playing () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.config.cast_mode = false;
    model.playback_target = PlaybackTarget.LOCAL;
    var detected = new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "Live Station", "");
    updateModel (detected, model, commands);
    updateModel (new CastAdoptFailedMessage ("id-1"), model, commands);
    assert (!model.playing);
    assert (model.playback_stopped);
    assert (model.cast_status == CastStatus.READY);
    assert (!model.cast_attached);
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (!model.config.cast_mode);
    // A detected session must never be re-loaded just because adoption failed.
    assert (commands.cast_calls == 0);
    assert (model.cast_remote_label != "");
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
    assert (model.cast_remote_label != "");
    assert (!model.playing);
}

void test_cast_detected_seeds_stream_title () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    var msg = new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "First Track", "");
    updateModel (msg, model, commands);
    assert (model.stream_title == "First Track");
    assert (model.last_notified_title == "First Track");
}

void test_cast_metadata_updates_title () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.playing = true;
    model.cast_attached = true;
    model.current_station = make_station ("u1");
    updateModel (new CastMetadataMessage ("id-1", "Track A"), model, commands);
    assert (model.stream_title == "Track A");
    assert (model.track_history.length == 1);
    updateModel (new CastMetadataMessage ("id-1", "Track B"), model, commands);
    assert (model.stream_title == "Track B");
    assert (model.track_history.length == 2);
    updateModel (new CastMetadataMessage ("id-2", "Track C"), model, commands);
    assert (model.stream_title == "Track B");
}

void test_cast_metadata_empty_keeps_title () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.playing = true;
    model.cast_attached = true;
    model.current_station = make_station ("u1");
    updateModel (new CastMetadataMessage ("id-1", "Track A"), model, commands);
    // A MEDIA_STATUS without media.metadata carries no title: it must not
    // erase the one that is already shown.
    updateModel (new CastMetadataMessage ("id-1", ""), model, commands);
    assert (model.stream_title == "Track A");
    assert (model.track_history.length == 1);
}

void test_cast_started_starts_track_metadata () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.current_stream_url = "https://example.test/live";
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
    model.current_stream_url = "https://example.test/live";
    updateModel (new CastStartedMessage ("id-1"), model, commands);
    assert (commands.start_cast_metadata_calls == 0);
}

void test_cast_adopted_starts_track_metadata () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.current_stream_url = "https://example.test/live";
    updateModel (new CastAdoptedMessage ("id-1", "PLAYING"), model, commands);
    assert (commands.start_cast_metadata_calls == 1);
}

void test_cast_paused_stops_track_metadata () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.playing = true;
    model.cast_attached = true;
    model.current_stream_url = "https://example.test/live";
    updateModel (new CastPausedMessage ("id-1"), model, commands);
    assert (commands.stop_cast_metadata_calls == 1);
}

void test_cast_lost_stops_track_metadata () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.playing = true;
    model.current_stream_url = "https://example.test/live";
    updateModel (new CastLostMessage ("id-1", "lost"), model, commands);
    assert (commands.stop_cast_metadata_calls == 1);
}

void test_cast_metadata_ignored_when_titles_disabled () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.config.cast_track_titles = false;
    model.playing = true;
    model.cast_attached = true;
    model.current_station = make_station ("u1");
    updateModel (new CastMetadataMessage ("id-1", "Track A"), model, commands);
    assert (model.stream_title == "");
}

void test_set_cast_track_titles_disabled_stops_metadata () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.playing = true;
    model.cast_attached = true;
    model.current_stream_url = "https://example.test/live";
    model.stream_title = "Song";
    model.last_notified_title = "Song";
    updateModel (new SetCastTrackTitlesMessage (false), model, commands);
    assert (!model.config.cast_track_titles);
    assert (commands.save_calls == 1);
    assert (commands.stop_cast_metadata_calls == 1);
    assert (model.stream_title == "");
    assert (model.last_notified_title == "");
}

void test_set_cast_track_titles_enabled_starts_metadata () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.config.cast_track_titles = false;
    model.playing = true;
    model.cast_attached = true;
    model.current_stream_url = "https://example.test/live";
    updateModel (new SetCastTrackTitlesMessage (true), model, commands);
    assert (model.config.cast_track_titles);
    assert (commands.start_cast_metadata_calls == 1);
}

void test_set_cast_track_titles_interval_applies () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.playing = true;
    model.cast_attached = true;
    model.current_stream_url = "https://example.test/live";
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
    assert (model.cast_remote_label != "");
    assert (!model.playing);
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
    assert (model.cast_resume_pending);
}

void test_cast_adopted_marks_playing () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_device_id = "id-1";
    model.playback_target = PlaybackTarget.CAST;
    updateModel (new CastAdoptedMessage ("id-1", "PLAYING"), model, commands);
    assert (model.cast_status == CastStatus.PLAYING);
    assert (model.playing);
    assert (model.cast_attached);
    assert (commands.inhibit_sleep_calls == 1);
}

void test_cast_adopted_marks_paused () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_device_id = "id-1";
    model.playback_target = PlaybackTarget.CAST;
    updateModel (new CastAdoptedMessage ("id-1", "PAUSED"), model, commands);
    assert (model.cast_status == CastStatus.PAUSED);
    assert (!model.playing);
    assert (model.cast_attached);
}

void test_cast_toggle_pauses_attached () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_attached = true;
    model.cast_status = CastStatus.PLAYING;
    model.current_stream_url = "https://example.test/s1";
    model.playing = true;
    updateModel (new TogglePlayMessage (), model, commands);
    assert (commands.pause_cast_calls == 1);
    assert (commands.stop_cast_calls == 0);
    // The model waits for the device to confirm the pause.
    assert (model.cast_status == CastStatus.PLAYING);
    assert (model.playing);
    updateModel (new CastPausedMessage ("id-1"), model, commands);
    assert (model.cast_status == CastStatus.PAUSED);
    assert (!model.playing);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_toggle_stop_not_attached_returns_local () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_attached = false;
    model.current_stream_url = "https://example.test/s1";
    model.playing = true;
    updateModel (new TogglePlayMessage (), model, commands);
    assert (commands.stop_cast_calls == 1);
    assert (commands.pause_cast_calls == 0);
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (!model.config.cast_mode);
    assert (commands.save_calls >= 1);
}

void test_cast_toggle_resumes_attached () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_attached = true;
    model.cast_device_volume = 0.5;
    model.current_stream_url = "https://example.test/s1";
    model.playing = false;
    updateModel (new TogglePlayMessage (), model, commands);
    assert (commands.resume_cast_calls == 1);
    assert (commands.cast_calls == 0);
    assert (model.playing);
    assert (model.cast_status == CastStatus.CONNECTING);
    assert (model.cast_device_volume == -1.0);
}

void test_cast_lost_clears_attached () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_attached = true;
    updateModel (new CastLostMessage ("id-1", "lost"), model, commands);
    assert (!model.cast_attached);
    assert (!model.playing);
}

void test_cast_adopt_failed_does_not_restart_stream () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.config.resume_playback = true;
    model.config.add_station (make_station ("s1"));
    model.config.last_station_id = "s1";
    model.stream_title = "Remote track";
    updateModel (new CastAdoptFailedMessage ("id-1"), model, commands);
    // Re-loading the last station would restart the stream that is still
    // playing on the device; keep it show-only instead.
    assert (commands.cast_calls == 0);
    assert (model.cast_status == CastStatus.READY);
    assert (!model.playing);
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (!model.config.cast_mode);
    assert (model.stream_title == "");
    assert (commands.stop_cast_metadata_calls == 1);
}

void test_cast_paused_first_status_attaches () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_attached = false;
    updateModel (new CastPausedMessage ("id-1"), model, commands);
    assert (model.cast_status == CastStatus.PAUSED);
    assert (model.cast_attached);
    assert (!model.playing);
    // The device owns its level: attaching never overwrites it with ours.
    assert (commands.set_cast_volume_calls == 0);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_started_keeps_receiver_volume () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.CONNECTING;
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
    model.cast_status = CastStatus.CONNECTING;
    model.cast_reconnecting = true;
    model.config.cast_track_titles = true;
    model.current_stream_url = "https://example.test/live";
    updateModel (new CastAdoptedMessage ("id-1", "PLAYING"), model, commands);
    assert (!model.cast_reconnecting);
    assert (model.cast_attached);
    // The reader is restarted: a re-attach stopped it.
    assert (commands.stop_cast_metadata_calls == 1);
    assert (commands.start_cast_metadata_calls == 1);
}

void test_cast_to_selected_clears_reconnecting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.cast_reconnecting = true;
    model.current_stream_url = "https://example.test/live";
    updateModel (new CastToSelectedMessage (), model, commands);
    assert (!model.cast_reconnecting);
    assert (model.cast_status == CastStatus.CONNECTING);
    assert (commands.cast_calls == 1);
}

void test_cast_volume_adopted_while_detached () {
    // The receiver owns the level even when the sender is detached: its
    // RECEIVER_STATUS volume is adopted without a live attachment.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = false;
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
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = true;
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
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = true;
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
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = true;
    model.cast_device_volume = 0.45;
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
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = true;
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
    model.playback_target = PlaybackTarget.LOCAL;
    model.cast_status = CastStatus.IDLE;
    model.config.volume = 0.3;
    updateModel (new CastVolumeMessage ("id-1", 0.9), model, commands);
    assert (model.config.volume == 0.3);
}

void test_play_station_clears_reconnecting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = true;
    model.cast_device_volume = 0.5;
    model.cast_reconnecting = true;
    updateModel (new PlayStationMessage (make_station ("s1")), model, commands);
    assert (!model.cast_reconnecting);
    assert (model.cast_status == CastStatus.CONNECTING);
    assert (model.cast_device_volume == -1.0);
    assert (commands.cast_calls == 1);
}

void test_toggle_play_restarts_cast_when_not_reconnecting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = false;
    model.playing = false;
    model.cast_reconnecting = false;
    model.cast_device_volume = 0.5;
    model.current_stream_url = "https://example.test/live";
    updateModel (new TogglePlayMessage (), model, commands);
    assert (!model.cast_reconnecting);
    assert (model.cast_status == CastStatus.CONNECTING);
    assert (model.cast_device_volume == -1.0);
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
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = false;
    model.cast_reconnecting = true;
    updateModel (message, model, commands);
    assert (model.cast_reconnecting);
    assert (!model.cast_attached);
    assert (model.cast_status == CastStatus.PLAYING);
}

void assert_reconnecting_cleared (Gradio.Message message) {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = true;
    model.cast_reconnecting = true;
    updateModel (message, model, commands);
    assert (!model.cast_reconnecting);
}

void test_toggle_play_ignored_while_reconnecting () {
    // The socket is gone, so neither PAUSE nor STOP can reach the device:
    // tearing the cast down would orphan a session that is still playing.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = false;
    model.cast_reconnecting = true;
    model.playing = true;
    updateModel (new TogglePlayMessage (), model, commands);
    assert (model.cast_reconnecting);
    assert (model.playback_target == PlaybackTarget.CAST);
    assert (model.cast_status == CastStatus.PLAYING);
    assert (model.playing);
    assert (commands.stop_cast_calls == 0);
    assert (commands.pause_cast_calls == 0);
}

void test_cast_commands_ignored_while_reconnecting () {
    // Stop, Play on this computer and Stop casting must not tear down a cast
    // they cannot reach: the receiver would keep playing.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = false;
    model.cast_reconnecting = true;
    model.playing = true;
    model.current_stream_url = "https://example.test/live";
    updateModel (new StopPlaybackMessage (), model, commands);
    updateModel (new PlayLocalMessage (), model, commands);
    updateModel (new StopCastMessage (), model, commands);
    assert (model.cast_reconnecting);
    assert (model.playback_target == PlaybackTarget.CAST);
    assert (model.playing);
    assert (commands.stop_cast_calls == 0);
    assert (commands.play_calls == 0);
    assert (commands.stop_calls == 0);
}

void test_cast_commands_work_after_reconnect () {
    // Once the re-attach resolves the same commands must work again.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.CONNECTING;
    model.cast_attached = false;
    model.cast_reconnecting = true;
    model.playing = true;
    model.current_stream_url = "https://example.test/live";
    updateModel (new CastAdoptedMessage ("id-1", "PLAYING"), model, commands);
    assert (!model.cast_reconnecting);
    updateModel (new StopCastMessage (), model, commands);
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (commands.stop_cast_calls == 1);
}

void test_cast_reconnect_adopts_while_connecting () {
    // The re-attach must resolve even when the status still reads CONNECTING,
    // otherwise the flag wedges the UI on "Reconnecting…".
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.CONNECTING;
    model.playing = true;
    model.cast_reconnecting = true;
    updateModel (new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "", "Default Media Receiver"),
        model, commands);
    assert (commands.adopt_cast_calls == 1);
    assert (model.cast_status == CastStatus.CONNECTING);
}

void test_cast_sender_lost_ignored_for_other_device () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = true;
    updateModel (new CastSenderLostMessage ("id-2", 0), model, commands);
    assert (commands.sync_cast_calls == 0);
    assert (!model.cast_reconnecting);
}

void test_cast_volume_ignored_for_other_device () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = true;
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
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = true;
    model.playing = true;
    model.cast_device_volume = 0.5;
    var cmd = updateModel (new CastSenderLostMessage ("id-1", 0), model, commands);
    assert (cmd != null);
    assert (commands.sync_cast_calls == 1);
    // The old poller must not keep publishing titles for the previous stream.
    assert (commands.stop_cast_metadata_calls == 1);
    assert (model.cast_status == CastStatus.PLAYING);
    assert (!model.cast_attached);
    assert (model.cast_reconnecting);
    assert (model.cast_device_volume == -1.0);
    assert (model.playing);
    assert (model.player_status == _("Reconnecting…"));
}

void test_cast_sender_lost_ignored_while_local () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.playback_target = PlaybackTarget.LOCAL;
    model.cast_status = CastStatus.IDLE;
    updateModel (new CastSenderLostMessage ("id-1", 0), model, commands);
    assert (commands.sync_cast_calls == 0);
    assert (!model.cast_reconnecting);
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
        model.cast_attached = true;
        model.cast_status = CastStatus.PLAYING;
        updateModel (new CastSenderLostMessage ("id-1", now + i), model,
            commands);
    }
    assert (commands.sync_cast_calls == 3);
    assert (model.cast_reconnecting);
    model.cast_attached = true;
    model.cast_status = CastStatus.PLAYING;
    updateModel (new CastSenderLostMessage ("id-1", now + 3), model, commands);
    // Past the cap the cast is reported lost, so the controls work again.
    assert (commands.sync_cast_calls == 3);
    assert (!model.cast_reconnecting);
    assert (model.cast_status == CastStatus.LOST);
    assert (model.player_status == _("Device disconnected"));
}

void test_cast_sender_lost_quiet_period_resets_streak () {
    // Drops far apart are separate incidents, not a flapping loop: a cast that
    // survives for a while must not accumulate its way to a reported loss.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    int64 now = 1000000000;
    for (int i = 0; i < 3; i++) {
        model.cast_attached = true;
        model.cast_status = CastStatus.PLAYING;
        updateModel (new CastSenderLostMessage ("id-1", now + i), model,
            commands);
    }
    model.cast_reconnect_last_us = now - 300 * 1000000L;
    model.cast_attached = true;
    model.cast_status = CastStatus.PLAYING;
    updateModel (new CastSenderLostMessage ("id-1", now + 3), model, commands);
    assert (commands.sync_cast_calls == 4);
    assert (model.cast_reconnecting);
    assert (model.cast_status == CastStatus.PLAYING);
}

void test_cast_volume_not_sent_while_reconnecting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = false;
    model.cast_reconnecting = true;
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
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = true;
    model.cast_reconnecting = true;
    updateModel (new PlayLocalMessage (), model, commands);
    assert (model.cast_reconnecting);
    assert (model.cast_attached);
    assert (model.playback_target == PlaybackTarget.CAST);
}

void test_cast_reconnect_without_session_reports_lost () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.playing = true;
    model.cast_reconnecting = true;
    updateModel (new CastSessionDetectedMessage ("id-1", "", "", "", ""),
        model, commands);
    assert (!model.cast_reconnecting);
    assert (model.cast_status == CastStatus.LOST);
    assert (!model.playing);
    assert (model.player_status == _("Device disconnected"));
}

void test_cast_reconnect_adopt_failure_reports_lost () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.playing = true;
    model.cast_reconnecting = true;
    updateModel (new CastAdoptFailedMessage ("id-1"), model, commands);
    assert (!model.cast_reconnecting);
    assert (model.cast_status == CastStatus.LOST);
    assert (model.playback_target == PlaybackTarget.CAST);
}

void test_cast_reconnect_reattaches_live_session () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.playing = true;
    model.cast_reconnecting = true;
    updateModel (new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "Live", "Default Media Receiver"),
        model, commands);
    assert (commands.adopt_cast_calls == 1);
    assert (commands.last_adopt_url == "https://example.test/live");
    assert (model.playback_target == PlaybackTarget.CAST);
}

void test_cast_reconnect_keeps_reconnecting_status () {
    // Between the probe resolving and the adoption completing the socket is
    // still down: the player must keep telling the user it is reconnecting.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.current_stream_url = "https://example.test/live";
    model.playing = true;
    model.cast_reconnecting = true;
    model.player_status = _("Reconnecting…");
    updateModel (new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "", "Default Media Receiver"),
        model, commands);
    assert (commands.adopt_cast_calls == 1);
    assert (model.player_status == _("Reconnecting…"));
}

void test_cast_reattach_keeps_title_when_probe_has_none () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.current_stream_url = "https://example.test/live";
    model.stream_title = "Creed - One Last Breath";
    model.last_notified_title = "Creed - One Last Breath";
    model.playing = true;
    model.cast_reconnecting = true;
    updateModel (new CastSessionDetectedMessage ("id-1",
        "https://example.test/live", "PLAYING", "", "Default Media Receiver"),
        model, commands);
    // The receiver exposes no metadata, so the probe's title is empty: the ICY
    // title already shown must survive the re-attach.
    assert (model.stream_title == "Creed - One Last Breath");
    assert (model.last_notified_title == "Creed - One Last Breath");
}

void test_cast_adopt_clears_title_for_another_stream () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.current_stream_url = "https://example.test/live";
    model.stream_title = "Old title";
    model.playing = true;
    model.cast_reconnecting = true;
    updateModel (new CastSessionDetectedMessage ("id-1",
        "https://example.test/other", "PLAYING", "", "Default Media Receiver"),
        model, commands);
    assert (model.stream_title == "");
    assert (model.last_notified_title == "");
}

void test_local_metadata_ignored_while_casting () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.playing = true;
    model.stream_title = "Cast title";
    updateModel (new PlayerMetadataChangedMessage ("Local title", 192),
        model, commands);
    assert (model.stream_title == "Cast title");
}

void test_cast_adopt_restarts_metadata_without_title () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.current_stream_url = "https://example.test/live";
    model.stream_title = "";
    updateModel (new CastAdoptedMessage ("id-1", "PLAYING"), model, commands);
    assert (commands.stop_cast_metadata_calls == 1);
    assert (commands.start_cast_metadata_calls == 1);
}

void test_cast_adopt_keeps_metadata_with_title () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.current_stream_url = "https://example.test/live";
    model.stream_title = "Creed - One Last Breath";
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
    model.current_stream_url = "https://example.test/live";
    model.stream_title = "Creed - One Last Breath";
    model.cast_reconnecting = true;
    updateModel (new CastAdoptedMessage ("id-1", "PLAYING"), model, commands);
    assert (commands.stop_cast_metadata_calls == 1);
    assert (commands.start_cast_metadata_calls == 1);
}

void test_select_cast_device_after_loss_keeps_lost () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.LOST;
    model.cast_error = "Device disconnected";
    updateModel (new SelectCastDeviceMessage ("id-1", "Kitchen", "127.0.0.1",
        8009), model, commands);
    assert (model.cast_status == CastStatus.LOST);
    assert (model.cast_error == "Device disconnected");
}

void test_play_station_clears_remote_label () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    model.cast_remote_label = "Kitchen is casting";
    model.cast_pending_label = "Kitchen is casting";
    model.playback_target = PlaybackTarget.LOCAL;
    updateModel (new PlayStationMessage (make_station ("s1")), model, commands);
    assert (model.cast_remote_label == "");
    assert (model.cast_pending_label == "");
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
    model.current_station = station;
    model.current_stream_url = "https://example.test/s1";
    model.playing = true;
    model.cast_retry_on_discovery = true;
    model.cast_resume_pending = true;
    updateModel (new PlayLocalMessage (), model, commands);
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (!model.cast_retry_on_discovery);
    assert (!model.cast_resume_pending);
    updateModel (new CastDevicesDiscoveredMessage (
        new CastDevice[] { make_cast_device ("id-1", "Kitchen") }), model,
        commands);
    assert (commands.cast_calls == 0);
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (model.playing);
}

void test_cast_remove_current_station_ignored_while_reconnecting () {
    // The receiver cannot be told to stop, so removing the casted station would
    // leave it playing a station the app no longer has.
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    var station = make_station ("s1");
    model.config.add_station (station);
    model.current_station = station;
    model.playing = true;
    model.cast_retry_on_discovery = true;
    model.cast_resume_pending = true;
    model.cast_attached = true;
    model.cast_reconnecting = true;
    updateModel (new RemoveStationMessage ("s1"), model, commands);
    assert (model.current_station == station);
    assert (model.config.stations.length == 1);
    assert (model.playback_target == PlaybackTarget.CAST);
    assert (model.cast_reconnecting);
    assert (model.cast_retry_on_discovery);
    assert (model.cast_resume_pending);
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
    model.current_station = station;
    model.playing = true;
    model.cast_retry_on_discovery = true;
    model.cast_resume_pending = true;
    model.cast_attached = true;
    updateModel (new RemoveStationMessage ("s1"), model, commands);
    assert (model.current_station == null);
    assert (model.playback_target == PlaybackTarget.LOCAL);
    assert (!model.cast_retry_on_discovery);
    assert (!model.cast_resume_pending);
    assert (!model.cast_attached);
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
    model.current_station = casted;
    model.cast_reconnecting = true;
    updateModel (new RemoveStationMessage ("s2"), model, commands);
    assert (model.current_station == casted);
    assert (model.config.stations.length == 1);
    assert (model.cast_reconnecting);
}

void test_cast_detected_while_connecting_is_ignored () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    var station = make_station ("s1");
    model.config.add_station (station);
    model.current_station = station;
    model.current_stream_url = "https://example.test/s1";
    model.cast_status = CastStatus.CONNECTING;
    model.playing = true;
    updateModel (new CastSessionDetectedMessage ("id-1",
        "https://example.test/other", "PLAYING", "Other", "Default"), model,
        commands);
    assert (commands.adopt_cast_calls == 0);
    assert (model.current_station == station);
    assert (model.current_stream_url == "https://example.test/s1");
}

void test_cast_discover_ignored_while_playing () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.PLAYING;
    model.cast_attached = true;
    model.playing = true;
    updateModel (new DiscoverCastDevicesMessage (), model, commands);
    assert (commands.discover_cast_calls == 0);
    assert (model.cast_status == CastStatus.PLAYING);
    updateModel (new CastDiscoveryFailedMessage ("boom"), model, commands);
    assert (model.cast_status == CastStatus.PLAYING);
    assert (model.cast_error == "");
    updateModel (new SelectCastDeviceMessage ("id-2", "Bedroom",
        "127.0.0.2", 8009), model, commands);
    assert (model.cast_device_id == "id-1");
}

void test_cast_adopt_failed_releases_sleep () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.playing = true;
    model.cast_status = CastStatus.CONNECTING;
    updateModel (new CastAdoptFailedMessage ("id-1"), model, commands);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_discovery_failed_releases_retry_sleep () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    model.cast_status = CastStatus.DISCOVERING;
    model.cast_retry_on_discovery = true;
    updateModel (new CastDiscoveryFailedMessage ("no devices"), model, commands);
    assert (commands.release_sleep_calls == 1);
}

void test_cast_adopted_paused_releases_sleep () {
    var model = make_model ();
    var commands = new CastRecordingCommands ();
    prepare_cast_model (model);
    updateModel (new CastAdoptedMessage ("id-1", "PAUSED"), model, commands);
    assert (!model.playing);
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
