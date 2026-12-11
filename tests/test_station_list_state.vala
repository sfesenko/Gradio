// SPDX-License-Identifier: GPL-3.0-or-later

using Gradio;

RadioStation make_row_station (string id, string name, string url) {
    var station = new RadioStation ();
    station.id = id;
    station.name = name;
    station.url = url;
    return station;
}

string signature_of (GLib.GenericArray<RadioStation> stations) {
    return StationListState.signature (stations, false, 32, false);
}

void test_signature_tracks_every_station_field () {
    // Rows cache the station object they were built from and dispatch it on
    // Add/Play/Details, so reusing a row for a changed object must be
    // impossible. A dropped field silently reintroduces the stale-row bug.
    var stations = new GLib.GenericArray<RadioStation> ();
    stations.add (make_row_station ("a", "Alpha", "https://example.test/a"));
    string current = signature_of (stations);

    stations.get (0).name = "Beta";
    assert (current != signature_of (stations));
    current = signature_of (stations);

    stations.get (0).url = "https://example.test/b";
    assert (current != signature_of (stations));
    current = signature_of (stations);

    stations.get (0).original_url = "https://example.test/original";
    assert (current != signature_of (stations));
    current = signature_of (stations);

    stations.get (0).favicon = "https://example.test/favicon.png";
    assert (current != signature_of (stations));
    current = signature_of (stations);

    stations.get (0).country = "UA";
    assert (current != signature_of (stations));
    current = signature_of (stations);

    stations.get (0).countrycode = "UA";
    assert (current != signature_of (stations));
    current = signature_of (stations);

    stations.get (0).state = "Kyiv";
    assert (current != signature_of (stations));
    current = signature_of (stations);

    stations.get (0).language = "ukrainian";
    assert (current != signature_of (stations));
    current = signature_of (stations);

    stations.get (0).tags = "jazz,news";
    assert (current != signature_of (stations));
    current = signature_of (stations);

    stations.get (0).codec = "MP3";
    assert (current != signature_of (stations));
    current = signature_of (stations);

    stations.get (0).homepage = "https://example.test";
    assert (current != signature_of (stations));
    current = signature_of (stations);

    stations.get (0).bitrate = 128;
    assert (current != signature_of (stations));
    current = signature_of (stations);

    stations.get (0).is_local = true;
    assert (current != signature_of (stations));
    current = signature_of (stations);

    stations.get (0).orphaned = true;
    assert (current != signature_of (stations));
    current = signature_of (stations);

    stations.get (0).broken = true;
    assert (current != signature_of (stations));
    current = signature_of (stations);

    stations.get (0).id = "b";
    assert (current != signature_of (stations));
}

void test_signature_ignores_vote_counters () {
    // The row never reads the counters, and a vote reply must not rebuild
    // every row (which would cancel an in-progress drag).
    var stations = new GLib.GenericArray<RadioStation> ();
    stations.add (make_row_station ("a", "Alpha", "https://example.test/a"));
    string current = signature_of (stations);

    stations.get (0).votes = 5;
    assert (current == signature_of (stations));
    stations.get (0).clickcount = 7;
    assert (current == signature_of (stations));
}

void test_signature_tracks_station_order () {
    var first = make_row_station ("a", "Alpha", "https://example.test/a");
    var second = make_row_station ("b", "Beta", "https://example.test/b");
    var stations = new GLib.GenericArray<RadioStation> ();
    stations.add (first);
    stations.add (second);
    string current = signature_of (stations);

    stations.remove_index (0);
    stations.add (first);
    assert (current != signature_of (stations));
}

void test_signature_tracks_presentation_flags () {
    var stations = new GLib.GenericArray<RadioStation> ();
    stations.add (make_row_station ("a", "Alpha", "https://example.test/a"));

    string plain = StationListState.signature (stations, false, 32, false);
    assert (plain != StationListState.signature (stations, true, 32, false));
    assert (plain != StationListState.signature (stations, false, 48, false));
    assert (plain != StationListState.signature (stations, false, 32, true));
}

void test_reorderable_only_for_custom_library () {
    assert (StationListState.reorderable (true, LibrarySortMode.CUSTOM));
    assert (!StationListState.reorderable (true, LibrarySortMode.NAME));
    assert (!StationListState.reorderable (false, LibrarySortMode.CUSTOM));
}

int main (string[] args) {
    Test.init (ref args);
    Test.add_func ("/station-list-state/signature_fields",
        test_signature_tracks_every_station_field);
    Test.add_func ("/station-list-state/signature_order",
        test_signature_tracks_station_order);
    Test.add_func ("/station-list-state/signature_votes",
        test_signature_ignores_vote_counters);
    Test.add_func ("/station-list-state/signature_flags",
        test_signature_tracks_presentation_flags);
    Test.add_func ("/station-list-state/reorderable",
        test_reorderable_only_for_custom_library);
    return Test.run ();
}
