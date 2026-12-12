// SPDX-License-Identifier: GPL-3.0-or-later

namespace Gradio {

    public interface ConfigCommands : GLib.Object {
        public abstract Elmish.Cmd<Message>? save_config ();
    }

    public interface FaviconCommands : GLib.Object {
        public abstract Elmish.Cmd<Message>? load_favicons (GLib.GenericArray<RadioStation> stations);
    }

    public interface SleepCommands : GLib.Object {
        public abstract Elmish.Cmd<Message>? inhibit_sleep ();
        public abstract Elmish.Cmd<Message>? release_sleep ();
    }

    public interface VolumeCommands : GLib.Object {
        public abstract Elmish.Cmd<Message>? set_volume (double volume);
    }

    public interface SearchCommands : GLib.Object, ConfigCommands, FaviconCommands {
        public abstract Elmish.Cmd<Message>? search (string query, uint generation);
        public abstract Elmish.Cmd<Message>? discover (uint generation);
        public abstract Elmish.Cmd<Message>? discover_server ();
        public abstract Elmish.Cmd<Message>? load_filter_options ();
    }

    public interface LibraryCommands : GLib.Object, ConfigCommands, FaviconCommands {
        public abstract Elmish.Cmd<Message>? clear_favicon_cache ();
        public abstract Elmish.Cmd<Message>? export_playlist (GLib.GenericArray<RadioStation> stations, string path);
        public abstract Elmish.Cmd<Message>? export_stations (GLib.GenericArray<RadioStation> stations, string path);
        public abstract Elmish.Cmd<Message>? import_stations (string path);
        public abstract Elmish.Cmd<Message>? refresh_library (GLib.GenericArray<RadioStation> stations);
        public abstract Elmish.Cmd<Message>? vote (string station_id);
    }

    public interface PlayerCommands : GLib.Object, SleepCommands {
        public abstract Elmish.Cmd<Message>? notify_error (string message);
        public abstract Elmish.Cmd<Message>? notify_now_playing (string station_name, string title);
    }

    public interface CastCommands : GLib.Object, ConfigCommands, SleepCommands, VolumeCommands {
        public abstract Elmish.Cmd<Message>? adopt_cast (string device_id, string host, int port, string url);
        public abstract Elmish.Cmd<Message>? cast (string device_id, string host, int port, string url);
        public abstract Elmish.Cmd<Message>? discover_cast ();
        public abstract Elmish.Cmd<Message>? set_cast_metadata_interval (int seconds);
        public abstract Elmish.Cmd<Message>? start_cast_metadata (string device_id, string url);
        public abstract Elmish.Cmd<Message>? stop_cast (string device_id, string host, int port);
        public abstract Elmish.Cmd<Message>? stop_cast_metadata ();
        public abstract Elmish.Cmd<Message>? sync_cast (string device_id, string host, int port);
    }

    public interface ShellCommands : GLib.Object, ConfigCommands, VolumeCommands {
        public abstract Elmish.Cmd<Message>? background_on_close ();
        public abstract Elmish.Cmd<Message>? quit_application ();
        public abstract Elmish.Cmd<Message>? release_background ();
        public abstract Elmish.Cmd<Message>? set_cast_volume (double volume);
    }

    public class Commands : GLib.Object, ConfigCommands, FaviconCommands, SleepCommands,
            VolumeCommands, SearchCommands, LibraryCommands, PlayerCommands, CastCommands,
            ShellCommands {
        public virtual Elmish.Cmd<Message>? search (string query, uint generation) { return null; }
        public virtual Elmish.Cmd<Message>? play (RadioStation station) { return null; }
        public virtual Elmish.Cmd<Message>? stop () { return null; }
        public virtual Elmish.Cmd<Message>? set_volume (double volume) { return null; }
        public virtual Elmish.Cmd<Message>? set_cast_volume (double volume) { return null; }
        public virtual Elmish.Cmd<Message>? save_config () { return null; }
        public virtual Elmish.Cmd<Message>? load_favicons (GLib.GenericArray<RadioStation> stations) { return null; }
        public virtual Elmish.Cmd<Message>? clear_favicon_cache () { return null; }
        public virtual Elmish.Cmd<Message>? vote (string station_id) { return null; }
        public virtual Elmish.Cmd<Message>? notify_error (string message) { return null; }
        public virtual Elmish.Cmd<Message>? import_stations (string path) { return null; }
        public virtual Elmish.Cmd<Message>? export_stations (GLib.GenericArray<RadioStation> stations, string path) { return null; }
        public virtual Elmish.Cmd<Message>? export_playlist (GLib.GenericArray<RadioStation> stations, string path) { return null; }
        public virtual Elmish.Cmd<Message>? load_filter_options () { return null; }
        public virtual Elmish.Cmd<Message>? refresh_library (GLib.GenericArray<RadioStation> stations) { return null; }
        public virtual Elmish.Cmd<Message>? discover_server () { return null; }
        public virtual Elmish.Cmd<Message>? discover (uint generation) { return null; }
        public virtual Elmish.Cmd<Message>? report_click (string station_id) { return null; }
        public virtual Elmish.Cmd<Message>? background_on_close () { return null; }
        public virtual Elmish.Cmd<Message>? quit_application () { return null; }
        public virtual Elmish.Cmd<Message>? release_background () { return null; }
        public virtual Elmish.Cmd<Message>? inhibit_sleep () { return null; }
        public virtual Elmish.Cmd<Message>? release_sleep () { return null; }
        public virtual Elmish.Cmd<Message>? notify_now_playing (string station_name, string title) { return null; }
    public virtual Elmish.Cmd<Message>? discover_cast () { return null; }
    public virtual Elmish.Cmd<Message>? cast (string device_id, string host, int port, string url) { return null; }
    public virtual Elmish.Cmd<Message>? stop_cast (string device_id, string host, int port) { return null; }
    public virtual Elmish.Cmd<Message>? sync_cast (string device_id, string host, int port) { return null; }
    public virtual Elmish.Cmd<Message>? adopt_cast (string device_id, string host, int port, string url) { return null; }
    public virtual Elmish.Cmd<Message>? pause_cast (string device_id) { return null; }
    public virtual Elmish.Cmd<Message>? resume_cast (string device_id) { return null; }
    // Layer 2: silent local reader of the casted stream for track metadata.
    public virtual Elmish.Cmd<Message>? start_cast_metadata (string device_id, string url) { return null; }
    public virtual Elmish.Cmd<Message>? stop_cast_metadata () { return null; }
    public virtual Elmish.Cmd<Message>? set_cast_metadata_interval (int seconds) { return null; }

        public static Elmish.Cmd<Message>? chain (Elmish.Cmd<Message>? first, Elmish.Cmd<Message>? second) {
            if (first == null)
                return second;
            if (second == null)
                return first;
            return new Elmish.Cmd<Message> ((dispatch) => {
                Elmish.Cmd.exec<Message> (dispatch, first);
            }, second);
        }
    }
}
