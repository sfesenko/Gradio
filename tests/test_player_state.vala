// SPDX-License-Identifier: GPL-3.0-or-later

using Gradio;

void test_defaults () {
    var player = new PlayerState ();
    assert (player.station == null);
    assert (!player.playing);
    assert (!player.playback_stopped);
    assert (!player.playback_failed);
    assert (player.target == PlaybackTarget.LOCAL);
    assert (player.stream_url == "");
    assert (player.stream_title == "");
    assert (player.stream_bitrate == 0);
    assert (player.status == "");
    assert (player.track_history.length == 0);
    assert (player.last_notified_title == "");
}

int main (string[] args) {
    GLib.Test.init (ref args);
    GLib.Test.add_func ("/player-state/defaults", test_defaults);
    return GLib.Test.run ();
}
