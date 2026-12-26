---
name: fde-feedback-flywheel
description: "FDE 错误自免疫、Horon 膝跳反射分流、排障沉淀与底座反哺飞轮技能（v2.6：含单步收口快路径）。USE WHEN: Loop 1 连挂 3 轮或 Swarm 超 2 轮熔断、人工第 2 次纠正同类错误、对抗审查产出实锤、需沉淀 Horon 电路或 .fde/solutions/ 排障卡、归档 .fde/changes/ 与 feature-list、或触发三次法则反哺底座（触发词: feedback flywheel, 错题免疫, 失败飞轮, shift left, reflect, meditate, oops, solutions, horon, 三次法则, 底座反哺）。NOT FOR: 仅出现 1 次且非高危安全的偶发笔误。"
---

# FDE Feedback Flywheel（v2.6 错误免疫、Horon 分流与反哺飞轮）

> 核心原则：`@poteto` **Shift Left** + `/oops` 先查状态 + **仓库硬门禁 vs Horon 个人膝跳反射双轨分流** + 单步快路径收口（防止 3 技能接力太重导致飞轮空转）。

## `.fde/` 契约
- **Reads**：熔断日志 / 第 2 次人工纠偏 / 审查实锤 / Shadow 失败簇 + `.fde/05-incidents-and-lessons.md` + `check-feature-list.py --brief`
- **Writes**：更新 `.fde/05-incidents-and-lessons.md` +（按分流）双夹具/规则、或 Horon `sensor/guard` 电路、或 ≤50 行 `.fde/solutions/<category>/<slug>.md` + 脱敏反哺草案
- **Next**：复杂 AST/Lint 编译交 `fde-prose-to-lint`；简单错题走本技能**单步收口快路径**直接闭环
- **Graceful Degradation**：无 `.fde/` 时直接输出免疫方案、夹具代码、Horon 节点建议或排障卡

## 硬停机门禁
1. **业务 PR 隔离**：技能或底座护栏改动不混进业务功能 PR（紧急修 CI 除外，贴 `governance-allowed`）。
2. **防过度免疫**：仅对 ① `repeat_count >= 2`；② 红区安全/数据完整事故；③ Shadow 失败簇触发编译；偶发笔误仅登记观察。
3. **放宽护栏前先扩 Eval**：`/meditate` 定期做减法（含检查哪些 Skill/规则可因模型变强直接删掉——`Disappearing Skills`），但放宽旧护栏前必先把其拦截案例写入 `golden-cases.json`。
4. **排障卡严守 ≤50 行**：能编译成 Lint/测试/Horon 电路的绝不写成 `.fde/solutions/` 散文卡。
5. **底座反哺强制脱敏**：回流至本工具箱仓库（`fde-toolkit`，并通过 `fde-sync.sh` 同步老仓）前，逐行核查零客户名、零私有域名与凭据。

## 执行协议（4 步飞轮 + 双轨分流）

1. **Step 1 `/oops` 先查状态再查代码**：遇熔断先依序排查 ① `.fde/state.md` / `feature-list.json` 是否冲突过时；② 虚拟环境/构建缓存/`node_modules`/僵尸进程；③ `.env` 与 Docker 入口配置；④ 脏 Worktree。确认环境无误再定性代码/规则缺陷。
2. **Step 2 四分流路由（消灭“两张皮”）**：在 `05-incidents` 聚类递增 `repeat_count` 后按性质分流：
   - **分支 A（仓库代码/架构/团队通用错误）** → 造 `bad/good` 夹具 + 编译进 `ast-grep`/测试/CI（小规则直接在本步验红并删旧散文完成**单步收口**；复杂规则交 `fde-prose-to-lint`）。
   - **分支 B（个人跨项目协作习惯 / 工具调用瞬间防呆）** → 如切分支、禁 `npm`、禁 `rm -rf`、提交/回复坏习惯——**直接按 `horon-circuit` 建 Horon `sensor/guard` 全局膝跳反射**，绝不再往每个项目重复塞 `AGENTS.md` 散文！
   - **分支 C（无法机械化的高价值环境/SDK 排障根因）** → 写 ≤50 行 YAML 卡进 `.fde/solutions/<category>/<slug>.md`（`title/category/symptoms/root_cause/verified_date` + 解法），标 `hold_documented`。
   - **分支 D（单次非高危笔误）** → 仅登记观察，结束。
3. **Step 3 冷归档防膨胀收口**：特性合并后，及时执行 `check-feature-list.py --archive-change <slug>`；当 `verify-loop.sh` 报 `fde-bloat-budget` WARN（`passing > 10` 或 `>15KB`）时，先 `--archive --dry-run` 再 `--archive`，仅把永久新口径提炼回 `AGENTS.md`（≤5 行索引）或 `03-boundary-contract.md`。
4. **Step 4 三频次防腐与底座同步**：
   - **`/reflect`（高频）**：熔断/第 2 次纠偏/合并后执行 Step 1–3；
   - **`/ruminate`（每周五）**：扫本周 `git log` 高频修复与 Shadow 日志，宁交 3 条硬核不凑 9 条水文；
   - **`/meditate`（模型升级/大里程碑）**：可行动项 `<3` 条直接早退；做 **Kirby 减法审计**（淘汰冗余 Skill 段落与已失效护栏，放宽前先扩 Eval）；达 **Rule of 3（≥3）** 或修补了通用脚本坑（如 monorepo / `ast-grep`）时，脱敏反哺底座并用 `fde-sync.sh --dry-run` 同步已有项目。

## 失败分支（If X Fails → Y）
- **`bad/` 夹具未变红或 `good/` 误杀** → 严禁标 `enforced` 或删文，修规则直至 `test-guardrails.sh` 全绿；
- **`.fde/solutions/` 卡片其实可 Lint 或超 50 行** → 驳回写卡，转门禁或压缩至 ≤50 行；
- **待归档 `changes/<slug>` 仍有未 `passing` 项** → 硬拦截归档；
- **反哺草案含客户私有信息** → 强制泛化脱敏后复审再落盘。
