namespace core;

import std;

fn append_spaces(dst: u8[>..]&, n: i64) {
    for i in n {
        dst.push(32);
    }
}
