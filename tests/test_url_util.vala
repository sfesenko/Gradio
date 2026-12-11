// SPDX-License-Identifier: GPL-3.0-or-later

using Gradio;

void test_is_http_url () {
    assert (UrlUtil.is_http_url ("http://example.test/a"));
    assert (UrlUtil.is_http_url ("https://example.test/a"));
    assert (!UrlUtil.is_http_url ("rtsp://example.test/a"));
    assert (!UrlUtil.is_http_url (""));
    assert (!UrlUtil.is_http_url ("youtube:video:abc"));
}

int main (string[] args) {
    Test.init (ref args);
    Test.add_func ("/url-util/is_http_url", test_is_http_url);
    return Test.run ();
}
