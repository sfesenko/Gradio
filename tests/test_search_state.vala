// SPDX-License-Identifier: GPL-3.0-or-later

using Gradio;

void test_search_defaults () {
    var search = new SearchState ();
    assert (search.query == "");
    assert (!search.active);
    assert (!search.searching);
    assert (search.error == null);
    assert (search.generation == 0);
    assert (search.results.length == 0);
    assert (search.filter_countries.length == 0);
    assert (search.filter_languages.length == 0);
    assert (search.filter_tags.length == 0);
}

void test_discover_defaults () {
    var discover = new DiscoverState ();
    assert (discover.popular.length == 0);
    assert (discover.new_stations.length == 0);
    assert (!discover.loading);
    assert (discover.error == null);
    assert (discover.generation == 0);
    assert (discover.pending == 0);
    assert (!discover.has_results ());
    assert (!discover.should_show_error ());
}

int main (string[] args) {
    Test.init (ref args);
    Test.add_func ("/search-state/defaults", test_search_defaults);
    Test.add_func ("/discover-state/defaults", test_discover_defaults);
    return Test.run ();
}
