namespace template_code;

import std;
import .internal.template_code_core;

struct CodeEmitter {
    buf:        u8[..255] = "",
    indent:     i64       = 0,
    step:       i64       = 4,
    max_indent: i64       = 4,
    lines:      i64       = 0,
}

inline fn code_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "indent_depth_exceeded"; }
    if rc == 2 { return "indent_underflow"; }
    return "buffer_overflow";
}

inline fn reset(em: CodeEmitter&) {
    em.buf = "";
    em.indent = 0;
    em.lines = 0;
}

inline fn indent_push(em: CodeEmitter&) -> i64 {
    if em.indent >= em.max_indent {
        return 1;
    }
    em.indent += 1;
    return 0;
}

inline fn indent_pop(em: CodeEmitter&) -> i64 {
    if em.indent <= 0 {
        return 2;
    }
    em.indent -= 1;
    return 0;
}

inline fn append_blank_line(em: CodeEmitter&) -> i64 {
    if em.buf.len + 1 > 255 {
        return 3;
    }
    em.buf.append("\n");
    em.lines += 1;
    return 0;
}

inline fn append_line(em: CodeEmitter&, text: const u8[:]) -> i64 {
    let sp = if em.indent > 0 && em.step > 0 { em.indent * em.step } else { 0 };
    if em.buf.len + sp + text.len + 1 > 255 {
        return 3;
    }
    template_code_core::append_spaces_fixed(em.buf, sp);
    em.buf.append(text);
    em.buf.append("\n");
    em.lines += 1;
    return 0;
}

inline fn emit_block(em: CodeEmitter&, header: const u8[:], body_line: const u8[:]) -> i64 {
    if em.indent >= em.max_indent {
        return 1;
    }
    let sp = if em.indent > 0 && em.step > 0 { em.indent * em.step } else { 0 };
    if em.buf.len + sp + header.len + 3 > 255 {
        return 3;
    }
    template_code_core::append_spaces_fixed(em.buf, sp);
    em.buf.append(header);
    em.buf.append(" {\n");
    em.lines += 1;

    em.indent += 1;
    if body_line.len > 0 {
        let rc2 = append_line(em, body_line);
        if rc2 != 0 { return rc2; }
    }
    if em.indent <= 0 {
        return 2;
    }
    em.indent -= 1;
    return append_line(em, "}");
}
