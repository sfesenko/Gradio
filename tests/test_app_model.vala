// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Sergii Fesenko

using Gradio;

AppModel make_model () {
    return new AppModel (new AppConfig ("/tmp/gradio-test-app-model.json"));
}

RadioStation make_station (string id) {
    var station = new RadioStation ();
    station.id = id;
    station.name = id;
    station.url = "https://example.test/" + id;
    return station;
}

void test_find_station_prefers_library () {
    var model = make_model ();
    var library = make_station ("x");
    model.config.stations.add (library);
    model.search_results.add (make_station ("x"));
    assert (model.find_station ("x") == library);
}

void test_find_station_searches_discover_sources () {
    var model = make_model ();
    var new_station = make_station ("new");
    model.discover_new.add (new_station);
    assert (model.find_station ("new") == new_station);
    assert (model.find_station ("missing") == null);
}

void test_searchable_stations_dedupes_in_scan_order () {
    var model = make_model ();
    model.config.stations.add (make_station ("x"));
    model.search_results.add (make_station ("x"));
    model.search_results.add (make_station ("y"));
    model.discover_popular.add (make_station ("z"));
    model.discover_new.add (make_station ("z"));
    model.discover_new.add (make_station ("w"));

    var ids = new GLib.StringBuilder ();
    foreach (var station in model.searchable_stations ())
        ids.append_printf ("%s,", station.id);
    assert (ids.str == "x,y,z,w,");
}

int main (string[] args) {
    Test.init (ref args);
    Test.add_func ("/app-model/find_station_prefers_library", test_find_station_prefers_library);
    Test.add_func ("/app-model/find_station_searches_discover", test_find_station_searches_discover_sources);
    Test.add_func ("/app-model/searchable_order", test_searchable_stations_dedupes_in_scan_order);
    return Test.run ();
}
