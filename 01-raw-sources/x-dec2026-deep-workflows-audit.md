# 2026-12-27 X 登录态高价值工作流增量实查归档（v3.1 能力升级依据）

> **采信口径**：全部 12 条原帖均为 2026-12-27 在登录态 `https://x.com` 打开原帖页展开全文及关键回复核验的一手实战内容（时间跨度 2026-11-17 至 2026-12-27），已与本目录既有底稿全量查重（零重复）。严守 v3.0 极简边界：**只吸收真正补齐能力盲区、零脚手架膨胀的机制，明确拒绝重型编排壳。**

---

## 一、直接吸收进 v3.0 技能与模板的 8 条高杠杆原帖

| 来源与日期 | 互动量级 | 核心工程机制与实证数据 | 落地位置 | 原帖 URL |
| :--- | :--- | :--- | :--- | :--- |
| **`@trq212`**（2026-12-27） | 15.8K★ / 21.3K 书签 | 实现过程中持续记录所有「需求未明说、AI 自行拍板的设计与品味决策 + 备选方案」，交活时统一自报，避免人类通读全量 diff 挖隐式假设。 | `fde-verify`、`fde-ui-craft` 交付出口 | https://x.com/trq212/status/2136923689232855137 |
| **`@bcherny`**（2026-12-26 / 12-27） | 1.7K★ / 4.4K 书签（+QT 1.3K★） | 扫描老仓历史 Bug/回归，用最简类型与 Lint 规则爬坡覆盖（Claude Code 仓一夜拦掉 30%–40% 历史回归；社区实测 45 分钟零新增依赖从 35.6% 爬至 94.1%）。 | `fde-shift-left` 老仓回归挖掘 | https://x.com/bcherny/status/2136639215517786301 |
| **`@Prayag12B`**（2026-12-15） | 177★ / 268 书签 | 扫最近 50 条 `fix:`/`revert:` 聚类复发根因转确定性门禁；**关键铁律**：新检查必须在历史 Bug Commit 跑红、Fix Commit 跑绿；独立验证不得信作者挑子集跑出的“全绿”。 | `fde-shift-left` 双 Commit 验真、`fde-verify` | https://x.com/Prayag12B/status/2132816277827911719 |
| **`@addyosmani`**（2026-11-17 & 12-18） | 5.2K★ / 12.7K 书签；3.0K★ / 6.2K 书签 | 拆解 Claude Code 团队验证体系：① 审 PR 必须读 base 分支 `REVIEW.md`/规则（**防裁判被篡改**），且 edit Hook 拦不住 Shell `sed` 改测试，须在审查红区严防改松测试；② **具象边界 I/O 样例 + 先红复现测试**破代码/测试同源偏差；③ Flaky 测试禁加 `sleep`/`skip`/刷重试；④ Diff 触发式检查清单与迁移期新旧双跑（Differential Testing）。 | `fde-kickoff`、`fde-verify`、`acceptance.md.template`、`REVIEW.md.template` | https://x.com/addyosmani/status/2122590683055993308 ；https://x.com/addyosmani/status/2133821323004760171 |
| **`@gwevans6`**（2026-12-23） | 5.9K★ / 13.3K 书签 | 4,000+ 会话 / 7,000+ UI 纠偏炼出的硬核去 AI 味黑名单：封杀 eyebrow 眉标、`"01"/"02"` 假编号、`"X，而不是 Y"` 腔、`a · b` 拼接条、彩色左竖线、`IconSparkles`、装饰 KPI 砖与呼吸点；**选中态禁改 `font-weight` 防抖动**；单视图 ≤1 实心主按钮、禁弹窗套弹窗、Tab/筛选进 URL、删 UI 顺手清孤儿代码（zombie plumbing）。 | `fde-ui-craft` 反 AI 味底线与 Mode B/C/D | https://x.com/gwevans6/status/2135441238375489556 |
| **`@ChromiumDev`**（2026-12-24） | 707★ / 420 书签 | Chrome 159+ 原生支持 `/inspect-in-devtools`（支持 Antigravity / Claude Code / Codex / Cursor）：在 Elements/Network/Performance/Styles 面板直接圈选具体节点、请求、Trace 或实时 CSS 修改发给 Agent，取代整页 HTML/HAR 倾倒。 | `fde-ui-craft`、`fde-verify` 调试推荐 | https://x.com/ChromiumDev/status/2135844236977447021 |
| **`@TiagerBao`**（2026-12-10） | 1.0K★ / 1.3K 书签 | 实测 `playwright-cli` + Skill vs 浏览器 MCP：10 步 Web 测试 **~27K vs ~114K Token（4 倍省流）**；单次检查 1 条 Shell/2 轮 vs 19 工具调用/9 轮。 | `fde-verify`、`smoke-runtime.sh` 探针建议 | https://x.com/TiagerBao/status/2130977880884891850 |

---

## 二、周期自检、架构参考与明确暂不引入（4 条）

| 来源与日期 | 互动量级 | 核心内容 | 处置结论 | 原帖 URL |
| :--- | :--- | :--- | :--- | :--- |
| **`@JJBondBuilds`**（2026-12-18） | 4.7K★ / 9.3K 书签 | 拆解 Anthropic《Rethinking Claude Code》：为旧模型写的 `IMPORTANT`/`MUST` 保姆约束会反噬强推理新模型；用官方指南+现配置出只读减法 diff 审计。 | 纳入 `fde-shift-left` **模型升级周期减法自检** | https://x.com/JJBondBuilds/status/2133783768112775552 |
| **`@savvy_luvvvv`**（2026-12-20） | 378★ / 456 书签 | 拆解 Google Harness²（行为 Diff 迭代）与 `auto-harness`（扫失败日志自动提补丁跑回归，Tau3 `0.56 → 0.78`），指出多数废轮次耗在重复微决策。 | **个人参考**（用于定期抽查自身失败日志调优个人规则/记忆，不塞客户仓） | https://x.com/savvy_luvvvv/status/2134593400955715607 |
| **`@ErwinWu000`**（2026-11-30） | 3.1K★ / 7.6K 书签 | 多 Agent 编排器四大分布式原语：双层线程（`AppThread`/`ProviderThread`+游标增量切换保 KV Cache）、`Task ID` 与 `Dispatch ID` 分离防过期回调覆盖、持久化邮箱胜过 RPC 树、CLI+Skill 胜过全量 MCP。 | **架构参考**（留作 FDE 多 Agent 平台设计资料，不改轻量模板） | https://x.com/ErwinWu000/status/2127418399672463751 |
| **`@akshay_pachaar`**（2026-12-21） | 460★ / 710 书签 | `HarnessRouter` / UHP 统一多 Harness 路由协议（单入口切规划/编码/审查不同 CLI）。 | **暂不引入**（早期重型编排壳，违背 v3.0 工具无关极简定位） | https://x.com/akshay_pachaar/status/2134990929958518884 |
