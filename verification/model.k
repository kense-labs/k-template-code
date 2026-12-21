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

    // Exercise indent_push, indent_pop, append_blank_line, reset
    var em2 = template_code::CodeEmitter { step: 2, max_indent: 2, .. };
    let p1 = template_code::indent_push(em2);
    let l1 = template_code::append_line(em2, "a();");
    let b1 = template_code::append_blank_line(em2);
    let q1 = template_code::indent_pop(em2);
    law(idx, true, p1 == 0 && l1 == 0 && b1 == 0 && q1 == 0, em2.lines == 2 && em2.indent == 0);
    idx += 1;

    template_code::reset(em2);
    let q2 = template_code::indent_pop(em2);
    law(idx, false, q2 == 0, em2.lines == 0 && q2 == 2);
}
