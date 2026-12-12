// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Sergii Fesenko

using Cast;
public enum Gradio.ViewMode {
    LIBRARY,
    ADD_STATION
}

public enum Gradio.DiscoverMode {
    POPULAR,
    NEW
}

public enum Gradio.CastStatus {
    IDLE,
    DISCOVERING,
    READY,
    CONNECTING,
    PLAYING,
    BUFFERING,
    PAUSED,
    STOPPED,
    FAILED,
    LOST
}

public enum Gradio.CastLossAction {
    WAIT,
    PLAY_LOCAL
}

public enum Gradio.PlaybackTarget {
    LOCAL,
    CAST
}

public enum Gradio.MessageKind {
    SET_VIEW,
    SEARCH_REQUESTED,
    SEARCH_RESULTS,
    SEARCH_FAILED,
    ADD_STATION,
    ADD_LOCAL_STATION,
    UPDATE_LOCAL_STATION,
    OPEN_STATION_EDITOR,
    CLOSE_STATION_EDITOR,
    SET_LIBRARY_SORT,
    REFRESH_LIBRARY,
    LIBRARY_REFRESHED,
    REMOVE_STATION,
    MOVE_STATION,
    PLAY_STATION,
    TOGGLE_PLAY,
    PLAYER_STATE_CHANGED,
    PLAYER_METADATA_CHANGED,
    PLAYER_ERROR,
    PLAYER_RECONNECTING,
    SHOW_DETAILS,
    HIDE_DETAILS,
    SET_VOLUME,
    SET_SHOW_TECHNICAL_INFO,
    CONFIG_SAVE_FAILED,
    REQUEST_FAVICONS,
    FAVICON_LOADED,
    CLEAR_FAVICON_CACHE,
    WINDOW_GEOMETRY_CHANGED,
    SET_ICON_SIZE,
    SET_SEARCH_SORT_MODE,
    SET_SEARCH_FILTER,
    FAVICON_DISCOVERED,
    VOTE_STATION,
    VOTE_SUCCEEDED,
    VOTE_FAILED,
    STOP_PLAYBACK,
    IMPORT_STATIONS,
    STATIONS_IMPORTED,
    IMPORT_FAILED,
    EXPORT_STATIONS,
    EXPORT_SUCCEEDED,
    EXPORT_FAILED,
    EXPORT_PLAYLIST,
    SET_RESUME_PLAYBACK,
    RESTORE_LAST_STATION,
    REQUEST_FILTER_OPTIONS,
    FILTER_OPTIONS_LOADED,
    DISCOVER_SERVER,
    SERVER_DISCOVERED,
    SERVER_DISCOVERY_FAILED,
    REQUEST_DISCOVER,
    DISCOVER_RESULTS,
    DISCOVER_FAILED,
    SET_BACKGROUND_PLAYBACK,
    WINDOW_CLOSE_REQUESTED,
    WINDOW_RAISED,
    SET_NOTIFICATIONS,
    SET_SHOW_STATUS_BAR,
    SET_PLAYER_IN_HEADER,
    DISCOVER_CAST_DEVICES,
    CAST_DEVICES_DISCOVERED,
    CAST_DISCOVERY_FAILED,
    SELECT_CAST_DEVICE,
    CAST_TO_SELECTED,
    CAST_STARTED,
    CAST_STOPPED,
    CAST_FAILED,
    CAST_LOST,
    CAST_SENDER_LOST,
    CAST_VOLUME,
    CAST_PAUSED,
    CAST_BUFFERING,
    STOP_CAST,
    PLAY_LOCAL,
    SET_CAST_LOSS_ACTION,
    SYNC_CAST_SESSION,
    CAST_SESSION_DETECTED,
    CAST_ADOPTED,
    CAST_ADOPT_FAILED,
    CAST_METADATA,
    SET_CAST_KEEP_ON_QUIT,
    SET_CAST_TRACK_TITLES,
    SET_CAST_TRACK_TITLES_INTERVAL
}

public abstract class Gradio.Message {
    public abstract MessageKind kind { get; }
}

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

// The socket dropped but the receiver may still be playing: re-probe instead.
// The receiver's volume, used to mirror changes made on another sender.
