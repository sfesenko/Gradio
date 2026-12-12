// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Sergii Fesenko

using Gradio;
using Cast;

void test_search_requested_empty () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search.results.add (make_station ("u1"));
    model.search.searching = true;

    var cmd = updateModel (new SearchRequestedMessage ("   "), model, commands);
    assert (cmd != null);
    assert (model.search.results.length == 0);
    assert (model.search.searching == false);
    assert (model.search.active == false);
    assert (commands.search_calls == 0);
    assert (commands.discover_calls == 1);
    assert (commands.last_discover_generation == model.discover.generation);
    assert (model.discover.loading);
    assert (model.discover.pending == 2);
}

void test_search_requested_empty_keeps_loaded_discover () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover.popular.add (make_station ("u1"));

    var cmd = updateModel (new SearchRequestedMessage (""), model, commands);
    assert (cmd == null);
    assert (commands.discover_calls == 0);
    assert (model.discover.popular.length == 1);
}

void test_search_requested_blank_with_filter_browses () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.search_filters.country = "Ukraine";
    model.search.generation = 3;

    var cmd = updateModel (new SearchRequestedMessage ("   "), model, commands);

    assert (cmd != null);
    assert (model.search.active == true);
    assert (model.search.searching == true);
    assert (model.search.generation == 4);
    assert (commands.search_calls == 1);
    assert (commands.last_query == "");
    assert (commands.last_generation == 4);
}

void test_search_clear_invalidates_in_flight () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search.generation = 1;
    model.search.searching = true;

    updateModel (new SearchRequestedMessage (""), model, commands);
    assert (model.search.generation == 2);
    assert (model.search.searching == false);

    var results = new GLib.GenericArray<RadioStation> ();
    results.add (make_station ("u1"));
    updateModel (new SearchResultsMessage (results, 1), model, commands);
    assert (model.search.results.length == 0);

    updateModel (new SearchFailedMessage ("late", 1), model, commands);
    assert (model.search.error == null);
}

void test_search_requested () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    var cmd = updateModel (new SearchRequestedMessage ("  jazz  "), model, commands);
    assert (cmd != null);
    assert (model.search.searching == true);
    assert (model.search.query == "jazz");
    assert (model.search.generation == 1);
    assert (commands.search_calls == 1);
    assert (commands.last_query == "jazz");
    assert (commands.last_generation == 1);
}

void test_search_results_current () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search.generation = 3;
    model.search.searching = true;
    model.search.error = "old";

    var results = new GLib.GenericArray<RadioStation> ();
    results.add (make_station ("u1"));
    updateModel (new SearchResultsMessage (results, 3), model, commands);

    assert (model.search.results.length == 1);
    assert (model.search.searching == false);
    assert (model.search.error == null);
}

void test_search_results_stale () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search.generation = 3;
    model.search.searching = true;

    var results = new GLib.GenericArray<RadioStation> ();
    results.add (make_station ("u1"));
    updateModel (new SearchResultsMessage (results, 2), model, commands);

    assert (model.search.results.length == 0);
    assert (model.search.searching == true);
}

void test_search_failed () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search.generation = 2;
    model.search.searching = true;

    updateModel (new SearchFailedMessage ("offline", 2), model, commands);
    assert (model.search.error == "offline");
    assert (model.search.searching == false);

    updateModel (new SearchFailedMessage ("stale", 1), model, commands);
    assert (model.search.error == "offline");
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

void test_search_results_request_favicons () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("found");
    model.search.generation = 7;

    var results = new GLib.GenericArray<RadioStation> ();
    results.add (station);
    updateModel (new SearchResultsMessage (results, 7), model, commands);

    assert (commands.favicon_calls == 1);
    assert (commands.last_favicon_stations.length == 1);
    assert (commands.last_favicon_stations.get (0) == station);
}

void test_set_search_sort_mode_saves_without_search () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search.query = "jazz";
    model.search.generation = 4;

    updateModel (new SetSearchSortModeMessage (SearchSortMode.VOTES), model, commands);

    assert (model.config.search_sort == SearchSortMode.VOTES);
    assert (commands.save_calls == 1);
    assert (commands.search_calls == 0);
    assert (model.search.generation == 4);
}

void test_set_search_filter_reruns_search () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.ADD_STATION;
    model.search.query = "jazz";
    model.search.generation = 2;

    updateModel (new SetSearchFilterMessage (SearchFilterKind.COUNTRY, "Germany"), model, commands);

    assert (model.config.search_filters.country == "Germany");
    assert (commands.save_calls == 1);
    assert (commands.search_calls == 1);
    assert (model.search.generation == 3);
}

void test_set_search_filter_without_query_searches_all () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.ADD_STATION;
    model.search.generation = 2;

    updateModel (new SetSearchFilterMessage (SearchFilterKind.TAG, "jazz"), model, commands);

    assert (model.config.search_filters.tag == "jazz");
    assert (commands.save_calls == 1);
    assert (commands.search_calls == 1);
    assert (commands.last_query == "");
    assert (model.search.active == true);
    assert (model.search.generation == 3);
}

void test_set_search_filter_outside_add_view_only_saves () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.LIBRARY;

    updateModel (new SetSearchFilterMessage (SearchFilterKind.COUNTRY, "Germany"), model, commands);

    assert (model.config.search_filters.country == "Germany");
    assert (commands.save_calls == 1);
    assert (commands.search_calls == 0);
    assert (model.search.active == false);
}

void test_set_search_sort_filter_only_saves () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.config.search_filters.country = "Ukraine";
    model.search.active = true;
    model.search.generation = 4;

    updateModel (new SetSearchSortModeMessage (SearchSortMode.CLICKS), model, commands);

    assert (commands.save_calls == 1);
    assert (commands.search_calls == 0);
    assert (model.search.generation == 4);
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

void test_discover_results_popular () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover.generation = 5;
    model.discover.pending = 2;
    model.discover.loading = true;
    var stations = new GLib.GenericArray<RadioStation> ();
    stations.add (make_station ("u1"));

    var cmd = updateModel (new DiscoverResultsMessage (
        DiscoverMode.POPULAR, stations, 5), model, commands);
    assert (cmd != null);
    assert (model.discover.popular.length == 1);
    assert (model.discover.new_stations.length == 0);
    assert (model.discover.pending == 1);
    assert (model.discover.loading);
    assert (commands.favicon_calls == 1);
}

void test_discover_results_new () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover.generation = 5;
    model.discover.pending = 1;
    model.discover.loading = true;
    var stations = new GLib.GenericArray<RadioStation> ();
    stations.add (make_station ("u2"));

    var cmd = updateModel (new DiscoverResultsMessage (
        DiscoverMode.NEW, stations, 5), model, commands);
    assert (cmd != null);
    assert (model.discover.popular.length == 0);
    assert (model.discover.new_stations.length == 1);
    assert (model.discover.pending == 0);
    assert (!model.discover.loading);
}

void test_discover_results_stale_generation () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover.generation = 5;
    model.discover.pending = 2;
    model.discover.loading = true;
    var stations = new GLib.GenericArray<RadioStation> ();
    stations.add (make_station ("u1"));

    updateModel (new DiscoverResultsMessage (
        DiscoverMode.POPULAR, stations, 4), model, commands);
    assert (model.discover.popular.length == 0);
    assert (model.discover.pending == 2);
    assert (model.discover.loading);
    assert (commands.favicon_calls == 0);
}

void test_discover_failure () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover.generation = 5;
    model.discover.pending = 2;
    model.discover.loading = true;

    updateModel (new DiscoverFailedMessage (DiscoverMode.POPULAR, "down", 5), model, commands);
    assert (model.discover.error == "down");
    assert (model.discover.pending == 1);
    assert (model.discover.loading);

    updateModel (new DiscoverFailedMessage (DiscoverMode.NEW, "down too", 5), model, commands);
    assert (model.discover.pending == 0);
    assert (!model.discover.loading);
}

void test_discover_failure_stale_generation () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover.generation = 5;
    model.discover.pending = 2;
    model.discover.loading = true;

    updateModel (new DiscoverFailedMessage (DiscoverMode.POPULAR, "late", 4), model, commands);
    assert (model.discover.error == null);
    assert (model.discover.pending == 2);
    assert (model.discover.loading);
}

void test_discover_partial_failure_keeps_results () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.discover.generation = 5;
    model.discover.pending = 2;
    model.discover.loading = true;

    updateModel (new DiscoverFailedMessage (DiscoverMode.POPULAR, "down", 5), model, commands);
    var stations = new GLib.GenericArray<RadioStation> ();
    stations.add (make_station ("u1"));
    updateModel (new DiscoverResultsMessage (DiscoverMode.NEW, stations, 5), model, commands);

    assert (model.discover.error == "down");
    assert (model.discover.has_results ());
    assert (!model.discover.should_show_error ());
    assert (!model.discover.loading);
}

void test_discover_show_error_when_empty () {
    var model = make_model ();
    model.discover.error = "down";
    assert (!model.discover.has_results ());
    assert (model.discover.should_show_error ());
}

void test_server_discovered_retries_failed_search () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search.active = true;
    model.search.query = "jazz";
    model.search.error = "offline";
    model.search.generation = 3;

    var cmd = updateModel (new ServerDiscoveredMessage ("https://radio.test/json"),
        model, commands);
    assert (cmd != null);
    assert (commands.search_calls == 1);
    assert (commands.last_query == "jazz");
    assert (model.search.generation == 4);
    assert (model.search.searching);
    assert (model.search.error == null);
}

void test_server_discovered_retries_discover () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.ADD_STATION;
    model.discover.error = "offline";

    var cmd = updateModel (new ServerDiscoveredMessage ("https://radio.test/json"),
        model, commands);
    assert (cmd != null);
    assert (commands.discover_calls == 1);
    assert (model.discover.loading);
    assert (model.discover.pending == 2);
}

void test_server_discovered_restarts_pending_discover () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.ADD_STATION;
    model.discover.loading = true;
    model.discover.pending = 2;
    model.discover.generation = 7;

    var cmd = updateModel (new ServerDiscoveredMessage ("https://radio.test/json"),
        model, commands);
    assert (cmd != null);
    assert (commands.discover_calls == 1);
    assert (model.discover.generation == 8);
    assert (model.discover.loading);
    assert (model.discover.pending == 2);
}

void test_server_discovered_restarts_pending_search () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.search.active = true;
    model.search.query = "jazz";
    model.search.searching = true;
    model.search.generation = 3;

    var cmd = updateModel (new ServerDiscoveredMessage ("https://radio.test/json"),
        model, commands);
    assert (cmd != null);
    assert (commands.search_calls == 1);
    assert (model.search.generation == 4);
    assert (model.search.searching);
}

void test_set_view_add_requests_discover_when_filters_empty () {
    var model = make_model ();
    var commands = new RecordingCommands ();

    var cmd = updateModel (new SetViewMessage (ViewMode.ADD_STATION), model, commands);
    assert (cmd != null);
    assert (model.view == ViewMode.ADD_STATION);
    assert (commands.discover_calls == 1);
    assert (commands.search_calls == 0);
    assert (model.discover.loading);
    assert (model.discover.pending == 2);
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
    assert (model.search.active);
    assert (model.search.searching);
}

void test_clearing_filters_requests_discover_when_empty () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    model.view = ViewMode.ADD_STATION;
    model.config.search_filters.country = "Ukraine";
    model.search.active = true;

    var cmd = updateModel (new SetSearchFilterMessage (SearchFilterKind.COUNTRY, ""),
        model, commands);
    assert (cmd != null);
    assert (commands.save_calls == 1);
    assert (commands.search_calls == 0);
    assert (commands.discover_calls == 1);
    assert (!model.search.active);
    assert (model.discover.loading);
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

void register_search_tests () {
    Test.add_func ("/update/clear_last_filter_stops_search", test_clearing_last_filter_stops_filter_search);
    Test.add_func ("/update/request_discover", test_request_discover);
    Test.add_func ("/update/search_requested_empty", test_search_requested_empty);
    Test.add_func ("/update/search_requested_blank_with_filter", test_search_requested_blank_with_filter_browses);
    Test.add_func ("/update/search_clear_invalidates_in_flight", test_search_clear_invalidates_in_flight);
    Test.add_func ("/update/search_requested", test_search_requested);
    Test.add_func ("/update/search_results_current", test_search_results_current);
    Test.add_func ("/update/search_results_stale", test_search_results_stale);
    Test.add_func ("/update/search_failed", test_search_failed);
    Test.add_func ("/update/request_filter_options", test_request_filter_options_starts_command);
    Test.add_func ("/update/filter_options_loaded", test_filter_options_loaded_sets_names);
    Test.add_func ("/update/search_results_request_favicons", test_search_results_request_favicons);
    Test.add_func ("/update/set_search_sort_mode", test_set_search_sort_mode_saves_without_search);
    Test.add_func ("/update/set_search_filter", test_set_search_filter_reruns_search);
    Test.add_func ("/update/set_search_filter_no_query", test_set_search_filter_without_query_searches_all);
    Test.add_func ("/update/set_search_filter_outside_add", test_set_search_filter_outside_add_view_only_saves);
    Test.add_func ("/update/set_search_sort_filter_only", test_set_search_sort_filter_only_saves);
    Test.add_func ("/update/discover_server_request", test_discover_server_request);
    Test.add_func ("/update/server_discovered", test_server_discovered);
    Test.add_func ("/update/server_discovery_failed", test_server_discovery_failed);
    Test.add_func ("/update/search_empty_keeps_discover", test_search_requested_empty_keeps_loaded_discover);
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
}
