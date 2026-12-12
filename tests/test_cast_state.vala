// SPDX-License-Identifier: GPL-3.0-or-later

using Gradio;
using Cast;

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

CastDevice make_device (string id, string host, int port) {
    return new CastDevice (id, id, host, port, "Google Home");
}

void test_effective_endpoint_prefers_configured_host () {
    var cast = new CastState ();
    cast.host = "10.0.0.5";
    cast.port = 1234;
    cast.device_id = "dev-1";
    cast.devices = new CastDevice[] { make_device ("dev-1", "10.0.0.9", 8009) };
    assert (cast.effective_host () == "10.0.0.5");
    assert (cast.effective_port () == 1234);
}

void test_effective_endpoint_falls_back_to_device () {
    var cast = new CastState ();
    cast.device_id = "dev-1";
    cast.devices = new CastDevice[] { make_device ("dev-1", "10.0.0.9", 8123) };
    assert (cast.effective_host () == "10.0.0.9");
    assert (cast.effective_port () == 8123);
}

void test_effective_endpoint_without_match () {
    var cast = new CastState ();
    cast.port = 8009;
    cast.device_id = "missing";
    cast.devices = new CastDevice[] { make_device ("other", "10.0.0.9", 8123) };
    assert (cast.effective_host () == "");
    assert (cast.effective_port () == 8009);
}

void test_note_sender_loss_retries_and_sets_flags () {
    var cast = new CastState ();
    assert (cast.note_sender_loss (1000000) == CastLossDecision.RETRY);
    assert (cast.reconnect_attempts == 1);
    assert (cast.reconnect_last_us == 1000000);
    assert (!cast.attached);
    assert (cast.reconnecting);
    assert (cast.device_volume == -1.0);
    assert (cast.error == "");
}

void test_note_sender_loss_gives_up_after_four_quick_drops () {
    var cast = new CastState ();
    assert (cast.note_sender_loss (1000000) == CastLossDecision.RETRY);
    assert (cast.note_sender_loss (2000000) == CastLossDecision.RETRY);
    assert (cast.note_sender_loss (3000000) == CastLossDecision.RETRY);
    assert (cast.note_sender_loss (4000000) == CastLossDecision.GIVE_UP);
    assert (cast.reconnect_attempts == 0);
}

void test_note_sender_loss_quiet_period_resets_streak () {
    var cast = new CastState ();
    assert (cast.note_sender_loss (1000000) == CastLossDecision.RETRY);
    assert (cast.note_sender_loss (2000000) == CastLossDecision.RETRY);
    assert (cast.note_sender_loss (3000000) == CastLossDecision.RETRY);
    int64 after_quiet = 3000000 + CastState.RECONNECT_STREAK_US + 1;
    assert (cast.note_sender_loss (after_quiet) == CastLossDecision.RETRY);
    assert (cast.reconnect_attempts == 1);
}

int main (string[] args) {
    Test.init (ref args);
    Test.add_func ("/cast-state/defaults", test_defaults);
    Test.add_func ("/cast-state/is_active", test_is_active_matrix);
    Test.add_func ("/cast-state/effective_endpoint_configured", test_effective_endpoint_prefers_configured_host);
    Test.add_func ("/cast-state/effective_endpoint_device", test_effective_endpoint_falls_back_to_device);
    Test.add_func ("/cast-state/effective_endpoint_missing", test_effective_endpoint_without_match);
    Test.add_func ("/cast-state/note_loss_retry", test_note_sender_loss_retries_and_sets_flags);
    Test.add_func ("/cast-state/note_loss_cap", test_note_sender_loss_gives_up_after_four_quick_drops);
    Test.add_func ("/cast-state/note_loss_quiet", test_note_sender_loss_quiet_period_resets_streak);
    return Test.run ();
}
