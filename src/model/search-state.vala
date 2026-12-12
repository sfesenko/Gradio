// SPDX-License-Identifier: GPL-3.0-or-later

namespace Gradio {
    public class SearchState {
        public string query = "";
        public bool active = false;
        public bool searching = false;
        public string? error = null;
        public uint generation = 0;
        public GLib.GenericArray<RadioStation> results =
            new GLib.GenericArray<RadioStation> ();
        public string[] filter_countries = {};
        public string[] filter_languages = {};
        public string[] filter_tags = {};
    }

    public class DiscoverState {
        public GLib.GenericArray<RadioStation> popular =
            new GLib.GenericArray<RadioStation> ();
        public GLib.GenericArray<RadioStation> new_stations =
            new GLib.GenericArray<RadioStation> ();
        public bool loading = false;
        public string? error = null;
        public uint generation = 0;
        public int pending = 0;

        public bool has_results () {
            return popular.length > 0 || new_stations.length > 0;
        }

        public bool should_show_error () {
            return error != null && !has_results ();
        }
    }
}
