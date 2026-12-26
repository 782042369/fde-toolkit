---
name: fde-delusional-refactor
description: "FDE 妄想式 10x/100x 极限重构与性能跃迁技能（v2.6）。USE WHEN: 原型已跑通但特判 ≥3 处腐烂、延迟/Token 成本超预算、回归震荡、需跳出局部最优做 100x 提速或删半简化、或将历史 Bug 全转属性测试（触发词: be-delusional, delusional refactor, 妄想重构, 10x, 100x, 删一半代码, 跳出局部最优, 极限优化）。NOT FOR: 脆弱遗留紧急热修、安全补丁、紧耦合小改、或缺乏契约测试锁与真实基线的混沌代码。"
---

# FDE Delusional Refactor（v2.6 极限重构与 10x/100x 跃迁）

> 核心原则：单轴极限目标 + 2–3 条硬不变量 + 冻结基线与契约测试锁 + 「1 改 1 验 1 TSV」。**无真实压测与回归测试底座时严禁裸跑“提速 100 倍”——那只会逼出删边界条件与假基准。**

## `.fde/` 契约
- **Reads**：`.fde/03-boundary-contract.md` + `.fde/04-baselines.md` + 现有契约测试
- **Writes**：更新 `.fde/04-baselines.md`（基线/前后实测/7 问结论）+ `.fde/local/refactor-log.tsv` + 隔离分支代码
- **Next**：`fde-adversarial-verify`（独立读真实 Diff 搞崩与验收）
- **Graceful Degradation**：无 `.fde/` 时直接在对话输出诊断、单代码块 Prompt 与实测对比

## 禁用边界与硬停机门禁
- **严禁用于**：线上紧急热修、安全补丁、紧耦合小改、无测试兜底代码；严禁生产部署、`git push --force` 或外部付费压测。
1. **无基线/无测试锁直接停机**：开工前必须先在 `.fde/04-baselines.md` 冻结实测基线且契约测试全绿；缺则只允许先补测试与测量脚本。
2. **方案确认后才动手**：输出阶段一诊断与单代码块改写 Prompt 后**立刻停机**，等用户明确批准再在隔离分支开工。
3. **四不妥协**：单轴放大（禁范围膨胀）、只锁 1 个最狠方案（禁 A/B/C 和稀泥）、硬不变量限 **2–3 条**、禁自动降档（仅实测撞到物理/算法极限 **Honest Floor** 时凭 Profile/反例停止）。
4. **锚点防陈旧**：所有数字绑定 `base SHA + head SHA + patch-id`；转述的倍率一律视为未核验，须亲自重跑。

## 执行协议（4 步闭环）

1. **Step 0 栈探测 + 冻结基线与测试锁**：核查真实技术栈（含 `frontend/`/`backend/`），跑通契约测试与真实 Benchmark，将 P50/P95、Token、LOC 等基线冻进 `.fde/04-baselines.md`。
2. **锁 2–3 条硬不变量**：① 对外契约与黄金集零回归；② 红区权限/脱敏/幂等边界零削弱；③ `verify-loop.sh` 全绿零裸豁免。
3. **四选一单轴改写（输出后强制停机）**：
   - **A. 10x–100x 性能/成本跃迁**（同环境交替多轮 Benchmark + Profile + 7 问）
   - **B. 激进减法**（零回归净删 ≥50% 代码，验 `git diff --stat`）
   - **C. 全量系统化**（将 `git log` 历史 Bug 逐条转为永久 Property/Contract Test）
   - **D. 穷尽证伪**（提取隐式不变量，形式化验证或给出最小可复现反例）
4. **隔离分支「1 改 1 验 1 TSV」+ Brendan Gregg 7 问**：
   - 切 `refactor/delusional-<slug>`；每次只验 1 个假设，**净进步才 commit，无进步或回归立刻 discard**，逐轮记 `.fde/local/refactor-log.tsv`；
   - 交付必答 7 问（限速器是什么 / 双方生产调优对等 / 物理极限 / 零错输出 / 交替多轮中位数与波动 / 端到端受益 / 工作全在计时区内），写回 `.fde/04-baselines.md`。

## 失败分支（If X Fails → Y）
- **缺测试锁或基线** → 拒开工，仅交付最小测试锁与测量脚本；
- **单轮无进步/回归** → 立刻 `git checkout -- .` 丢弃并在 TSV 记因，严禁带病叠补丁；
- **连撞 3 轮墙** → 熔断拉火焰图判 **Honest Floor** 或前提错误，记 `.fde/05-incidents-and-lessons.md` 停机汇报；
- **最终未达标或答不出限速器** → 标 `ABORT` 丢弃分支，保留基线留档。
