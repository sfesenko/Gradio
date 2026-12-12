// SPDX-License-Identifier: GPL-3.0-or-later

using Gradio;

RadioStation make_station (string id) {
    var station = new RadioStation ();
    station.id = id;
    station.name = id;
    station.url = "https://example.test/" + id;
    return station;
}

void test_defaults () {
    var library = new LibraryState ();
    assert (library.order.length == 0);
    assert (library.revision == 0);
    assert (library.favicons.size () == 0);
    assert (library.favicon_sources.size () == 0);
    assert (library.voted_ids.size () == 0);
    assert (library.votes_pending.size () == 0);
}

void test_ensure_order_sorts_and_caches () {
    var config = new AppConfig ("/tmp/gradio-test-library-state.json");
    config.stations.add (make_station ("b"));
    config.stations.add (make_station ("a"));
    config.library_sort = LibrarySortMode.NAME;
    var library = new LibraryState ();
    library.ensure_order (config);
    assert (library.order.get (0).id == "a");
    var cached = library.order;
    library.ensure_order (config); // no rebuild
    assert (library.order == cached);
    assert (library.order.get (0).id == "a");
    library.invalidate ();
    library.ensure_order (config);
    assert (library.order.length == 2);
}

void test_favicon_requires_matching_source_and_path () {
    var library = new LibraryState ();
    var station = make_station ("x");
    station.favicon = "https://example.test/x.png";
    library.favicons.set ("x", "/cache/x.png");
    library.favicon_sources.set ("x", station.favicon);
    assert (library.favicon_for (station) == "/cache/x.png");
    library.favicon_sources.set ("x", "https://example.test/old.png");
    assert (library.favicon_for (station) == null);
}

int main (string[] args) {
    GLib.Test.init (ref args);
    GLib.Test.add_func ("/library-state/defaults", test_defaults);
    GLib.Test.add_func ("/library-state/ensure-order-sorts-and-caches", test_ensure_order_sorts_and_caches);
    GLib.Test.add_func ("/library-state/favicon-requires-matching-source-and-path", test_favicon_requires_matching_source_and_path);
    return GLib.Test.run ();
}
