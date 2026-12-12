// SPDX-License-Identifier: GPL-3.0-or-later

namespace Cast {

    public class CastDevice {
        public string id;
        public string name;
        public string host;
        public int port;
        public string model;

        public CastDevice (string id, string name, string host, int port, string model) {
            this.id = id;
            this.name = name;
            this.host = host;
            this.port = port;
            this.model = model;
        }

        // Index of the device with this id, or -1.
        public static int index_of (CastDevice[] devices, string id) {
            if (id == "")
                return -1;
            for (uint i = 0; i < devices.length; i++) {
                if (devices[i].id == id)
                    return (int) i;
            }
            return -1;
        }

        // Rows carry the whole device, so a cached row must be rebuilt when any
        // value dispatched on selection changes. Keep this pure for tests.
        public static string list_signature (CastDevice[] devices) {
            var builder = new GLib.StringBuilder ();
            builder.append_printf ("%u\x1f", devices.length);
            for (uint i = 0; i < devices.length; i++) {
                var device = devices[i];
                builder.append_printf ("%s\x1f%s\x1f%s\x1f%d\x1f",
                    device.id, device.name, device.host, device.port);
            }
            return builder.str;
        }
    }
}
