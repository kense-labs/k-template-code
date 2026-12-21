import std;
import template_code from "..";

fn main() {
    var em = template_code::CodeEmitter { step: 2, max_indent: 3, .. };
    assert(template_code::emit_block(em, "fn main()", "print(1);") == 0);
    assert(em.indent == 0 && em.lines == 3 && em.buf[..] == "fn main() {\n  print(1);\n}\n");

    // Test reset, indent_push, indent_pop, append_blank_line
    template_code::reset(em);
    assert(em.indent == 0 && em.lines == 0 && em.buf[..] == "");
    assert(template_code::indent_pop(em) == 2);
    assert(template_code::indent_push(em) == 0 && em.indent == 1);
    assert(template_code::append_line(em, "let x = 1;") == 0);
    assert(template_code::append_blank_line(em) == 0);
    assert(template_code::indent_pop(em) == 0 && em.indent == 0);
    assert(em.lines == 2 && em.buf[..] == "  let x = 1;\n\n");

    em.indent = 3;
    let rc_d = template_code::emit_block(em, "if ok", "x();");
    assert(rc_d == 1 && template_code::code_diagnostic(rc_d) == "indent_depth_exceeded");

    // Indent underflow, buffer overflow & diagnostics
    var em_u = template_code::CodeEmitter { indent: -1, step: 2, max_indent: 3, .. };
    let rc_u = template_code::emit_block(em_u, "fn f()", "");
    assert(rc_u == 2 && template_code::code_diagnostic(rc_u) == "indent_underflow");
    var em_big = template_code::CodeEmitter { step: 2, max_indent: 3, .. };
    var big: u8[>..] = [];
    for i in 250 { big.push(97); }
    let rc_o = template_code::emit_block(em_big, "fn g()", big[..]);
    assert(rc_o == 3 && template_code::code_diagnostic(rc_o) == "buffer_overflow");
    print("E2E OK");
}
