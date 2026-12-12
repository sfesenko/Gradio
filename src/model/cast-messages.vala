// SPDX-License-Identifier: GPL-3.0-or-later

using Cast;

public class Gradio.SetCastLossActionMessage : Gradio.Message {
    public CastLossAction action;

    public SetCastLossActionMessage (CastLossAction action) { this.action = action; }

    public override MessageKind kind { get { return MessageKind.SET_CAST_LOSS_ACTION; } }
}

public class Gradio.DiscoverCastDevicesMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.DISCOVER_CAST_DEVICES; } }
}

public class Gradio.CastDevicesDiscoveredMessage : Gradio.Message {
    public CastDevice[] devices;

    public CastDevicesDiscoveredMessage (CastDevice[] devices) { this.devices = devices; }

    public override MessageKind kind { get { return MessageKind.CAST_DEVICES_DISCOVERED; } }
}

public class Gradio.CastDiscoveryFailedMessage : Gradio.Message {
    public string error;

    public CastDiscoveryFailedMessage (string error) { this.error = error; }

    public override MessageKind kind { get { return MessageKind.CAST_DISCOVERY_FAILED; } }
}

public class Gradio.SelectCastDeviceMessage : Gradio.Message {
    public string device_id;
    public string device_name;
    public string device_host;
    public int device_port;

    public SelectCastDeviceMessage (string device_id, string device_name,
            string device_host, int device_port) {
        this.device_id = device_id;
        this.device_name = device_name;
        this.device_host = device_host;
        this.device_port = device_port;
    }

    public override MessageKind kind { get { return MessageKind.SELECT_CAST_DEVICE; } }
}

public class Gradio.CastToSelectedMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.CAST_TO_SELECTED; } }
}

public class Gradio.CastStartedMessage : Gradio.Message {
    public string device_id;

    public CastStartedMessage (string device_id) { this.device_id = device_id; }

    public override MessageKind kind { get { return MessageKind.CAST_STARTED; } }
}

public class Gradio.CastStoppedMessage : Gradio.Message {
    public string device_id;

    public CastStoppedMessage (string device_id) { this.device_id = device_id; }

    public override MessageKind kind { get { return MessageKind.CAST_STOPPED; } }
}

public class Gradio.CastFailedMessage : Gradio.Message {
    public string device_id;
    public string error;

    public CastFailedMessage (string device_id, string error) {
        this.device_id = device_id;
        this.error = error;
    }

    public override MessageKind kind { get { return MessageKind.CAST_FAILED; } }
}

// The socket dropped but the receiver may still be playing: re-probe instead.
public class Gradio.CastLostMessage : Gradio.Message {
    public string device_id;
    public string error;

    public CastLostMessage (string device_id, string error) {
        this.device_id = device_id;
        this.error = error;
    }

    public override MessageKind kind { get { return MessageKind.CAST_LOST; } }
}

public class Gradio.CastSenderLostMessage : Gradio.Message {
    public string device_id;
    public int64 at_us;

    public CastSenderLostMessage (string device_id, int64 at_us) {
        this.device_id = device_id;
        this.at_us = at_us;
    }

    public override MessageKind kind { get { return MessageKind.CAST_SENDER_LOST; } }
}

// The receiver's volume, used to mirror changes made on another sender.
public class Gradio.CastVolumeMessage : Gradio.Message {
    public string device_id;
    public double volume;

    public CastVolumeMessage (string device_id, double volume) {
        this.device_id = device_id;
        this.volume = volume;
    }

    public override MessageKind kind { get { return MessageKind.CAST_VOLUME; } }
}

public class Gradio.CastPausedMessage : Gradio.Message {
    public string device_id;

    public CastPausedMessage (string device_id) { this.device_id = device_id; }

    public override MessageKind kind { get { return MessageKind.CAST_PAUSED; } }
}

public class Gradio.CastBufferingMessage : Gradio.Message {
    public string device_id;

    public CastBufferingMessage (string device_id) { this.device_id = device_id; }

    public override MessageKind kind { get { return MessageKind.CAST_BUFFERING; } }
}

public class Gradio.StopCastMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.STOP_CAST; } }
}

public class Gradio.SyncCastSessionMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.SYNC_CAST_SESSION; } }
}

public class Gradio.CastSessionDetectedMessage : Gradio.Message {
    public string device_id;
    public string content_id;
    public string player_state;
    public string title;
    public string app_name;

    public CastSessionDetectedMessage (string device_id, string content_id,
            string player_state, string title, string app_name) {
        this.device_id = device_id;
        this.content_id = content_id;
        this.player_state = player_state;
        this.title = title;
        this.app_name = app_name;
    }

    public override MessageKind kind { get { return MessageKind.CAST_SESSION_DETECTED; } }
}

public class Gradio.CastAdoptedMessage : Gradio.Message {
    public string device_id;
    public string player_state;

    public CastAdoptedMessage (string device_id, string player_state) {
        this.device_id = device_id;
        this.player_state = player_state;
    }

    public override MessageKind kind { get { return MessageKind.CAST_ADOPTED; } }
}

public class Gradio.CastAdoptFailedMessage : Gradio.Message {
    public string device_id;

    public CastAdoptFailedMessage (string device_id) { this.device_id = device_id; }

    public override MessageKind kind { get { return MessageKind.CAST_ADOPT_FAILED; } }
}

public class Gradio.CastMetadataMessage : Gradio.Message {
    public string device_id;
    public string title;

    public CastMetadataMessage (string device_id, string title) {
        this.device_id = device_id;
        this.title = title;
    }

    public override MessageKind kind { get { return MessageKind.CAST_METADATA; } }
}

public class Gradio.SetCastKeepOnQuitMessage : Gradio.Message {
    public bool enabled;

    public SetCastKeepOnQuitMessage (bool enabled) { this.enabled = enabled; }

    public override MessageKind kind { get { return MessageKind.SET_CAST_KEEP_ON_QUIT; } }
}

public class Gradio.SetCastTrackTitlesMessage : Gradio.Message {
    public bool enabled;

    public SetCastTrackTitlesMessage (bool enabled) { this.enabled = enabled; }

    public override MessageKind kind { get { return MessageKind.SET_CAST_TRACK_TITLES; } }
}

public class Gradio.SetCastTrackTitlesIntervalMessage : Gradio.Message {
    public int seconds;

    public SetCastTrackTitlesIntervalMessage (int seconds) {
        this.seconds = seconds;
    }

    public override MessageKind kind { get { return MessageKind.SET_CAST_TRACK_TITLES_INTERVAL; } }
}
