// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Sergii Fesenko

using Gradio;

class RecordingCommands : Gradio.Commands {
    public int search_calls = 0;
    public int play_calls = 0;
    public int stop_calls = 0;
    public int set_volume_calls = 0;
    public int save_calls = 0;
    public int favicon_calls = 0;
    public int clear_favicon_calls = 0;
    public int vote_calls = 0;
    public int notify_calls = 0;
    public int import_calls = 0;
    public int export_calls = 0;
    public string last_import_path = "";
    public string last_export_path = "";
    public int last_export_count = 0;
    public int playlist_calls = 0;
    public string last_playlist_path = "";
    public int last_playlist_count = 0;
    public int filter_option_calls = 0;
    public int refresh_calls = 0;
    public int last_refresh_count = 0;
    public int discover_server_calls = 0;
    public int discover_calls = 0;
    public uint last_discover_generation = 0;
    public int report_click_calls = 0;
    public string last_report_click_id = "";
    public string last_vote_id = "";
    public string last_notification = "";
    public string last_query = "";
    public uint last_generation = 0;
    public double last_volume = -1;
    public GLib.GenericArray<RadioStation> last_favicon_stations = new GLib.GenericArray<RadioStation> ();
    public int background_calls = 0;
    public int quit_calls = 0;
    public int release_background_calls = 0;
    public int inhibit_sleep_calls = 0;
    public int release_sleep_calls = 0;
    public int now_playing_calls = 0;
    public string last_now_playing_station = "";
    public string last_now_playing_title = "";

    private Elmish.Cmd<Gradio.Message> dummy () {
        return new Elmish.Cmd<Gradio.Message> ((dispatch) => {});
    }

    public override Elmish.Cmd<Gradio.Message>? search (string query, uint generation) {
        search_calls++;
        last_query = query;
        last_generation = generation;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? play (RadioStation station) {
        play_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? stop () {
        stop_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? set_volume (double volume) {
        set_volume_calls++;
        last_volume = volume;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? save_config () {
        save_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? load_favicons (GLib.GenericArray<RadioStation> stations) {
        favicon_calls++;
        last_favicon_stations = new GLib.GenericArray<RadioStation> ();
        for (uint i = 0; i < stations.length; i++)
            last_favicon_stations.add (stations.get (i));
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? clear_favicon_cache () {
        clear_favicon_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? vote (string station_id) {
        vote_calls++;
        last_vote_id = station_id;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? notify_error (string message) {
        notify_calls++;
        last_notification = message;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? import_stations (string path) {
        import_calls++;
        last_import_path = path;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? export_stations (GLib.GenericArray<RadioStation> stations, string path) {
        export_calls++;
        last_export_path = path;
        last_export_count = (int) stations.length;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? export_playlist (GLib.GenericArray<RadioStation> stations, string path) {
        playlist_calls++;
        last_playlist_path = path;
        last_playlist_count = (int) stations.length;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? load_filter_options () {
        filter_option_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? refresh_library (GLib.GenericArray<RadioStation> stations) {
        refresh_calls++;
        last_refresh_count = (int) stations.length;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? discover_server () {
        discover_server_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? discover (uint generation) {
        discover_calls++;
        last_discover_generation = generation;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? report_click (string station_id) {
        report_click_calls++;
        last_report_click_id = station_id;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? background_on_close () {
        background_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? quit_application () {
        quit_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? release_background () {
        release_background_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? inhibit_sleep () {
        inhibit_sleep_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? release_sleep () {
        release_sleep_calls++;
        return dummy ();
    }

    public override Elmish.Cmd<Gradio.Message>? notify_now_playing (string station_name, string title) {
        now_playing_calls++;
        last_now_playing_station = station_name;
        last_now_playing_title = title;
        return dummy ();
    }
}

AppModel make_model () {
    return new AppModel (new AppConfig ("/tmp/gradio-test-config.json"));
}

RadioStation make_station (string id) {
    var station = new RadioStation ();
    station.id = id;
    station.name = id;
    station.url = "https://example.test/" + id;
    station.favicon = "https://example.test/" + id + ".png";
    return station;
}
