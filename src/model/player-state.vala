// SPDX-License-Identifier: GPL-3.0-or-later

// Playback state shared by the local player and the cast session.
public class Gradio.PlayerState {
    public RadioStation? station = null;
    public bool playing = false;
    // True after an explicit stop (stop button, MPRIS Stop, station removal)
    // as opposed to a pause/toggle; MPRIS reports "Stopped" for this state.
    public bool playback_stopped = false;
    public bool playback_failed = false;
    public PlaybackTarget target = PlaybackTarget.LOCAL;
    public string stream_url = "";
    public string stream_title = "";
    public int stream_bitrate = 0;
    // Transient playback text shown on the player's track line
    // ("Connecting…", "Reconnecting…", error messages).
    public string status = "";
    public string[] track_history = {};
    public string last_notified_title = "";
}
