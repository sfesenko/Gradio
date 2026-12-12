// SPDX-License-Identifier: GPL-3.0-or-later

using Cast;

namespace Gradio {
    public class CastState {
        public CastStatus status = CastStatus.IDLE;
        public string? device_id = null;
        public string? device_name = null;
        public string host = "";
        public int port = 8009;
        public CastDevice[] devices = {};
        public string error = "";
        public bool resume_pending = false;
        public bool retry_on_discovery = false;
        // True while a cast media session is attached and controllable
        // (started by Gradio or adopted from the device).
        public bool attached = false;
        // True while a dropped sender socket is being re-probed and re-attached: no
        // command can reach the receiver, so every cast control is inert.
        public bool reconnecting = false;
        // Sender drops seen in quick succession and the monotonic time of the last
        // one. A receiver that drops the sender again right after every attach
        // would otherwise keep the app reconnecting forever.
        public int reconnect_attempts = 0;
        public int64 reconnect_last_us = 0;
        // Last level the receiver reported, or -1 before the first report. Used to
        // drop a duplicate report, not to decide whether a change is real.
        public double device_volume = -1.0;
        // Device is casting something Gradio is not controlling (no usable URL).
        public string remote_label = "";
        // Label kept while adoption is in flight, used if it fails.
        public string pending_label = "";

        // The cast is the current output and a media session is live or starting.
        // Stopped/lost/failed casts keep playback_target = CAST for a later
        // restart, but must not look active. This is not the volume-control gate:
        // volume is pushed only while attached.
        public bool is_active () {
            return status == CastStatus.CONNECTING ||
                status == CastStatus.PLAYING ||
                status == CastStatus.BUFFERING ||
                status == CastStatus.PAUSED;
        }

        // A receiver that drops the sender again right after every attach is not
        // recovering. Retrying forever would keep every cast control inert, so
        // after a few quick drops the cast is reported lost.
        public const int MAX_RECONNECTS = 3;
        // Drops further apart than this are separate incidents, not a flapping
        // loop: a cast that played for a while starts a fresh streak.
        public const int64 RECONNECT_STREAK_US = 120 * 1000000L;

        public string effective_host () {
            if (host != "")
                return host;
            foreach (var device in devices) {
                if (device.id == device_id)
                    return device.host;
            }
            return "";
        }

        public int effective_port () {
            if (host != "")
                return port;
            foreach (var device in devices) {
                if (device.id == device_id && device.port > 0)
                    return device.port;
            }
            return port;
        }

        // Count quick consecutive drops: a receiver that kills each new sender
        // is not coming back, and retrying would leave every control inert.
        public CastLossDecision note_sender_loss (int64 now_us) {
            if (now_us - reconnect_last_us > RECONNECT_STREAK_US)
                reconnect_attempts = 0;
            reconnect_last_us = now_us;
            reconnect_attempts++;
            if (reconnect_attempts > MAX_RECONNECTS) {
                reconnect_attempts = 0;
                return CastLossDecision.GIVE_UP;
            }
            attached = false;
            device_volume = -1.0;
            reconnecting = true;
            error = "";
            return CastLossDecision.RETRY;
        }
    }

    public enum CastLossDecision {
        RETRY,
        GIVE_UP
    }
}
