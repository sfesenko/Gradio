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

void test_state_flag_matrix () {
    var player = new PlayerState ();
    player.state = PlaybackState.IDLE;
    assert (!player.playing && !player.playback_stopped && !player.playback_failed);
    player.state = PlaybackState.PLAYING;
    assert (player.playing && !player.playback_stopped && !player.playback_failed);
    player.state = PlaybackState.PAUSED;
    assert (!player.playing && !player.playback_stopped && !player.playback_failed);
    player.state = PlaybackState.STOPPED;
    assert (!player.playing && player.playback_stopped && !player.playback_failed);
    player.state = PlaybackState.FAILED;
    assert (!player.playing && player.playback_stopped && player.playback_failed);
    player.state = PlaybackState.RECONNECTING;
    assert (!player.playing && !player.playback_stopped && !player.playback_failed);
}

void test_transitions_and_stopped_preservation () {
    var player = new PlayerState ();
    player.mark_playing ();
    assert (player.playing);
    player.mark_paused ();
    assert (player.state == PlaybackState.PAUSED);
    player.mark_stopped ();
    player.mark_reconnecting ();
    assert (player.state == PlaybackState.STOPPED); // stopped stays stopped
    player.mark_failed ();
    player.mark_reconnecting ();
    assert (player.state == PlaybackState.STOPPED); // failed clears to stopped
    player.mark_playing ();
    player.mark_reconnecting ();
    assert (player.state == PlaybackState.RECONNECTING);
    player.mark_playing ();
    player.note_pipeline_stopped ();
    assert (player.state == PlaybackState.PAUSED);
}

void test_note_pipeline_stopped_preserves_stop_and_failure () {
    var player = new PlayerState ();
    player.mark_stopped ();
    player.note_pipeline_stopped ();
    assert (player.state == PlaybackState.STOPPED);
    assert (player.playback_stopped);
    assert (!player.playback_failed);

    player.mark_failed ();
    player.note_pipeline_stopped ();
    assert (player.state == PlaybackState.FAILED);
    assert (player.playback_stopped);
    assert (player.playback_failed);
}

int main (string[] args) {
    GLib.Test.init (ref args);
    GLib.Test.add_func ("/player-state/defaults", test_defaults);
    GLib.Test.add_func ("/player-state/state-flag-matrix", test_state_flag_matrix);
    GLib.Test.add_func ("/player-state/transitions-and-stopped-preservation", test_transitions_and_stopped_preservation);
    GLib.Test.add_func ("/player-state/note-pipeline-stopped-preserves-stop-and-failure", test_note_pipeline_stopped_preserves_stop_and_failure);
    return GLib.Test.run ();
}
