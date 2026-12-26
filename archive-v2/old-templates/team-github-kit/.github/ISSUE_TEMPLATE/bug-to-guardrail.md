---
name: "Bug → Guardrail（错题转硬门禁）"
about: "将线上故障、异构实锤或第 2 次同类错误转化为永久造红夹具与机器门禁（Loop 2 自免疫闭环）"
title: "[Bug-to-Guardrail] INC-XXX: <一句话描述重复错因>"
labels:
  - "fde-hygiene"
  - "bug-to-guardrail"
---

## 1. 错题溯源与免疫资格（对接 `.fde/05-incidents-and-lessons.md`）

- **Incident ID**：`INC-[XXX]`
- **触发来源**：`[ ] 线上/Shadow 故障` ｜ `[ ] 第 2 次人工 Review 纠偏` ｜ `[ ] Loop 1 三轮熔断` ｜ `[ ] 异构对抗实锤` ｜ `[ ] 周五 Git 热点巡检`
- **关联 Commit / PR / Trace 证据**：`[粘贴 SHA / PR # / 脱敏报错输出]`
- **当前重复次数（`repeat_count`）**：`[2+]`（单次偶发非安全笔误仅登记观察，不盲目造规则）
- **跨客户复用计数（`Rule of 3`）**：`[1 / 2 / 3]`（≥3 或行业共性触发底座脱敏反哺）

---

## 2. 根因定界与 7 层确定性落点选型

- **根因一句话**：`[为什么现有类型/Lint/测试没有在写码阶段拦住它？]`
- **目标拦截层级（选最高可行层级，禁止以“没插件”退回 L7 散文）**：
  - [ ] L1 代码库架构 / 原语封装（如封装安全 API、目录隔离）
  - [ ] L2 静态类型 / `dependency-cruiser.cjs` / `ast-grep-rules.yml` / ESLint / Ruff
  - [ ] L3 契约测试 / 属性测试 / 黄金集 Eval（`.fde/evals/golden-cases.json`）
  - [ ] L5 运行时断言 / 熔断护栏
  - [ ] L7 不可约外部契约（须标 `HOLD` 并论证为何 L1–L6 无法拦截）

---

## 3. Loop 2 自免疫执行清单（配合 `fde-feedback-flywheel` + `fde-prose-to-lint`）

- [ ] **Step 1：造红夹具成对落盘**
  - 违规样本：`.fde/guardrail-fixtures/bad/[bad-xxx.<ext>]`
  - 合规样本：`.fde/guardrail-fixtures/good/[good-xxx.<ext>]`
  - 已注册至 `.fde/guardrail-fixtures/manifest.json`（含虚拟路径与报错关键字断言）
- [ ] **Step 2：编译确定性门禁（报错文案必须自带「正确替代写法」）**
  - 规则 ID：`[fde-xxx-rule-id]`
  - 落盘位置：`[guardrails/ast-grep-rules.yml 或对应规则文件]`
- [ ] **Step 3：反空转双断言自证通过**
  - 运行 `bash scripts/test-guardrails.sh --inject-bug` 全部 PASS（`BAD=RED(OK)` + `GOOD=GREEN(OK)` + 故障注入通过）
- [ ] **Step 4：清淤旧散文 & 回灌黄金集 Eval**
  - 已删除 `AGENTS.md`（保持 ≤120 行）中被本门禁替代的重复自然语言规则（未误删 `HOLD` 项）
  - 已将脱敏边界样本追加进 `.fde/evals/golden-cases.json`（绑定 `source_incident: INC-XXX`）并跑通 `eval-runner.py run`
- [ ] **Step 5：独立治理 PR 合入并更新账本**
  - 本门禁通过独立治理 PR 合入（不与业务代码混提），`.fde/05-incidents-and-lessons.md` 状态更新为 `prose_deleted`
