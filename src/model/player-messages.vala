// SPDX-License-Identifier: GPL-3.0-or-later

public class Gradio.PlayStationMessage : Gradio.Message {
    public RadioStation station;
    public PlayStationMessage (RadioStation station) { this.station = station; }
    public override MessageKind kind { get { return MessageKind.PLAY_STATION; } }
}

public class Gradio.TogglePlayMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.TOGGLE_PLAY; } }
}

public class Gradio.PlayerStateChangedMessage : Gradio.Message {
    public bool playing;
    public PlayerStateChangedMessage (bool playing) { this.playing = playing; }
    public override MessageKind kind { get { return MessageKind.PLAYER_STATE_CHANGED; } }
}

public class Gradio.PlayerMetadataChangedMessage : Gradio.Message {
    public string title;
    public int bitrate;
    public PlayerMetadataChangedMessage (string title, int bitrate) {
        this.title = title;
        this.bitrate = bitrate;
    }
    public override MessageKind kind { get { return MessageKind.PLAYER_METADATA_CHANGED; } }
}

public class Gradio.PlayerErrorMessage : Gradio.Message {
    public string message;
    public PlayerErrorMessage (string message) { this.message = message; }
    public override MessageKind kind { get { return MessageKind.PLAYER_ERROR; } }
}

public class Gradio.PlayerReconnectingMessage : Gradio.Message {
    public string message;
    public PlayerReconnectingMessage (string message) { this.message = message; }
    public override MessageKind kind { get { return MessageKind.PLAYER_RECONNECTING; } }
}

public class Gradio.StopPlaybackMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.STOP_PLAYBACK; } }
}

public class Gradio.PlayLocalMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.PLAY_LOCAL; } }
}
