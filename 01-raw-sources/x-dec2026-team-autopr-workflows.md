# 2026-12 X 登录态多人协作、自动 PR 与高价值实战工作流归档（截至 2026-12-25）

> **采信口径**：全部原帖均为 2026-12-25 在登录态 `https://x.com` 展开全文核验的一手实战复盘（跳出 `@poteto` 单一视角，覆盖一线高吞吐工程团队、Claude Code 作者、Anthropic 内部工程与中文圈深度拆解），直接驱动本工具箱 **v2.7 多人分级自动 PR、Merge Queue 防撞库与 PR Steward 自动推进闭环**。

---

## 一、高价值实战原帖精选台账

| 来源与日期 | 互动量级 | 核心实战数据 / 踩坑血案 | 对本系统 v2.7 的直接吸收落点 | 原帖 URL |
| :--- | :--- | :--- | :--- | :--- |
| **`@tvykruta`**（2026-12-22） | 1,119★ / 1,988 书签 | 20 Agent 并行 **8 周合并 2,508 PR**（峰值 107 PR/天）；暴露 3 大崩溃点：① CI 20–35m 而 11m 合并一次致 29% PR 反复过期重跑；② 共享测试 helper 致每个小 PR 多跑 1,382 无关测；③ **两个绿灯 PR 相隔 37s 合并生成同编号 DB 迁移（`0370`）线上直接炸库**（引用研究：79.4% Agent PR 与其他开放 PR 重叠，跨 Agent 冲突率 41.7%）。 | ① `fde-pr-gate.yml` 支持 **`merge_group`** 接 GitHub Merge Queue；② 新增**数据库迁移防重复编号/多头冲突硬拦截**且迁移/依赖变更强制升 **Tier 2 人工审批**；③ 倡导两层 CI（Pre-merge ≤2m 快检 + Post-merge 全量）。 | `https://x.com/tvykruta/status/2135051134892912721` |
| **`@bcherny`**（Boris Cherny，Claude Code 作者，2026-12-24） | 73K★ / 149K 书签 | 12 帖实战长线程：Anthropic 内部转向云端异步 Projects，推行 **PR Stewarding（自动盯 PR、自动修 CI/评论直到可合）** + **分级自动审批** + **每周定时 Routines（删死代码、fuzzing、修 flaky tests、压 CI P90 <5m）**；强调高目标弱步骤指令。 | 落地 **`scripts/fde-auto-pr.sh`（`claim` / `submit` / `steward`）** 实现 PR 自动提交、CI 轮询自修（≤2 轮封顶）与分级自动推进。 | `https://x.com/bcherny/status/2135821781680509089` |
| **`@dotey`**（拆解 Anthropic PM Morgan Lunt，2026-11-20） | 348★ / 469 书签 | Anthropic 团队级自动审查架构：**三档人类参与（Tier 0 零人 / Tier 1 发起人+自动审绿灯即合 / Tier 2 核心域 2+ 人必审）**；3 大血坑：① 7 个审查机器人互怼刷出 50–200 commit → **合并为单一主审去重**；② 死磕鸡毛蒜皮 → **单轮全量报出 + 阻断/Nit/遗留三档 + ≤3 轮收敛**；③ 审查规范独立放 **`REVIEW.md`**，每周扫人类反驳评论自动反哺。 | ① 落地 **Tier 0 / Tier 1 / Tier 2** 自动定级；② 新增根目录 **`REVIEW.md.template`**（与 `AGENTS.md` 解耦）；③ `fde-weekly-hygiene.yml` 新增每周反驳评论汇总提醒反哺 `REVIEW.md`。 | `https://x.com/dotey/status/2123555597387813050` |
| **`@0xRajat`**（2026-12-23） | 717★ / 1,470 书签 | Agent 原生代码库 59 条 CI 提速：目标 `pre-commit <3s`、`PR P95 <2m`；**核心避雷：仅 `main` 写共享依赖缓存、PR 分支只读不写**（防并发 PR 驱逐热缓存）；提供单命令本地复现必需 CI 检查。 | 在 `fde-pr-gate.yml` 固化新提交取消旧跑、只读缓存最佳实践指引与单命令本地 `verify-loop.sh` 对齐。 | `https://x.com/0xRajat/status/2135684988943376757` |
| **`@akshay_pachaar`**（2026-12-08 & 12-16） | 687★ / 1,231 书签；262★ | ① 独立 Evaluator **必须剥夺写/编辑工具**防偷偷打补丁糊弄过关；② **`git worktree` 只隔代码不隔共享账本**，多 Agent 并发会抢同一工单或崩溃卡死 `building`，须用原子认领 + 租约/状态分支经 Merge Queue 合入主干。 | ① `fde-auto-pr.sh claim` 查开放 PR 防抢活；② 个人 PR 不改共享 `feature-list.json` 翻绿，由 **`fde-main-state-sync.yml` 主干单写者合并后自动翻 `passing`**，根除多人 JSON 冲突。 | `https://x.com/akshay_pachaar/status/2130310275698245713` |
| **`@ClaudeDevs`**（2026-12-15 / 12-18） | 10K★ / 23K★ | 推出 `/eval-builder`，直接用团队**历史真实出过 Bug 的旧 PR** 构建审查回归评测集，量化召回率与误报率。 | 纳入 `REVIEW.md` 与 `fde-adversarial-verify` 长期评测演进指引。 | `https://x.com/ClaudeDevs/status/2133677663692947473` |
| **`@TiagerBao`**（2026-10-30） | 2.3K★ / 3.3K 书签 | 微软 `TokenEconomizer` 实测降本 18.4%–30.9%：自动打断同一报错上的死循环空烧额度 + 裁剪闲置工具 + 项目级踩坑复利。 | 与本系统“≤2 轮自动修 CI 熔断刹车阀 + 禁止死循环”高度共振。 | `https://x.com/TiagerBao/status/2116025945769599313` |
