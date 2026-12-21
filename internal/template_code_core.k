namespace template_code_core;

import std;

inline fn append_spaces_fixed(dst: u8[..255]&, n: i64) {
    var rem = n;
    while rem >= 8 {
        dst.append("        ");
        rem -= 8;
    }
    if rem >= 4 {
        dst.append("    ");
        rem -= 4;
    }
    if rem >= 2 {
        dst.append("  ");
        rem -= 2;
    }
    if rem == 1 {
        dst.append(" ");
    }
}
