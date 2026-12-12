// SPDX-License-Identifier: GPL-3.0-or-later

public class Gradio.SearchRequestedMessage : Gradio.Message {
    public string query;
    public SearchRequestedMessage (string query) { this.query = query; }
    public override MessageKind kind { get { return MessageKind.SEARCH_REQUESTED; } }
}

public class Gradio.SearchResultsMessage : Gradio.Message {
    public GLib.GenericArray<RadioStation> stations;
    public uint generation;
    public SearchResultsMessage (GLib.GenericArray<RadioStation> stations, uint generation) {
        this.stations = stations;
        this.generation = generation;
    }
    public override MessageKind kind { get { return MessageKind.SEARCH_RESULTS; } }
}

public class Gradio.SearchFailedMessage : Gradio.Message {
    public string message;
    public uint generation;
    public SearchFailedMessage (string message, uint generation) {
        this.message = message;
        this.generation = generation;
    }
    public override MessageKind kind { get { return MessageKind.SEARCH_FAILED; } }
}

public class Gradio.SetSearchSortModeMessage : Gradio.Message {
    public SearchSortMode mode;

    public SetSearchSortModeMessage (SearchSortMode mode) { this.mode = mode; }

    public override MessageKind kind { get { return MessageKind.SET_SEARCH_SORT_MODE; } }
}

public class Gradio.SetSearchFilterMessage : Gradio.Message {
    public SearchFilterKind field;
    public string value;

    public SetSearchFilterMessage (SearchFilterKind field, string value) {
        this.field = field;
        this.value = value;
    }

    public override MessageKind kind { get { return MessageKind.SET_SEARCH_FILTER; } }
}

public class Gradio.RequestFilterOptionsMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.REQUEST_FILTER_OPTIONS; } }
}

public class Gradio.FilterOptionsLoadedMessage : Gradio.Message {
    public SearchFilterKind field;
    public string[] names;

    public FilterOptionsLoadedMessage (SearchFilterKind field, string[] names) {
        this.field = field;
        this.names = names;
    }

    public override MessageKind kind { get { return MessageKind.FILTER_OPTIONS_LOADED; } }
}

public class Gradio.RequestDiscoverMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.REQUEST_DISCOVER; } }
}

public class Gradio.DiscoverServerMessage : Gradio.Message {
    public override MessageKind kind { get { return MessageKind.DISCOVER_SERVER; } }
}

public class Gradio.ServerDiscoveredMessage : Gradio.Message {
    public string api_base;

    public ServerDiscoveredMessage (string api_base) { this.api_base = api_base; }

    public override MessageKind kind { get { return MessageKind.SERVER_DISCOVERED; } }
}

public class Gradio.ServerDiscoveryFailedMessage : Gradio.Message {
    public string message;

    public ServerDiscoveryFailedMessage (string message) { this.message = message; }

    public override MessageKind kind { get { return MessageKind.SERVER_DISCOVERY_FAILED; } }
}

public class Gradio.DiscoverResultsMessage : Gradio.Message {
    public DiscoverMode mode;
    public GLib.GenericArray<RadioStation> stations;
    public uint generation;

    public DiscoverResultsMessage (DiscoverMode mode,
            GLib.GenericArray<RadioStation> stations, uint generation) {
        this.mode = mode;
        this.stations = stations;
        this.generation = generation;
    }

    public override MessageKind kind { get { return MessageKind.DISCOVER_RESULTS; } }
}

public class Gradio.DiscoverFailedMessage : Gradio.Message {
    public DiscoverMode mode;
    public string message;
    public uint generation;

    public DiscoverFailedMessage (DiscoverMode mode, string message, uint generation) {
        this.mode = mode;
        this.message = message;
        this.generation = generation;
    }

    public override MessageKind kind { get { return MessageKind.DISCOVER_FAILED; } }
}
