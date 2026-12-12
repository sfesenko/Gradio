// SPDX-License-Identifier: GPL-3.0-or-later

public class Gradio.SetViewMessage : Gradio.Message {
    public ViewMode view;
    public SetViewMessage (ViewMode view) { this.view = view; }
    public override MessageKind kind { get { return MessageKind.SET_VIEW; } }
}

public class Gradio.ShowDetailsMessage : Gradio.Message {
    public RadioStation? station;
    public ShowDetailsMessage (RadioStation? station) { this.station = station; }
    public override MessageKind kind { get { return MessageKind.SHOW_DETAILS; } }
}

public class Gradio.HideDetailsMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.HIDE_DETAILS; } }
}

public class Gradio.SetVolumeMessage : Gradio.Message {
    public double volume;
    public SetVolumeMessage (double volume) { this.volume = volume; }
    public override MessageKind kind { get { return MessageKind.SET_VOLUME; } }
}

public class Gradio.SetShowTechnicalInfoMessage : Gradio.Message {
    public bool enabled;
    public SetShowTechnicalInfoMessage (bool enabled) { this.enabled = enabled; }
    public override MessageKind kind { get { return MessageKind.SET_SHOW_TECHNICAL_INFO; } }
}

public class Gradio.ConfigSaveFailedMessage : Gradio.Message {
    public string message;
    public ConfigSaveFailedMessage (string message) { this.message = message; }
    public override MessageKind kind { get { return MessageKind.CONFIG_SAVE_FAILED; } }
}

public class Gradio.WindowGeometryChangedMessage : Gradio.Message {
    public int width;
    public int height;
    public bool maximized;

    public WindowGeometryChangedMessage (int width, int height, bool maximized) {
        this.width = width;
        this.height = height;
        this.maximized = maximized;
    }

    public override MessageKind kind { get { return MessageKind.WINDOW_GEOMETRY_CHANGED; } }
}

public class Gradio.SetIconSizeMessage : Gradio.Message {
    public int size;

    public SetIconSizeMessage (int size) { this.size = size; }

    public override MessageKind kind { get { return MessageKind.SET_ICON_SIZE; } }
}

public class Gradio.SetResumePlaybackMessage : Gradio.Message {
    public bool enabled;

    public SetResumePlaybackMessage (bool enabled) { this.enabled = enabled; }

    public override MessageKind kind { get { return MessageKind.SET_RESUME_PLAYBACK; } }
}

public class Gradio.RestoreLastStationMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.RESTORE_LAST_STATION; } }
}

public class Gradio.SetBackgroundPlaybackMessage : Gradio.Message {
    public bool enabled;

    public SetBackgroundPlaybackMessage (bool enabled) { this.enabled = enabled; }

    public override MessageKind kind { get { return MessageKind.SET_BACKGROUND_PLAYBACK; } }
}

public class Gradio.WindowCloseRequestedMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.WINDOW_CLOSE_REQUESTED; } }
}

public class Gradio.WindowRaisedMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.WINDOW_RAISED; } }
}

public class Gradio.SetNotificationsMessage : Gradio.Message {
    public bool enabled;

    public SetNotificationsMessage (bool enabled) { this.enabled = enabled; }

    public override MessageKind kind { get { return MessageKind.SET_NOTIFICATIONS; } }
}

public class Gradio.SetShowStatusBarMessage : Gradio.Message {
    public bool enabled;

    public SetShowStatusBarMessage (bool enabled) { this.enabled = enabled; }

    public override MessageKind kind { get { return MessageKind.SET_SHOW_STATUS_BAR; } }
}

public class Gradio.SetPlayerInHeaderMessage : Gradio.Message {
    public bool enabled;

    public SetPlayerInHeaderMessage (bool enabled) { this.enabled = enabled; }

    public override MessageKind kind { get { return MessageKind.SET_PLAYER_IN_HEADER; } }
}
