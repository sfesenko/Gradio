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
    }
}
