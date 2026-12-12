// SPDX-License-Identifier: GPL-3.0-or-later

public enum Gradio.PlaybackState {
    IDLE,
    PLAYING,
    PAUSED,
    STOPPED,
    FAILED,
    RECONNECTING
}

// Playback state shared by the local player and the cast session.
public class Gradio.PlayerState {
    public PlaybackState state = PlaybackState.IDLE;
    public RadioStation? station = null;
    public PlaybackTarget target = PlaybackTarget.LOCAL;
    public string stream_url = "";
    public string stream_title = "";
    public int stream_bitrate = 0;
    // Transient playback text shown on the player's track line
    // ("Connecting…", "Reconnecting…", error messages).
    public string status = "";
    public string[] track_history = {};
    public string last_notified_title = "";

    // Derived flags for MPRIS, the view, and recovery paths; state is the
    // source of truth.
    public bool playing {
        get { return state == PlaybackState.PLAYING; }
    }

    // True for an explicit stop (stop button, MPRIS Stop, station removal) or
    // a failure, unlike a pause; MPRIS reports "Stopped".
    public bool playback_stopped {
        get {
            return state == PlaybackState.STOPPED ||
                state == PlaybackState.FAILED;
        }
    }

    public bool playback_failed {
        get { return state == PlaybackState.FAILED; }
    }

    public void mark_playing () {
        state = PlaybackState.PLAYING;
    }

    public void mark_paused () {
        state = PlaybackState.PAUSED;
    }

    public void mark_stopped () {
        state = PlaybackState.STOPPED;
    }

    public void mark_failed () {
        state = PlaybackState.FAILED;
    }

    // The pipeline stopped on its own. A stop/failure keeps its reason; a
    // pipeline that was playing is a pause (live radio cannot buffer).
    public void note_pipeline_stopped () {
        if (state == PlaybackState.STOPPED || state == PlaybackState.FAILED)
            return;
        state = PlaybackState.PAUSED;
    }

    // A re-attach keeps an explicit stop visible and turns a failure into a
    // stop.
    public void mark_reconnecting () {
        if (state == PlaybackState.STOPPED || state == PlaybackState.FAILED) {
            state = PlaybackState.STOPPED;
            return;
        }
        state = PlaybackState.RECONNECTING;
    }
}
