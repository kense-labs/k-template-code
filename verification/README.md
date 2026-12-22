# 有限域契约验证

- 实现提交 `6002baa5877640d9668478ae5586f460e911e251`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为源码缩进块输出器，跟踪缩进层级、块起止花括号配对与缩进深度上限，防止缩进下溢与超深嵌套。
- [独立判据及枚举](model.k) 生成 26 个观察值，期望为真的有 13 个，为假的有 13 个。
- 输入边界为覆盖不同缩进步长 (2/4)、块嵌套深度、下溢关闭与超深限制共 32 组样本。
- 契约文件 SHA-256 为 `2db47c8975c63242a1413e68e8e82452ebd726442ccf68106f8284b667ea84be`。

## 结果

```text
states: 51 generated, 26 distinct, 0 left on queue, depth 2
actions (times enabled): Done=25 Evaluate=25
VERDICT: PASS
states: 53 generated, 27 distinct, 0 left on queue, depth 2
actions (times enabled): Done=26 Evaluate=26
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `inline fn emit_block(em: CodeEmitter&, header: const u8[:], body_line: const u8[:]) -> i64 {
    if em.indent >= em.max_indent {
        return 1;` 改为 `inline fn emit_block(em: CodeEmitter&, header: const u8[:], body_line: const u8[:]) -> i64 {
    if em.indent >= em.max_indent + 32 {
        return 1;` 后，第 6 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
