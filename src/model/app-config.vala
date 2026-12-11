// SPDX-License-Identifier: GPL-3.0-or-later

using Json;

namespace Gradio {

    public errordomain ConfigError {
        NEWER_VERSION
    }

    public class AppConfig : GLib.Object {
        public const int FORMAT_VERSION = 1;
        public const int DEFAULT_WINDOW_WIDTH = 900;
        public const int DEFAULT_WINDOW_HEIGHT = 600;
        public const int MIN_WINDOW_WIDTH = 320;
        public const int MIN_WINDOW_HEIGHT = 240;
        public const int MAX_WINDOW_SIZE = 16384;
        public const int DEFAULT_ICON_SIZE = 48;
        public const int DEFAULT_CAST_TRACK_TITLES_INTERVAL = 20;

        public double volume = 0.8;
        public bool show_technical_info = false;
        public int window_width = DEFAULT_WINDOW_WIDTH;
        public int window_height = DEFAULT_WINDOW_HEIGHT;
        public bool maximized = false;
        public int icon_size = DEFAULT_ICON_SIZE;
        public bool resume_playback = false;
        public bool background_playback = false;
        public bool notifications_enabled = true;
        public bool show_status_bar = true;
        public bool player_in_header = false;
        public string last_station_id = "";
        public string cast_device_id = "";
        public string cast_device_name = "";
        public string cast_host = "";
        public int cast_port = 8009;
        public CastLossAction cast_loss_action = CastLossAction.WAIT;
        public bool cast_mode = false;
        public bool cast_keep_on_quit = true;
        // Read the cast stream's ICY metadata locally (silent GStreamer
        // pipeline) to show track titles; the receiver exposes none.
        public bool cast_track_titles = true;
        // Seconds between ICY metadata polls while casting.
        public int cast_track_titles_interval = DEFAULT_CAST_TRACK_TITLES_INTERVAL;
        public SearchSortMode search_sort = SearchSortMode.RELEVANCE;
        public LibrarySortMode library_sort = LibrarySortMode.CUSTOM;
        public bool library_sort_descending = false;
        public SearchFilters search_filters = new SearchFilters ();
        public GLib.GenericArray<RadioStation> stations = new GLib.GenericArray<RadioStation> ();

        public string path { get; private set; }

        public AppConfig (string? path = null) {
            this.path = path ?? default_path ();
        }

        public static int normalize_track_titles_interval (int seconds) {
            switch (seconds) {
                case 10:
                case 20:
                case 30:
                case 60:
                    return seconds;
                default:
                    return DEFAULT_CAST_TRACK_TITLES_INTERVAL;
            }
        }

        public static int[] track_titles_interval_choices () {
            return { 10, 20, 30, 60 };
        }

        public static int normalize_icon_size (int size) {
            switch (size) {
                case 32:
                case 48:
                case 64:
                case 96:
                    return size;
                default:
                    return DEFAULT_ICON_SIZE;
            }
        }

        public static string cast_loss_action_to_string (CastLossAction action) {
            switch (action) {
                case CastLossAction.PLAY_LOCAL:
                    return "play_local";
                default:
                    return "wait";
            }
        }

        public static CastLossAction cast_loss_action_from_string (string value) {
            switch (value) {
                case "play_local":
                    return CastLossAction.PLAY_LOCAL;
                default:
                    return CastLossAction.WAIT;
            }
        }

        public static string default_path () {
            return GLib.Path.build_filename (GLib.Environment.get_user_config_dir (), "gradio", "config.json");
        }

        public static AppConfig load (string path) throws GLib.Error {
            var config = new AppConfig (path);
            if (!GLib.FileUtils.test (path, GLib.FileTest.EXISTS))
                return config;

            string contents;
            GLib.FileUtils.get_contents (path, out contents);
            if (contents.strip () == "")
                return config;

            var parser = new Json.Parser ();
            parser.load_from_data (contents);
            var root = parser.get_root ();
            if (root == null || root.get_value_type () != typeof (Json.Object))
                throw new GLib.FileError.FAILED ("invalid config root");

            var obj = root.get_object ();
            int64 version = obj.get_int_member_with_default ("version", FORMAT_VERSION);
            if (version > FORMAT_VERSION)
                throw new ConfigError.NEWER_VERSION (
                    "config format version %lld is newer than supported %d".printf (
                        (long) version, FORMAT_VERSION));
            // Older versions load with defaults for missing members; add
            // explicit migrations here when FORMAT_VERSION is bumped.

            var settings_node = obj.get_member ("settings");
            var settings = settings_node != null && settings_node.get_value_type () == typeof (Json.Object)
                ? settings_node.get_object () : null;
            if (settings != null) {
                var volume_node = settings.get_member ("volume");
                if (volume_node != null && volume_node.get_value_type () == typeof (double)) {
                    double value = volume_node.get_double ();
                    if (value == value)
                        config.volume = value.clamp (0.0, 1.0);
                } else if (volume_node != null && volume_node.get_value_type () == typeof (int64)) {
                    config.volume = ((double) volume_node.get_int ()).clamp (0.0, 1.0);
                }
                config.show_technical_info = settings.get_boolean_member_with_default ("show_technical_info", config.show_technical_info);

                int width = (int) settings.get_int_member_with_default ("window_width", config.window_width);
                int height = (int) settings.get_int_member_with_default ("window_height", config.window_height);
                if (width >= MIN_WINDOW_WIDTH && width <= MAX_WINDOW_SIZE)
                    config.window_width = width;
                if (height >= MIN_WINDOW_HEIGHT && height <= MAX_WINDOW_SIZE)
                    config.window_height = height;
                config.maximized = settings.get_boolean_member_with_default ("maximized", config.maximized);
                config.icon_size = normalize_icon_size (
                    (int) settings.get_int_member_with_default ("icon_size", config.icon_size));
                config.resume_playback = settings.get_boolean_member_with_default (
                    "resume_playback", config.resume_playback);
                config.background_playback = settings.get_boolean_member_with_default (
                    "background_playback", config.background_playback);
                config.notifications_enabled = settings.get_boolean_member_with_default (
                    "notifications_enabled", config.notifications_enabled);
                config.show_status_bar = settings.get_boolean_member_with_default (
                    "show_status_bar", config.show_status_bar);
                config.player_in_header = settings.get_boolean_member_with_default (
                    "player_in_header", config.player_in_header);
                config.last_station_id = settings.get_string_member_with_default (
                    "last_station", config.last_station_id);
                config.cast_device_id = settings.get_string_member_with_default (
                    "cast_device_id", config.cast_device_id);
                config.cast_device_name = settings.get_string_member_with_default (
                    "cast_device_name", config.cast_device_name);
                config.cast_host = settings.get_string_member_with_default (
                    "cast_host", config.cast_host);
                config.cast_port = (int) settings.get_int_member_with_default (
                    "cast_port", config.cast_port);
                if (config.cast_port <= 0 || config.cast_port > 65535)
                    config.cast_port = 8009;
                config.cast_loss_action = cast_loss_action_from_string (
                    settings.get_string_member_with_default ("cast_loss_action",
                        cast_loss_action_to_string (config.cast_loss_action)));
                config.cast_mode = settings.get_boolean_member_with_default (
                    "cast_mode", config.cast_mode);
                config.cast_keep_on_quit = settings.get_boolean_member_with_default (
                    "cast_keep_on_quit", config.cast_keep_on_quit);
                config.cast_track_titles = settings.get_boolean_member_with_default (
                    "cast_track_titles", config.cast_track_titles);
                config.cast_track_titles_interval =
                    normalize_track_titles_interval (
                        (int) settings.get_int_member_with_default (
                            "cast_track_titles_interval",
                            config.cast_track_titles_interval));
                config.search_sort = StationSort.search_from_string (
                    settings.get_string_member_with_default ("search_sort",
                        StationSort.search_to_string (config.search_sort)));
                config.library_sort = StationSort.library_sort_from_string (
                    settings.get_string_member_with_default ("library_sort",
                        StationSort.library_sort_to_string (config.library_sort)));
                config.library_sort_descending = settings.get_boolean_member_with_default (
                    "library_sort_descending", config.library_sort_descending);

                var filters_node = settings.get_member ("search_filters");
                if (filters_node != null && filters_node.get_value_type () == typeof (Json.Object)) {
                    var filters = filters_node.get_object ();
                    config.search_filters.country = filters.get_string_member_with_default ("country", "");
                    config.search_filters.state = filters.get_string_member_with_default ("state", "");
                    config.search_filters.language = filters.get_string_member_with_default ("language", "");
                    config.search_filters.tag = filters.get_string_member_with_default ("tag", "");
                }
            }

            var array_node = obj.get_member ("stations");
            var array = array_node != null && array_node.get_value_type () == typeof (Json.Array)
                ? array_node.get_array () : null;
            if (array != null) {
                for (uint i = 0; i < array.get_length (); i++) {
                    var element = array.get_element (i);
                    if (element == null || element.get_value_type () != typeof (Json.Object))
                        continue;
                    var station = RadioStation.from_json_object (element.get_object ());
                    if (station == null || station.id == "" || station.name == "" ||
                            station.url == "")
                        continue;
                    config.add_station (station);
                }
            }

            return config;
        }

        public void save () throws GLib.Error {
            string dir = GLib.Path.get_dirname (path);
            GLib.DirUtils.create_with_parents (dir, 0755);

            string data = to_json ();
            string tmp = path + ".tmp";
            GLib.FileUtils.set_contents (tmp, data);
            if (GLib.FileUtils.rename (tmp, path) != 0) {
                GLib.FileUtils.remove (tmp);
                throw new GLib.FileError.FAILED ("could not replace config file");
            }
        }

        // Serialization only. The UI path uses ConfigStore to write it without
        // blocking; save() is the synchronous startup/shutdown/test path.
        public string to_json () throws GLib.Error {
            var root = new Json.Object ();
            root.set_int_member ("version", FORMAT_VERSION);

            var settings = new Json.Object ();
            settings.set_double_member ("volume", volume);
            settings.set_boolean_member ("show_technical_info", show_technical_info);
            settings.set_int_member ("window_width", window_width);
            settings.set_int_member ("window_height", window_height);
            settings.set_boolean_member ("maximized", maximized);
            settings.set_int_member ("icon_size", icon_size);
            settings.set_boolean_member ("resume_playback", resume_playback);
            settings.set_boolean_member ("background_playback", background_playback);
            settings.set_boolean_member ("notifications_enabled", notifications_enabled);
            settings.set_boolean_member ("show_status_bar", show_status_bar);
            settings.set_boolean_member ("player_in_header", player_in_header);
            settings.set_string_member ("last_station", last_station_id);
            settings.set_string_member ("cast_device_id", cast_device_id);
            settings.set_string_member ("cast_device_name", cast_device_name);
            settings.set_string_member ("cast_host", cast_host);
            settings.set_int_member ("cast_port", cast_port);
            settings.set_string_member ("cast_loss_action",
                cast_loss_action_to_string (cast_loss_action));
            settings.set_boolean_member ("cast_mode", cast_mode);
            settings.set_boolean_member ("cast_keep_on_quit", cast_keep_on_quit);
            settings.set_boolean_member ("cast_track_titles", cast_track_titles);
            settings.set_int_member ("cast_track_titles_interval",
                cast_track_titles_interval);
            settings.set_string_member ("search_sort", StationSort.search_to_string (search_sort));
            settings.set_string_member ("library_sort",
                StationSort.library_sort_to_string (library_sort));
            settings.set_boolean_member ("library_sort_descending", library_sort_descending);

            var filters = new Json.Object ();
            filters.set_string_member ("country", search_filters.country);
            filters.set_string_member ("state", search_filters.state);
            filters.set_string_member ("language", search_filters.language);
            filters.set_string_member ("tag", search_filters.tag);
            settings.set_object_member ("search_filters", filters);
            root.set_object_member ("settings", settings);

            var array = new Json.Array ();
            for (uint i = 0; i < stations.length; i++)
                array.add_element (stations.get (i).to_json_node ());
            root.set_array_member ("stations", array);

            var node = new Json.Node (Json.NodeType.OBJECT);
            node.set_object (root);

            var generator = new Json.Generator ();
            generator.set_root (node);
            generator.set_pretty (true);
            size_t length;
            return generator.to_data (out length);
        }

        public bool add_station (RadioStation station) {
            if (contains_station (station.id))
                return false;
            stations.add (station);
            return true;
        }

        public bool remove_station (string id) {
            for (uint i = 0; i < stations.length; i++) {
                if (stations.get (i).id == id) {
                    stations.remove_index (i);
                    return true;
                }
            }
            return false;
        }

        public bool move_station (string id, string target_id, bool after) {
            if (id == target_id)
                return false;

            int from = -1;
            int target = -1;
            for (uint i = 0; i < stations.length; i++) {
                if (stations.get (i).id == id)
                    from = (int) i;
                if (stations.get (i).id == target_id)
                    target = (int) i;
            }
            if (from < 0 || target < 0)
                return false;

            var station = stations.get ((uint) from);
            stations.remove_index ((uint) from);

            target = -1;
            for (uint i = 0; i < stations.length; i++) {
                if (stations.get (i).id == target_id) {
                    target = (int) i;
                    break;
                }
            }
            if (target < 0) {
                // Defensive: the target existed before the removal, so this
                // cannot happen today. Restore the station rather than lose it.
                stations.insert (from, station);
                return false;
            }

            int insert_at = target + (after ? 1 : 0);
            stations.insert (insert_at, station);
            // Landing on the old slot is a no-op: the array is identical to
            // before, so the caller need not save it.
            return insert_at != from;
        }

        public bool contains_station (string id) {
            return find_station (id) != null;
        }

        public RadioStation? find_station_by_url (string url) {
            if (url == "")
                return null;
            for (uint i = 0; i < stations.length; i++) {
                var station = stations.get (i);
                if (station.url == url || station.original_url == url)
                    return station;
            }
            return null;
        }

        public ImportSummary import_stations (GLib.GenericArray<RadioStation> incoming) {
            var summary = new ImportSummary ();
            for (uint i = 0; i < incoming.length; i++) {
                var station = incoming.get (i);
                if (station.id == "" || station.name == "" || station.url == "") {
                    summary.skipped++;
                    continue;
                }
                if (find_station (station.id) != null ||
                        find_station_by_url (station.url) != null ||
                        find_station_by_url (station.original_url) != null) {
                    summary.skipped++;
                    continue;
                }
                stations.add (station);
                summary.imported++;
            }
            return summary;
        }

        public RadioStation? find_station (string id) {
            for (uint i = 0; i < stations.length; i++) {
                var station = stations.get (i);
                if (station.id == id)
                    return station;
            }
            return null;
        }
    }
}
