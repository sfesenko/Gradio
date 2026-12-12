// SPDX-License-Identifier: GPL-3.0-or-later

using Gradio;

void test_defaults () {
    var cast = new CastState ();
    assert (cast.status == CastStatus.IDLE);
    assert (cast.device_id == null);
    assert (cast.device_name == null);
    assert (cast.host == "");
    assert (cast.port == 8009);
    assert (cast.devices.length == 0);
    assert (cast.error == "");
    assert (!cast.resume_pending);
    assert (!cast.retry_on_discovery);
    assert (!cast.attached);
    assert (!cast.reconnecting);
    assert (cast.reconnect_attempts == 0);
    assert (cast.reconnect_last_us == 0);
    assert (cast.device_volume == -1.0);
    assert (cast.remote_label == "");
    assert (cast.pending_label == "");
    assert (!cast.is_active ());
}

void test_is_active_matrix () {
    var cast = new CastState ();
    foreach (var status in new CastStatus[] {
            CastStatus.CONNECTING, CastStatus.PLAYING,
            CastStatus.BUFFERING, CastStatus.PAUSED }) {
        cast.status = status;
        assert (cast.is_active ());
    }
    foreach (var status in new CastStatus[] {
            CastStatus.IDLE, CastStatus.DISCOVERING, CastStatus.READY,
            CastStatus.STOPPED, CastStatus.FAILED, CastStatus.LOST }) {
        cast.status = status;
        assert (!cast.is_active ());
    }
}

int main (string[] args) {
    Test.init (ref args);
    Test.add_func ("/cast-state/defaults", test_defaults);
    Test.add_func ("/cast-state/is_active", test_is_active_matrix);
    return Test.run ();
}
