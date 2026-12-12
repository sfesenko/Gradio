// SPDX-License-Identifier: GPL-3.0-or-later

using Gradio;

internal Elmish.Cmd<Gradio.Message>? begin_discover (Gradio.AppModel model,
        Gradio.Commands commands) {
    model.discover_generation++;
    model.discover_pending = 2;
    model.discover_loading = true;
    model.discover_error = null;
    model.discover_popular = new GLib.GenericArray<RadioStation> ();
    model.discover_new = new GLib.GenericArray<RadioStation> ();
    return commands.discover (model.discover_generation);
}

internal Elmish.Cmd<Gradio.Message>? update_search_requested (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var requested = msg as SearchRequestedMessage;
    if (requested == null)
        return null;
    string query = requested.query.strip ();
    if (query == "" && model.config.search_filters.is_empty ()) {
        model.search_generation++;
        model.search_query = "";
        model.search_active = false;
        model.search_results = new GLib.GenericArray<RadioStation> ();
        model.search_error = null;
        model.searching = false;
        if (model.discover_popular.length == 0 &&
                model.discover_new.length == 0 &&
                !model.discover_loading)
            return begin_discover (model, commands);
        return null;
    }
    model.search_generation++;
    model.searching = true;
    model.search_error = null;
    model.search_active = true;
    model.search_query = query;
    return commands.search (query, model.search_generation);
}

internal Elmish.Cmd<Gradio.Message>? update_search_results (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var results = msg as SearchResultsMessage;
    if (results == null || results.generation != model.search_generation)
        return null;
    model.search_results = results.stations;
    model.searching = false;
    model.search_error = null;
    return commands.load_favicons (results.stations);
}

internal Elmish.Cmd<Gradio.Message>? update_search_failed (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var failed = msg as SearchFailedMessage;
    if (failed == null || failed.generation != model.search_generation)
        return null;
    model.searching = false;
    model.search_error = failed.message;
    return null;
}

internal Elmish.Cmd<Gradio.Message>? update_set_search_sort_mode (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var search_sort = msg as SetSearchSortModeMessage;
    if (search_sort == null || search_sort.mode == model.config.search_sort)
        return null;
    model.config.search_sort = search_sort.mode;
    // Search results are sorted client-side, so changing the order
    // never needs another network request.
    return commands.save_config ();
}

internal Elmish.Cmd<Gradio.Message>? update_set_search_filter (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var filter = msg as SetSearchFilterMessage;
    if (filter == null)
        return null;
    string value = filter.value.strip ();
    bool changed = false;
    switch (filter.field) {
        case SearchFilterKind.COUNTRY:
            changed = model.config.search_filters.country != value;
            model.config.search_filters.country = value;
            break;
        case SearchFilterKind.STATE:
            changed = model.config.search_filters.state != value;
            model.config.search_filters.state = value;
            break;
        case SearchFilterKind.LANGUAGE:
            changed = model.config.search_filters.language != value;
            model.config.search_filters.language = value;
            break;
        case SearchFilterKind.TAG:
            changed = model.config.search_filters.tag != value;
            model.config.search_filters.tag = value;
            break;
    }
    if (!changed)
        return null;
    var save = commands.save_config ();
    // Filters are Add-view state: changing them elsewhere must not
    // trigger a network search behind the user's back.
    if (model.view != ViewMode.ADD_STATION)
        return save;
    if (model.search_query == "" && model.config.search_filters.is_empty ()) {
        model.search_generation++;
        model.search_active = false;
        model.search_results = new GLib.GenericArray<RadioStation> ();
        model.search_error = null;
        model.searching = false;
        if (model.discover_popular.length == 0 &&
                model.discover_new.length == 0 &&
                !model.discover_loading)
            return Commands.chain (save, begin_discover (model, commands));
        return save;
    }
    model.search_generation++;
    model.searching = true;
    model.search_error = null;
    model.search_active = true;
    return Commands.chain (save,
        commands.search (model.search_query, model.search_generation));
}

internal Elmish.Cmd<Gradio.Message>? update_request_filter_options (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    return commands.load_filter_options ();
}

internal Elmish.Cmd<Gradio.Message>? update_filter_options (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var options = msg as FilterOptionsLoadedMessage;
    if (options == null || options.names.length == 0)
        return null;
    switch (options.field) {
        case SearchFilterKind.COUNTRY:
            model.filter_countries = options.names;
            break;
        case SearchFilterKind.LANGUAGE:
            model.filter_languages = options.names;
            break;
        case SearchFilterKind.TAG:
            model.filter_tags = options.names;
            break;
        default:
            break;
    }
    return null;
}

internal Elmish.Cmd<Gradio.Message>? update_request_discover (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    return begin_discover (model, commands);
}

internal Elmish.Cmd<Gradio.Message>? update_discover_results (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var discover_results = msg as DiscoverResultsMessage;
    if (discover_results == null ||
            discover_results.generation != model.discover_generation)
        return null;
    if (discover_results.mode == DiscoverMode.POPULAR)
        model.discover_popular = discover_results.stations;
    else
        model.discover_new = discover_results.stations;
    if (model.discover_pending > 0)
        model.discover_pending--;
    model.discover_loading = model.discover_pending > 0;
    return commands.load_favicons (discover_results.stations);
}

internal Elmish.Cmd<Gradio.Message>? update_discover_failed (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var discover_failed = msg as DiscoverFailedMessage;
    if (discover_failed == null ||
            discover_failed.generation != model.discover_generation)
        return null;
    model.discover_error = discover_failed.message;
    if (model.discover_pending > 0)
        model.discover_pending--;
    model.discover_loading = model.discover_pending > 0;
    return null;
}

internal Elmish.Cmd<Gradio.Message>? update_discover_server (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    model.server_ready = false;
    model.server_error = null;
    return commands.discover_server ();
}

internal Elmish.Cmd<Gradio.Message>? update_server_discovered (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var discovered = msg as ServerDiscoveredMessage;
    if (discovered == null)
        return null;
    model.server_ready = true;
    model.server_error = null;
    if (model.search_active && (model.search_error != null || model.searching)) {
        model.search_generation++;
        model.searching = true;
        model.search_error = null;
        return commands.search (model.search_query, model.search_generation);
    }
    if (model.view == ViewMode.ADD_STATION && !model.search_active)
        return begin_discover (model, commands);
    return null;
}

internal Elmish.Cmd<Gradio.Message>? update_server_discovery_failed (Gradio.Message msg, Gradio.AppModel model, Gradio.Commands commands) {
    var discovery_error = msg as ServerDiscoveryFailedMessage;
    if (discovery_error == null)
        return null;
    model.server_ready = false;
    model.server_error = discovery_error.message;
    model.status_message = _("Using the default radio-browser server");
    return null;
}
