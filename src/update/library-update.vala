// SPDX-License-Identifier: GPL-3.0-or-later

using Gradio;

private Elmish.Cmd<Gradio.Message>? update_import_stations (Gradio.Message msg, Gradio.AppModel model, Gradio.LibraryCommands commands) {
    var import = msg as ImportStationsMessage;
    if (import == null || import.path == "")
        return null;
    return commands.import_stations (import.path);
}

private Elmish.Cmd<Gradio.Message>? update_stations_imported (Gradio.Message msg, Gradio.AppModel model, Gradio.LibraryCommands commands) {
    var imported = msg as StationsImportedMessage;
    if (imported == null)
        return null;
    var summary = model.config.import_stations (imported.stations);
    if (summary.imported == 1)
        model.status_message = _("Imported 1 station, skipped %d").printf (summary.skipped);
    else
        model.status_message = _("Imported %d stations, skipped %d").printf (
            summary.imported, summary.skipped);
    if (summary.imported == 0)
        return null;
    model.library.invalidate ();
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_import_failed (Gradio.Message msg, Gradio.AppModel model) {
    var import_error = msg as ImportFailedMessage;
    if (import_error == null)
        return null;
    model.status_message = import_error.message;
    return null;
}

private Elmish.Cmd<Gradio.Message>? update_export_stations (Gradio.Message msg, Gradio.AppModel model, Gradio.LibraryCommands commands) {
    var export = msg as ExportStationsMessage;
    if (export == null || export.path == "")
        return null;
    var copy = new GLib.GenericArray<RadioStation> ();
    for (uint i = 0; i < model.config.stations.length; i++)
        copy.add (model.config.stations.get (i));
    return commands.export_stations (copy, export.path);
}

private Elmish.Cmd<Gradio.Message>? update_export_succeeded (Gradio.Message msg, Gradio.AppModel model) {
    var exported = msg as ExportSucceededMessage;
    if (exported == null)
        return null;
    model.status_message = _("Exported %d stations").printf (exported.count);
    return null;
}

private Elmish.Cmd<Gradio.Message>? update_export_failed (Gradio.Message msg, Gradio.AppModel model) {
    var export_error = msg as ExportFailedMessage;
    if (export_error == null)
        return null;
    model.status_message = export_error.message;
    return null;
}

private Elmish.Cmd<Gradio.Message>? update_export_playlist (Gradio.Message msg, Gradio.AppModel model, Gradio.LibraryCommands commands) {
    var playlist = msg as ExportPlaylistMessage;
    if (playlist == null || playlist.path == "")
        return null;
    var playlist_copy = new GLib.GenericArray<RadioStation> ();
    for (uint i = 0; i < model.config.stations.length; i++)
        playlist_copy.add (model.config.stations.get (i));
    return commands.export_playlist (playlist_copy, playlist.path);
}

private Elmish.Cmd<Gradio.Message>? update_add_station (Gradio.Message msg, Gradio.AppModel model, Gradio.LibraryCommands commands) {
    var add = msg as AddStationMessage;
    if (add == null)
        return null;
    if (model.config.find_station_by_url (add.station.url) != null ||
            model.config.find_station_by_url (add.station.original_url) != null) {
        model.status_message = _("Already in library");
        return null;
    }
    if (model.config.add_station (add.station)) {
        model.library.invalidate ();
        model.status_message = _("Added %s").printf (add.station.name);
        return commands.save_config ();
    }
    model.status_message = _("Already in library");
    return null;
}

private Elmish.Cmd<Gradio.Message>? update_add_local_station (Gradio.Message msg, Gradio.AppModel model, Gradio.LibraryCommands commands) {
    var add_local = msg as AddLocalStationMessage;
    if (add_local == null)
        return null;
    string? validation = StationValidation.validate (add_local.station.name,
        add_local.station.url, add_local.station.homepage, model.config);
    if (validation != null) {
        model.status_message = validation;
        return null;
    }
    var local = add_local.station.copy ();
    local.id = RadioStation.new_local_id ();
    local.is_local = true;
    local.orphaned = false;
    local.name = local.name.strip ();
    local.url = local.url.strip ();
    local.original_url = local.original_url.strip ();
    local.homepage = local.homepage.strip ();
    local.country = local.country.strip ();
    local.state = local.state.strip ();
    local.language = local.language.strip ();
    local.tags = local.tags.strip ();
    local.codec = local.codec.strip ();
    if (local.original_url == "")
        local.original_url = local.url;
    model.config.add_station (local);
    model.library.invalidate ();
    model.status_message = _("Added %s").printf (local.name);
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_update_local_station (Gradio.Message msg, Gradio.AppModel model, Gradio.LibraryCommands commands) {
    var update_local = msg as UpdateLocalStationMessage;
    if (update_local == null)
        return null;
    var existing = model.config.find_station (update_local.station.id);
    if (existing == null || !existing.is_local) {
        model.status_message = _("Only local stations can be edited");
        return null;
    }
    string? update_validation = StationValidation.validate (update_local.station.name,
        update_local.station.url, update_local.station.homepage, model.config,
        existing.id);
    if (update_validation != null) {
        model.status_message = update_validation;
        return null;
    }
    existing.name = update_local.station.name.strip ();
    string new_url = update_local.station.url.strip ();
    // For a local station the URL is the address the user typed, so
    // original_url always mirrors it. Keeping a stale one would make
    // find_station_by_url match an address the station no longer uses.
    existing.original_url = new_url;
    existing.url = new_url;
    existing.homepage = update_local.station.homepage.strip ();
    existing.state = update_local.station.state.strip ();
    existing.language = update_local.station.language.strip ();
    existing.country = update_local.station.country.strip ();
    existing.tags = update_local.station.tags.strip ();
    if (update_local.station.codec.strip () != "")
        existing.codec = update_local.station.codec.strip ();
    if (update_local.station.bitrate > 0)
        existing.bitrate = update_local.station.bitrate;
    model.library.invalidate ();
    model.status_message = _("Saved %s").printf (existing.name);
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_open_station_editor (Gradio.Message msg, Gradio.AppModel model) {
    var open = msg as OpenStationEditorMessage;
    if (open == null)
        return null;
    // The modal cannot switch stations in place. Ignore a second Open so the
    // model keeps pointing at the station the visible dialog is editing.
    if (model.editor_open)
        return null;
    // Only stations that live in the config can be saved back to it. Resolve
    // by id: the message may carry a stale copy, and the dialog must edit the
    // object update_update_local_station will persist.
    RadioStation? station = null;
    if (open.station != null) {
        station = model.config.find_station (open.station.id);
        if (station == null || !station.is_local)
            return null;
    }
    model.editor_open = true;
    model.editor_station = station;
    return null;
}

private Elmish.Cmd<Gradio.Message>? update_close_station_editor (Gradio.Message msg, Gradio.AppModel model) {
    model.editor_open = false;
    model.editor_station = null;
    return null;
}

private Elmish.Cmd<Gradio.Message>? update_remove_station (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var remove = msg as RemoveStationMessage;
    if (remove == null)
        return null;
    bool was_current = model.player.station != null &&
        model.player.station.id == remove.station_id;
    // Removing the casted station stops the cast, and a dropped socket cannot
    // deliver that: the receiver would keep playing a station the app dropped.
    if (was_current && model.cast.reconnecting) {
        model.status_message = _("Waiting for the cast to reconnect");
        return null;
    }
    if (!model.config.remove_station (remove.station_id)) {
        model.status_message = _("Station not found");
        return null;
    }
    model.library.invalidate ();

    if (model.details_station != null && model.details_station.id == remove.station_id) {
        model.details_station = null;
        model.details_visible = false;
    }
    // Editing an object that no longer exists cannot succeed; close the modal
    // through the same model path a dialog close uses.
    if (model.editor_station != null && model.editor_station.id == remove.station_id) {
        model.editor_open = false;
        model.editor_station = null;
    }
    if (model.config.last_station_id == remove.station_id)
        model.config.last_station_id = "";

    if (was_current) {
        model.player.station = null;
        model.player.stream_url = "";
        model.player.playing = false;
        model.player.stream_title = "";
        model.player.stream_bitrate = 0;
        model.details_station = null;
        model.details_visible = false;
        model.player.playback_stopped = true;
        model.status_message = _("Station removed");
        if (model.player.target == PlaybackTarget.CAST &&
                model.cast.device_id != null && model.cast.device_id != "") {
            model.player.target = PlaybackTarget.LOCAL;
            model.cast.status = CastStatus.STOPPED;
            model.cast.attached = false;
            model.config.cast_mode = false;
            model.cast.resume_pending = false;
            model.cast.retry_on_discovery = false;
            model.cast.remote_label = "";
            model.cast.pending_label = "";
            return Commands.chain (commands.stop_cast (model.cast.device_id,
                model.cast.effective_host (), model.cast.effective_port ()),
                Commands.chain (commands.release_sleep (), commands.save_config ()));
        }
        return Commands.chain (commands.stop (),
            Commands.chain (commands.release_sleep (), commands.save_config ()));
    }

    model.status_message = _("Station removed");
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_move_station (Gradio.Message msg, Gradio.AppModel model, Gradio.LibraryCommands commands) {
    var move = msg as MoveStationMessage;
    if (move == null)
        return null;
    if (!model.config.move_station (move.station_id, move.target_id, move.after))
        return null;
    model.library.invalidate ();
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_set_library_sort (Gradio.Message msg, Gradio.AppModel model, Gradio.LibraryCommands commands) {
    var library_sort = msg as SetLibrarySortMessage;
    if (library_sort == null)
        return null;
    if (library_sort.mode == model.config.library_sort &&
            library_sort.descending == model.config.library_sort_descending)
        return null;
    model.config.library_sort = library_sort.mode;
    model.config.library_sort_descending = library_sort.descending;
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_refresh_library (Gradio.Message msg, Gradio.AppModel model, Gradio.LibraryCommands commands) {
    var refresh = new GLib.GenericArray<RadioStation> ();
    for (uint i = 0; i < model.config.stations.length; i++) {
        var station = model.config.stations.get (i);
        if (!station.is_local && station.id != "")
            refresh.add (station);
    }
    if (refresh.length == 0)
        return null;
    return commands.refresh_library (refresh);
}

private Elmish.Cmd<Gradio.Message>? update_library_refreshed (Gradio.Message msg, Gradio.AppModel model, Gradio.LibraryCommands commands) {
    var refreshed = msg as LibraryRefreshedMessage;
    if (refreshed == null)
        return null;
    bool changed = false;
    for (uint i = 0; i < refreshed.updated.length; i++) {
        var incoming = refreshed.updated.get (i);
        var existing = model.config.find_station (incoming.id);
        if (existing == null || existing.is_local)
            continue;
        existing.name = incoming.name;
        existing.url = incoming.url;
        existing.original_url = incoming.original_url;
        existing.favicon = incoming.favicon;
        existing.country = incoming.country;
        existing.countrycode = incoming.countrycode;
        existing.state = incoming.state;
        existing.language = incoming.language;
        existing.tags = incoming.tags;
        existing.codec = incoming.codec;
        existing.bitrate = incoming.bitrate;
        existing.homepage = incoming.homepage;
        existing.broken = incoming.broken;
        existing.votes = incoming.votes;
        existing.clickcount = incoming.clickcount;
        existing.orphaned = false;
        changed = true;
    }
    foreach (string missing_id in refreshed.missing_ids) {
        var existing = model.config.find_station (missing_id);
        if (existing != null && !existing.is_local && !existing.orphaned) {
            existing.orphaned = true;
            changed = true;
        }
    }
    if (changed) {
        model.library.invalidate ();
        var save = commands.save_config ();
        if (refreshed.updated.length > 0)
            return Commands.chain (save,
                commands.load_favicons (model.searchable_stations ()));
        return save;
    }
    return null;
}

private Elmish.Cmd<Gradio.Message>? update_request_favicons (Gradio.Message msg, Gradio.AppModel model, Gradio.LibraryCommands commands) {
    return commands.load_favicons (model.searchable_stations ());
}

private Elmish.Cmd<Gradio.Message>? update_favicon_loaded (Gradio.Message msg, Gradio.AppModel model) {
    var loaded = msg as FaviconLoadedMessage;
    if (loaded == null)
        return null;
    var station = model.find_station (loaded.station_id);
    if (station == null || station.favicon != loaded.url)
        return null;
    model.library.favicon_sources.set (loaded.station_id, loaded.url);
    model.library.favicons.set (loaded.station_id, loaded.path);
    return null;
}

private Elmish.Cmd<Gradio.Message>? update_favicon_discovered (Gradio.Message msg, Gradio.AppModel model, Gradio.LibraryCommands commands) {
    var discovered = msg as FaviconDiscoveredMessage;
    if (discovered == null)
        return null;
    var known = model.config.find_station (discovered.station_id);
    if (known == null || known.favicon != "" || !Http.is_valid_url (discovered.url))
        return null;
    known.favicon = discovered.url;
    return commands.save_config ();
}

private Elmish.Cmd<Gradio.Message>? update_clear_favicon_cache (Gradio.Message msg, Gradio.AppModel model, Gradio.LibraryCommands commands) {
    model.library.favicons.remove_all ();
    model.library.favicon_sources.remove_all ();
    model.status_message = _("Favicon cache cleared");
    return Commands.chain (commands.clear_favicon_cache (),
        commands.load_favicons (model.searchable_stations ()));
}

private Elmish.Cmd<Gradio.Message>? update_vote_station (Gradio.Message msg, Gradio.AppModel model, Gradio.LibraryCommands commands) {
    var vote = msg as VoteStationMessage;
    if (vote == null || vote.station_id == "")
        return null;
    if (model.library.voted_ids.contains (vote.station_id) ||
            model.library.votes_pending.contains (vote.station_id))
        return null;
    var votable = model.find_station (vote.station_id);
    if (votable == null) {
        model.status_message = _("Station not found");
        return null;
    }
    if (votable.is_local) {
        model.status_message = _("Local stations cannot be voted for");
        return null;
    }
    model.library.votes_pending.set (vote.station_id, true);
    model.status_message = _("Voting…");
    return commands.vote (vote.station_id);
}

private Elmish.Cmd<Gradio.Message>? update_vote_succeeded (Gradio.Message msg, Gradio.AppModel model) {
    var voted = msg as VoteSucceededMessage;
    if (voted == null)
        return null;
    model.library.votes_pending.remove (voted.station_id);
    model.library.voted_ids.set (voted.station_id, true);
    var voted_station = model.find_station (voted.station_id);
    if (voted_station != null) {
        if (voted.station != null)
            voted_station.votes = voted.station.votes;
        else
            voted_station.votes++;
    }
    model.status_message = _("Thanks for voting");
    return null;
}

private Elmish.Cmd<Gradio.Message>? update_vote_failed (Gradio.Message msg, Gradio.AppModel model) {
    var vote_error = msg as VoteFailedMessage;
    if (vote_error == null)
        return null;
    model.library.votes_pending.remove (vote_error.station_id);
    model.status_message = vote_error.message;
    return null;
}
