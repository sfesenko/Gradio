// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Sergii Fesenko

using Gradio;
using Cast;

void test_remove_current_station () {
    var model = make_model ();
    var commands = new RecordingCommands ();
    var station = make_station ("u1");
    model.config.add_station (station);
    model.player.station = station;
    model.player.stream_url = station.url;
    model.player.state = PlaybackState.PLAYING;
    model.details_visible = true;
    model.details_station = station;

    var cmd = updateModel (new RemoveStationMessage ("u1"), model, commands);
    assert (cmd != null);
    assert (model.player.station == null);
    assert (model.player.stream_url == "");
    assert (model.player.playing == false);
    assert (model.details_visible == false);
    assert (model.details_station == null);

    Elmish.Cmd.exec<Gradio.Message> ((message) => {}, cmd);
    assert (commands.stop_calls == 1);
    assert (commands.release_sleep_calls == 1);
    assert (commands.save_calls == 1);
}

int main (string[] args) {
    Test.init (ref args);

    Test.add_func ("/update/remove_current_station", test_remove_current_station);
    register_shell_tests ();
    register_player_tests ();
    register_library_tests ();
    register_cast_tests ();
    register_search_tests ();

    return Test.run ();
}
