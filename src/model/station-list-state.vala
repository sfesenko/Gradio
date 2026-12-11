// SPDX-License-Identifier: GPL-3.0-or-later

namespace Gradio {
    // Pure decisions for StationList row diffing and drag-and-drop. Kept out of
    // the widget so tests can cover them without GTK.
    public class StationListState {
        // Every value StationRow renders or dispatches, so a cached row is
        // rebuilt instead of acting on stale metadata. Reorderability is part
        // of the key so toggling custom sort rebuilds the drag controllers.
        // Vote/click counters are excluded: the row never reads them, and a
        // vote reply would otherwise rebuild every row.
        public static string signature (GLib.GenericArray<RadioStation> stations,
                bool show_technical_info, int icon_size, bool reorderable) {
            var builder = new GLib.StringBuilder ();
            for (uint i = 0; i < stations.length; i++) {
                var station = stations.get (i);
                builder.append_printf (
                    "%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%d\x1f%s\x1f%d\x1f%d\x1f%d\x1e",
                    station.id, station.name, station.url, station.original_url,
                    station.favicon, station.country, station.countrycode,
                    station.state, station.language, station.tags, station.codec,
                    station.bitrate, station.homepage,
                    station.is_local ? 1 : 0, station.orphaned ? 1 : 0,
                    station.broken ? 1 : 0);
            }
            builder.append_printf ("%s\x1f%d\x1f%s",
                show_technical_info ? "tech" : "plain", icon_size,
                reorderable ? "r" : "n");
            return builder.str;
        }

        public static bool reorderable (bool library_mode, LibrarySortMode sort) {
            return library_mode && sort == LibrarySortMode.CUSTOM;
        }
    }
}
