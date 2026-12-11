// SPDX-License-Identifier: GPL-3.0-or-later

namespace Gradio {

    public class UrlUtil {
        // Cast payloads are adopted only when the detected content is a plain
        // HTTP stream; this is deliberately a prefix check, not full URL
        // validation, so it stays cheap and allocation-free.
        public static bool is_http_url (string url) {
            return url.has_prefix ("http://") || url.has_prefix ("https://");
        }
    }
}
