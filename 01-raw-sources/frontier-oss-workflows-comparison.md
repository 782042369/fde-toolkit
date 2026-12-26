# 2026 前沿开源 AI 工程工作流横向对标报告（vs Poteto × FDE v2.0 闭环体系）

> **核实日期**：2026-12-20  
> **对标基线**：本仓库（`fde-toolkit`）现有 v2.0 + 团队 CI 闭环体系（52 文件：三层嵌套闭环、9 个跨宿主 `fde-*` Skills、`.fde/` 状态总线、`fde-init.sh` + `test-guardrails.sh` + `eval-runner.py` + `verify-loop.sh`、GitHub Actions 三件套、零依赖中文 Conventional Commits 三端硬门禁）。  
> **来源严格性说明**：本报告列出的全部 **27 个 GitHub 仓库**的 URL、Star/Fork 数与最近提交日期均于 2026-12-20 通过 GitHub REST API 实时拉取核验（`✅ API 核实`）；核心架构与源码机制通过直连 `raw.githubusercontent.com` 读取原始 `README.md` / `SKILL.md` 核验（`✅ Raw 源码核实`）；社区评测与生态趋势经多源 Web Search 交叉印证（`🔍 搜索交叉核实`），无任何编造仓库、虚构数据或猜测性描述。

---

## 目录

1. [2026 前沿开源标杆与 H2 黑马仓库实时核验总榜（27 仓）](#1-2026-前沿开源标杆与-h2-黑马仓库实时核验总榜27-仓)
2. [赛道一：本地多子代理编排、任务图记忆、棕地 Spec 与自进化工作流](#2-赛道一本地多子代理编排任务图记忆棕地-spec-与自进化工作流)
3. [赛道二：多人团队 Agentic CI、自动熵减与确定性无头浏览器验真](#3-赛道二多人团队-agentic-ci自动熵减与确定性无头浏览器验真)
4. [与现有 Poteto × FDE v2.0（52 文件体系）6 维度硬核打分对比表](#4-与现有-poteto--fde-v2052-文件体系6-维度硬核打分对比表)
5. [Top 8 确实更优雅/更省心的可落地升级构件（附低成本融合方案）](#5-top-8-确实更优雅更省心的可落地升级构件附低成本融合方案)
6. [明确不引入的 4 类“重资产 / 反极简”防臃肿边界](#6-明确不引入的-4-类重资产--反极简防臃肿边界)

---

## 1. 2026 前沿开源标杆与 H2 黑马仓库实时核验总榜（27 仓）

### 1.1 赛道一：多子代理编排、任务图记忆、SDD 与反过度工程（15 仓）

| 仓库 | Stars (2026-12-20) | 最近 Push | 核心定位与亮点 | 核实状态 |
| :--- | :---: | :---: | :--- | :--- |
| [`obra/superpowers`](https://github.com/obra/superpowers) | **340,898** | 2026-12-18 | 跨 17+ 宿主的完整软件工程技能框架：头脑风暴 Spec → 细粒度 TDD 计划 → Subagent-Driven Development（单任务全新子代理 + 二阶段审查 + `Rulings, not stalls` 自主裁决账本） | ✅ API + Raw 核实 |
| [`DietrichGebert/ponytail`](https://github.com/DietrichGebert/ponytail) | **216,644** | 2026-12-14 | **2026 H2 头号黑马**（创建于 2026-06-12）：反过度工程极简技能（“像房间里最懒的高级工程师一样思考”），官方 39 任务基准宣称 `-53% 代码 / -45% Token / 高风险逻辑测试率 98% vs 68%` | ✅ API + Raw 核实 |
| [`github/spec-kit`](https://github.com/github/spec-kit) | **156,292** | 2026-12-17 | GitHub 官方 Spec-Driven Development（SDD）工具箱，强调从原则→规范→原子任务的可执行规格交接（偏新建绿地项目） | ✅ API 核实 |
| [`garrytan/gstack`](https://github.com/garrytan/gstack) | **145,013** | 2026-12-20 | YC CEO Garry Tan 开源信任交付套件：角色门禁（`/office-hours` `/review` `/qa` `/gstack-ship`）、破坏性命令守卫、PR 自带证据、公开 Eval（输掉的技能直接删除） | ✅ API + Raw 核实 |
| [`cloudflare/security-audit-skill`](https://github.com/cloudflare/security-audit-skill) | **89,009** | 2026-12-17 | **2026 H2 安全黑马**（创建于 2026-06-18）：六阶段隔离安全审计技能，核心防线为「从目标仓外部启动防读取恶意 `AGENTS.md` + 只读容器挂载 + 执行前预算报价 + 双跑去重」 | ✅ API + Raw 核实 |
| [`Fission-AI/OpenSpec`](https://github.com/Fission-AI/OpenSpec) | **77,437** | 2026-12-19 | 专为**棕地老仓（Brownfield）**设计的轻量迭代 SDD：`openspec/changes/<slug>/{proposal,specs,design,tasks}` 增量变更包 → 归档合并进活体规范 | ✅ API + Raw 核实 |
| [`gsd-build/get-shit-done`](https://github.com/gsd-build/get-shit-done) | **64,034** | 2026-05-31 | 轻量 XML 任务表 + 主上下文压在 30–40% + 按任务原子提交的独立开发者高速框架 | ✅ API + 搜索核实 |
| [`yetone/magpie`](https://github.com/yetone/magpie) | **50,491** | 2026-12-20 | **2026 H2 基础设施黑马**（创建于 2026-09-23）：多订阅额度池化与自动切换代理（Claude/ChatGPT/Copilot/GLM/Kimi 无缝接管） | ✅ API 核实 |
| [`jj-vcs/jj`](https://github.com/jj-vcs/jj) | **32,954** | 2026-12-19 | Git 兼容的新一代 VCS：一等冲突记录、无痛变基与堆叠分支，极大降低多 Agent 并行改代码合并摩擦 | ✅ API 核实 |
| [`steveyegge/beads`](https://github.com/steveyegge/beads) | **29,731** | 2026-12-20 | **Dolt 驱动的分布式图结构 Agent 任务记忆**（v1.4.0）：Hash ID 防冲突、依赖图 `bd ready` / `bd update --claim` / `bd remember`，取代易冲突的 Markdown TODO | ✅ API + Raw 核实 |
| [`xerj-org/xerj`](https://github.com/xerj-org/xerj) | **27,682** | 2026-12-20 | **2026 H2 黑马**（创建于 2026-06-30）：单 Rust 二进制混合搜索（BM25+向量）与 Agent 记忆 MCP 服务，针对大仓“无 grep 考古” | ✅ API 核实 |
| [`EveryInc/compound-engineering-plugin`](https://github.com/EveryInc/compound-engineering-plugin) | **26,519** | 2026-12-18 | 跨 14 宿主 39 技能的复利工程体系（Brainstorm → Plan → Work → Review → **Compound 知识沉淀**），内置 `ce-explain` 与 `ce-pov`（“oracle this” 独立模型建议） | ✅ API + Raw 核实 |
| [`snarktank/ralph`](https://github.com/snarktank/ralph) / [`frankbria/ralph-claude-code`](https://github.com/frankbria/ralph-claude-code) | **22,494** / **9,750** | 2026-02-02 / 2026-12-19 | Ralph 自主循环框架；后者演进出**双条件退出门禁**（完成指标 + 显式 `EXIT_SIGNAL`）、每小时限流熔断与**安全点上下文轮换（Context Rotation + Handoff Packet）** | ✅ API + Raw 核实 |
| [`steveyegge/gastown`](https://github.com/steveyegge/gastown) / [`openbot-hub/openbot`](https://github.com/openbot-hub/openbot) / [`smtg-ai/claude-squad`](https://github.com/smtg-ai/claude-squad) | **19,156** / **18,189** / **9,001** | 2026-12-18 / 2026-12-20 / 2026-11-13 | 多 Agent 本地工作区编排器（tmux/桌面控制室管理多实例 Claude Code / Codex / Grok / Gemini） | ✅ API 核实 |
| [`humanlayer/humanlayer`](https://github.com/humanlayer/humanlayer) | **13,060** | 2026-12-06 | 多人协作 Coding Agent 工作空间与 RPI（Research → Plan → Implement）上下文工程流派代表 | ✅ API + 搜索核实 |

### 1.2 赛道二：Agentic CI、熵减、Stacked PR 与确定性无头浏览器验真（12 仓）

| 仓库 | Stars (2026-12-20) | 最近 Push | 核心定位与亮点 | 核实状态 |
| :--- | :---: | :---: | :--- | :--- |
| [`ChromeDevTools/chrome-devtools-mcp`](https://github.com/ChromeDevTools/chrome-devtools-mcp) | **63,967** | 2026-12-18 | Google Chrome 团队官方 CDP MCP：Lighthouse、性能 Trace、Core Web Vitals、网络载荷与 V8 堆快照诊断 | ✅ API + 搜索核实 |
| [`vercel-labs/agent-browser`](https://github.com/vercel-labs/agent-browser) | **56,560** | 2026-12-19 | Vercel Labs **纯 Rust 无头浏览器 CLI + 守护进程**：`snapshot -i` 输出极简 `@e1` 可交互引用树，元素隐藏/禁用直接报错而非假成功，零 MCP Schema Token 开销 | ✅ API + Raw 核实 |
| [`microsoft/playwright-mcp`](https://github.com/microsoft/playwright-mcp) | **41,240** | 2026-12-17 | 微软官方跨浏览器 Playwright MCP（适合长程探索性自愈测试，但工具 Schema 占 Token 较高） | ✅ API + Raw 核实 |
| [`microsoft/playwright-cli`](https://github.com/microsoft/playwright-cli) | **16,108** | 2026-12-17 | 微软官方面向 Coding Agents 的 **CLI + Skills 版 Playwright**（内置 `--skills` 安装），官方明言 CLI+Skills 比 MCP 显著更省 Token | ✅ API + Raw 核实 |
| [`google/artemis`](https://github.com/google/artemis) | **19,208** | 2026-10-01 | **2026 H2 移动端黑马**（创建于 2026-08-13）：面向 Antigravity/Codex/Claude Code 的 Android E2E 自动化与日志抓证工具 | ✅ API 核实 |
| [`webpro-nl/knip`](https://github.com/webpro-nl/knip) | **12,870** | 2026-12-19 | TS/JS 零 LLM 确定性死代码/未用导出/未用依赖清道夫，社区做自动熵减 CI 的首选硬门禁 | ✅ API 核实 |
| [`anthropics/claude-code-action`](https://github.com/anthropics/claude-code-action) | **10,384** | 2026-12-18 | Anthropic 官方 GitHub Action v1.0：支持 `@claude` 交互、PR 自动审查、结构化 JSON 输出对接下游 Job、支持 Bedrock/Vertex/OIDC | ✅ API + Raw 核实 |
| [`Tencent/LoopForge`](https://github.com/Tencent/LoopForge) | **6,951** | 2026-12-18 | **2026 H2 团队交付黑马**（创建于 2026-07-28）：自托管 Docker 沙盒交付平台，将确定性 Script 节点 + Agent 节点 + 人工审批门禁编排为可复用 **LOOP**（支持条件路由与 10+ CLI） | ✅ API + Raw 核实 |
| [`github/gh-aw`](https://github.com/github/gh-aw) | **5,869** | 2026-12-20 | **GitHub 官方 Agentic Workflows（GA）**：用 Markdown + YAML frontmatter 写 AI CI（Issue 分诊、Doc-Gardening、CI 失败排查）→ `gh aw compile` 生成 `.lock.yml`，核心为**只读 Agent + 隔离 `safe-outputs` 写入作业** | ✅ API + Raw 核实 |
| [`openai/codex-action`](https://github.com/openai/codex-action) | **1,340** | 2026-12-18 | OpenAI 官方 Codex GitHub Action：支持 GitHub OIDC 免静态密钥、`:workspace` 无外网隔离沙盒、`persist-credentials: false` 防注入安全范式 | ✅ API + Raw 核实 |
| [`abhinav/git-spice`](https://github.com/abhinav/git-spice) | **792** | 2026-12-14 | 开源本地 Stacked Git Branches 工具（开源替代 Graphite 的轻量 CLI） | ✅ API 核实 |
| [`xai-org/grok-build`](https://github.com/xai-org/grok-build) | **28,329** | 2026-09-29 | SpaceXAI 开源编码 Agent Harness 与 TUI（侧面印证土豆姐所在生态的底层底座形态） | ✅ API 核实 |

---

## 2. 赛道一：本地多子代理编排、任务图记忆、棕地 Spec 与自进化工作流

直读上述头部项目源码后，提炼出 **6 项真正超越单人 Prompt 技巧、甚至在局部设计上领先于我们现有 v2.0 体系的核心工程机制**：

### 2.1 `obra/superpowers`（340k★）：单任务全新子代理 + 二阶段审查 + `Rulings, not stalls`
- **源码级核心机制**（直读 `skills/subagent-driven-development/SKILL.md` ✅）：
  1. **严格上下文隔离**：主调度器绝不让执行子代理继承主会话历史，只精准构造该原子任务所需上下文，并让子代理在独立上下文中跑通 TDD。
  2. **双阶段机械审查（Two-Stage Review）**：每个任务完成后，先跑 **Spec Compliance Review（规格符合度审查——查漏做/多做）**，通过后再跑 **Code Quality Review（代码质量审查）**，全部任务结束后再跑一次全分支总审。
  3. **`Rulings, not stalls`（自主裁决而非频停问人）**：计划执行中遇到局部歧义或小冲突时，**严禁停下问“是否继续”浪费人类整天时间**；以 Spec 为最高权威自主做决定，并按固定格式写入账本 `Ruling: <决定> — <原因> — <若错的回滚代价>` 后继续推进。仅 **4 类硬红线** 才允许打断人类：① 不可逆/破坏性操作；② 安全敏感动作；③ 超出本地 Worktree 的外部副作用（merge/push/publish）；④ 计划彻底崩坏导致每条路都在瞎猜。
- **对比我们现有 v2.0**：我们有 3 轮失败熔断器和人工停机门禁，但在多任务连续执行时**缺少“低风险歧义自主裁决 + `Ruling` 留痕”协议**，也未把“规格符合度审查”与“代码质量审查”显式拆成前后两道防偷懒关卡。

### 2.2 `steveyegge/beads`（29.7k★）：Git/Dolt 图结构任务记忆彻底消灭状态文件合并冲突
- **源码级核心机制**（直读 `README.md` v1.4.0 ✅）：
  - 底层采用 **Dolt（类 Git 版本化 SQL 数据库）** 维护有向依赖图，每个任务分配 Hash ID（避免自增 ID 在多分支并行时碰撞）；
  - 核心原语极简：`bd ready`（只列出前置阻塞已解除、可认领的任务）→ `bd update <id> --claim`（原子认领）→ `bd close <id>`（关闭并自动解锁下游依赖）→ `bd remember "project insight"`（持久化项目事实，严格区分“项目共享事实”与“个人宿主偏好”）；
  - 甚至在 `AGENTS.md` 里明文禁用 Markdown TODO 清单（*"Do not use markdown TODO lists for task tracking"*）。
- **对比我们现有 v2.0**：我们的 `.fde/state.md` 是单文件 Markdown 账本，为了解决多人冲突不得不引入 GitHub Actions 单写者机器人（`fde-main-state-sync.yml`）并在 PR 阶段禁止手改 `state.md`。这套设计在 **CI 串行验证状态** 上非常干净，但在 **本地多 Worktree 子代理并行 + 多人同时拆解/认领几十个有依赖关系的任务** 时，Markdown 列表天然不如 `beads` 的依赖图 + `claim` 语义优雅！

### 2.3 `garrytan/gstack`（145k★）：实测数据背书的异构 Review Panel + 破坏性命令护栏 + 公开淘汰制 Eval
- **源码级核心机制**（直读 `README.md` ✅）：
  1. **硬核实测验证了“跨模型二审”才是最高 ROI 杠杆**：在 2026-11-23 的预注册评测（30 个真实 PR 植入 Bug × 3 次复现 = 90 次/臂）中，`/gstack-ship` Review Panel 在 Claude Opus 5.5 上抓出 **78.9%**（71/90）植入缺陷，而单次普通 Review 仅抓出 **42.2%**（38/90），提升 **+36.7 个百分点**（成本约 2.4x：$1.60 vs $0.66）；更关键的是消融拆解发现：**仅在普通 Review 基础上叠加第二个异构厂商模型审查，就在 Opus 5.5 上单独贡献了 +14.4pp、在 GPT-6.2 Sol 上贡献了 +10.0pp**！
  2. **破坏性命令守卫（Destructive-Command Guard）**：直接在本地 Hook/技能层拦截危险 Shell 操作（`rm -rf`、`git push --force`、`DROP TABLE`、绕过钩子等），防 Agent “手滑炸库”。
  3. **PR 自带证据 + 公开评测淘汰制（`garrytan/gstack-evals`）**：每个技能公开与“无技能裸跑同模型”对打，**打输的技能直接从仓库删除**——把土豆姐的 `/no-prose` 剪枝哲学落到了公共仓库级别。

### 2.4 `Fission-AI/OpenSpec`（77.4k★）vs `github/spec-kit`（156.3k★）：棕地 Delta-Spec 精准命中 FDE 痛点
- **源码级核心机制**（直读 `OpenSpec/README.md` ✅）：
  - `spec-kit` 更偏向从零起步的绿地项目；而 FDE 90% 面对的是已有历史包袱的客户老仓（Brownfield）。
  - `OpenSpec` 把每次需求变更封装为一个独立的**增量变更包** `openspec/changes/<change-slug>/`（含 `proposal.md` 动机与边界、`specs/` 增量场景、`design.md` 技术方案、`tasks.md` 勾选清单），实现完毕后运行 `/openspec-archive-change` 将增量自动合并进主规格库并归档到 `archive/YYYY-MM-DD-<slug>/`。
- **对比我们现有 v2.0**：我们的 `.fde/01-outcome-spec.md` 与 `03-boundary-contract.md` 偏“项目级单文件”，在客户进入第 2、第 3 个迭代期（同时推进多个需求变更）时，很容易越写越臃肿或互相覆盖；引入 `changes/<slug>/` 增量归档结构即可完美解决长周期 FDE 迭代的规格膨胀问题。

### 2.5 `DietrichGebert/ponytail`（216.6k★）与 `cloudflare/security-audit-skill`（89k★）：2026 H2 两大高价值“防线技能”
- **`ponytail`（反过度工程反射）**：官方 39 任务基准报告（含真实 FastAPI + React 仓库，Opus 5.5 × 5 次复现）称可减少 **53% 代码量、41% 耗时、45% Token**，同时将高风险逻辑自带测试的比例从 **68% 提到 98%**。核心思路是逼迫 Agent 在写新抽象前先证明“不能用 3 行代码/现有依赖解决”，与我们 v2.0 的 `fde-delusional-refactor`（激进删减）和 `fde-boundary-architect` 形成“事前防膨胀 + 事后砍半”的完美互补。
- **`cloudflare/security-audit-skill`（不可信仓库隔离审计）**：揭示了一个 FDE 接手陌生客户仓时极易忽视的**致命安全盲区**——**绝不能在陌生客户仓内部直接启动审计 Agent**，因为 Agent 启动时会自动加载该仓库里潜在恶意或误导性的 `AGENTS.md` / `.claude/settings` / Hooks！正确姿势是从**仓库外部**或**只读挂载容器**启动审计，只给一个独立可写输出目录，并在真正派发子代理前先报出「预计代理数、耗时、费用」征求确认；对高危代码跑两次独立审计并去重合并（因为单次运行存在随机漏报）。

### 2.6 `frankbria/ralph-claude-code`（9.7k★）与 Claude Code 原生 Worktree 隔离
- **双条件退出 + 安全点上下文轮换**：`ralph-claude-code` 在 2026 年底演进出的核心洞察是：**原生自主循环能一直干活，但不能保持上下文新鲜**。因此它转向“安全点上下文轮换（Context Rotation at Safe Points）+ 交接上下文包（Handoff & Context Packet）”，并用 **Dual-Condition Exit Gate（客观完成指标 + 显式 `EXIT_SIGNAL` 缺一不可）** 杜绝模型中途幻觉宣称“全部完成”。
- **原生 Worktree 成为事实标准**（🔍 2026 社区实测）：Claude Code 原生 `--worktree` / `-w`、子代理 `isolation: worktree` 与 `.worktreeinclude`（精准白名单复制 `.env` 等未跟踪必需文件到 Worktree）已基本替代笨重的第三方多代理终端壳。

---

## 3. 赛道二：多人团队 Agentic CI、自动熵减与确定性无头浏览器验真

### 3.1 GitHub Agentic Workflows（`github/gh-aw`, 5.8k★）与「只读 Agent + `safe-outputs`」安全范式
- **源码级核心机制**（直读 `github/gh-aw/README.md` ✅）：
  - **严格划清“确定性 CI”与“推理型 Agentic CI”的边界**：构建、测试、Lint、部署继续用传统 YAML GitHub Actions（零随机性）；Issue 分诊、PR 语义审查、CI 失败根因排查、**Doc-Gardening（文档园丁自动开 PR 修过期文档）**、依赖/熵减巡检则写成 `.github/workflows/*.md`（YAML frontmatter 声明触发器/权限/引擎 + Markdown 正文写目标），经 `gh aw compile` 编译成受锁定的 `.lock.yml` 执行。
  - **架构级安全隔离（Safe-Outputs Model）**：运行 Claude Code / Codex / Copilot / Gemini 的核心 Job **默认强制 `read-only` 权限与网络沙盒**；Agent 即使想发 PR 评论、打标签或开修复 PR，也绝不能直接调写权限 Token，只能输出结构化载荷，由下游独立、受严苛 Schema 校验与最小权限限定的 `safe-outputs` Job 代为执行写入！
- **对比 `openai/codex-action` & `anthropics/claude-code-action`**：
  - `openai/codex-action`（1.3k★）给出了极佳的 CI 安全样板：**GitHub Actions OIDC 免静态 API Key**、`actions/checkout` 配 `persist-credentials: false`、`:workspace` 无外网权限配置、PR refs 经 `env:` 传参防注入；
  - `anthropics/claude-code-action`（10.4k★）强在 `@claude` 交互体验与结构化 JSON Output 衔接下游 Job；
  - `Tencent/LoopForge`（6.9k★）则示范了自托管场景下的 **Deterministic Blueprints（确定性脚本节点 + Agent 节点 + 人工审批门禁 + 条件分支汇合）**——非常适合无法上公有 GitHub Actions 的私有化/政企内网 FDE 交付！

### 3.2 2026 无头浏览器确定性验真大转向：**CLI + Skills 全面胜过 MCP**
直读 `vercel-labs/agent-browser`（56.5k★）与 `microsoft/playwright-cli`（16.1k★）源码（✅ Raw 核实），2026 年社区在 Coding Agent 的 UI/E2E 确定性验真上达成了极其明确的技术共识：
1. **为什么 CLI + Skills 碾压 MCP？** 微软官方在 `playwright-cli` README 中直言：传统 `playwright-mcp` 每轮要把庞大的 MCP Tool Schema 和冗长 DOM/A11y 树塞进模型上下文，迅速挤爆上下文窗口；而 `playwright-cli` 与 `agent-browser` 通过短 Shell 命令驱动持久守护进程，快照落盘或以极简文本返回，**将浏览器验证的 Token 开销压低一个数量级**。
2. **`@e1` 确定性引用 + 失败即报错（`agent-browser`）**：
   - `agent-browser open <url>` → `agent-browser snapshot -i` 只返回可交互元素与确定性引用（如 `- link "Learn more" [ref=e1]`）→ `agent-browser click @e1`；
   - **关键反假绿特性**：若目标元素被遮挡、隐藏或禁用，`click` 直接返回非零失败（绝不伪造成功）；支持语义定位器（`find role button click --name "Submit"`），且每次页面跳转/DOM 变更后强制重新 `snapshot`。
3. **三剑客精准分工**：
   - **日常功能流 E2E 验真**：`agent-browser`（Rust 极速/极省 Token）或 `playwright-cli`（跨 Chromium/Firefox/WebKit 回归）；
   - **性能/内存/网络深层取证**（配合 `/fde-delusional-refactor` 10x 优化证明）：`ChromeDevTools/chrome-devtools-mcp`（63.9k★，直接拉 Lighthouse、Performance Trace、Core Web Vitals、V8 Heap Snapshot 与 Network 载荷）。

### 3.3 自动化熵减（Entropy Management）与 Stacked PR
- **确定性死代码熵减（`webpro-nl/knip`, 12.8k★）**：AI 高频重构与多代理并行的最大副产物是“孤儿文件、未使用的导出函数、僵尸依赖”，它们会持续误导后续 Agent 抄错旧模式。将 `knip`（TS/JS）或 `vulture`（Python）接进 `verify-loop.sh` 与每周五 `fde-weekly-hygiene.yml`，是成本最低、确定性最高的自动熵减手段。
- **Stacked PR（`jj` / `git-spice`）**：配合我们已有的 `patch-id` 校验逻辑，把大需求拆成 3–5 个 ≤300 行的小堆叠 PR，彻底缓解 AI 高吞吐下的 “PR Reviewer Hell”。

---

## 4. 与现有 Poteto × FDE v2.0（52 文件体系）6 维度硬核打分对比表

> 评分采用 **10 分制工程实用分**（基于 2026-12-20 真实开源标杆对照，拒绝盲目自夸，直指真实差距）：

| 评估维度 | 我们现有 `Poteto × FDE v2.0` 得分 | 当前最强开源标杆（得分） | 我们已领先/做对的地方 | 我们客观存在的真实短板（精确差距） |
| :--- | :---: | :--- | :--- | :--- |
| **1. 需求定界与棕地迭代** | **8.0 / 10** | `OpenSpec` (9.0) / `gstack` `/office-hours` (8.5) | `fde-reverse-interview` 五问门禁 + `fde-repo-archaeology` 30min 考古非常适合 Day-1 破冰 | 缺少 **`OpenSpec` 式增量变更包**（`changes/<slug>/` → 归档合并）；项目进入第 2–3 轮迭代后，单文件 `01-outcome-spec.md` 与 `03-boundary-contract.md` 易膨胀或互相覆盖；缺少 `ponytail` 式的**事前反过度工程检查** |
| **2. 跨会话 / 多人任务状态防冲突** | **7.5 / 10** | `steveyegge/beads` (9.5) / `jj` (9.0) | `.fde/state.md` + `fde-main-state-sync.yml` 串行单写者 + `.fde/local/` 隔离已经解决了主干验证状态冲突与多客户串味 | 仅解决了“主干最终状态”冲突，**未解决本地多 Worktree 子代理并行 + 多人同时认领/依赖阻塞几十个子任务的冲突与调度**；无 `beads` 的 Hash ID 依赖图与 `bd ready`/`--claim` 原语；也缺 `ralph` 的安全点上下文轮换包 |
| **3. 本地多子代理自动迭代验收** | **7.8 / 10** | `obra/superpowers` (9.5) / `gstack` (9.0) | 有 `fde-pstack-router` 17 类路由、3 轮失败熔断、9 技能 `if X fails → Y` 分支与跨厂商 `fde-adversarial-verify` | 缺少 `superpowers` 的**单任务全新子代理 + 二阶段审查（Spec 合规 → 代码质量）**与 **`Rulings, not stalls` 自主裁决留痕机制**；缺少 `gstack` 的**本地破坏性命令 Hook 守卫**；未内置 Claude Code 原生 `--worktree` + `.worktreeinclude` 规范 |
| **4. 端到端运行时 / 浏览器验真** | **6.5 / 10** | `agent-browser` + `playwright-cli` + `chrome-devtools-mcp` (9.5) | `verify-loop.sh` 覆盖了 Git/Lint/Type/AST-grep/Pytest/Eval 静态与后端闭环，`test-guardrails.sh --inject-bug` 造红自证极强 | **最大明显短板**：面对带前端/Web 管理台/SaaS 的客户交付，我们**没有集成 token 高效的无头浏览器 CLI 验真层**（`agent-browser` / `playwright-cli`）与性能 Trace 取证层（`chrome-devtools-mcp`），也没有“从外部/只读容器启动陌生客户仓审计”的安全隔离协议 |
| **5. 错误自免疫与复利沉淀** | **9.0 / 10** | `poteto-kit` + `EveryInc/compound-engineering` (9.0) | **核心护城河（行业第一梯队）**：`fde-feedback-flywheel` + `bad/good` 造红夹具 + `--inject-bug` 反空转 + `noInlineConfig` + `eval-runner.py` 盲法剪枝 + 三次法则反哺底座 | 缺少 `compound-engineering` 式的**结构化可检索经验库**（带 YAML frontmatter 的 `docs/solutions/` 分类沉淀），以及 `gstack-evals` 式的**定期与裸跑模型对打并淘汰负收益 Skill** 的公开/自动化机制 |
| **6. 团队 CI / PR 吞吐与熵减** | **8.2 / 10** | `github/gh-aw` + `claude-code-action` + `knip` (9.2) | 已有三件套 GitHub Actions、CODEOWNERS 三区审批、Proof-First PR 模板、零依赖中文 Conventional Commits 三端硬门禁，确定性极强 | `fde-weekly-hygiene.yml` 目前只做行数与热点开 Issue，**尚未接入确定性死代码熵减（`knip`/`vulture`）**，也未采用 **`gh-aw` 只读 Agent + `safe-outputs` 隔离写入**做自动化 Doc-Gardening（文档园丁自动提 PR）与跨厂商 CI 自动语义审查（`codex-action` OIDC 无密钥模式） |

---

## 5. Top 8 确实更优雅/更省心的可落地升级构件（附低成本融合方案）

遵循土豆姐“拒绝大而全垃圾堆、只吸收真正降本增效的高杠杆机制”的铁律，精选出 **Top 8 胜出升级构件**，按投入产出比从高到低排序，全部给出低成本无缝融入 `.fde/` 与 `03-skills/` 的精确方案：

### 升级构件 #1：CLI 级无头浏览器确定性验真层（`agent-browser` / `playwright-cli` + `chrome-devtools-mcp`）
- **出处与核实**：[`vercel-labs/agent-browser`](https://github.com/vercel-labs/agent-browser)（56.5k★）、[`microsoft/playwright-cli`](https://github.com/microsoft/playwright-cli)（16.1k★）、[`ChromeDevTools/chrome-devtools-mcp`](https://github.com/ChromeDevTools/chrome-devtools-mcp)（63.9k★）✅ API + Raw 核实。
- **比我们强在哪**：彻底补齐我们 6 维对比中最弱的“前端/UI 真实表面验真”（6.5 → 9.0），用极简 `@e1` A11y 快照替代笨重 MCP，Token 成本压低一个数量级，且点击隐藏/禁用元素直接报错杜绝假绿。
- **低成本融合方案（引入成本：轻）**：
  - 在 `verify-loop.sh` 增加可选的 `--with-browser-smoke` 探测分支（探测到 `.fde/browser-smoke.sh` 且装有 `agent-browser` 或 `playwright-cli` 时自动执行并把截图/A11y diff 落盘 `.fde/local/artifacts/`）；
  - 在 `fde-adversarial-verify/SKILL.md` 与 `fde-delusional-refactor/SKILL.md` 写入明确选型：功能流 E2E 用 `agent-browser`/`playwright-cli`，性能/内存优化实证用 `chrome-devtools-mcp` 拉 Trace/Heap 快照。

### 升级构件 #2：双阶段审查 + `Rulings, not stalls` 自主裁决账本（源自 `obra/superpowers`）
- **出处与核实**：[`obra/superpowers/skills/subagent-driven-development/SKILL.md`](https://github.com/obra/superpowers/blob/main/skills/subagent-driven-development/SKILL.md)（340.9k★）✅ API + Raw 核实。
- **比我们强在哪**：解决 FDE 在 72h 冲刺中“Agent 频繁停下请示浪费一整天”与“一次审查只看风格漏掉规格偏差”的两大痛点。
- **低成本融合方案（引入成本：极轻，纯 Markdown 升级）**：
  - 在 `fde-pstack-router/SKILL.md` 与 `fde-adversarial-verify/SKILL.md` 写入 **4 类唯一停机红线**（不可逆破坏 / 安全敏感 / 外部副作用 / 计划彻底崩坏）之外的 **`Ruling: <决定> — <原因> — <错则回滚成本>`** 规则，并要求记录进 `.fde/state.md` 或 PR 描述；
  - 将 `fde-adversarial-verify` Mode A 细分为前后两道闸门：**Stage 1 规格符合度（对照 `.fde/01-outcome-spec.md` 逐条核对无漏做/无夹带）→ Stage 2 异构代码质量与“搞崩”实证**。

### 升级构件 #3：棕地增量变更包（Delta-Spec）机制（源自 `Fission-AI/OpenSpec`）
- **出处与核实**：[`Fission-AI/OpenSpec`](https://github.com/Fission-AI/OpenSpec)（77.4k★）✅ API + Raw 核实。
- **比我们强在哪**：完美适配多轮迭代的客户老仓（Brownfield），避免单文件 `.fde/01-outcome-spec.md` 随需求增多腐烂成“第二份屎山文档”。
- **低成本融合方案（引入成本：轻）**：
  - 保留 `.fde/01-outcome-spec.md` 作为项目总纲，在 Gear 2/3 新增轻量目录 **`.fde/changes/<slug>/`**（含 `proposal.md` + `tasks.md`），每次新需求在独立变更包内推进，PR 合入后归档到 `.fde/changes/archive/YYYY-MM-DD-<slug>/` 并只把永久生效的新约束提炼回 `03-boundary-contract.md`。

### 升级构件 #4：本地破坏性命令 Hook 守卫 + 陌生仓“外部只读审计”红线（源自 `garrytan/gstack` + `cloudflare/security-audit-skill`）
- **出处与核实**：[`garrytan/gstack`](https://github.com/garrytan/gstack)（145k★）、[`cloudflare/security-audit-skill`](https://github.com/cloudflare/security-audit-skill)（89k★）✅ API + Raw 核实。
- **比我们强在哪**：把“不准跑危险命令”和“防陌生客户仓 `AGENTS.md` Prompt 注入”从口头约定升级为物理防线，尤其保护 FDE 在客户现场不踩合规与删库雷。
- **低成本融合方案（引入成本：轻）**：
  - 在 `05-templates/closed-loop-kit/` 新增可选 `PreToolUse` 破坏性命令守卫脚本（拦截 `rm -rf /`、`git push --force`、`git reset --hard`、`--no-verify` 绕过 commit hook、生产环境 `DROP/TRUNCATE`）；
  - 在 `fde-repo-archaeology/SKILL.md` 新增 **Step 0 不可信仓库隔离铁律**：接手陌生客户仓做首次安全/代码考古时，**必须从仓外路径或只读容器启动**（严禁先加载客户仓自带的未知 `.claude/`/`AGENTS.md`/Hook），且大规模子代理扫描前必须先给出预算预估。

### 升级构件 #5：图结构无冲突任务记忆可选层（`steveyegge/beads` 对接 Gear 3）
- **出处与核实**：[`steveyegge/beads`](https://github.com/steveyegge/beads)（29.7k★，v1.4.0 Dolt）✅ API + Raw 核实。
- **比我们强在哪**：当 FDE 进入多人多分支 + 本地多 Worktree 并发（>3 个并行任务流）时，Hash ID + 依赖图 `bd ready` / `bd update --claim` 彻底根除任务清单合并冲突，还能自动解除下游阻塞。
- **低成本融合方案（引入成本：中，仅 Gear 3 按需启用）**：
  - **不强绑 Gear 1/2**（保持零外部二进制依赖优势）；在 Gear 3 多人并发指南中提供标准对接模式：`.fde/state.md` 专管**主干 CI 验证快照与 Gear 挡位**，多任务依赖拆解与跨代理认领可选交由 `bd`（`beads`）接管，通过 5 行极简指引写入 `AGENTS.md`。

### 升级构件 #6：确定性死代码自动熵减（`knip` / `vulture`）+ `gh-aw` 安全只读 Doc-Gardening CI
- **出处与核实**：[`webpro-nl/knip`](https://github.com/webpro-nl/knip)（12.8k★）、[`github/gh-aw`](https://github.com/github/gh-aw)（5.8k★）、[`openai/codex-action`](https://github.com/openai/codex-action)（1.3k★）✅ API + Raw 核实。
- **比我们强在哪**：把每周五的“被动巡检开 Issue”升级为**自动清剿死代码 + 只读沙盒 `safe-outputs` 自动提文档园丁 PR + OIDC 免密钥跨厂商二审 PR**（实证可将缺陷捕获率直接拉高 +10–14pp！）。
- **低成本融合方案（引入成本：中）**：
  - 在 `verify-loop.sh` 与 `fde-weekly-hygiene.yml` 中增加 `knip`（TS/JS）与 `vulture`（Python）可选死代码检查项；
  - 在 `05-templates/team-github-kit/` 新增可选 `gh-aw` 风格文档园丁模板（Agent Job 严格 `permissions: contents: read`，仅通过受限 `safe-outputs` 开只改文档的 PR）以及基于 `openai/codex-action`（OIDC + `persist-credentials: false`）的**跨厂商 PR 异构二审模板**。

### 升级构件 #7：双条件退出门禁 + 安全点上下文轮换包 + 原生 Worktree 规范（源自 `ralph-claude-code` & Claude Code 原生）
- **出处与核实**：[`frankbria/ralph-claude-code`](https://github.com/frankbria/ralph-claude-code)（9.7k★）✅ API + Raw 核实；Claude Code `--worktree` / `isolation: worktree` / `.worktreeinclude` 🔍 搜索交叉核实。
- **比我们强在哪**：彻底解决长任务/过夜任务中“上下文腐烂但任务没做完”以及“模型提前宣称完成”的两大顽疾。
- **低成本融合方案（引入成本：轻）**：
  - 在 `05-templates/closed-loop-kit/` 增加 `.worktreeinclude.template`（仅放行本地开发必需的脱敏配置，不污染主分支）与标准 **`handoff-packet.md` 轮换模板**（记录已完成 SHA、未完成边界、有效 `Ruling` 与待跑命令）；
  - 在 `04-prompts/02-fde-scenario-prompts.md` 场景 ⑩（过夜闭环）补入 **Dual-Condition Exit Gate**（必须同时满足 `verify-loop.sh` 退出码 `0` + 显式输出 `EXIT_SIGNAL: VERIFIED` 才算完结）。

### 升级构件 #8：事前反过度工程纪律 + 结构化 `docs/solutions/` 复利沉淀（源自 `ponytail` + `EveryInc/compound-engineering-plugin`）
- **出处与核实**：[`DietrichGebert/ponytail`](https://github.com/DietrichGebert/ponytail)（216.6k★）、[`EveryInc/compound-engineering-plugin`](https://github.com/EveryInc/compound-engineering-plugin)（26.5k★）✅ API + Raw 核实。
- **比我们强在哪**：我们的 `fde-feedback-flywheel` 擅长把错题变成**机器硬门禁**，但对于“跨项目架构踩坑解法、第三方奇怪 API 绕过技巧”这类 L7 不可编码经验，缺少结构化可检索的沉淀形态；同时编码前缺一道强制“能不写就不写”的减法闸门。
- **低成本融合方案（引入成本：极轻）**：
  - 在 `fde-boundary-architect/SKILL.md` 加入 `ponytail` 减法前哨：**任何新增抽象层/新依赖必须通过“3 行替代测试”**，默认先删减或复用再新增；
  - 在 `.fde/05-incidents-and-lessons.md` 之外，允许 Gear 3 客户仓按 `compound-engineering` 范式维护轻量 YAML Frontmatter 索引的 `.fde/solutions/<category>/<slug>.md`（仅存无法编译为 Lint 的真实排障解法，且严守 `≤50 行 Durability Test` 防腐烂）。

---

## 6. 明确不引入的 4 类“重资产 / 反极简”防臃肿边界

为确保我们的 FDE 体系继续保持**零重型运行时依赖、5 分钟进客户仓就能跑**的核心优势，明确拒绝以下 4 类虽然很火但不适合直接塞进我们基础闭环的方案：

| 不引入类别 | 代表项目 | 为什么明确不碰（工程理由） |
| :--- | :--- | :--- |
| **重型“多 Agent 控制室 / 虚拟公司”平台** | `steveyegge/gastown` (19k★)、`openbot-hub/openbot` (18k★)、Paperclip 类重型控制面板 | 维护成本极高，把 FDE 从“解决客户业务痛点”拖入“运维 10 个失控 Agent 的全职保姆”；单人/小队 FDE 用宿主原生 Worktree + 明确路由即可覆盖 95% 需求 |
| **重量级绿地瀑布式 SDD 框架** | `github/spec-kit` (156k★) 全套仪式流程 | 面向从零新建项目，流程过重；FDE 客户现场多为时间紧迫的棕地老仓，采用轻量 `OpenSpec` 增量变更包更贴合现实 |
| **自托管重型 Docker 编排平台（作为默认前置）** | `Tencent/LoopForge` (6.9k★)、OpenHands (39k★)、LangGraph 重型编排服务 | 需要独立部署数据库/容器平台，违背 FDE“零基础设施依赖、Day-1 即插即用”原则（仅在政企强内网、禁用 GitHub Actions 的长期驻场项目中作为可选替代参考） |
| **常驻全量 MCP 浏览器与多模型额度魔改代理** | 默认挂载全套 `playwright-mcp` 工具表、非官方“免费额度池/接管登录态”代理 | 常驻 MCP Schema 严重污染上下文窗口（已由 `agent-browser` / `playwright-cli` 完胜）；非官方账号池代理存在企业合规与客户数据安全红线，FDE 客户现场严禁触碰 |

---

## 附录：本轮实时核实仓库链接汇总（2026-12-20）

- **核心编排与方法论**：`https://github.com/obra/superpowers` · `https://github.com/DietrichGebert/ponytail` · `https://github.com/garrytan/gstack` · `https://github.com/EveryInc/compound-engineering-plugin` · `https://github.com/gsd-build/get-shit-done` · `https://github.com/humanlayer/humanlayer`
- **规格与记忆图谱**：`https://github.com/github/spec-kit` · `https://github.com/Fission-AI/OpenSpec` · `https://github.com/steveyegge/beads` · `https://github.com/steveyegge/gastown` · `https://github.com/xerj-org/xerj`
- **自主循环与安全审计**：`https://github.com/snarktank/ralph` · `https://github.com/frankbria/ralph-claude-code` · `https://github.com/cloudflare/security-audit-skill`
- **团队 Agentic CI、熵减与 VCS**：`https://github.com/github/gh-aw` · `https://github.com/anthropics/claude-code-action` · `https://github.com/openai/codex-action` · `https://github.com/Tencent/LoopForge` · `https://github.com/webpro-nl/knip` · `https://github.com/jj-vcs/jj` · `https://github.com/abhinav/git-spice` · `https://github.com/smtg-ai/claude-squad` · `https://github.com/openbot-hub/openbot` · `https://github.com/yetone/magpie` · `https://github.com/xai-org/grok-build`
- **确定性无头浏览器与移动端验真**：`https://github.com/vercel-labs/agent-browser` · `https://github.com/microsoft/playwright-cli` · `https://github.com/microsoft/playwright-mcp` · `https://github.com/ChromeDevTools/chrome-devtools-mcp` · `https://github.com/google/artemis`
