---
name: fde-context-hygiene
description: "FDE 上下文卫生审计、注释除草、冷归档与多客户防污染技能（v2.6：纯净 5 条注释白名单 + 极简防膨胀）。USE WHEN: AGENTS.md 超 120 行、规则/文档与代码脱节、.fde/feature-list.json 或 changes 膨胀、代码充斥复述实现的废话注释、或跨客户仓切换需防串味（触发词: context hygiene, earn your tokens, no-comments, comment-sicko, 清理文档, AGENTS.md 瘦身, 删注释, 冷归档, 客户仓切换）。NOT FOR: 需要把规则编译为新 Lint 门禁（先跑 fde-prose-to-lint）。"
---

# FDE Context Hygiene（v2.6 上下文除草、冷归档与防串味）

> 核心原则：ETH Zurich 2026 与 `@marcos_placona` 53 沙盒实证——冗余上下文推高 20%+ 成本、反降成功率，27KB 长文档里的检查命令 Agent 从不执行，而 3 句话极简版每次必执行。**每一字节常驻上下文都必须 Earn Its Tokens，`AGENTS.md` 守死 ≤120 行。**

## `.fde/` 契约
- **Reads**：`AGENTS.md` / 规则文档 / 代码注释 + `.fde/02-repo-map.md`（`HOLD`）+ `.fde/05-incidents-and-lessons.md` + `check-feature-list.py --brief`
- **Writes**：瘦身后的 `AGENTS.md`（≤120 行）+ `.fde/archive/` 冷归档 + 更新 `.fde/local/client-context-switch-card.md` + 更新 `05-incidents`（`prose_deleted`）
- **Next**：存疑长效文本需证伪 → `fde-adversarial-verify`（Mode B 盲法消融）
- **Graceful Degradation**：无 `.fde/` 时直接输出只读清淤清单与瘦身 Diff

## 硬停机门禁
1. **先出只读清单停机确认**：未获用户批准前严禁批量删改任何文档或注释。
2. **禁注释 5 条纯净白名单（`comment-sicko` + `HOLD` 铁律）**：
   - **仅允许保留以下 5 类代码注释**：① 法律/License 头；② **外部依赖/平台/协议怪癖**（查不实一律标 `HOLD` 保留并回写 `02-repo-map.md`）；③ 纯风格豁免（如 `prettier-ignore`，拦正确性/安全的裸豁免必杀）；④ 对外公开 SDK / 公共 API 契约文档；⑤ 外部 Issue/RFC 链接。
   - **重点清除**：复述参数/返回值与逐行代码的噪音注释、为脆弱 `setTimeout`/补丁辩解的逃逸舱注释（标 `REFACTOR-HACK` 提根因修法）、无机械门禁的 `DO NOT REMOVE` 祈祷注释。
3. **未验红不裸删**：`COMPILE-FIRST` 条款必须先经 `test-guardrails.sh` 验红（账本 `enforced`）再删旧散文。
4. **冷库隔离 & 跨客户换窗**：切换客户仓必须新开会话，`.fde/local/` 绝不入 Git；`.fde/archive/` 仅回溯事故时按需翻阅，平时禁读。

## 执行协议（4 步清淤法）

1. **体积与膨胀盘点**（跳过 `node_modules/`、`.venv/`、`dist/`、`.fde/archive/`）：
   - 统计 `AGENTS.md`、各类规则文件与 `.fde/*.md` 行数/字节数，核查死路径与模板错位路径（如分离仓里残留的假 `src/core/`）；
   - 运行 `python3 scripts/check-feature-list.py --brief` 检查膨胀（活跃 `passing > 10` 或 `>15KB` 或 `.fde/changes/ > 3`），对已完成项做 `--archive --dry-run` 与 `--archive-change <slug>` 预演；
   - 扫描噪音注释与 `REFACTOR-HACK` 逃逸舱注释（严格保护 5 类白名单与 `HOLD`）。
2. **四标签裁决 + Durability Test（单篇记忆 ≤50 行）**：
   - **`DELETE`**：复述源码/`package.json` 的概览、已 `enforced` 旧散文、过时 PoC 尸体、逐行复述型噪音注释；
   - **`COMPILE-FIRST`**：可机械化但尚未落门禁的规则 → 转 `fde-prose-to-lint`（个人跨仓防呆 → 转 Horon 电路）；
   - **`REFACTOR-HACK`**：为脆弱 Hack 辩解的注释 → 同步给最小根因修法；
   - **`HOLD` / `KEEP`**：外部平台怪癖（必留）与不可推断的私域硬口径/命令（压到最薄）。
3. **瘦身 `AGENTS.md`（≤120 行）**：只留 4 块——一键 `verify-loop.sh` 命令、真实三区目录表、不可推断的私域硬口径/脱敏红线（≤5 行）、短指针（且指引新会话用 `check-feature-list.py --brief`）。
4. **更新切换卡并停机确认**：刷新 `.fde/local/client-context-switch-card.md`，输出《清淤与冷归档清单》停机待批，批后执行并回写 `prose_deleted`。

## 失败分支（If X Fails → Y）
- **外部怪癖查无出处** → 严禁删，标 `HOLD` 回写 `02-repo-map.md`；
- **删文/清注释后 `verify-loop.sh` 变红** → 立刻回滚该项并转 `fde-prose-to-lint` 补门禁；
- **`.fde/local/` 被误 `git add`** → 立刻 `git reset HEAD .fde/local/` 并核查 `.gitignore`。
