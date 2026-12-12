// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Sergii Fesenko

using Gradio;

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
    assert (model.library.order.get (0).id == "b");
    assert (model.library.order.get (1).id == "c");
    assert (model.library.order.get (2).id == "a");

    // Unrelated messages reuse the cached order.
    updateModel (new SetVolumeMessage (0.5), model, commands);
    assert (model.library.order.get (0).id == "b");

    updateModel (new SetLibrarySortMessage (LibrarySortMode.NAME, false), model, commands);
    assert (model.library.order.get (0).id == "a");
    assert (model.library.order.get (1).id == "b");
    assert (model.library.order.get (2).id == "c");

    updateModel (new SetLibrarySortMessage (LibrarySortMode.NAME, true), model, commands);
    assert (model.library.order.get (0).id == "c");

    updateModel (new SetLibrarySortMessage (LibrarySortMode.CUSTOM, false), model, commands);
    updateModel (new MoveStationMessage ("a", "c", false), model, commands);
    assert (model.library.order.get (0).id == "b");
    assert (model.library.order.get (1).id == "a");
    assert (model.library.order.get (2).id == "c");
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

    assert (model.library.order.get (0).name == "Alpha");
}

void test_vote_starts_command () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.add_station (make_station ("u1"));

    var cmd = updateModel (new VoteStationMessage ("u1"), model, commands);
    assert (cmd != null);
    assert (commands.vote_calls == 1);
    assert (commands.last_vote_id == "u1");
    assert (model.library.votes_pending.contains ("u1"));
    assert (!model.library.voted_ids.contains ("u1"));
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
    model.library.voted_ids.set ("u1", true);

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
    model.library.votes_pending.set ("u1", true);

    var updated = make_station ("u1");
    updated.votes = 4;
    var cmd = updateModel (new VoteSucceededMessage ("u1", updated), model, commands);

    assert (cmd == null);
    assert (model.library.voted_ids.contains ("u1"));
    assert (!model.library.votes_pending.contains ("u1"));
    assert (station.votes == 4);
    assert (model.status_message == "Thanks for voting");
}

void test_vote_success_without_station_increments_count () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    station.votes = 3;
    model.config.add_station (station);
    model.library.votes_pending.set ("u1", true);

    updateModel (new VoteSucceededMessage ("u1", null), model, commands);
    assert (station.votes == 4);
}

void test_vote_failure_reports_and_clears_pending () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.add_station (make_station ("u1"));
    model.library.votes_pending.set ("u1", true);

    updateModel (new VoteFailedMessage ("u1", "try later"), model, commands);
    assert (!model.library.votes_pending.contains ("u1"));
    assert (!model.library.voted_ids.contains ("u1"));
    assert (model.status_message == "try later");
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

void test_export_failure_reports_status () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new ExportFailedMessage ("disk full"), model, commands);
    assert (model.status_message == "disk full");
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

void test_request_favicons_loads_library_and_results () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var library = make_station ("lib");
    var found = make_station ("found");
    model.config.add_station (library);
    model.search.results.add (found);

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

    assert (model.library.favicon_for (station) == "/cache/u1.png");
}

void test_favicon_loaded_rejects_stale_url () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);

    updateModel (new FaviconLoadedMessage ("u1", "https://old.test/u1", "/cache/u1.png"), model, commands);

    assert (model.library.favicons.size () == 0);
    assert (model.library.favicon_for (station) == null);
}

void test_favicon_loaded_stores_for_discover_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("d1");
    model.discover.popular.add (station);

    updateModel (new FaviconLoadedMessage ("d1", station.favicon, "/cache/d1.png"), model, commands);

    assert (model.library.favicon_for (station) == "/cache/d1.png");
}

void test_favicon_loaded_ignores_unknown_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    updateModel (new FaviconLoadedMessage ("missing", "https://example.test/x", "/cache/x.png"),
        model, commands);

    assert (model.library.favicons.size () == 0);
}

void test_favicon_failure_uses_fallback () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);

    updateModel (new FaviconLoadedMessage ("u1", station.favicon, ""), model, commands);

    assert (model.library.favicon_for (station) == null);
}

void test_favicon_loaded_ignores_station_without_favicon () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    station.favicon = "";
    model.config.add_station (station);

    updateModel (new FaviconLoadedMessage ("u1", "https://example.test/x.png", "/cache/x.png"),
        model, commands);

    assert (model.library.favicons.size () == 0);
    assert (model.library.favicon_for (station) == null);
}

void test_favicon_stale_source_is_not_rendered () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);

    updateModel (new FaviconLoadedMessage ("u1", station.favicon, "/cache/u1.png"), model, commands);
    station.favicon = "https://example.test/changed.png";

    assert (model.library.favicon_for (station) == null);
}

void test_clear_favicon_cache () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);
    model.library.favicons.set ("u1", "/cache/u1.png");
    model.library.favicon_sources.set ("u1", station.favicon);

    updateModel (new ClearFaviconCacheMessage (), model, commands);

    assert (model.library.favicons.size () == 0);
    assert (model.library.favicon_sources.size () == 0);
    assert (commands.clear_favicon_calls == 1);
    assert (commands.favicon_calls == 1);
    assert (model.status_message == "Favicon cache cleared");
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
    model.search.results.add (station);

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
    assert (model.library.votes_pending.size () == 0);
}

void register_library_tests () {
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
    Test.add_func ("/update/import_starts_command", test_import_stations_starts_command);
    Test.add_func ("/update/import_success", test_import_success_merges_and_saves);
    Test.add_func ("/update/import_failure", test_import_failure_reports_status);
    Test.add_func ("/update/export_starts_command", test_export_starts_command);
    Test.add_func ("/update/export_success", test_export_success_reports_status);
    Test.add_func ("/update/export_failure", test_export_failure_reports_status);
    Test.add_func ("/update/remove_clears_last_station", test_remove_current_station_clears_last_station);
    Test.add_func ("/update/export_playlist", test_export_playlist_starts_command);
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
}
