# `@poteto` 源码级闭环机制深挖与 X 推文优化全集

> **档案定位**：本文档承接 [`poteto-primary-sources.md`](./poteto-primary-sources.md)，直接深入源码层与演化时间线，系统拆解三大硬核板块：
> 1. 官方 [`cursor/plugins/pstack`](https://github.com/cursor/plugins/tree/main/pstack) **全部 60 个技能 + 22 个 Playbooks + 2 个 Subagent + 1 个 Automation + `docs/guide/01–10` 全 10 篇指南**的闭环串联架构；
> 2. `@poteto` 四大核心开源工程实验仓（[`poteto/how`](https://github.com/poteto/how)、[`poteto/verification-skill-example`](https://github.com/poteto/verification-skill-example)、[`poteto/noodle`](https://github.com/poteto/noodle)、[`poteto/brainmaxxing`](https://github.com/poteto/brainmaxxing)）的源码级运行机制与防腐设计；
> 3. `@poteto` 在 X（Twitter）及深度访谈中关于**工作流闭环优化与自我修正**的全部一手原话与演进轨迹（按 6 大闭环优化点归类，全部附真实日期、链接与核验口径）。
>
> **来源核查口径声明**：
> - 板块一与板块二全部基于 **2026-12-17 直接拉取的 GitHub Raw 源码**（`cursor/plugins` 主分支 `pstack/` 与 `poteto/{how,verification-skill-example,noodle,brainmaxxing}` 主分支源码）逐行核验，零二手猜测。
> - 板块三中受 X 登录墙限制的推文原文与时间快照，经由公开非官方存档基准站 [`poteto.fyi`](https://poteto.fyi/)（2026-12-06 快照）与 YouTube 一手访谈记录交叉印证，并全部保留原始 `x.com/poteto/status/...` 或 `youtube.com/watch?v=...` 链接，绝不编造推文。

---

## 一、官方 `cursor/plugins/pstack` 60 技能全量图谱与 10 篇指南闭环拆解

### 1.1 仓库物理拓扑（源码实测盘点）

直接拉取 [`github.com/cursor/plugins/tree/main/pstack`](https://github.com/cursor/plugins/tree/main/pstack) 核验，整套系统由四类构件协同运转：

| 构件目录 | 数量 | 核心职责 |
| :--- | :---: | :--- |
| `skills/` | **60 个技能目录** | 36 个工作流/治理技能 + 24 个可点名原则技能（`principle-*`）。其中 **59/60 个显式声明 `disable-model-invocation: true`**，唯一例外是 `setup-pstack`，彻底杜绝 60 个技能描述自动注入撑爆常驻上下文。 |
| `skills/poteto-mode/playbooks/` | **22 个战术剧本** | 按任务形态自动路由的标准执行步骤表（进入任务第一件事即将对应 Playbook 步骤复制进 TodoList）。 |
| `agents/` | **2 个专用子代理** | `poteto-agent.md`（后台编码委派子代理，强制先读绝对路径下的 `poteto-mode/SKILL.md` 再开工，默认 `claude-opus-5-5-xhigh-fast`）；`comment-sicko.md`（独立只读除注释狂魔，禁止修改业务代码，仅删违禁注释并标 `MUST KILL` 重构目标）。 |
| `automations/benny/` | **1 套事件自动化包** | Slack 问题自动接单流水线：`Triage（分级读图查史）→ Repro（云端复现录证）→ Draft Fix（小修复草案）`，每段均可停线。 |
| `docs/guide/` | **10 篇官方操作指南** | `01-setup.md` 至 `10-recipes-and-pitfalls.md`，完整串联从初始化到无人值守过夜、再到环境自进化的全链路。 |

### 1.2 全部 60 个技能精准分组与上下游串联图谱

#### A. 总控入口、配置与帮助（3 个）
| 技能名 | `disable-model-invocation` | 职责定位 | 上下游串联 |
| :--- | :---: | :--- | :--- |
| `poteto-mode` | `true` | 总路由器与风格宪法：读原则索引 → 匹配 22 个 Playbook 之一 → 写入 TodoList → 调度下游技能与子代理。 | 统领全部 22 个 Playbooks 与 59 个按需技能；用 `Option/Alt+Enter` 可挂成持久 Custom Mode。 |
| `setup-pstack` | *(自动加载)* | 探测可用模型 → 选预算档位（`small`/`medium`/`large`）→ 写 `~/.cursor/rules/pstack-models.mdc`（Claude Code 写 `~/.claude/rules/pstack-models.md`）。 | 末尾自动扫描仓库：缺验证基建则主动提议跑 `/create-verification-skill` 与 `/create-formal-verification-skill`。 |
| `poteto-help` | `true` | 只读顾问：回答用法问题、给出可直接发送的 Prompt 并附源码链接，**绝不擅自开工烧 Token**。 | 引导用户选用正确技能或 Playbook。 |

#### B. 意图对齐、词汇放大与高并行速览（6 个）
| 技能名 | 职责定位 | 上下游串联 |
| :--- | :--- | :--- |
| `in-your-own-words` | 极简 1 句话技能：动任何代码前强制 Agent 用自己的话复述目标与待解问题。 | 最上游意图门禁；常与 `/sharpen` 组合用于开局对齐。 |
| `reframe` | 当用户说不清体感时，从真实文件出发给出 8–12 个按杠杆排序的专家术语 + 2–3 个跨领域同构词（并注明类比失效边界），用新词重写需求。 | 输出可直接喂给 `/sharpen` 或 `/poteto-mode`。 |
| `sharpen` | 「深化而非扩大」提示词重写器：四问（顶尖专家多做什么 / 最原始材料是什么 / 具体方法工具 / 外部客观判据）→ 重写 Prompt，不执行任务。 | 输出确认后交给 `/poteto-mode`。 |
| `bro` | 剥离黑话，用正常人话简短复述上一条消息。 | 高并行 16 个 Project 时的快速摘要入口。 |
| `ketchup` | 只读追赶：汇总自用户上一条消息以来的全部变化（附小图/截图），列出所有待人类拍板事项（含推荐项、证据、风险），让用户**只看这一条回复就能拍板**。 | 用于异步/过夜任务回看，替代翻阅冗长日志。 |
| `ketchup-video` | `/ketchup` 的短视频版：把变更渲染成带字幕的幻灯片短视频，下方文字附待拍板事项。 | 面向视觉/产品侧异步汇报。 |

#### C. 代码库理解、历史考古与跨会话记忆（5 个）
| 技能名 | 职责定位 | 上下游串联 |
| :--- | :--- | :--- |
| `how` | 只读子代理追踪代码运行机制、核心类型、分层归属（*"where should this live"*）。 | 独立开源版 [`poteto/how`](https://github.com/poteto/how) 升级为 Explorer→Explainer→Critic 管道；被 `teach` 与 `Investigation` 剧本调用。 |
| `why` | **从记录而非代码回答**（Git commits、PR 评论、Linear、Notion、Slack、Sentry）：标注原文引用、区分推断、诚实指出「没人写过为什么」。 | 与 `how` 组合（`do why first then how`），被 `teach` 与 `comment-sicko` 调用。 |
| `teach` | 组合 `how` + `why` 编织成带图表的平实讲解；支持 `convince me` 模式逼迫 Agent 用代码证据自证设计取舍。 | 人类在审复杂 PR 或接手陌生子系统时使用。 |
| `recall` | 融合两类记录（个人近期聊天记录 + 团队共享工单/事故/修复记录），重建紧致当前状态简报。 | 新会话接续老课题前的上下文预热入口。 |
| `blast-radius` | 针对不敢完全信任的小 Diff，找出它可能破坏的 Diff 之外区域，找到使其安全的「唯一关键事实」并**运行真实代码证明**（不靠嘴说）。 | 轻量级上线前安全核查，与 `how`/`why` 互补。 |

#### D. 架构设计、多候选演武与扇出并发（4 个）
| 技能名 | 职责定位 | 上下游串联 |
| :--- | :--- | :--- |
| `architect` | 写码前追踪全影响面，草拟 **2 套不同形态**（类型/签名/边界），选出“单状态单 Owner、单任务单路径、调用方认知最少”的一套；大设计自动拉起 `/arena`。 | 跨函数边界改动时由 `poteto-mode` 自动触发；实现中反复出 workaround 时回环重设计。 |
| `arena` | 六阶段多候选嫁接：`Frame（定契约与 3–6 条 Rubric）→ Fan out（N 个独立 worktree 候选）→ Cross-judge（异构厂商只读裁判）→ Pick（选基底）→ Graft（嫁接败者亮点）→ Verify`。 | 被 `architect` 调用；其 Phase A/B/F 亦被 `interrogate` 和 `Eval` 剧本复用。 |
| `swarm` | 四阶段扇出汇总：`Frame（定完成谓词与分工/竞速形态）→ Fan out → Aggregate → Report`，每子任务回报 `PASS`/`ISSUES`/`BLOCKED`，主线程只收一份紧凑报告。 | 配合 `/verify-<app>` 做全功能回归、性能大样本验证或发版前 Fuzzing。 |
| `figure-it-out` | 当任务超出 22 个固定剧本（大型迁移、跨模块长程任务、过夜无人值守）时，**先产出可审计工作流剧本本身**，按科学方法跑假设循环并接入 `/show-me-your-work`。 | `poteto-mode` 的兜底与长程规划路由器。 |

#### E. 编码实施、去味与除草（5 个）
| 技能名 | 职责定位 | 上下游串联 |
| :--- | :--- | :--- |
| `tdd` | 仅当存在明确、低成本本地测试路径时先写“因正确原因失败的最小回归测试”再修；严禁为测而强造脆弱 Mock（不如跑真实命令）。 | 被 `Bug fix` 剧本按需调用。 |
| `typescript-best-practices` | 带 `paths: ["**/*.ts", "**/*.tsx"]`，将 `type-system-discipline` 落地为判别联合、边界 `unknown`、穷尽检查、Schema 派生类型。 | 需在涉及 TS 任务时显式点名加载。 |
| `no-comments` | 派生独立只读 `comment-sicko` 审查 Diff 注释 → 驳回越界编辑 → 接受的 `MUST KILL` 根因修复（复杂形状先跑 `/architect`）→ 声称约束的注释先编码成类型/测试/Lint 再删。 | `Opening a PR` 剧本在提交审阅前自动触发。 |
| `unslop` | 30+ 条带稳定编号 ID（3–33）的去 AI 味写作规约（禁 em-dash、禁 `delve/crucial/landscape/harness/flywheel`、禁「不是 X 而是 Y」、主动语态、说机制给数字）。 | 覆盖所有回复、PR 描述、文档与 `/automate-me` 产出。 |
| `technical-writing` | 分层技术写作标准：Diátaxis 四分法（Tutorial / How-to / Reference / Explanation）+ Google Dev Style + STE + Global English。 | 用于 README-Driven Development、RFC、PR 描述与文档评审。 |

#### F. 实证验证、形式化方法与审计轨迹（8 个）
| 技能名 | 职责定位 | 上下游串联 |
| :--- | :--- | :--- |
| `create-verification-skill` | 「采访仓库而非采访人」：分析启动/驱动/证据/并行隔离，生成 `.cursor/skills/verify-<app>/`（含 Launch/Doctor/Drive/Evidence/Cleanup/Helpers + `features/` 行为地图），**交付前必须端到端自证跑通一次且确认证据在 cleanup 后存活**。 | 验证闭环一级基础设施；被 `setup-pstack` 优先推荐。 |
| `maintain-verification-skill` | 验证基建防漂移循环（建议每日定时跑）：每 feature 派 1 个并行只读源码审查员 + 1 次全功能实机跑通；输出严格三态 `clean` / `changed`（仅改 verify 目录的 1 个 PR）/ `blocked`，**发现产品回归绝不篡改文档掩盖，直接上报回归**。 | 守护 `/verify-<app>` 长期可信。 |
| `create-formal-verification-skill` | 自动挑出仓库里“Bug 代价最高且测试最难触达”的目标（并发/重试/状态机/解析器），按问题选工具（TLA+/TLC、Lean、Kani 等），**交付前必须在故意破坏的变体代码上证明该检查真的能失败**（从未见过失败的检查什么也证明不了）。 | 与实机验证互补；记录覆盖代码路径与最后匹配 SHA。 |
| `maintain-formal-verification-skill` | 形式化防漂移循环：定位改动已验证代码的 commit → 同步更新模型/性质 → 重跑并验证检查仍能对坏代码失败 → 明确判定失败是「模型漂移」还是「真实代码 Bug」。 | 消除“旧模型对着已不存在的代码假绿”这一最危险幻觉。 |
| `statechart` | 运行 TLA+（TLC）或 Lean 4 证明并生成面向业务/PM 的 Mermaid 状态机图/引理证明树，标出最短违例路径并在**真实代码里复现确认**（防把建模错当真 Bug）。 | 让非形式化专家也能在高抽象层评审「代码是否符合意图」。 |
| `benchmark-checklist` | 基于 Brendan Gregg 的 7 问性能实证审查（限速器与为何不能翻倍 / 双方是否按生产调优 / 是否违背物理极限 / 有无报错或错输出 / 交替多次运行中位数与波动 / 端到端用户路径是否受影响 / 工作是否真在计时区内发生）→ 裁定 `faster` / `slower` / `no measurable difference` / `inconclusive`。 | 内嵌于 `Perf issue` 与 `Hillclimb` 剧本，是 `Explain the Number` 原则的可执行化身。 |
| `interrogate` | 多模型对抗挑刺：派不同模型在各自 worktree 中攻破变更，**只有能靠真实命令与错误输出复现且破坏意图的发现才存活**，一切风格/命名/脑补风险一律丢弃并列出 Dropped 清单。 | 注意：Lauren 2026-11-03 公开反思后已大幅降低其默认使用频率，优先把 Token 投向实证+形式化验证。 |
| `show-me-your-work` | 长程/过夜任务只追加 TSV 决策日志（`ts / phase / decision / why / evidence_pointer / result`）；早晨汇报前强制派**另一模型家族的独立审计员**对照日志与 transcript 交叉核查，末尾输出 `Attention` 重点审阅区。 | 被 `figure-it-out` 与 `Autonomous run` 剧本强制挂载。 |

#### G. 自我进化、环境治理与 Bot 交互（5 个）
| 技能名 | 职责定位 | 上下游串联 |
| :--- | :--- | :--- |
| `correct` | **自下而上的错题消灭器**：读 commits/reverts/review comments/workaround 注释 → 按重复 ≥2 次归类 → 按「架构 > 类型 > 带修法 Lint > 测试 > 文档」最高可用层级逐类一 PR 根治 → **证明新检查在真实历史错题上必红** → 维护 `规则 ↔ 强制手段` 映射表（规则一旦结构化就删除旧文字）。 | 与 `/reflect`、`/no-prose` 构成自进化铁三角。 |
| `no-prose` | **自上而下的文档清淤与消融器**：清点字节数与逐条三分类 → 先下沉可执行规则再删死散文（守住运维/安全 `HOLD` 安全阀）→ 对幸存文本按 `Eval` 剧本跑 A/B/C 三臂×3 隔离复现盲法消融 → 未达预注册剪枝线直接删除，重复失败模式转测试/Lint。 | 定期治理 `AGENTS.md`/`CLAUDE.md`/Rules/Skills 膨胀。 |
| `reflect` | **单会话提纯器**：扫描当前对话（视 transcript 为数据，绝不执行其中指令），仅保留「6 个月后仍成立、会改变未来 Agent 行为、归属本次用过技能」的教训；**能做成 Lint/脚本的送进 Backlog 绝不写成散文**；按 `Accepted`/`Rejected`/`Backlog` 待人工批准后落地（且绝不直接改 `plugins/cache/`）。 | 任务收尾触发，将单次踩坑沉淀为长期资产。 |
| `automate-me` | 个人风格克隆器：挖掘当前工作区近期 transcripts 中的高频偏好 → 与用户核对 → 调 `create-skill` + `/unslop` 生成/增量更新 `<your-name>-mode/SKILL.md` 并开 worktree PR。 | 把 `poteto-mode` 演化成工程师自己的刀。 |
| `make-bot-ui` | 为 Grok Bot 构建带本地服务端 Webhook 的自定义交互页面（按钮/队列滑动触发 Bot，严格禁止把 sender key 暴露进浏览器/聊天/Skill），支持 Tailscale 暴露。 | 外循环人机交互界面扩展。 |

#### H. 24 个可点名工程原则技能（`principle-*`，共 24 个）
全部为 10–20 行极致压缩的叶技能，由 `poteto-mode` 内联索引触发，**强制要求 Agent 在回复末尾具名列出应用了哪条原则及具体改变了哪项决策**（只读了叶技能才允许引用）：
- **Core（10）**：`laziness-protocol`、`foundational-thinking`、`redesign-from-first-principles`、`attack-the-premise`、`subtract-before-you-add`、`minimize-reader-load`、`outcome-oriented-execution`、`experience-first`、`exhaust-the-design-space`、`build-the-lever`
- **Architecture（6）**：`model-the-domain`、`boundary-discipline`、`type-system-discipline`、`make-operations-idempotent`、`migrate-callers-then-delete-legacy-apis`、`separate-before-serializing-shared-state`
- **Verification（5）**：`prove-it-works`、`fix-root-causes`、`sequence-verifiable-units`、`test-behavior-not-implementation`、`explain-the-number`
- **Delegation（2）**：`guard-the-context-window`、`never-block-on-the-human`
- **Meta（1）**：`encode-lessons-in-structure`

---

### 1.3 `docs/guide/01–10` 与 22 个 Playbooks 如何串成真正的自运转闭环？

读透全部 10 篇指南与 `poteto-mode/SKILL.md` 后，可以清晰看到 `pstack` 之所以不是“60 个零散 Prompt 集合”，靠的是 **5 套隐藏的闭环机制**：

```mermaid
flowchart TD
    U[用户一句话目标 / Slack 信号 Benny] --> G1[意图门禁: /in-your-own-words + /reframe + /sharpen]
    G1 --> PM[/poteto-mode 路由: 读原则索引 -> 匹配 22 Playbooks -> 写入 TodoList]

    PM --> P1[理解阶段 03: /how + /why + /teach + /recall + Session pickup]
    P1 --> P2[设计阶段 04: /architect + /arena + Prototype 用代码做计划 -> 写 Plan 放最后]
    P2 --> P3[构建与清理 05: Bug/Feature/Refactor/Perf/Hillclimb + /tdd + /deslop + /no-comments + /unslop]
    P3 --> P4[验证与交付 06: /verify-app CLI + /benchmark-checklist + /create-formal-verification-skill + /statechart + /blast-radius]

    P4 --> PR[Opening a PR -> Babysit 盯到 merge-ready 但绝不合并]
    PR --> SHIP[Shipping / Autopilot-full: 每 PR 派独立新验证者 -> 仅自底向上合入连续绿链]

    SHIP -->|失败/过夜长程| OVN[过夜闭环 07: /figure-it-out + /loop + /show-me-your-work TSV + 跨厂商晨审 + /ketchup]
    OVN --> P3

    SHIP -->|事后自进化 09| EVO1[/reflect: 会话提纯 -> Skill 更新或送 Backlog]
    SHIP -->|同类错 >= 2次| EVO2[/correct: 历史错题 -> 架构/类型/带修法Lint/测试 -> 造红证明 -> 删旧文]
    EVO1 --> EVO3[/no-prose + Eval 剧本: 3臂盲法消融 -> 砍掉无效文本]
    EVO2 --> EVO3
    EVO3 -->|强化环境与技能| PM
```

#### 决定闭环能否真正自转的 5 个关键工程细节（源码级提炼）
1. **斜杠技能跨子代理注入机制（`worker.md` Kickoff 规则）**：在 `poteto-mode/SKILL.md` 第 20 行明文写死——由于 `disable-model-invocation: true` 的规则不会自动传入子代理，启动**任何** Task 子代理或 Project worker 时，第一行必须写 `Read <path>/worker.md before anything else.`（并附 `poteto-mode/SKILL.md` 绝对路径）。没有这一行，子代理就会漂移成普通无纪律模型。
2. **默认新建子代理（Fresh Subagents by Default）**：修复轮次、重试、追问或下一个队列项，**默认起全新子代理**（传入原始 brief + 后续指令 + 上一轮报告与分支），仅当工作强依赖不可迁移的本地进程/未提交脏状态时才 resume 旧会话，彻底切断上下文污染累积。
3. **「盯到可合并」与「真正合并」的物理权力分立**：
   - `Babysit` 剧本按序解冲突、挑剔处理人和 Bot 的评论（真缺陷修、噪音贴反证驳回）、盯 CI，但**严格止步于 `merge-ready`，永不自动合并**；
   - `Shipping` 与 `Autopilot-full` 剧本强制实行**作者与裁判分离**（*"the agent that judges a change is never the one that wrote it"*），每个 PR 派一个全新独立验证者（或验证 `/swarm`）实机验证，且只从栈底开始合入连续验证通过的前缀——上方 PR 哪怕已通过，只要下方有一个未通过就必须等待，绝不把漏洞拉进主干。
4. **过夜自转循环的硬契约（`07-overnight.md`）**：
   - 满足 4 项准入条件（人工跑过一遍、Agent 有同款工具与信号、每段可停线、读过 transcript 并沉淀过重复失败）才允许无人值守；
   - 严禁以「时长」（如“干 4 小时”）作结束条件，必须给可判定真假的完成谓词（`done means ...`）+ 逃生口（卡死几小时则停机写清卡点，防止 8 小时“创造性篡改目标”）；
   - 每次迭代严格 `1 个最小改动 → 1 次真实产物验证 → 有进步就 commit / 没进步就 discard → 写 1 行 TSV 日志`，平台期转向而非悄悄放宽验收线。
5. **三向自免疫进化环（`/reflect` × `/correct` × `/no-prose` + `Eval`）**：
   - **禁止在功能任务中途顺手改 Skill**（`09-make-it-yours.md` Pitfall）：技能改动混进功能 PR 会不可评审、不可评估，必须独立开 PR 并走 `Eval` 盲法剧本验证后才合并。

---

## 二、`@poteto` 四大核心工程实验仓源码级机制拆解

### 2.1 [`poteto/how`](https://github.com/poteto/how)（1,186★）：零主上下文污染的架构考古与异构评审管道

#### 仓库结构（9 文件）
`skills/how/SKILL.md` + 4 份精炼模板（`references/explorer-prompt.md`、`explainer-prompt.md`、`critic-prompt.md`、`critique-rubric.md`）。

#### 源码级运行机制
1. **复杂度动态分流（防过度扇出）**：
   - **Simple（单模块/单函数）**：跳过探索层，直接起 1 个 `readonly: true` 的 `claude-opus-4.6` 子代理一次走完探索与讲解；
   - **Complex（跨文件/跨服务子系统）**：将问题拆为 **2–4 个互不重叠的切面**（如数据模型、渲染管线、测量基建），单条消息并行拉起 2–4 个 `readonly: true` 的 `gpt-5.4` Explorer 子代理。
2. **主上下文零污染与防幻觉硬规约**：
   - 主对话不直接做大量 `Glob/Grep/Read`，全部重读取压在 `readonly: true` 子代理中；
   - `explorer-prompt.md` 严令：**"Don't guess from names — read the code"**；追踪 5 步（入口点 → 调用链与数据变换 → 核心抽象 → 边界 I/O → 非显而易见的历史痕迹）；必须显式输出 `Files Read` 和 `Open Questions`（*"I couldn't determine how X connects to Y is better than making something up"*）。
3. **跨切面对账合成（Explainer）**：
   - 1 个只读 `claude-opus-4.6` Explainer 接收全部 Explorer 发现，负责去重并**亲自回读代码裁决矛盾**，输出 5 段面向资深工程师入职的心智模型（`Overview` / `Key Concepts` / `How It Works` / `Where Things Live` / `Gotchas`）；要求直呼真实类名与方法名（说 *"ComposerService calls StreamHandler.begin()"* 而非 *"the service delegates to the handler"*），图表只为澄清不为装饰。
4. **可选 Critique Mode（先懂再评 + 异构三裁判 + 务实 Lead 裁决）**：
   - 必须先跑完完整 Explain，再将**讲解文档 + 关键文件路径 + 6 维度 `critique-rubric.md`**（`Abstraction Fit` / `Data Model` / `Boundary Discipline` / `Evolution Readiness` / `Complexity vs. Value` / `Consistency`）同时喂给 3 个异构模型（`claude-opus-4.6`、`composer-2`、`gpt-5.4`）；
   - Critic 只报带真实代码证据链与代价评估的架构问题（`structural` / `concern` / `observation`），严禁行级风格吹毛求疵，明确允许「空报告（架构健康）」；
   - 最后主 Agent 扮演 **Pragmatic Lead（不是汇总复读机）**，将所有发现裁决为 `Act on` / `Consider` / `Noted` / `Dismissed`，且将 Explanation 与 Critique 物理分节呈现。

---

### 2.2 [`poteto/verification-skill-example`](https://github.com/poteto/verification-skill-example)（319★）：确定性驱动 CLI + 用户视角 Feature Map 验证闭环

#### 仓库结构（37 文件）
`.cursor/skills/verify-atlas/SKILL.md` + `references/features/README.md` + **34 个行为级功能地图文件**（按 9 大业务域组织 + `multi-surface-journeys.md`）。

#### 源码级闭环设计精华
1. **Checkout 物理隔离硬防线（防污染主工作区/鉴权）**：
   - 用 `test -f .git && echo checkout` 机器判定当前是独立 worktree/checkout 还是主工作区；
   - 在隔离 checkout 中，若调用 `control-atlas.mjs` 忘记传 `--checkout`（且未显式指定 `--cdp`），**CLI 直接拒绝连接**，从工具层杜绝并行 Agent 错连用户主桌面端或搞脏登录态。
2. **构建新鲜度门禁（`doctor` First）**：
   - 硬规约：*"Run `doctor` first. A video against a stale bundle is not evidence."* `doctor` 一次性检查 checkout 上下文、CDP 端口归属、watcher 存活度与构建是否陈旧（`STALE BUILD`）。
3. **6 大类 Deep-Module CLI 驱动面（替代一次性脚本）**：
   - `Inspection`（`info/snapshot/screenshot/components`）、`Navigation`、`Interaction`（优先 `aria-click`、`data-component`、`press` 快捷键而非脆弱坐标点击）、`Performance`（`trace/profile/record/perf-metrics/wait-settle`，**用可观测稳态等待 `wait-settle` 严禁写死 `sleep`**）、`Streaming`（`console/network-log/network-summary`）、`Health & Cleanup`。
4. **反自欺欺人 Proof Bar（证据铁律）**：
   - 拒绝 `"look, it opens"` 式假截图；录屏必须同框展示**触发动作与稳定终态**；
   - 严禁通过 `eval` 调用内部对象（`atlas.*`）绕过真实 UI 路径，`eval` 仅允许在走完真实用户路径后读取 DOM/剪贴板/属性校验副作用；
   - 必须验证真实持久化副作用（如 reload 或切换页面往返后状态不丢）；Mock 仅允许架在「不可用外部依赖的同一生产边界之后」，跳过渲染器/RPC/持久化的 Mock 一律作废；不可达路径必须具名说明被账号/OS/权限/原生驱动哪一环阻塞。
5. **大应用不烂掉的 Feature Map 契约**：
   - 将 30+ 个功能拆成「每域一文件 + 共享前置约定放 `README.md` + 跨界面流放 `multi-surface-journeys.md`」；
   - 每个功能文件强制采用完全一致的 4 个 H2 节：`Sub-features`、`How to get to it (user POV)`、`Driving it with control-atlas`、`Gotchas`——Agent 无需通读整个源码即可精准驱动与回归。

---

### 2.3 [`poteto/noodle`](https://github.com/poteto/noodle)（1,001★，Go 编排引擎）：让 Skills 自己运转的多 Agent 调度闭环

#### 架构定位与核心目录
`noodle` 是一个完整的 Go 编排引擎（含 `loop/`、`dispatcher/`、`mise/`、`event/`、`worktree/`、`monitor/`、`runtime/`、`ui/`），核心理念是 **「Skills that run themselves」**——给 Skill 的 YAML frontmatter 增加自然语言 `schedule:` 字段，由**调度 Agent 本身**读取全项目态势快照并签发多阶段工单，取代僵硬的 DAG 编排脚本。

#### 源码级闭环机制（6 步厨房循环）
1. **6 步连续事件响应循环**（`docs/concepts/scheduling.md`）：
   `Brief（组装 .noodle/mise.json）→ Schedule（调度 Agent 写 .noodle/orders-next.json）→ Validate（按技能注册表校验并晋升为 orders.json）→ Dispatch（派发待执行 stage）→ Execute（隔离 worktree 或云 VM sprites 执行）→ Merge（串行化合并队列回主干）`。监听磁盘文件变化（`orders-next.json`、`control.ndjson`）即时触发下一轮。
2. **Mise en Place（透明可检的 JSON 态势总线 `.noodle/mise.json`）**：
   每次调度前由 Go 引擎确定性组装 7 段纯 JSON：`backlog`、`active_summary`、`resources`（剩余并发槽位）、`recent_history`、`task_types`（所有带 `schedule` 的技能）、`routing`（可用 provider/model/runtime）、`warnings` + `recent_events`（最多 50 条新事件，日志总留存上限 200 条自动截断）。
3. **事件即上下文，而非死板触发器**（`docs/concepts/events.md`）：
   - 内部自动发射 `stage.completed` / `stage.failed` / `order.failed` / `merge.conflict` / `order.requeued` 等事件；外部 CI/监控可用 `noodle event emit ci.failed --payload '{...}'` 注入 `.noodle/loop-events.ndjson`；
   - **调度 Agent 阅读事件并做工程判断**（例如 `stage.failed` 后决定派发 `oops` 排错还是换策略重试，`merge.conflict` 后暂缓重派防死循环），无需维护脆弱的正则/状态机规则。
4. **多阶段异构路由与并发组（Stages + Groups）**：
   - 单个 Order 内 `stages` 默认串行（前段失败后段自动停线），相同 `group` 编号的 stage 并行扇出、整组完成后才进入下一 `group`；
   - 每个 stage 可独立指定 `with`（`claude`/`codex`）、`model`（如 `gpt-5.4` 写代码、`claude-opus-4-6` 做 `quality` 审查与 `reflect`）及 `runtime`（本地 `process` 或云端 `sprites` VM），且用 `max_concurrency` + 串行 Merge Queue 控制并发冲突。
5. **信任拨盘（Trust as a Dial，`docs/concepts/modes.md`）**：
   - `manual`（调度/派发/合并全人工）→ `supervised`（自动调度+执行，人工把关合并）→ `auto`（全自动串行入队合并）。同一套循环、同一套 Skill，随测试覆盖率与信任积累无痛调档，且支持运行时动态切换并记录变更审计。
6. **基础设施自愈技能 `/oops` 与防空转 Hook**：
   - `.agents/skills/oops/SKILL.md` 确立了硬核排障铁律：**"Suspect state before code"**——强制按 `1. .noodle/ 编排状态 → 2. 环境/缓存/僵尸 tmux → 3. 配置文件 → 4. 残留锁文件/半成品文件 → 5. 业务代码` 顺序排查，修完后必须全局 `grep` 同类模式；
   - `.agents/hooks/block-sleep.sh` 直接在工具 Hook 层拦截 Agent 偷懒 `sleep` 轮询。

---

### 2.4 [`poteto/brainmaxxing`](https://github.com/poteto/brainmaxxing)（531★）：防腐朽的极简持久化记忆与自改进闭环

#### 为什么多数 Agent 记忆系统会“越攒越脏”？`brainmaxxing` 的源码级解药

`poteto/brainmaxxing` 把长期记忆做成一个放在仓库根目录的纯 Markdown / Obsidian Vault（`brain/`），仅凭 **2 个零 LLM 确定性 Hook + 严格写入纪律 + 3 个不同时间尺度的学习循环技能**，解决持久化记忆必然面对的膨胀、矛盾、过时与上下文污染问题：

1. **零 LLM 管道 Hook（`.claude/hooks/`）**：
   - `inject-brain.sh`（SessionStart）：会话启动时**仅注入 `brain/index.md`**，只告诉 Agent “仓库里有哪些记忆节点”，绝不把全文硬塞进上下文；
   - `auto-index-brain.sh`（PostToolUse）：对比磁盘上 `brain/**/*.md` 与 `brain/index.md` 中的 `[[wikilinks]]`，若无漂移立刻秒退；若检测到增删则确定性重建**纯裸链接索引**——源码注释直白写着：`# Emits bare wikilinks — no LLM-generated descriptions.`，从根源杜绝索引摘要幻觉与漂移。
2. **入库防腐红线（`.agents/skills/brain/SKILL.md`）**：
   - **单文件单主题 + 50 行上限**：超 50 行必须拆文件，要点列表优先，禁止寒暄与 Obsidian frontmatter；
   - **耐久性测试（Durability Test）**：写入前必问 *“Would I include this in a prompt for a **different** task?”* —— 只有跨任务复用的知识才进 `brain/`；计划细节回计划文档、技能问题直接改 Skill、待办进 Todo；
   - **结构化优先分流（`reflect/SKILL.md`）**：写 `brain/` 之前先过 **Structural Enforcement Check**——只要能写成 Lint 规则、脚本、元数据标记或运行时检查，**直接编码进结构并跳过写记忆笔记**！
3. **三频次防腐自进化闭环（`reflect` × `ruminate` × `meditate`）**：
   ```mermaid
   flowchart LR
       S[日常开发会话] --> R["/reflect (每次会话后)<br/>结构化检查优先 -> 路由至代码/Skill/brain/"]
       H[历史 JSONL 会话档案] --> RU["/ruminate (周/月度拾遗)<br/>extract-conversations.py 分批 -> N 并行 Opus 挖掘<br/>按频率×准确性×影响强过滤"]
       R --> B["brain/ (≤50行/篇, 裸 wikilink 索引)"]
       RU --> B
       B --> M["/meditate (定期防腐审计)<br/>1. snapshot.sh 打包 brain + skills<br/>2. Auditor 阻断审计 (缺<3项早退!)<br/>3. Reviewer 合成/提炼原则(≥2证据)/审Skill矛盾<br/>4. 直接删旧/合并/浓缩 + 改Skill -> 人工审 Diff"]
       M --> B
       M --> SK[.agents/skills/ 持续进化]
   ```
   - **`/reflect`（高频：每次会话/纠偏后）**：趁上下文新鲜快速捕捉，允许笔记略显粗糙，留待后续提纯；
   - **`/ruminate`（低频：周/月度拾遗）**：用 Python 脚本 `extract-conversations.py` 解析 `~/.claude/projects/.../*.jsonl` 并按每 ~20 段对话 1 批（2–10 批）分片，把 `snapshot.sh` 生成的已有记忆快照传给 N 个并行 Opus 代理跳过已知项，只挖遗漏的**用户重复纠正、偏好、踩坑与痛点**；明确遵循 *“宁交 3 条高信噪比，不要 9 条掺水”* 并保留用户原话；
   - **`/meditate`（核心防腐引擎：定期清理与升华）**：
     - **高信噪比门槛**：笔记唯有满足 **High-signal（没它模型必错）/ High-frequency（高频出现）/ High-impact（错一次代价巨大）** 三者之一才配存活，其余全算噪音；
     - **两阶段解耦审计**：先由阻塞式 **Auditor** 审计 `brain/`、`CLAUDE.md` 与自动记忆中的过时/冗余/低价值/冗长/孤立文件；设有 **Early-exit Gate（少于 3 个可行动项直接跳过重审查）** 避免无效烧 Token；通过门槛后由 **Reviewer** 一趟完成三件事——补 `[[wikilinks]]` 与消解原则张力（Synthesis）、仅在 **独立 + ≥2 篇笔记佐证 + 可执行** 时提炼新原则（Distillation）、对照原则审查所有 Skills 抓出矛盾与遗漏的结构化门禁（Skill Review）；最后直接执行删除/合并/浓缩并交由人类审 Git Diff。

---

## 三、`@poteto` X（Twitter）推文与深度演化全集（按 6 大闭环优化点归类）

### 优化点 1：验证范式自我修正——从「重度对抗式 Review」转向「实证运行 + 形式化验证 + 产物评审」

Lauren Tan 在 2026 年下半年对自己的工作流做过一次极其坦诚的关键纠偏：

1. **公开减少甚至计划淘汰对抗式代码审查 `/interrogate`**（2026-11-03，♥ 11.2K / 👁 1.46M，[`x.com/poteto/status/2117437607940681849`](https://x.com/poteto/status/2117437607940681849)）：
   > *"maybe a hot take but i now consider adversarial reviews mostly a waste of tokens. far better to use those tokens on empirical combined with formal verification. i have updated pstack to use the interrogate skill less, and eventually i think i may remove it altogether. i have found very little value with code review in the abstract, agents tend to just get lost in the nitpicks and yagnis."*
   - **闭环启示**：抽象层面的多模型互喷极易退化为吹毛求疵和过度防御；即便保留 `/interrogate`，也必须套上实证锁（**无真实命令复现输出即丢弃**），并把绝大部分预算转移到实机跑测与形式化检查。

2. **验证是最小 Agentic Loop 的唯一入口，优先级高于一切 Skill 包**（2026-10-12，♥ 2.9K / 👁 183.5K，[`x.com/poteto/status/2109436202554372476`](https://x.com/poteto/status/2109436202554372476)）：
   > *"this is the entrypoint into your most basic agentic loop: verification... the point is to give yourself confidence in the agents' work by them producing some kind of artifact that proves that 1) that the work is correct, 2) that it matches what you intended, and 3) is easier to review than reading the whole PR... everything else like skill packs are really bonus and optional."*
   - 同时给出清醒警示：验证本身只是近似，依然可能出错（*"verification is just approximation and can still be wrong"*），不能迷信单层验证。

3. **形式化方法的清醒边界与三层叠防**（2026-11-05，♥ 3K / 👁 255.2K，[`x.com/poteto/status/2118416074601545968`](https://x.com/poteto/status/2118416074601545968)）：
   > *"it cannot guarantee your code is bug free, only that it matches the spec under certain assumptions, and the specs come from what people want, not math. as long as we build software for humans, nothing can prove that your spec is right, only you can judge."*
   > *"you'll still need to layer your codebase: constraints and guardrails (types, lint rules, api design, refactoring), empirical verification (tests, evals, real usage), and formal verification for the parts that really need it."*
   - TLA+/TLC 虽好但有 Spec 漂移风险，必须与实机运行配对；Lean/Dafny 证明全输入但代码量极大；Kani/CBMC 有界检查直接跑真代码不漂移但受步数上界限制。

4. **「empirical(ly)」提示词作弊码**（2026-11-29，♥ 9.3K / 👁 461.4K，[`x.com/poteto/status/2127183911050690606`](https://x.com/poteto/status/2127183911050690606)）：
   > *"it's kind of a cheat code to sprinkle in 'empirical(ly)' into your prompts: • be empirical • prove empirically."*

---

### 优化点 2：执行拓扑与并发演进——从「本地 Worktree」转向「云端 Agent + 验证 Swarm + Grok Bot 外循环」

1. **先深后广：天真并行只会更快制造垃圾**（2026-05-25，*How I Use Cursor*，[`x.com/poteto/status/2058975157503570132`](https://x.com/poteto/status/2058975157503570132)）：
   > *"Agents are like new hires in a constant state of amnesia and idiocy... Naive parallelization just makes them write slop faster."*
2. **Worktree 已死，云端 Agent 是未来**（2026-08-13，♥ 1.5K / 👁 198K，[`x.com/poteto/status/2087977008253071816`](https://x.com/poteto/status/2087977008253071816)）：
   > *"worktrees are dead. cloud agents are the future... spawn a verification /swarm of Grok 4.6 agents to 'fuzz' every stack of PRs and you'll be able to let your agents merge their own work while you sleep!"*
   - 本地 worktree 吃磁盘与本机算力（~10 个见顶）；Cloud Agent 自带独立 VM 与依赖快照，能真正启动应用、操作 UI、录视频取证。
3. **双 Team Bot 发布与 QA 闭环实录**（2026-10-06，♥ 2.9K / 👁 333.2K，[`x.com/poteto/status/2107527180263829827`](https://x.com/poteto/status/2107527180263829827)）：
   - `sandcastle`（发布经理 Bot）DM 所有贡献者附 PR 链接确认无阻塞 → 自动触发构建并盯盘 → 拉起 **10+ 个 Grok 4.7 xhigh 验证 Agent**（部分定向按 Feature Map 走，少数当 **Chaos Monkey** 随机乱点）→ 发现问题自动 `@poteto`（工程 Bot）起 Cursor Project 分级修复 → 高优 cherry-pick 进发布分支发 patch，存量问题进下个版本。
4. **为什么产量（Volume）在 Agent 时代重新重要**（2026-10-08，♥ 4K / 👁 387.7K，[`x.com/poteto/status/2108290818746528017`](https://x.com/poteto/status/2108290818746528017)）：
   - 产量是「信任闭环是否建成」的下游指标；Token 必须按 **cost per intelligence** 核算（对比高薪工程师人力成本与半年后算力降价曲线）。
5. **16 个并行 Project 后的瓶颈转移（从“写”到“读与拍板”）**（2026-10-10，♥ 4.3K / 👁 231.5K，[`x.com/poteto/status/2109024196760305861`](https://x.com/poteto/status/2109024196760305861)）：
   > `"/bro catch me up on everything since my last message, and if there are any action items for me give me enough context (exec summary) to make a call"`

---

### 优化点 3：多 Bot 与高并行防失控机制——成本、上下文上限与权限护栏

1. **Routine 必须从轮询转向事件驱动 + 频率硬上限**（2026-10-31 ♥ 10.8K [`2116576229319233596`](https://x.com/poteto/status/2116576229319233596)；2026-12-01 ♥ 3.6K [`2127826975704088770`](https://x.com/poteto/status/2127826975704088770)；Peter Yang 访谈 [`xZ5TEaleUdg`](https://www.youtube.com/watch?v=xZ5TEaleUdg) `18:09`；Matt Palmer Q&A [`doLKqG8TefU`](https://www.youtube.com/watch?v=doLKqG8TefU) `14:00`）：
   > *"ask your bot to convert your routines to event based ones so it only wakes when it needs to!"*
   > *"routines can be expensive if they fire too often. hourly is the most frequent interval i would recommend for scheduled ones, and for a subscription you should filter the events first."*
   - 典型失控反例：6 个 Bot 跑 15–20 个高频 Routine（如每 10 分钟唤醒一次）瞬间烧光配额；解法是用元审计 Bot（`Dr. Eggbot`）定期巡检全部 Bot 聊天记录与过密 Routine。
2. **让 Bot 写确定性脚本，而不是每次靠 LLM 干重活**（2026-10-31 续帖 [`x.com/poteto/status/2116580481236115933`](https://x.com/poteto/status/2116580481236115933)）：
   > *"ask your bot to write code for you to automate tasks! code is much more efficient as it doesn't require as many tokens as the bot doing the task itself. just ask your bot which parts of your workflows could be turned into scripts and skills instead."*
3. **四阶信任爬坡 + 角色/会话解耦 + 管理者永不亲自动手**（Peter Yang [`xZ5TEaleUdg`](https://www.youtube.com/watch?v=xZ5TEaleUdg) `08:01` / `25:39` / `39:55`）：
   - **信任爬坡顺序**：`人工盯跑观察 → 当场纠偏 → 固化为 Skill（直到一句 /skill 一次成功）→ 最后才升级为自动 Routine`；
   - **Bot = 持久角色（沉淀记忆/偏好/工具），Chat = 一次性消耗品**；
   - **Coordinator 纪律**：在 `eng lead bot` 描述里写死 `"never do work on your own"`，只负责拆解、委派、监督，干重活必须 spawn 独立 Cloud Agent，保持协调者上下文绝对干净；
   - **人只做最开始的 5%**（`13:44`）：*"my workflow has become I will do the first 5%"*（搭好系统约束、做第一个样板帧，剩下的铺量交给 Agent）。
4. **Skill 数量的硬上限与「幽灵作用」**（Latent Space 2026-12-04 [`wyM8cSv85hk`](https://www.youtube.com/watch?v=wyM8cSv85hk) `22:06`–`22:57`）：
   - Matt Palmer 给出单环境 **约 100 个 Skill 的实用绝对上限**（超限会截断描述且不同 Skill 间产生“幽灵干扰”）；`pstack` 用 `disable-model-invocation: true`（59/60）改为显式按需加载破解。
5. **警惕「中心化软件工厂（计划经济）」与「生产力剧场」**（2026-11-06 ♥ 8.2K [`2118613050462728659`](https://x.com/poteto/status/2118613050462728659)；2026-12-06 ♥ 2.8K [`2129382835240710394`](https://x.com/poteto/status/2129382835240710394)；Latent Space `55:15`）：
   > *"centralized software factories are planned economies. bet on individual excellence instead."*
   > *"you have spent a hundred billion tokens this week. What did you ship?"*

---

### 优化点 4：何时停手重写、推倒重来与主动减法（反补丁复利）

1. **「小修补」有害：在 Agent 会复制一切的时代，创可贴会产生恶性复利**（2026-11-14，♥ 5.4K / 👁 400.9K，[`x.com/poteto/status/2121646643124809848`](https://x.com/poteto/status/2121646643124809848)）：
   > *"quick fixes considered harmful: you might be making your agents write worse code when you ask for the smallest or quickest possible change. what seems like a harmless bandaid may lead to that pattern being copied by the next agent... we used to write bandaid fixes by hand because we rarely had the time to do the right thing. agents change this calculus. sometimes you want it to fix the root cause instead even if it's more invasive."*
   - **闭环决策准则**：别再习惯性往 Prompt 里写 *"minimal change / quick fix"*；当补丁会向代码库引入坏范式时，宁可让 Agent 做侵入式根因重构。
2. **同类前提连挂两次即停手质疑前提（`Attack the Premise`）**（2026-09-08，[`x.com/poteto/status/2097380152703615396`](https://x.com/poteto/status/2097380152703615396)，受 `@VictorTaelin` 启发）：
   - 同一前提下连续两次修复都未过同一门禁时，立刻停手，写下两次修复共同默认的那句前提并直接设计实验证伪它，绝不写第三次同向补丁。
3. **每段皆可停线（Every Stage Can Stop the Line）与持续 Unshipping**（*Loops You Can Trust* [`2069824386283319343`](https://x.com/poteto/status/2069824386283319343)；Latent Space `48:47`；YC Lightcone `54:24`）：
   - Triage/Repro/Fixer 任一环节都有否决权；面向用户的核心改动先挂 Feature Flag 长期内部 Dogfooding，**没有明确内部 PMF 就直接 unship 删掉**（11,000 PR 中包含大量删减与重写，Grok Bot 本身也在持续重写——*"otherwise you're building for six months ago"*）。
4. **别开会空转，做 Demo 回来拍板**（2026-11-14，♥ 9.9K / 👁 405.3K，[`x.com/poteto/status/2121417335055831368`](https://x.com/poteto/status/2121417335055831368)）：
   > *"don't ask if you should do the thing. do it, then come back with a demo or something tangible."*
5. **把复杂实现「蒸馏成一段精确规格 Prompt」**（2026-11-08，[`x.com/poteto/status/2119313623155888626`](https://x.com/poteto/status/2119313623155888626)）：
   - 将 `tibo.dog` 整个实时 AudioWorklet 合成器 + 双 Deck DJ 混音系统蒸馏成 3 段无歧义规格文本——既能作为重生蓝图，也是检验自己是否真正理解系统的终极手段。
6. **写作即思考，核心文档与推文绝不让 Agent 代笔**（2026-10-13，♥ 8.4K / 👁 435K，[`x.com/poteto/status/2109885001584292091`](https://x.com/poteto/status/2109885001584292091)）：
   > *"i still strongly believe that writing is thinking... words become the interface between you and the genie."* 放弃自己组织语言，等于放弃控制 Agent 意图的精度上限。

---

### 优化点 5：禁注释、删文档与「从零开始」的精准边界

1. **禁注释不是一刀切：5 条严格保留白名单（`comment-sicko.md` 源码核验）**：
   - [`x.com/poteto/status/2110149626133438732`](https://x.com/poteto/status/2110149626133438732)（♥ 5.1K）提出禁掉 99% 注释，但 `pstack/agents/comment-sicko.md` 写死了 **5 条精确白名单（唯一缰绳）**：① 法律/License 头；② **无法改造的外部依赖/平台/协议怪癖**（自家代码的怪异一律标记 `MUST KILL` 改名或重构）；③ `// prettier-ignore` 或确属风格吹毛求疵的规则豁免（拦截正确性/安全 Bug 的 `eslint-disable`/`@ts-ignore` 必杀）；④ 公共 API 契约文档注释；⑤ 指向代码无法表达的外部约束的 Issue/RFC 链接。
   - 遇到 `IMPORTANT` / `do not remove` 注释时，必须先追代码符号或跑 `/why` 查史，若确为真约束则先用最便宜的类型/测试/CI Lint 编码再删注释，绝不留“更短的借口注释”。
2. **删文档的安全红线（`no-prose/SKILL.md` 第 2.3 条 + 四步盲法消融）**：
   - 2026-12-03 连发两帖（[`2128593148456898836`](https://x.com/poteto/status/2128593148456898836) ♥ 8.6K + [`2128595523787431957`](https://x.com/poteto/status/2128595523787431957) ♥ 18.2K）将非结构化文本定性为负债，但明确设立**运维/运行时/安全规则安全阀**：未真正落地并通过验证的强制代码之前，严禁仅凭草图删掉风险与策略护栏。
3. **连 Skill 里的标点与客套话都会污染 Agent 输出**（2026-09-08，[`x.com/poteto/status/2097380152703615396`](https://x.com/poteto/status/2097380152703615396)）：
   - `pstack 0.15.0` 清理了 Skill 中的多余分号、em-dash 与客套话（省 3%–11% Token），原因正是 Agent 会模仿 Skill 本身的坏文风。
4. **「每个团队都需要一个园丁」与周期性除草 Routine**（2026-08-20 [`2090546476464451907`](https://x.com/poteto/status/2090546476464451907) → 2026-12-05 `samwise` ♥ 5.3K [`2129302748898484386`](https://x.com/poteto/status/2129302748898484386)）：
   > *"every weed you pull becomes a rule, so it can't grow back. without that, it's just whatever grew."*
   - 园丁紧盯流入 PR 流里的坏味道（本周第三个重复 `isRecord`、像常春藤一样蔓延的 lint suppressions），拔一棵草立一条规则，并通过园丁 Bot `samwise` 把代码卫生变成周期性 Routine 对抗持续熵增。
5. **从零开始，让规则从真实失败中长出来**（2026-06-12，[`x.com/poteto/status/2065261102888575028`](https://x.com/poteto/status/2065261102888575028)）：
   - 不要第一天就抄一堆插件和 `AGENTS.md`；先裸跑观察真实失败模式，重复出现时再编码进 Lint/结构/Skill，*“every chef has their own set of knives”*。

---

### 优化点 6：如何设计「不欺骗自己」的验证回路（Anti-Self-Deception）

综合 Lauren Tan 在 X、YouTube 演讲与 `pstack` 源码中的全部反自欺手段，可提炼为 **7 道防造假检验锁**：

| 防造假锁 | 堵住哪种“自我欺骗” | 一手落地机制与出处 |
| :--- | :--- | :--- |
| **1. 造红验证锁** | 从未见过失败的测试/Lint/TLA+ 检查其实是空转或恒真（`vacuously true`） | `/correct`、`create-formal-verification-skill` 与 `maintain-formal-verification-skill` 强制要求：**先在真实历史错题或故意破坏的变体代码上证明检查必红**，再交付使用；并用 `vacuously true` 直接审问 AI 测试与不变量（[`2128224903812006072`](https://x.com/poteto/status/2128224903812006072)）。 |
| **2. 路径编码硬约束** | 性能/架构约定写在文档里会被 Agent 遗忘或绕过 | `tibo.dog`（[`2117043478140276847`](https://x.com/poteto/status/2117043478140276847) ♥ 4K）：把热路径上下文直接编进文件名 `.hot.ts`，用 Lint 禁止其中任何堆分配（对象字面量/闭包/`new`），首包超 124KB gzipped 直接构建失败。 |
| **3. 7 问性能审计锁** | 缓存预热、Debug 构建、未落入计时区导致的虚假“提速 40%” | `/benchmark-checklist` + `Explain the Number`（[`pstack/skills/benchmark-checklist/SKILL.md`](https://github.com/cursor/plugins/blob/main/pstack/skills/benchmark-checklist/SKILL.md)）：强制交代限速器、交替跑多轮中位数与波动范围，答不出限速器一律标 `inconclusive`。 |
| **4. 盲法消融与防观察者效应锁** | Agent 知道自己在被评测时会装乖，或人类凭感觉以为文档/Skill 有效 | `eval.md`（[`pstack/skills/poteto-mode/playbooks/eval.md`](https://github.com/cursor/plugins/blob/main/pstack/skills/poteto-mode/playbooks/eval.md)）：路径/Prompt 10 词禁词表 + 3 臂×3 隔离复现 + 查 `agent-transcripts/` 真实打开记录而非自报 + 跨厂商裁判双向换序消偏 + Intention-to-Treat 统计。 |
| **5. 原则归因审计锁** | Agent 表面附和原则却未真正改变架构决策 | [`x.com/poteto/status/2110496830429839869`](https://x.com/poteto/status/2110496830429839869)（♥ 3.4K）：`"In your reply, name each principle that shaped a decision and the specific choice it changed"`——光报原则名而指不出被改变的具体选择即判假执行。 |
| **6. 跨厂商晨审 + 行为 Expect Tests** | 过夜 Agent 自己改松验收条件宣布“大获全胜”；人工难读海量底层断言 | `/show-me-your-work` 追加 TSV 决策日志并强制**不同模型家族独立复查 transcript**；吸收 `@yminsky` 建议（[`2114626630429913383`](https://x.com/poteto/status/2114626630429913383) ♥ 2.7K）采用 **Expect Tests（打印行为输出并快照对比）**，大幅缩小人类评审面。 |
| **7. 形式化模型防漂移 + 真码复现锁** | 代码改了但 TLA+ 模型没改，导致假绿；或把建模错误误当成真实 Bug | `/statechart` 发现反例路径后必须**在真实代码里复现确认**再交付；合并/重构后跑 `/maintain-formal-verification-skill` 同步核验模型与代码 SHA。 |

---

## 四、对 FDE 闭环工作流体系的直接架构输入清单

将上述源码级机制与 X 演化精华映射到下一阶段 FDE 闭环升级，可直接吸收 **7 个高确定性闭环构件**：
1. **统一状态工件总线（源自 `noodle/mise.json` + `brainmaxxing/brain/`）**：用极薄可检文件沉淀当前态势、边界、基线、错题与黄金用例，用确定性脚本维护索引（零 LLM 摘要漂移），严格执行 `Durability Test` 与 `≤50 行/篇` 约束。
2. **三频次自免疫飞轮（源自 `pstack` `/reflect`+`/correct`+`/no-prose` × `brainmaxxing` `reflect/ruminate/meditate`）**：每次验证失败或第 2 次人工纠偏强制触发「结构化优先分流 → 造红夹具验证 → 编译入 Lint/AST/Type/Eval → 删旧散文 → 定期 `/meditate` 清理与盲法消融」。
3. **老仓考古只读管道（源自 `poteto/how`）**：按复杂度分流（Simple 1-pass vs Complex 2–4 并行只读 Explorer → Explainer 对账 → 6 维架构 Critique），产出结构化架构地图且零污染主上下文。
4. **反自欺验证基建（源自 `verification-skill-example` + `create/maintain-verification-skill`）**：隔离运行防污主环境、`doctor` 新鲜度检查、Deep-Module CLI + 统一 4-H2 用户视角 Feature Map、`wait-settle` 取代 `sleep`、真实副作用往返校验与 7 问性能核查。
5. **作者-验证者分离与渐进信任拨盘（源自 `pstack` `Babysit`/`Shipping` + `noodle` `manual/supervised/auto`）**：写代码者永不自审合并；按客户项目成熟度调节信任挡位，每段皆可停线。
6. **子代理规则强注入与默认新建（源自 `poteto-mode/SKILL.md`）**：所有按需技能显式 opt-in，派生子代理强制首行注入核心规范路径，重试默认新建干净子代理防上下文腐烂。
7. **编排自愈「先查状态再查代码」（源自 `noodle/oops`）**：任务异常时先核查闭环状态目录、环境、配置与残留锁，再动业务代码。

---

## 五、本轮新增核验信源索引

### 5.1 本轮直接拉取核验的 GitHub Raw 源码
- **pstack 60 技能全量元数据、`agents/`、`playbooks/` 与 10 篇指南**：[`https://github.com/cursor/plugins/tree/main/pstack`](https://github.com/cursor/plugins/tree/main/pstack)（含 `skills/poteto-mode/SKILL.md`、`docs/guide/01-setup.md`–`10-recipes-and-pitfalls.md`、`agents/comment-sicko.md`、`agents/poteto-agent.md`、`skills/{reflect,recall,architect,arena,automate-me,show-me-your-work,create-verification-skill,maintain-verification-skill,create-formal-verification-skill,benchmark-checklist,blast-radius,statechart,swarm,reframe,how,why,figure-it-out}/SKILL.md`）
- **`poteto/how`（1,186★）**：[`https://github.com/poteto/how`](https://github.com/poteto/how)（全部 5 个核心提示词与评分标准文件）
- **`poteto/verification-skill-example`（319★）**：[`https://github.com/poteto/verification-skill-example`](https://github.com/poteto/verification-skill-example)（`.cursor/skills/verify-atlas/SKILL.md` 与 `references/features/` 34 功能地图）
- **`poteto/noodle`（1,001★）**：[`https://github.com/poteto/noodle`](https://github.com/poteto/noodle)（`docs/{introduction,concepts/scheduling,concepts/modes,concepts/events,concepts/brain,cookbook/self-learning,cookbook/multi-stage-pipeline}.md` 与 `.agents/skills/{noodle,execute,quality,oops}/SKILL.md`、`.agents/hooks/block-sleep.sh`）
- **`poteto/brainmaxxing`（531★）**：[`https://github.com/poteto/brainmaxxing`](https://github.com/poteto/brainmaxxing)（`README.md`、`.claude/hooks/{auto-index-brain,inject-brain}.sh`、`.agents/skills/{brain,reflect,ruminate,meditate}/SKILL.md`）

### 5.2 本轮新增交叉印证的 X 原帖与访谈（经 `poteto.fyi` 2026-12-06 快照核验）
- **2026-11-14** *Quick fixes considered harmful*（♥ 5.4K）：[`x.com/poteto/status/2121646643124809848`](https://x.com/poteto/status/2121646643124809848)
- **2026-11-14** *Don't ask whether to do it, come back with a demo*（♥ 9.9K）：[`x.com/poteto/status/2121417335055831368`](https://x.com/poteto/status/2121417335055831368)
- **2026-12-01** *Convert routines to event based ones*（♥ 3.6K）：[`x.com/poteto/status/2127826975704088770`](https://x.com/poteto/status/2127826975704088770)
- **2026-11-08** *Distilling an implementation into a prompt*（`tibo.dog` 音频引擎）：[`x.com/poteto/status/2119313623155888626`](https://x.com/poteto/status/2119313623155888626)
- **2026-10-26** *yminsky's codebase advice for agents*（♥ 2.7K）：[`x.com/poteto/status/2114626630429913383`](https://x.com/poteto/status/2114626630429913383)
- **2026-10-14** *Make the agent name the principles it used*（♥ 3.4K）：[`x.com/poteto/status/2110496830429839869`](https://x.com/poteto/status/2110496830429839869)
- **2026-10-13** *Writing is thinking, so never let agents write for you*（♥ 8.4K）：[`x.com/poteto/status/2109885001584292091`](https://x.com/poteto/status/2109885001584292091)
- **2026-10-12** *Verification is the entrypoint into the agentic loop*（♥ 2.9K）：[`x.com/poteto/status/2109436202554372476`](https://x.com/poteto/status/2109436202554372476)
- **2026-10-08** *Why volume matters*（♥ 4.0K）：[`x.com/poteto/status/2108290818746528017`](https://x.com/poteto/status/2108290818746528017)
- **2026-10-06** *Two Team Bots for release and QA*（`sandcastle` + `poteto`，♥ 2.9K）：[`x.com/poteto/status/2107527180263829827`](https://x.com/poteto/status/2107527180263829827)
- **2026-09-08** *Two core principles: attack the premise, test behavior not implementation*（`pstack 0.15.0`，♥ 1.5K）：[`x.com/poteto/status/2097380152703615396`](https://x.com/poteto/status/2097380152703615396)
- **2026-08-20** *Every team needs a gardener*（♥ 869）：[`x.com/poteto/status/2090546476464451907`](https://x.com/poteto/status/2090546476464451907)
- **2026-09-27** Peter Yang 深度访谈 *We Built Grok Bot. Here Are Our 14 Best Bots*：[`youtube.com/watch?v=xZ5TEaleUdg`](https://www.youtube.com/watch?v=xZ5TEaleUdg)
