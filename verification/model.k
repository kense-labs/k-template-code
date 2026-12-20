import std;
import template_code from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for init_ind in 0..4 {
        for max_ind in 1..4 {
            for has_body in 2 {
                var em = template_code::CodeEmitter { indent: init_ind, step: 2, max_indent: max_ind, .. };
                let body = if has_body == 1 { "x();" } else { "" };
                let expected = init_ind < max_ind;
                let rc = template_code::emit_block(em, "if a", body);
                let actual = rc == 0;
                let post = if expected {
                    em.indent == init_ind && em.lines == 2 + has_body
                } else {
                    em.lines == 0 && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
}
