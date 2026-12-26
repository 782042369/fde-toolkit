---
name: fde-prose-to-lint
description: "FDE 软规则左移编译为确定性门禁技能（v2.6：Shift Left + 历史错题消灭 + 双断言造红）。USE WHEN: 同一类 AI 错误出现第 2 次、AGENTS.md 规则膨胀、挖掘 git log 高频 fix/revert 错题、将软规则编译为类型/ESLint/Ruff/dependency-cruiser/ast-grep/集成测试/CI 门禁（触发词: no-prose, prose to lint, shift left, make it impossible, 规则下沉, 规则转 lint, ast-grep, 错题编译, 确定性门禁）。NOT FOR: 尚无重复失败模式的空白探路仓，或仅属个人跨项目习惯（应直接建 Horon 电路）。"
---

# FDE Prose-to-Lint（v2.6 Shift Left 规则左移与造红自证）

> 核心原则：`@poteto` **“每次发现自己在纠正 Agent，就让它 Shift Left（左移到更早的确定性环节）”**。确定性检查是最省 Token 的护栏；未验红不准删旧散文，放宽护栏前必先扩 Eval。

## `.fde/` 契约
- **Reads**：`.fde/05-incidents-and-lessons.md` + `AGENTS.md` / 规则文档 / `git log` 热点
- **Writes**：新规则（`ast-grep-rules.yml` / `dependency-cruiser.cjs` / Lint / 集成契约测试）+ 成对 `.fde/guardrail-fixtures/{bad,good}/*` & `manifest.json` + 更新 `05-incidents`（`enforced`）
- **Next**：`fde-context-hygiene` 删已替代旧散文（或直接在同一收口中清理）
- **Graceful Degradation**：无 `.fde/` 时输出四列迁移表、规则代码与 `bad/good` 样例

## 硬停机门禁
1. **双断言验红前禁删散文**：每条新规则必配 `bad/`（必红）+ `good/`（必绿）夹具并跑通 `test-guardrails.sh`（自定义规则在无 `ast-grep` 环境会拒假绿，须装 `ast-grep` 实跑）。
2. **外部平台/合规条款 `HOLD` 防误删**：查无实据的外部约束标 `HOLD` 保留；安全/合规底线在真实代码门禁验红前严禁删文。
3. **封死逃逸舱 + 报错指路**：禁裸 `eslint-disable`/`@ts-ignore`/`# noqa`（须带过期日），报错文案必须直接写明**正确替代写法与文件路径**；依赖类型服务的规则缺类型时宁崩不假绿。
4. **放宽护栏前先扩 Eval**：删减/放宽旧规则前，先把该规则曾拦截的真实错题写入 `.fde/evals/golden-cases.json` 并过基线。
5. **个人跨项目习惯别塞仓库**：像“禁 npm / 自动切分支 / 禁 `rm -rf`”这类个人跨仓操作防呆，优先在 `fde-feedback-flywheel` 里直接下沉为 **Horon `sensor/guard` 电路**，而非往每个项目写重复文档。
6. **先停机确认再改文件**：输出迁移表后等人工确认再落地；严禁 auto-merge 或 `--force`。

## 执行协议（L1–L7 左移阶梯）

1. **三入口盘点**：读 `05-incidents`（`repeat_count >= 2` 或 `fixture_ready`）、逐条扫 `AGENTS.md`/规则文、挖 `git log --no-merges -i -E --grep='fix|bug|revert|hotfix|regress'` Top 20 热点文件。
2. **压向最高确定性层（禁以“没插件”偷懒退回 Prose）**：
   - **L1 代码形态**：强类型/判别联合、安全原语、三区边界、路径后缀编码；
   - **L2 静态分析**：Pyright/TS strict、`dependency-cruiser`/`import-linter`、`ast-grep`（同时覆盖单仓 `src/` 与 `backend/src/`、`frontend/src/`）；
   - **L3 自动化测试**：**优先集成测试、E2E、Snapshot/Golden、Property-based 与契约测试**（少写脆弱 Mock 单测）；
   - **L4 形式化方法**：仅核心状态机/资金对账按需用 TLA+/Lean/Z3；
   - **L5 运行时**：Zod/Pydantic 边界校验、脱敏、幂等与熔断断言、`smoke-runtime.sh`；
   - **L6 反馈闭环**：Git Hooks、`verify-loop.sh`、CI 门禁；
   - **L7 Agent 判断**：极薄 `AGENTS.md`（仅留前 6 层做不到的私域硬口径，须过盲法消融）。
3. **停机审批 → 落地双断言自证**：经确认后写规则与 `bad/good` 夹具，跑 `scripts/test-guardrails.sh --inject-bug` 记录真实输出，更新账本 `enforced` 并清理已替代旧散文。

## 失败分支（If X Fails → Y）
- **`FALSE_GREEN` / `FALSE_POSITIVE`** → 硬阻断删文，调准 AST/glob 直至双断言全通；
- **本机无 `ast-grep` 跑自定义规则** → 显式报错拒假绿，安装 `ast-grep` 或走 CI `--require-sg` 验真；
- **连修 3 轮静态规则仍抓不准** → 熔断停止死磕正则，改上移 L1 强类型原语或下沉 L3 集成/属性测试。
