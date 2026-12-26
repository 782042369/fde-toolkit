# 2025–2026 前沿 AI 工程闭环与 X 实战标杆横向对标（截至 2026-12-20）

> **档案定位**：本文档面向我们已落地的 **52 文件 `Poteto × FDE v2.0` 体系**（三层嵌套闭环、9 个闭环 Skills、`.fde/` 状态工件总线、造红夹具 + `test-guardrails.sh`、`eval-runner.py`、GitHub Actions 三件套与中文提交门禁），截至 **2026-12-20** 全网直查 `@poteto` 最新动态与全球顶级工程团队 / X 顶流实战派的一手博文与源码，回答一个核心问题：**有没有比我们现有 v2.0 方案更优秀、已经过大规模生产检验的闭环机制值得吸收？又有哪些流行噱头必须明确拒之门外？**
>
> **核验口径声明**：本文档所有外部链接均于 2026-12-20 通过 GitHub API 与 HTTP `curl` 实测可达（200 OK）或交叉检索核实发布日期；严禁编造 URL、推文或未证实数据。

---

## 一、`@poteto` 及核心仓库最新动态核查（截至 2026-12-20）

直接调用 GitHub Commits API 核查 `@poteto` 全部四大工程仓库与 `poteto.fyi` 归档快照，结论明确：**自我们上一轮深挖（2026-12-06 基准）至 2026-12-20，Lauren Tan 未发布推翻其既有倒金字塔与 `pstack` 方法论的新范式，但提交时间线彻底印证了其技术栈的收敛方向。**

| 仓库 | 最新 Commit 日期（UTC） | 最新 Commit SHA 与内容 | 核查结论 |
| :--- | :--- | :--- | :--- |
| [`cursor/plugins` (`pstack/`)](https://github.com/cursor/plugins/tree/main/pstack) | **2026-12-04** | `aa9d1df` `feat(pstack): add /no-prose skill, eval playbook controls, and /reframe recipe (#1422)` | **当前唯一持续维护的旗舰形态**。11 月底至 12 月初的核心增量集中在三件事：`/reframe` 专家词汇重写（#1324/#1326）、`/statechart` 增加 Lean 4 证明树编译（#1366）、`/no-prose` 盲法消融清理与 `eval` 防污染控制（#1422）——上述全部已完整吸收进我方 v2.0 体系。 |
| [`poteto/noodle`](https://github.com/poteto/noodle) | **2026-03-19** | `82d2921` `feat(skills): Add make-interfaces-feel-better skill` / `f649a51` `canonical state convergence` | 2026 春季多 Agent 编排孵化仓，核心思想已演进并沉淀至 Cursor Projects + Grok Bot 内外双循环。 |
| [`poteto/brainmaxxing`](https://github.com/poteto/brainmaxxing) | **2026-02-27** | `ec4d8e4` `docs: add plan and review to mermaid diagram` | 2026 初持久化记忆原实验仓，`reflect`/`meditate` 思想已收敛进 `pstack` `/reflect` 与 `/no-prose`。 |
| [`poteto/how`](https://github.com/poteto/how) | **2026-04-14** | `b1ef429` `initial commit` | 独立开源架构考古 Skill，已完整内化并演进至 `pstack/skills/how`。 |
| [`poteto.fyi`](https://poteto.fyi/sources/) | **2026-12-06** | 最新收录为 2026-12-06 推文（反对中心化软件工厂）与 12-04 Latent Space 访谈 | 12 月中旬未见重大新长文或框架推翻。 |

> **关键判断**：`@poteto` 的个人极限工作流已经打到单人+小团队的近天花板（月交付 3,000–11,000 PR / ~0.5% revert）；要进一步突破我们现有 v2.0 体系，必须**横向跳出单人视角**，向 **OpenAI、Stripe、Ramp、Shopify、Cloudflare、Vercel、Anthropic 及 X 顶流系统工程派** 吸收“组织级确定性编排、运行时可观测性、被动上下文工程、工具路由与多人防冲突状态图”五大维度的降维打击能力。

---

## 二、2025–2026 顶级工程团队与 X 实战派前沿标杆拆解

### 2.1 工业级无人值守闭环三巨头（OpenAI / Stripe / Ramp + Shopify）

#### 1. OpenAI Harness Engineering：0 手写代码交付百万行级产品（2026-02）
- **一手出处**：Ryan Lopopolo，[*Harness engineering: leveraging Codex in an agent-first world*](https://openai.com/index/harness-engineering/)（2026-02）
- **实证规模**：小团队历时 5 个月、**0 行手写代码**，由 Codex 生成并维护约 **100 万行代码、1,500+ 已合并 PR**。
- **超越 Poteto / 我们现有体系的核心硬核机制**：
  1. **每 Git Worktree 独立临时可观测栈（Agent-Legible Observability）**：每次任务在隔离 worktree 不仅起应用，还伴生一套轻量临时可观测性栈（如 VictoriaLogs / 指标与 Trace 采集），让 Agent 直接执行 **`LogQL` 查日志、`PromQL` 查指标、CDP 操浏览器**，从而自主验收性能 SLA（例如「服务启动 < 800ms」「核心用户旅程 Span < 2s」）。
  2. **Golden Principles + 自动化 Doc-Gardening 熵减代理**：把团队有立场的架构铁律（如“禁止手写临时工具函数、必须用共享 util 包；禁止 YOLO 探测未校验数据、必须边界解析”）编成机械规则，并配**定时后台熵减/Doc-Gardening Agent** 自动扫描文档与代码漂移、自动提清理修复 PR，把技术债偿还变成像垃圾回收一样的高频后台任务。
  3. **`AGENTS.md` 是“目录页”而非“百科全书”**：根文件只作导航索引，真正的架构真相存放在结构化、可被 Linter 校验鲜度的 `docs/` 中。

#### 2. Stripe Minions：确定性 Blueprint 混排 × 500→15 工具路由 × CI 两轮硬封顶（2026-02）
- **一手出处**：Stripe Engineering，[*Minions: Stripe's one-shot, end-to-end coding agents*](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents)（2026-02-09）与 [*Part 2*](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2)（2026-02-19）
- **实证规模**：每周端到端自动生成上千个生产 PR（基于 Block 开源 `Goose` 内部 fork），从 Slack 或工单触发一键落 PR。
- **超越我们现有体系的核心硬核机制**：
  1. **Deterministic Blueprints（确定性节点 × Agent 节点混排状态机）**：不是把整个工作流全丢给 LLM 自由发挥，而是用**代码写死的确定性节点**（拉分支、跑本地秒级 Lint、Git 提交、推远端、套 PR 模板、触发 CI）夹着**受限的 Agent 推理节点**，彻底封死“模型漏跑步骤或乱改流程”的可能。
  2. **CI 自修强封顶最多 2 轮（Max 2 CI Rounds）**：本地秒级 Lint 先拦截；推 CI 后**严格只允许最多 2 轮自动修复**（首次推/自动修 + 最多 1 轮针对残余测试失败的复修），2 轮不过立刻止损升级给人类——实证证明第 3 轮起边际收益急剧崩溃且狂烧算力。
  3. **Toolshed（中心化 MCP 精选路由）**：Stripe 内部 MCP 服务托管近 **500 个企业工具**，但绝不全量暴露给 Agent，而是按任务动态/静态裁剪成 **~15 个精准工具子集**（附破坏性动作安全阻断），防止工具定义撑爆上下文。
  4. **10 秒热池隔离 Devbox**：与人类工程师同款的预热 AWS EC2 开发盒（预装代码与缓存、物理隔离生产与真实客户数据），用物理沙盒而非复杂软权限作为第一道安全边界。

#### 3. Ramp Inspect & Shopify World/Nix/River：热快照云沙盒与多人共驾（2026-01 / 2025–2026）
- **一手出处**：Ramp Builders，[*Why We Built Our Own Background Agent*](https://builders.ramp.com/post/why-we-built-our-background-agent)（2026-01-12）；Shopify Engineering（`shopify.engineering`）关于 Monorepo `World` + `Nix` + 内部 Slack Agent `River` 的工程实践。
- **核心硬核机制**：
  1. **每 30 分钟定时刷新文件系统快照（Ramp Inspect on Modal）**：后台 Cron 每 30 分钟克隆仓库、装完依赖并打新快照，任务启动秒级恢复快照再同步 `HEAD`，彻底消灭冷启动与环境漂移（公开报道承担其极高比例的合并 PR）。
  2. **默认公开的多人共驾会话（Multiplayer Sessions）**：从 Slack `@inspect` 发起的会话默认对同事透明，队友可随时接管、补上下文、围观调试与前后截图验证，避免“黑盒单人 Agent 产出没人敢审”。
  3. **可复现环境底座先行（Shopify World + Nix）**：用 Nix 锁死本地、CI、生产三端一致环境，让 Agent 推理面零环境差异干扰。

---

### 2.2 上下文工程与工具效率两大颠覆性实证（Vercel / Cloudflare / Anthropic）

#### 4. Vercel Agent Evals：被动常驻索引（100%）吊打按需 Skills（53%）（2026-01）
- **一手出处**：Vercel Blog，[*AGENTS.md outperforms skills in our agent evals*](https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals)（2026-01-27）
- **震撼实测数据**（针对模型预训练未见过的 Next.js 16 新 API）：
  - **无文档基线**：`53%`
  - **默认按需 Agent Skills**：`53%`（**+0pp！在 56% 的评测案例中，模型根本没有主动调用该 Skill**）
  - **显式指令催促调用 Skill**：`79%`
  - **压缩文档索引直接写入 `AGENTS.md`（~8KB 被动常驻上下文）**：**`100%`**
- **核心颠覆认知**：**对于模型预训练没见过的基础事实（私有 SDK、新框架 API、客户非标字段口径），把决策权交给模型“自己决定要不要去查 Skill”本身就是高发失效点！** 必须区分：**高频私有事实/红线 → 压缩进被动常驻 `AGENTS.md`；重流程/多步骤动作 → 显式按需 `/skill`**。

#### 5. Cloudflare Code Mode：用 Typed SDK + `search()`/`execute()` 干掉 99.9% MCP 工具膨胀（2025-09 → 2026-02）
- **一手出处**：Cloudflare Blog，[*Code Mode: the better way to use MCP*](https://blog.cloudflare.com/code-mode/)（2025-09）与 [*Code Mode: give agents an entire API in 1,000 tokens*](https://blog.cloudflare.com/code-mode-mcp/)（2026-02-20）
- **核心机制**：面对 Cloudflare 2,500+ API 端点，传统 MCP 逐端点暴露 JSON Schema 会直接吃掉 **>100 万 Token**；Code Mode 将整套 API 转为强类型 TypeScript SDK 契约，只向模型暴露 **`search()` 与 `execute()` 两个工具（总计 ~1,000 Token，节省 99.9%）**，让模型写一段小代码在轻量 V8 Dynamic Worker 隔离沙盒内一次性组合调用，无本地文件系统且默认禁用外部 fetch 防提示注入。

#### 6. Anthropic 长程 Harness 双态架构 + Boris Cherny「写循环而非写 Prompt」（2025-11 → 2026）
- **一手出处**：Anthropic Engineering，[*Effective harnesses for long-running agents*](https://www.anthropic.com/research/effective-harnesses-for-long-running-agents)（2025-11-26）、[*Effective context engineering for AI agents*](https://www.anthropic.com/research/effective-context-engineering-for-ai-agents)；Boris Cherny（Claude Code 负责人）2026 公开实战分享。
- **核心硬核机制**：
  1. **Initializer Agent × Coding Agent 双态分离**：首会话仅做环境脚手架（`init.sh`）、初始提交、全量拆解并冻结 **`feature_list.json`**（所有条目初始 `"passes": false`）；后续每个新会话的 Coding Agent 只认领 **1 个** `passes: false` 条目，必须端到端实测通过后才准翻为 `true` 并提交。
  2. **JSON 比 Markdown 更抗模型偷改**：Anthropic 实测发现，用严格结构化 JSON 存储验收特性列表并明令“严禁删改需求描述、仅允许改 `passes` 字段”，模型擅自删难用例或改松口径提前宣布完工的概率显著低于 Markdown 清单。
  3. **Boris Cherny「My job is to write loops」**：单人跨独立 git worktree 并行 5–15 个实例，复杂任务强制 Plan Mode 先行，用 Hooks/测试/Linter 做程序化背压。

---

### 2.3 X 顶流实战派的 6 把尖刀（HumanLayer / Mitchell / steipete / Ralph / Compound / Beads / Simon & Addy）

| 实战派代表 | 一手出处（已核实 200 OK） | 最硬核且区别于 Poteto 的独门机制 |
| :--- | :--- | :--- |
| **Dex Horthy / HumanLayer** | [`github.com/humanlayer/advanced-context-engineering-for-coding-agents`](https://github.com/humanlayer/advanced-context-engineering-for-coding-agents)（2025–2026） | **40%–60% “Dumb Zone” 红线**（上下文超线即出现推理退化与谄媚附和 `"You're absolutely right"`）；**Frequent Intentional Compaction（FIC）** 在 `Research → Plan → Implement` 边界主动清空上下文只传压缩工件；明确把 **Sub-agent 定义为上下文防火墙**而非拟人角色。 |
| **Mitchell Hashimoto (`@mitchellh`)** | [*My AI Adoption Journey*](https://mitchellh.com/writing/my-ai-adoption-journey)（2026-02-05）；[`github.com/mitchellh/vouch`](https://github.com/mitchellh/vouch)（2026-02） | 提出 6 步进阶法（Step 5 **Engineer the Harness** 与 Step 6 每日下班前派发后台清扫/探索 Agent）；针对开源 AI Slop PR 泛滥推出 **Vouch** 显式信任背书准入机制（纯平面文件 + GitHub Actions，从“默认信任”转向“显式担保准入”）。 |
| **Peter Steinberger (`@steipete`)** | [*Just Talk To It*](https://steipete.me/posts/just-talk-to-it)（2025-10-14）；[*Shipping at Inference-Speed*](https://steipete.me/posts/2025/shipping-at-inference-speed) | **原生 CLI 全面优于 MCP**：批评臃肿 MCP 浪费数千 Token 定义且输出海量 JSON，主张用模型预训练极熟的原子 CLI（`gh`、`jq`、自建小 CLI）零额外上下文闭环；反对过度复杂的 Prompt 仪式与多代理戏台。 |
| **Geoffrey Huntley** | [*Ralph Wiggum as a "software engineer"*](https://ghuntley.com/ralph/)（2025–2026） | **极简新鲜上下文循环 + 强背压（Backpressure）**：每次迭代用干净上下文重读磁盘规格与状态，靠极快编译器/类型/测试构成物理背压把模型逼回正轨；强调「一个上下文窗口只做一件事」。 |
| **Kieran Klaassen (Every)** | [*Compound Engineering*](https://every.to/chain-of-thought/compound-engineering-how-every-codes-with-agents)（2025-12-11）；[`EveryInc/compound-engineering-plugin`](https://github.com/EveryInc/compound-engineering-plugin) | **`Plan → Work → Review → Compound` 复利循环**：80% 精力投在规划与评审、20% 投在写代码；每次解决棘手问题后强制沉淀到 **`docs/solutions/`**（按症状/根因/解法/预防结构化归档），让每一次交付都直接降低下一次交付的难度。 |
| **Steve Yegge** | [`github.com/gastownhall/beads`](https://github.com/gastownhall/beads)（原 `steveyegge/beads`，2025-10 至今） & *Gas Town*（2026-01） | **Beads 胜出**：用 Git-backed（JSONL/Dolt）+ **哈希 ID 依赖图**解决 Agent“初恋 50 次”失忆与多分支 Markdown 合并冲突；**Gas Town 警示**：20–40 并发实例实测沦为高烧钱、高看护成本的“暖气片”，证明无节制蜂群反噬效率。 |
| **Simon Willison & Addy Osmani** | [*Agentic Engineering Patterns*](https://simonwillison.net/guides/agentic-engineering-patterns/)（2026）；[*My LLM Coding Workflow*](https://addyosmani.com/blog/ai-coding-workflow/) | **对抗「认知债（Cognitive Debt）」**：用 **Linear Walkthroughs** 强制生成线性代码导读防止黑盒失控；用 **Showboat** 模式产出可一键重跑校验的图文实证报告；区分 **Conductor（单兵同步指挥）** 与 **Orchestrator（异步舰队编排）** 两种工作心态。 |

---

## 三、直面现有 52 文件体系（`Poteto × FDE v2.0`）：值得吸收 Top 8 vs 明确不碰的 6 大伪命题

> **基线盘点**：我们现有的 52 文件 `Poteto × FDE v2.0` 体系在**需求反采、红黄绿三区边界、造红自证夹具、盲法消融与中文提交门禁**上已处于行业第一梯队。以下 Top 8 严格聚焦**真正打到现有 52 文件体系盲区与弱点**的高杠杆升级机制。

### 3.1 值得吸收的 Top 8 升级机制

| 排名 | 升级机制与核实出处 | 比我们现有 v2.0 强在哪（精确差距） | 解决的 FDE 实战真痛点 | 引入复杂度与最小落地动作 |
| :---: | :--- | :--- | :--- | :--- |
| **1** | **被动常驻压缩索引 × 按需技能黄金切分**<br>出处：[Vercel Blog](https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals)（2026-01-27） | 我们当前 `AGENTS.md.template`（57 行）只放外部文档指针，过度依赖模型主动触发按需 Skill 或去读子文档；Vercel 实证 **56% 场景下模型根本不主动调 Skill（53% 零提升），而被动常驻压缩索引达 100%**。 | 客户私有 ERP 字段、奇葩内部 SDK、非标鉴权协议均在模型预训练之外；只留指针会导致 Agent 直接按“常规猜想”写错代码。 | **轻**<br>在 `AGENTS.md.template`（仍守 ≤120 行红线）增设「客户私有 API / 不可推断口径压缩索引表」（2–4KB 紧凑键值表），让关键私域事实 100% 被动可见，重流程仍留 `/skill`。 |
| **2** | **JSON 防篡改特性验收账本 + Initializer/Coding 双态交接**<br>出处：[Anthropic Engineering](https://www.anthropic.com/research/effective-harnesses-for-long-running-agents)（2025-11-26） | 我们当前 `.fde/state.md` 与 `01-outcome-spec.md` 全是自由 Markdown，模型在长程多轮迭代中仍可能偷改措辞或划掉难用例提前报完工；Anthropic 实证 **严格 JSON Schema（`feature_list.json` 仅允许翻 `passes: false→true`）大幅降低篡改率**，且首会话冻结全量清单、后续每会话只攻 1 条。 | 72h 垂直切片或跨周多模块 FDE 交付中，杜绝 Agent “跳过边缘异常用例却宣称 100% 完成”。 | **轻**<br>在 `.fde/` 增加 `.fde/feature-list.json`（由 `fde-boundary-architect` 冻结），`verify-loop.sh` 校验条目数只增不减、描述字段不可篡改。 |
| **3** | **40% “Dumb Zone” 上下文红线 + 主动频繁压缩（FIC）**<br>出处：[HumanLayer / Dex Horthy](https://github.com/humanlayer/advanced-context-engineering-for-coding-agents)（2025–2026） | 我们虽有 `fde-repo-archaeology` 子代理隔离与 3 轮失败熔断，但缺乏**单会话上下文占用率止损阀**——一旦会话冲过 40%–60%，模型推理质量塌缩且开始谄媚附和，强行继续修只会越修越烂。 | FDE 在客户老仓连续翻日志/排查 30 分钟后，主对话迅速掉进 Dumb Zone 产出高隐蔽性 Slop。 | **轻**<br>在 `fde-pstack-router` 与 SOP 写入硬规则：**上下文逼近 ~40% 或跨阶段（考古→定界→实现→验收）必须主动压缩进 `.fde/` 并新开洁净会话**，把 Sub-agent 严格当作上下文防火墙。 |
| **4** | **确定性 Blueprint 包装器 + CI 最多 2 轮硬封顶**<br>出处：[Stripe Minions P1/P2](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2)（2026-02-09 / 02-19） | 我们当前工作流阶段流转与“3 轮熔断”仍靠 `SKILL.md` 提醒 LLM 自觉遵守；Stripe 把分支创建、本地 Lint、提交、CI 与 **≤2 轮自修上限** 写进确定性外层 Blueprint 代码，只在编码推理节点唤醒 LLM，彻底消除“靠自觉”。 | 客户 CI 耗时贵且易出现 Agent 漏跑 `verify-loop.sh`、忘记 `--update-state` 或无限修 CI 烧预算。 | **中**<br>新增轻量 `05-templates/closed-loop-kit/run-blueprint.sh`（确定性壳：检查树干净 → 跑 `verify-loop.sh` → 失败最多允许 2 轮 Agent 修复 → 自动 `--update-state` 并止损上报）。 |
| **5** | **每 Worktree 轻量运行时可观测闭环 + 自动 Doc-Gardening 漂移巡检**<br>出处：[OpenAI Harness Engineering](https://openai.com/index/harness-engineering/)（2026-02） | 我们现有 `verify-loop.sh` 偏静态检查（Lint/AST/Dep）+ 离线黄金集，缺少**运行时结构化日志/耗时 Span/错误栈自主查询闭环**；且文档清淤依赖周五人工触发，缺少自动化代码↔文档漂移巡检。 | 客户现场 70% 的生产级隐蔽缺陷藏在异步重试、超时慢查询与脏数据静默吞错中；且客户仓高频合并 2 周后 `.fde/02-repo-map.md` 必漂移。 | **中**<br>① 为本地/Worktree 运行约定结构化 JSONL 日志输出 + 1 条 `scripts/query-logs.sh`（按 trace_id/level/duration 过滤断言 SLA）；② 在 `team-github-kit/.github/workflows/` 加周定时 `doc-gardening.yml` 自动检测 `.fde/` 引用路径与 `AGENTS.md` 漂移。 |
| **6** | **企业级工具上下文治理（原生 CLI 优先 × 任务级 ≤15 工具白名单 × Code Mode 思路）**<br>出处：[Cloudflare Code Mode](https://blog.cloudflare.com/code-mode-mcp/)（2026-02-20）、[Stripe Toolshed](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents)（2026-02）、[steipete](https://steipete.me/posts/just-talk-to-it)（2025-10） | 我们现有体系尚未对**企业客户多 MCP 工具挂载爆炸**设定硬纪律；客户现场常接 Jira/Confluence/DB/Slack/ERP 等大量 MCP，极易直接吃光上下文。 | FDE 进场一挂载客户全量 MCP，还没写一行代码就消耗数万 Token 且频繁调错工具。 | **轻–中**<br>在 `02-fde-playbook` 与 `fde-context-hygiene` 增补「工具治理三律」：① 能用 `gh`/`psql`/`curl+jq` 原子 CLI 绝不挂 MCP；② 必须挂 MCP 时按任务裁剪 ≤15 工具；③ 超大企业 OpenAPI 封装为薄 Typed CLI/SDK 供 Agent 写脚本调用。 |
| **7** | **可执行验真报告（Showboat）+ 线性导读（Linear Walkthrough）+ 结构化 `solutions/` 知识库**<br>出处：[Simon Willison](https://simonwillison.net/guides/agentic-engineering-patterns/)（2026）；[Compound Engineering](https://every.to/chain-of-thought/compound-engineering-how-every-codes-with-agents)（2025-12-11） | 我们当前验收输出偏原始日志，易造成**两类认知债**：① 客户 CTO/PM 看不懂终端回显；② FDE 自己面对 AI 一次性产出的千行模块缺乏心智地图；同时 `.fde/05-incidents-and-lessons.md` 单表不利于跨项目按症状检索复利。 | 客户验收扯皮、交接后客户团队不敢维护、FDE 自己接手 AI 代码沦为黑盒。 | **轻**<br>在 `fde-adversarial-verify` 交付模板引入「可重跑实证报告 + 5 分钟线性代码导读」；在 Gear 3 增设按 `症状/根因/解法/门禁` 组织的 `.fde/solutions/` 目录作为三次法则底座反哺源。 |
| **8** | **Gear 3 多人并发防冲突任务图（Git-Backed Hash-ID JSONL / Beads 范式）**<br>出处：[Beads (`gastownhall/beads`)](https://github.com/gastownhall/beads)（2025-10 至今） | 我们当前 `.fde/state.md` 与 `05-incidents-and-lessons.md` 在**单 FDE 单分支**极清爽，但在 **2–3 名 FDE + 多 Worktree 并发冲刺同一客户仓**时必然高频触发 Git 合并冲突，且无法表达任务间 `blocks/blocked-by` 依赖。 | 多人 FDE 驻场交付或并行多代理同时提交时，状态文件天天冲突、任务依赖全靠群聊口头同步。 | **中**<br>Gear 1/2 保持 `.fde/state.md` 极简不增负；Gear 3 多人协同提供可选 `.fde/tasks.jsonl`（每行独立哈希 ID + `blocked_by`，纯追加极少冲突）或直接对接 `bd` CLI。 |

> **附：值得关注的进阶重型基建（仅面向平台化团队，暂不塞入个人 FDE 脚手架）**：
> - **Ramp Inspect / Stripe Devbox 级 30 分钟热快照云沙盒**（复杂度：**重**）：当 FDE 团队规模化、拥有共享 Modal/AWS/Devcontainer 基础设施时再上，个人 FDE 阶段用 Docker Compose / Nix / `init.sh` 即可覆盖 80% 价值。
> - **Mitchell Hashimoto `Vouch` 信任准入**（复杂度：**轻**）：仅适用于对外开放 PR 的公共开源底座仓，不适用于封闭企业客户仓。

---

### 3.2 必须明确拒绝的 6 大伪命题与噱头（Anti-Patterns to Reject）

| 序号 | 伪命题 / 流行噱头 | 行业一手反证 | 为什么 FDE 必须明确不碰 |
| :---: | :--- | :--- | :--- |
| **1** | **Gas Town 式 20–40 Agent 狂热蜂群编排** | 2026 社区实测为“烧钱暖气片（cash guzzler）”，需多账号轮换与高强度人工救火（Go 时序 Bug、僵尸进程、失控 worker），连作者 Steve Yegge 亦自称如 “Swamp Thing” 并转向收敛；Lauren Tan 亦痛批中心化工厂为“计划经济”。 | FDE 现场最稀缺的是**确定性与客户信任**，不是同时跑 30 个失控终端炫技；2–4 个深度验证的并行工作流已远超客户评审吞吐。 |
| **2** | **无确定性背压的裸 Ralph Wiggum 无限循环** | Geoffrey Huntley 自己强调 Ralph 必须建立在极强确定性背压（全量单测/编译器）+ 单一明确任务上；一旦缺少强校验，通宵循环只会不断放大幻觉。 | 企业客户老仓往往测试残缺、业务口径含糊，裸挂 `while true` 过夜是在帮客户批量生产无法回滚的垃圾代码。 |
| **3** | **拟人化组织架构多 Agent 戏台（“19-Agent Trap”）** | HumanLayer、Anthropic 与 Gas Town 复盘一致证实：按“PM → 架构师 → 前端 → 后端 → QA”拟人切分只会制造传话失真与 Token 倍增。 | Sub-agent 只有两个正当理由：**上下文防火墙（隔离重读取）**与**异构独立验证（作者与裁判分离）**，绝不是玩角色扮演。 |
| **4** | **一股脑挂载几十个未裁剪 MCP Server** | Cloudflare 实测全量 MCP 定义吃掉 >1M Token；Stripe 将 ~500 工具严裁至 ~15；`steipete` 实证原生 CLI 零定义成本远胜 MCP。 | 客户现场工具越杂，盲挂 MCP 越快把会话推进 40% Dumb Zone。 |
| **5** | **盲信“写进按需 Skill，AI 需要时自己会去读”** | Vercel 2026-01 实测：默认按需 Skill 在 56% 案例中**从未被调用**，得分与完全无文档持平（53% vs 53%）。 | 涉及客户红区禁令、私有 API 与奇葩数据口径时，**绝不能赌模型自觉触发**——要么压缩进常驻 `AGENTS.md`，要么编译成 Lint/AST 硬报错。 |
| **6** | **用冗长瀑布式 Spec 审批文档替代 72h 可运行垂直切片** | Lauren Tan 实证 *“abstract plans only give you the illusion of progress”*；Kieran Klaassen 与 Simon Willison 亦强调可验证小步闭环。 | 客户现场需求 3 天一变，花一周写 50 页完美 Spec 只会收获 50 页过时废纸。 |

---

### 3.3 面向 `Poteto × FDE v2.1` 的最小高 ROI 演进建议（4 项“轻”改造即可先拿 80% 收益）

如果后续推进小版本升级，建议严格遵循土豆姐「克制增负、只加高杠杆」原则，优先落地 4 项**复杂度为「轻」**的补强（零外部重依赖）：
1. **升级 `AGENTS.md.template`（吸收 Vercel）**：在 ≤120 行硬红线内，把“纯外部指针”升级为「客户私有 API / 不可推断口径压缩索引表」，彻底堵住 56% 不主动调 Skill 的盲区。
2. **新增 `.fde/feature-list.json` + 防篡改校验（吸收 Anthropic）**：锁定垂直切片全量验收项（`passes: false → true`），由 `verify-loop.sh` 机械检查禁止删改条目。
3. **写入 40% Dumb Zone 压缩换窗纪律 + 工具治理三律（吸收 HumanLayer + Cloudflare/Stripe/steipete）**：进 `fde-pstack-router` 与 `fde-context-hygiene`，防止单会话上下文腐烂与 MCP 膨胀。
4. **交付报告升级为「可重跑实证文档 + 线性导读」（吸收 Simon Willison + Compound Engineering）**：直接提升客户技术总监验收通过率并消灭 FDE 认知债。

*(注：`run-blueprint.sh` 确定性外层包装 + CI 2 轮封顶、Worktree 轻量结构化日志查询、GitHub Actions 周定时 `doc-gardening.yml` 与 Gear 3 `tasks.jsonl` 多人防冲突账本，可作为第二批「中」复杂度增强按需开启。)*

---

## 四、全量一手信源核验台账（全部 HTTP 200 直连实测）

| 机构 / 作者 | 文章 / 仓库标题 | 发布/最新时间 | 已核验一手 URL |
| :--- | :--- | :--- | :--- |
| **OpenAI** (Ryan Lopopolo) | *Harness engineering: leveraging Codex in an agent-first world* | 2026-02 | [`https://openai.com/index/harness-engineering/`](https://openai.com/index/harness-engineering/) |
| **Stripe** | *Minions: Stripe's one-shot, end-to-end coding agents (Part 1)* | 2026-02-09 | [`https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents`](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents) |
| **Stripe** | *Minions: Stripe's one-shot, end-to-end coding agents — Part 2* | 2026-02-19 | [`https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2`](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2) |
| **Ramp** | *Why We Built Our Own Background Agent (Inspect)* | 2026-01-12 | [`https://builders.ramp.com/post/why-we-built-our-background-agent`](https://builders.ramp.com/post/why-we-built-our-background-agent) |
| **Vercel** | *AGENTS.md outperforms skills in our agent evals* | 2026-01-27 | [`https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals`](https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals) |
| **Cloudflare** | *Code Mode: the better way to use MCP* | 2025-09 | [`https://blog.cloudflare.com/code-mode/`](https://blog.cloudflare.com/code-mode/) |
| **Cloudflare** | *Code Mode: give agents an entire API in 1,000 tokens* | 2026-02-20 | [`https://blog.cloudflare.com/code-mode-mcp/`](https://blog.cloudflare.com/code-mode-mcp/) |
| **Anthropic** | *Effective harnesses for long-running agents* | 2025-11-26 | [`https://www.anthropic.com/research/effective-harnesses-for-long-running-agents`](https://www.anthropic.com/research/effective-harnesses-for-long-running-agents) |
| **Anthropic** | *Effective context engineering for AI agents* | 2025 | [`https://www.anthropic.com/research/effective-context-engineering-for-ai-agents`](https://www.anthropic.com/research/effective-context-engineering-for-ai-agents) |
| **Anthropic** | *Building effective agents* | 2024–2025 | [`https://www.anthropic.com/research/building-effective-agents`](https://www.anthropic.com/research/building-effective-agents) |
| **Mitchell Hashimoto** | *My AI Adoption Journey* | 2026-02-05 | [`https://mitchellh.com/writing/my-ai-adoption-journey`](https://mitchellh.com/writing/my-ai-adoption-journey) |
| **Mitchell Hashimoto** | *Vouch* (Explicit Contributor Trust for OSS) | 2026-02 | [`https://github.com/mitchellh/vouch`](https://github.com/mitchellh/vouch) |
| **Peter Steinberger** | *Just Talk To It — the no-bs Way of Agentic Engineering* | 2025-10-14 | [`https://steipete.me/posts/just-talk-to-it`](https://steipete.me/posts/just-talk-to-it) |
| **Peter Steinberger** | *Shipping at Inference-Speed* | 2025 | [`https://steipete.me/posts/2025/shipping-at-inference-speed`](https://steipete.me/posts/2025/shipping-at-inference-speed) |
| **Dex Horthy / HumanLayer** | *Advanced Context Engineering for Coding Agents (RPI & FIC)* | 2025–2026 | [`https://github.com/humanlayer/advanced-context-engineering-for-coding-agents`](https://github.com/humanlayer/advanced-context-engineering-for-coding-agents) |
| **Geoffrey Huntley** | *Ralph Wiggum as a "software engineer"* | 2025–2026 | [`https://ghuntley.com/ralph/`](https://ghuntley.com/ralph/) |
| **Kieran Klaassen (Every)** | *Compound Engineering: How Every Codes With Agents* | 2025-12-11 | [`https://every.to/chain-of-thought/compound-engineering-how-every-codes-with-agents`](https://every.to/chain-of-thought/compound-engineering-how-every-codes-with-agents) |
| **EveryInc** | *compound-engineering-plugin* | 2025–2026 | [`https://github.com/EveryInc/compound-engineering-plugin`](https://github.com/EveryInc/compound-engineering-plugin) |
| **Steve Yegge** | *Beads* (Git-Backed Graph Memory for Coding Agents) | 2025-10 至今 | [`https://github.com/gastownhall/beads`](https://github.com/gastownhall/beads) |
| **Simon Willison** | *Agentic Engineering Patterns* | 2026 | [`https://simonwillison.net/guides/agentic-engineering-patterns/`](https://simonwillison.net/guides/agentic-engineering-patterns/) |
| **Addy Osmani** | *My LLM Coding Workflow* | 2025–2026 | [`https://addyosmani.com/blog/ai-coding-workflow/`](https://addyosmani.com/blog/ai-coding-workflow/) |
| **Lauren Tan (`@poteto`)** | *cursor/plugins (`pstack`)* 最新动态核查 | 最新 commit 2026-12-04 | [`https://github.com/cursor/plugins/tree/main/pstack`](https://github.com/cursor/plugins/tree/main/pstack) |
