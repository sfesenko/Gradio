// SPDX-License-Identifier: GPL-3.0-or-later

public class Gradio.AddStationMessage : Gradio.Message {
    public RadioStation station;
    public AddStationMessage (RadioStation station) { this.station = station; }
    public override MessageKind kind { get { return MessageKind.ADD_STATION; } }
}

public class Gradio.AddLocalStationMessage : Gradio.Message {
    public RadioStation station;

    public AddLocalStationMessage (RadioStation station) { this.station = station; }

    public override MessageKind kind { get { return MessageKind.ADD_LOCAL_STATION; } }
}

public class Gradio.UpdateLocalStationMessage : Gradio.Message {
    public RadioStation station;

    public UpdateLocalStationMessage (RadioStation station) { this.station = station; }

    public override MessageKind kind { get { return MessageKind.UPDATE_LOCAL_STATION; } }
}

public class Gradio.OpenStationEditorMessage : Gradio.Message {
    public RadioStation? station;

    public OpenStationEditorMessage (RadioStation? station) { this.station = station; }

    public override MessageKind kind { get { return MessageKind.OPEN_STATION_EDITOR; } }
}

public class Gradio.CloseStationEditorMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.CLOSE_STATION_EDITOR; } }
}

public class Gradio.SetLibrarySortMessage : Gradio.Message {
    public LibrarySortMode mode;
    public bool descending;

    public SetLibrarySortMessage (LibrarySortMode mode, bool descending) {
        this.mode = mode;
        this.descending = descending;
    }

    public override MessageKind kind { get { return MessageKind.SET_LIBRARY_SORT; } }
}

public class Gradio.RemoveStationMessage : Gradio.Message {
    public string station_id;
    public RemoveStationMessage (string station_id) { this.station_id = station_id; }
    public override MessageKind kind { get { return MessageKind.REMOVE_STATION; } }
}

public class Gradio.MoveStationMessage : Gradio.Message {
    public string station_id;
    public string target_id;
    public bool after;

    public MoveStationMessage (string station_id, string target_id, bool after) {
        this.station_id = station_id;
        this.target_id = target_id;
        this.after = after;
    }

    public override MessageKind kind { get { return MessageKind.MOVE_STATION; } }
}

public class Gradio.RefreshLibraryMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.REFRESH_LIBRARY; } }
}

public class Gradio.LibraryRefreshedMessage : Gradio.Message {
    public GLib.GenericArray<RadioStation> updated;
    public string[] missing_ids;

    public LibraryRefreshedMessage (GLib.GenericArray<RadioStation> updated,
            string[] missing_ids) {
        this.updated = updated;
        this.missing_ids = missing_ids;
    }

    public override MessageKind kind { get { return MessageKind.LIBRARY_REFRESHED; } }
}

public class Gradio.RequestFaviconsMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.REQUEST_FAVICONS; } }
}

public class Gradio.FaviconLoadedMessage : Gradio.Message {
    public string station_id;
    public string url;
    public string path;

    public FaviconLoadedMessage (string station_id, string url, string path) {
        this.station_id = station_id;
        this.url = url;
        this.path = path;
    }

    public override MessageKind kind { get { return MessageKind.FAVICON_LOADED; } }
}

public class Gradio.FaviconDiscoveredMessage : Gradio.Message {
    public string station_id;
    public string url;

    public FaviconDiscoveredMessage (string station_id, string url) {
        this.station_id = station_id;
        this.url = url;
    }

    public override MessageKind kind { get { return MessageKind.FAVICON_DISCOVERED; } }
}

public class Gradio.ClearFaviconCacheMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.CLEAR_FAVICON_CACHE; } }
}

public class Gradio.VoteStationMessage : Gradio.Message {
    public string station_id;

    public VoteStationMessage (string station_id) { this.station_id = station_id; }

    public override MessageKind kind { get { return MessageKind.VOTE_STATION; } }
}

public class Gradio.VoteSucceededMessage : Gradio.Message {
    public string station_id;
    public RadioStation? station;

    public VoteSucceededMessage (string station_id, RadioStation? station) {
        this.station_id = station_id;
        this.station = station;
    }

    public override MessageKind kind { get { return MessageKind.VOTE_SUCCEEDED; } }
}

public class Gradio.VoteFailedMessage : Gradio.Message {
    public string station_id;
    public string message;

    public VoteFailedMessage (string station_id, string message) {
        this.station_id = station_id;
        this.message = message;
    }

    public override MessageKind kind { get { return MessageKind.VOTE_FAILED; } }
}

public class Gradio.ImportStationsMessage : Gradio.Message {
    public string path;

    public ImportStationsMessage (string path) { this.path = path; }

    public override MessageKind kind { get { return MessageKind.IMPORT_STATIONS; } }
}

public class Gradio.StationsImportedMessage : Gradio.Message {
    public GLib.GenericArray<RadioStation> stations;

    public StationsImportedMessage (GLib.GenericArray<RadioStation> stations) {
        this.stations = stations;
    }

    public override MessageKind kind { get { return MessageKind.STATIONS_IMPORTED; } }
}

public class Gradio.ImportFailedMessage : Gradio.Message {
    public string message;

    public ImportFailedMessage (string message) { this.message = message; }

    public override MessageKind kind { get { return MessageKind.IMPORT_FAILED; } }
}

public class Gradio.ExportStationsMessage : Gradio.Message {
    public string path;

    public ExportStationsMessage (string path) { this.path = path; }

    public override MessageKind kind { get { return MessageKind.EXPORT_STATIONS; } }
}

public class Gradio.ExportSucceededMessage : Gradio.Message {
    public string path;
    public int count;

    public ExportSucceededMessage (string path, int count) {
        this.path = path;
        this.count = count;
    }

    public override MessageKind kind { get { return MessageKind.EXPORT_SUCCEEDED; } }
}

public class Gradio.ExportFailedMessage : Gradio.Message {
    public string message;

    public ExportFailedMessage (string message) { this.message = message; }

    public override MessageKind kind { get { return MessageKind.EXPORT_FAILED; } }
}

public class Gradio.ExportPlaylistMessage : Gradio.Message {
    public string path;

    public ExportPlaylistMessage (string path) { this.path = path; }

    public override MessageKind kind { get { return MessageKind.EXPORT_PLAYLIST; } }
}
