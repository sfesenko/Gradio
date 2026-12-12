// SPDX-License-Identifier: GPL-3.0-or-later

namespace Gradio {

    // Drag handlers are owned by the row's controllers, so they must not keep
    // the row or the list alive. Weak fields break the row -> controller ->
    // closure -> row/list cycle; the list owns the context so it stays alive
    // while its controllers are connected.
    private class StationDragContext : GLib.Object {
        public weak StationList list;
        public weak StationRow row;
        public string station_id;

        public StationDragContext (StationList list, StationRow row, string station_id) {
            this.list = list;
            this.row = row;
            this.station_id = station_id;
        }

        public Gdk.ContentProvider? on_prepare (double x, double y) {
            var value = GLib.Value (typeof (string));
            value.set_string (station_id);
            return new Gdk.ContentProvider.for_value (value);
        }

        public void on_drag_begin (Gdk.Drag drag) {
            var row = this.row;
            if (row != null)
                row.set_dragging (true);
        }

        public void on_drag_end (Gdk.Drag drag, bool delete_data) {
            var row = this.row;
            if (row != null)
                row.set_dragging (false);
            var list = this.list;
            if (list != null)
                list.clear_drop_marks ();
        }

        public Gdk.DragAction on_enter (double x, double y) {
            return mark (x, y);
        }

        public Gdk.DragAction on_motion (double x, double y) {
            return mark (x, y);
        }

        private Gdk.DragAction mark (double x, double y) {
            var list = this.list;
            var row = this.row;
            if (list == null || row == null || !list.reorderable)
                return (Gdk.DragAction) 0;
            list.mark_drop (row, y >= row.get_height () / 2.0);
            return Gdk.DragAction.MOVE;
        }

        public void on_leave () {
            var row = this.row;
            if (row != null)
                row.set_drop_mark (StationDropSide.NONE);
        }

        public bool on_drop (GLib.Value value, double x, double y) {
            var list = this.list;
            var row = this.row;
            if (list == null || row == null || !list.reorderable)
                return false;
            string source_id = (string) value;
            bool after = StationSort.drop_after_in_stored_order (
                y >= row.get_height () / 2.0, list.descending);
            list.clear_drop_marks ();
            if (source_id != "" && source_id != station_id)
                list.dispatch_move (source_id, station_id, after);
            return true;
        }
    }

    // Renders a station array into rows. Owns the row signature and, in
    // library mode, drag-and-drop reordering, so callers only pass data in.
    public class StationList : Gtk.Box {
        private Gtk.ListBox list;
        private unowned Elmish.Dispatch<Message> dispatch;
        private StationRowMode mode;
        private string signature = "";
        internal bool reorderable = false;
        internal bool descending = false;
        private GLib.GenericArray<StationDragContext> drag_contexts =
            new GLib.GenericArray<StationDragContext> ();

        public StationList (Elmish.Dispatch<Message> dispatch, StationRowMode mode) {
            Object (orientation: Gtk.Orientation.VERTICAL, spacing: 0);
            this.dispatch = dispatch;
            this.mode = mode;
            hexpand = true;
            list = new Gtk.ListBox () {
                selection_mode = Gtk.SelectionMode.NONE,
                show_separators = true
            };
            append (list);
        }

        public void update (GLib.GenericArray<RadioStation> stations, AppModel model) {
            bool show_technical_info = model.config.show_technical_info;
            int icon_size = model.config.icon_size;
            reorderable = StationListState.reorderable (
                mode == StationRowMode.LIBRARY, model.config.library_sort);
            descending = model.config.library_sort_descending;

            string next = StationListState.signature (stations,
                show_technical_info, icon_size, reorderable);
            if (next != signature) {
                signature = next;
                // Drop the old handlers before their rows go away; the new
                // rows get fresh contexts below.
                drag_contexts = new GLib.GenericArray<StationDragContext> ();
                list.remove_all ();
                for (uint i = 0; i < stations.length; i++) {
                    var station = stations.get (i);
                    var row = new StationRow (station, mode,
                        show_technical_info, icon_size, dispatch);
                    list.append (row);
                    if (reorderable)
                        drag_contexts.add (attach_drag (row));
                }
            }

            for (uint i = 0; i < stations.length; i++) {
                var station = stations.get (i);
                var row = list.get_row_at_index ((int) i) as StationRow;
                if (row == null)
                    continue;
                row.set_drag_enabled (reorderable);
                row.set_favicon (model.library.favicon_for (station));
                if (mode == StationRowMode.LIBRARY) {
                    bool is_current = model.player.station != null &&
                        model.player.station.id == station.id;
                    row.set_state (is_current, model.player.playing, false,
                        model.player.stream_title);
                } else {
                    row.set_state (false, false,
                        model.config.contains_station (station.id));
                }
            }
        }

        private StationDragContext attach_drag (StationRow row) {
            var context = new StationDragContext (this, row, row.station_id);
            var source = new Gtk.DragSource () {
                actions = Gdk.DragAction.MOVE
            };
            source.prepare.connect (context.on_prepare);
            source.drag_begin.connect (context.on_drag_begin);
            source.drag_end.connect (context.on_drag_end);
            row.attach_drag_source (source);

            var target = new Gtk.DropTarget (typeof (string), Gdk.DragAction.MOVE);
            target.enter.connect (context.on_enter);
            target.motion.connect (context.on_motion);
            target.leave.connect (context.on_leave);
            target.drop.connect (context.on_drop);
            row.add_controller (target);
            return context;
        }

        internal void mark_drop (StationRow row, bool after) {
            clear_drop_marks ();
            row.set_drop_mark (after ? StationDropSide.AFTER : StationDropSide.BEFORE);
        }

        internal void dispatch_move (string source_id, string target_id, bool after) {
            dispatch (new MoveStationMessage (source_id, target_id, after));
        }

        internal void clear_drop_marks () {
            for (int i = 0; ; i++) {
                var row = list.get_row_at_index (i) as StationRow;
                if (row == null)
                    break;
                row.set_drop_mark (StationDropSide.NONE);
            }
        }
    }
}
