// SPDX-License-Identifier: GPL-3.0-or-later

void test_object_from_valid () {
    var obj = Cast.Utils.object_from ("{\"a\":\"b\",\"n\":3}");
    assert (obj != null);
    assert (obj.get_string_member ("a") == "b");
    assert (obj.get_int_member ("n") == 3);
}

void test_object_from_invalid () {
    assert (Cast.Utils.object_from ("not json") == null);
    assert (Cast.Utils.object_from ("[1,2]") == null);
    assert (Cast.Utils.object_from ("") == null);
}

void test_string_member () {
    var obj = Cast.Utils.object_from ("{\"a\":\"b\",\"n\":3}");
    assert (Cast.Utils.string_member (obj, "a") == "b");
    assert (Cast.Utils.string_member (obj, "missing") == "");
    assert (Cast.Utils.string_member (obj, "n") == "");
}

void test_int_member () {
    var obj = Cast.Utils.object_from ("{\"n\":3,\"d\":2.5,\"s\":\"7\",\"x\":\"no\"}");
    assert (Cast.Utils.int_member (obj, "n") == 3);
    assert (Cast.Utils.int_member (obj, "d") == 2);
    assert (Cast.Utils.int_member (obj, "s") == 7);
    assert (Cast.Utils.int_member (obj, "x") == 0);
    assert (Cast.Utils.int_member (obj, "missing") == 0);
}

void test_int_member_range () {
    var obj = Cast.Utils.object_from (
        "{\"s\":\"7\",\"d\":2.5,\"huge\":3000000000,\"neg\":-3000000000,\"big\":1e300,\"negbig\":-1e300}");
    assert (Cast.Utils.int_member (obj, "s") == 7);
    assert (Cast.Utils.int_member (obj, "d") == 2);
    // Fits int64 but not int: reject instead of truncating.
    assert (Cast.Utils.int_member (obj, "huge") == 0);
    assert (Cast.Utils.int_member (obj, "neg") == 0);
    assert (Cast.Utils.int_member (obj, "big") == 0);
    assert (Cast.Utils.int_member (obj, "negbig") == 0);
    // NaN cannot be written in JSON text; build the node directly.
    var nan = new Json.Node (Json.NodeType.VALUE);
    nan.set_double (double.NAN);
    obj.set_member ("nan", nan);
    assert (Cast.Utils.int_member (obj, "nan") == 0);
}

void test_object_member () {
    var obj = Cast.Utils.object_from ("{\"o\":{\"a\":\"b\"},\"n\":3,\"nil\":null}");
    var nested = Cast.Utils.object_member (obj, "o");
    assert (nested != null);
    assert (Cast.Utils.string_member (nested, "a") == "b");
    assert (Cast.Utils.object_member (obj, "missing") == null);
    assert (Cast.Utils.object_member (obj, "n") == null);
    assert (Cast.Utils.object_member (obj, "nil") == null);
}

void test_array_member () {
    var obj = Cast.Utils.object_from ("{\"a\":[1,2],\"n\":3,\"nil\":null}");
    var list = Cast.Utils.array_member (obj, "a");
    assert (list != null);
    assert (list.get_length () == 2);
    assert (Cast.Utils.array_member (obj, "missing") == null);
    assert (Cast.Utils.array_member (obj, "n") == null);
    assert (Cast.Utils.array_member (obj, "nil") == null);
}

// The two copies are maintained by hand; fail if their behavior diverges.
void test_parity_with_json_util () {
    string[] docs = {
        "{\"a\":\"b\",\"n\":3,\"d\":2.5,\"s\":\"7\",\"o\":{\"x\":1},\"arr\":[1,2],\"nil\":null,\"b\":true}",
        "{}",
        "{\"n\":-3000000000,\"huge\":3000000000,\"big\":1e300,\"bad\":\"no\"}",
        "{\"nil\":null,\"o\":3,\"arr\":\"x\",\"s\":true}",
        "{\"o\":{\"child\":{\"arr\":[{\"k\":1},[2,null]],\"b\":false}},\"arr\":[[1],{\"z\":\"y\"}]}",
        "{\"empty\":\"\",\"zero\":0,\"negzero\":-0.0,\"max\":2147483647,\"min\":-2147483648,\"over\":2147483648,\"under\":-2147483649}",
        "{\"empty\":false,\"zero\":[],\"negzero\":{},\"max\":\"2147483647\",\"min\":\"-2147483648\",\"over\":\"2147483648\",\"under\":\"-2147483649\"}",
        "[]",
        "null",
        "3",
        "true",
        "not json",
        " {\"a\":1} ",
    };
    string[] names = {
        "a", "n", "d", "s", "o", "arr", "nil", "b",
        "huge", "big", "bad", "missing",
        "empty", "zero", "negzero", "max", "min", "over", "under",
    };
    foreach (var doc in docs) {
        var mine = Cast.Utils.object_from (doc);
        var theirs = Gradio.JsonUtil.object_from (doc);
        assert ((mine == null) == (theirs == null));
        if (mine == null)
            continue;
        assert (mine.equal (theirs));
        foreach (var name in names) {
            assert (Cast.Utils.string_member (mine, name)
                == Gradio.JsonUtil.string_member (theirs, name));
            assert (Cast.Utils.int_member (mine, name)
                == Gradio.JsonUtil.int_member (theirs, name));
            var mine_obj = Cast.Utils.object_member (mine, name);
            var theirs_obj = Gradio.JsonUtil.object_member (theirs, name);
            assert ((mine_obj == null) == (theirs_obj == null));
            if (mine_obj != null)
                assert (mine_obj.equal (theirs_obj));
            var mine_arr = Cast.Utils.array_member (mine, name);
            var theirs_arr = Gradio.JsonUtil.array_member (theirs, name);
            assert ((mine_arr == null) == (theirs_arr == null));
            if (mine_arr != null)
                assert (mine_arr.equal (theirs_arr));
        }
    }
}

int main (string[] args) {
    Test.init (ref args);
    Test.add_func ("/cast/json/object_from", test_object_from_valid);
    Test.add_func ("/cast/json/object_from_invalid", test_object_from_invalid);
    Test.add_func ("/cast/json/string_member", test_string_member);
    Test.add_func ("/cast/json/int_member", test_int_member);
    Test.add_func ("/cast/json/int_member_range", test_int_member_range);
    Test.add_func ("/cast/json/object_member", test_object_member);
    Test.add_func ("/cast/json/array_member", test_array_member);
    Test.add_func ("/cast/json/parity_with_json_util", test_parity_with_json_util);
    return Test.run ();
}
