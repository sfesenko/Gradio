// SPDX-License-Identifier: GPL-3.0-or-later

// Sorted view of config.stations plus the library's per-station caches.
// config.stations stays in custom order (the persisted source of truth);
// order is rebuilt only when the library or the sort settings change.
public class Gradio.LibraryState {
    public GLib.GenericArray<RadioStation> order =
        new GLib.GenericArray<RadioStation> ();
    public uint revision = 0;
    private uint order_revision = 0;
    private LibrarySortMode order_sort = LibrarySortMode.CUSTOM;
    private bool order_descending = false;
    public GLib.HashTable<string, string> favicons = new GLib.HashTable<string, string> (str_hash, str_equal);
    public GLib.HashTable<string, string> favicon_sources = new GLib.HashTable<string, string> (str_hash, str_equal);
    public GLib.HashTable<string, bool> voted_ids = new GLib.HashTable<string, bool> (str_hash, str_equal);
    public GLib.HashTable<string, bool> votes_pending = new GLib.HashTable<string, bool> (str_hash, str_equal);

    // Call whenever the library contents or any field used by
    // StationSort.sort_library() change. config.stations itself is never
    // reordered by sorting; custom order stays intact for drag-and-drop.
    public void invalidate () {
        revision++;
    }

    // Cache hits are O(1): the cached array is reused unless the revision,
    // sort mode, or descending flag changed. The length check also catches
    // direct config mutations made by tests.
    public void ensure_order (AppConfig config) {
        if (order_revision == revision &&
                order_sort == config.library_sort &&
                order_descending == config.library_sort_descending &&
                order.length == config.stations.length)
            return;
        order = StationSort.sort_library (config.stations,
            config.library_sort, config.library_sort_descending);
        order_revision = revision;
        order_sort = config.library_sort;
        order_descending = config.library_sort_descending;
    }

    public string? favicon_for (RadioStation station) {
        if (station.favicon == "")
            return null;
        unowned string? source = favicon_sources.lookup (station.id);
        if (source == null || source != station.favicon)
            return null;
        unowned string? path = favicons.lookup (station.id);
        if (path == null || path == "")
            return null;
        return path;
    }
}
