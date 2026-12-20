import std;
import template_code from "..";

fn main() {
    var em = template_code::CodeEmitter { step: 2, max_indent: 3, .. };
    assert(template_code::emit_block(em, "fn main()", "print(1);") == 0);
    assert(em.indent == 0 && em.lines == 3 && em.buf[..] == "fn main() {\n  print(1);\n}\n");

    em.indent = 3;
    let rc_d = template_code::emit_block(em, "if ok", "x();");
    assert(rc_d == 1 && template_code::code_diagnostic(rc_d) == "indent_depth_exceeded");
    print("E2E OK");
}
