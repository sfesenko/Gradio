// SPDX-License-Identifier: GPL-3.0-or-later

using Cast;

public class Gradio.AppModel {
    public ViewMode view = ViewMode.LIBRARY;
    public AppConfig config;
    // Sorted view of config.stations. config.stations stays in custom order
    // (the persisted source of truth); this array is rebuilt only when the
    // library or the sort settings change.
    public GLib.GenericArray<RadioStation> library_order =
        new GLib.GenericArray<RadioStation> ();
    public uint library_revision = 0;
    private uint library_order_revision = 0;
    private LibrarySortMode library_order_sort = LibrarySortMode.CUSTOM;
    private bool library_order_descending = false;
    public GLib.GenericArray<RadioStation> search_results = new GLib.GenericArray<RadioStation> ();
    public string search_query = "";
    public bool search_active = false;
    public bool searching = false;
    public string? search_error = null;
    public uint search_generation = 0;
    public RadioStation? current_station = null;
    public bool playing = false;
    // True after an explicit stop (stop button, MPRIS Stop, station removal)
    // as opposed to a pause/toggle; MPRIS reports "Stopped" for this state.
    public bool playback_stopped = false;
    public bool playback_failed = false;
    public bool window_hidden = false;
    public string last_notified_title = "";
    public string[] track_history = {};
    public string stream_title = "";
    public int stream_bitrate = 0;
    public bool details_visible = false;
    public RadioStation? details_station = null;
    // The station editor is model state so a click can open it reliably even
    // when the elmish view update coalesces a burst of messages.
    public bool editor_open = false;
    public RadioStation? editor_station = null;
    // Transient playback text shown on the player's track line
    // ("Connecting…", "Reconnecting…", error messages).
    public string player_status = "";
    // App-wide feedback ("Exported 10 stations", …) shown in the status bar.
    public string status_message = "";
    public GLib.HashTable<string, string> favicons = new GLib.HashTable<string, string> (str_hash, str_equal);
    public GLib.HashTable<string, string> favicon_sources = new GLib.HashTable<string, string> (str_hash, str_equal);
    public GLib.HashTable<string, bool> voted_ids = new GLib.HashTable<string, bool> (str_hash, str_equal);
    public GLib.HashTable<string, bool> votes_pending = new GLib.HashTable<string, bool> (str_hash, str_equal);
    public string[] filter_countries = {};
    public string[] filter_languages = {};
    public string[] filter_tags = {};
    public bool server_ready = false;
    public string? server_error = null;
    public GLib.GenericArray<RadioStation> discover_popular =
        new GLib.GenericArray<RadioStation> ();
    public GLib.GenericArray<RadioStation> discover_new =
        new GLib.GenericArray<RadioStation> ();
    public bool discover_loading = false;
    public string? discover_error = null;
    public uint discover_generation = 0;
    public int discover_pending = 0;
    public PlaybackTarget playback_target = PlaybackTarget.LOCAL;
    public CastStatus cast_status = CastStatus.IDLE;
    public string? cast_device_id = null;
    public string? cast_device_name = null;
    public string cast_device_host = "";
    public int cast_port = 8009;
    public CastDevice[] cast_devices = {};
    public string cast_error = "";
    public string current_stream_url = "";
    public bool cast_resume_pending = false;
    public bool cast_retry_on_discovery = false;
    // True while a cast media session is attached and controllable
    // (started by Gradio or adopted from the device).
    public bool cast_attached = false;
    // True while a dropped sender socket is being re-probed and re-attached: no
    // command can reach the receiver, so every cast control is inert.
    public bool cast_reconnecting = false;
    // Sender drops seen in quick succession and the monotonic time of the last
    // one. A receiver that drops the sender again right after every attach
    // would otherwise keep the app reconnecting forever.
    public int cast_reconnect_attempts = 0;
    public int64 cast_reconnect_last_us = 0;
    // Last level the receiver reported, or -1 before the first report. Used to
    // drop a duplicate report, not to decide whether a change is real.
    public double cast_device_volume = -1.0;
    // Device is casting something Gradio is not controlling (no usable URL).
    public string cast_remote_label = "";
    // Label kept while adoption is in flight, used if it fails.
    public string cast_pending_label = "";

    // The cast is the current output and a media session is live or starting.
    // Stopped/lost/failed casts keep playback_target = CAST for a later
    // restart, but must not look active. This is not the volume-control gate:
    // volume is pushed only while cast_attached.
    public bool cast_is_active () {
        if (playback_target != PlaybackTarget.CAST)
            return false;
        return cast_status == CastStatus.CONNECTING ||
            cast_status == CastStatus.PLAYING ||
            cast_status == CastStatus.BUFFERING ||
            cast_status == CastStatus.PAUSED;
    }

    public AppModel (AppConfig config) {
        this.config = config;
        this.cast_device_id = config.cast_device_id != ""
            ? config.cast_device_id : null;
        this.cast_device_name = config.cast_device_name != ""
            ? config.cast_device_name : null;
        this.cast_device_host = config.cast_host;
        this.cast_port = config.cast_port;
        if (config.cast_mode && this.cast_device_id != null) {
            this.playback_target = PlaybackTarget.CAST;
            this.cast_status = CastStatus.READY;
        } else {
            config.cast_mode = false;
        }
        ensure_library_order ();
    }

    // Call whenever the library contents or any field used by
    // StationSort.sort_library() change. config.stations itself is never
    // reordered by sorting; custom order stays intact for drag-and-drop.
    public void invalidate_library_order () {
        library_revision++;
    }

    // Kept O(1) for unrelated messages: the cached array is reused unless the
    // revision, the sort mode, or the descending flag changed. The length
    // check also catches direct config mutations made by tests.
    public void ensure_library_order () {
        if (library_order_revision == library_revision &&
                library_order_sort == config.library_sort &&
                library_order_descending == config.library_sort_descending &&
                library_order.length == config.stations.length)
            return;
        library_order = StationSort.sort_library (config.stations,
            config.library_sort, config.library_sort_descending);
        library_order_revision = library_revision;
        library_order_sort = config.library_sort;
        library_order_descending = config.library_sort_descending;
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

    private RadioStation? find_in (GLib.GenericArray<RadioStation> stations, string id) {
        for (uint i = 0; i < stations.length; i++) {
            var station = stations.get (i);
            if (station.id == id)
                return station;
        }
        return null;
    }

    public RadioStation? find_station (string id) {
        var found = find_in (this.config.stations, id);
        if (found != null)
            return found;
        found = find_in (this.search_results, id);
        if (found != null)
            return found;
        found = find_in (this.discover_popular, id);
        if (found != null)
            return found;
        return find_in (this.discover_new, id);
    }

    private void append_unique (GLib.GenericArray<RadioStation> target,
            GLib.HashTable<string, bool> seen,
            GLib.GenericArray<RadioStation> source) {
        for (uint i = 0; i < source.length; i++) {
            var station = source.get (i);
            if (seen.contains (station.id))
                continue;
            seen.set (station.id, true);
            target.add (station);
        }
    }

    public GLib.GenericArray<RadioStation> searchable_stations () {
        var result = new GLib.GenericArray<RadioStation> ();
        var seen = new GLib.HashTable<string, bool> (str_hash, str_equal);
        append_unique (result, seen, this.config.stations);
        append_unique (result, seen, this.search_results);
        append_unique (result, seen, this.discover_popular);
        append_unique (result, seen, this.discover_new);
        return result;
    }

    public bool discover_has_results () {
        return discover_popular.length > 0 || discover_new.length > 0;
    }

    public bool discover_should_show_error () {
        return discover_error != null && !discover_has_results ();
    }

    public string[] filter_options (SearchFilterKind field) {
        switch (field) {
            case SearchFilterKind.COUNTRY:
                return filter_countries;
            case SearchFilterKind.LANGUAGE:
                return filter_languages;
            case SearchFilterKind.TAG:
                return filter_tags;
            default:
                return {};
        }
    }
}
