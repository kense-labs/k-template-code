namespace template_code_core;

import std;

inline fn append_spaces(dst: u8[>..]&, n: i64) {
    for i in n {
        dst.push(32);
    }
}
