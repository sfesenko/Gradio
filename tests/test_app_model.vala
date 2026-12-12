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
    model.search.results.add (make_station ("x"));
    assert (model.find_station ("x") == library);
}

void test_find_station_searches_discover_sources () {
    var model = make_model ();
    var new_station = make_station ("new");
    model.discover.new_stations.add (new_station);
    assert (model.find_station ("new") == new_station);
    assert (model.find_station ("missing") == null);
}

void test_searchable_stations_dedupes_in_scan_order () {
    var model = make_model ();
    model.config.stations.add (make_station ("x"));
    model.search.results.add (make_station ("x"));
    model.search.results.add (make_station ("y"));
    model.discover.popular.add (make_station ("z"));
    model.discover.new_stations.add (make_station ("z"));
    model.discover.new_stations.add (make_station ("w"));

    var ids = new GLib.StringBuilder ();
    foreach (var station in model.searchable_stations ())
        ids.append_printf ("%s,", station.id);
    assert (ids.str == "x,y,z,w,");
}

void test_constructor_cast_defaults () {
    var config = new AppConfig ("/tmp/gradio-test-app-model.json");
    config.cast_device_id = "dev-1";
    config.cast_device_name = "Kitchen";
    config.cast_host = "10.0.0.5";
    config.cast_port = 1234;
    var model = new AppModel (config);
    assert (model.cast.device_id == "dev-1");
    assert (model.cast.device_name == "Kitchen");
    assert (model.cast.host == "10.0.0.5");
    assert (model.cast.port == 1234);
    assert (model.cast.status == CastStatus.IDLE);
    assert (!model.cast.is_active ());
}

void test_constructor_cast_mode_matrix () {
    var config = new AppConfig ("/tmp/gradio-test-app-model.json");
    config.cast_device_id = "dev-1";
    config.cast_mode = true;
    var cast_model = new AppModel (config);
    assert (cast_model.playback_target == PlaybackTarget.CAST);
    assert (cast_model.cast.status == CastStatus.READY);

    var no_device_config = new AppConfig ("/tmp/gradio-test-app-model.json");
    no_device_config.cast_mode = true;
    var local_model = new AppModel (no_device_config);
    assert (local_model.playback_target == PlaybackTarget.LOCAL);
    assert (local_model.cast.status == CastStatus.IDLE);
    assert (!no_device_config.cast_mode);
}

void test_cast_is_active_gates_on_target () {
    var model = make_model ();
    model.cast.status = CastStatus.PLAYING;
    model.playback_target = PlaybackTarget.LOCAL;
    assert (!model.cast_is_active ());
    model.playback_target = PlaybackTarget.CAST;
    assert (model.cast_is_active ());
}

int main (string[] args) {
    Test.init (ref args);
    Test.add_func ("/app-model/find_station_prefers_library", test_find_station_prefers_library);
    Test.add_func ("/app-model/find_station_searches_discover", test_find_station_searches_discover_sources);
    Test.add_func ("/app-model/searchable_order", test_searchable_stations_dedupes_in_scan_order);
    Test.add_func ("/app-model/constructor_cast_defaults", test_constructor_cast_defaults);
    Test.add_func ("/app-model/constructor_cast_mode", test_constructor_cast_mode_matrix);
    Test.add_func ("/app-model/cast_active_target", test_cast_is_active_gates_on_target);
    return Test.run ();
}
