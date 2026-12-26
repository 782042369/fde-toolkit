# Poteto 一手方法论 × 社区提炼 → FDE 六大核心战场精确映射手册

> **文档定位**：本手册承接 [FDE 能力蓝图](00-fde-role-blueprint.md)，将 Lauren Tan（`@poteto`）的一手工程体系（见 [`01-raw-sources/poteto-primary-sources.md`](../01-raw-sources/poteto-primary-sources.md)）与开源社区 25+ 仓库的二次演进与踩坑复盘（见 [`01-raw-sources/community-distillations.md`](../01-raw-sources/community-distillations.md)），精确翻译为 FDE 客户现场可执行的「**何时用、何时禁用、怎么防翻车**」作战决策矩阵。

---

## 一、核心思想同构：为什么 Poteto 体系与 FDE 现场天然咬合

Lauren Tan 在 SpaceX SI / Grok Bot 核心团队证明了一个反直觉事实：**团队单月合入 11,000 个生产 PR（个人 2,500–4,000+/月），回滚率却稳定在 ~0.5%**。支撑这一数字的不是“更长的提示词”或“全自动软件工厂”，而是：
- **<20% 是新功能 PR，>80% 是打磨、修 Bug、性能优化与持续删减（unshipping）**；
- **约 70% 的 Token 花在验证而非写代码**；
- **把每一次重复纠偏下沉到架构、类型、Lint、自动化测试与运行时验证 CLI**，让“最短编译路径”天然就是架构正确的路径。

FDE（前线部署工程师）面临的结构性矛盾与这一场景完全同构，甚至更严苛：
1. **多仓高熵**：不是守着一个干净自研仓，而是同时切入 2–3 个充满历史债与脏数据的客户现场仓；
2. **需求极度模糊，容错率却为零**：客户口头只有一句愿景，但一旦连上真实生产数据，写错一条财务/审批/工单记录就是 P0 事故；
3. **周期按周算**：没有 6 个月慢慢搭内部框架的奢侈时间，必须用 72 小时验证业务真伪，再在 4–8 周内加固交付并全身而退。

因此，FDE **不能照搬**大厂内部的全部重基建（例如为每个 6 周客户项目从零手写一个 Dune 框架或给所有模块写 Lean 证明），而必须按 **“轻量起步 → 错两次就固化 → 高危处上硬门禁”** 的原则做精准裁剪与映射。

---

## 二、Poteto 一手支柱 × FDE 现场作战转译总表

### 2.1 六大核心理论支柱在 FDE 现场的「用 / 禁 / 防」

| Poteto 一手支柱 | 核心机制 | FDE 现场何时用（When to Use） | FDE 现场何时禁用（When to Forbid） | 客户现场防翻车手段 |
| :--- | :--- | :--- | :--- | :--- |
| **1. `deepcoding` vs `Agony Pyramid™`** | 先用隔离 Subagent 探测高信噪比上下文并前置进对齐规格，避免主上下文被仓库历史垃圾污染后陷入返工痛苦金字塔 | 刚进陌生客户旧仓、跨模块改动、需求含糊且涉及多张历史表/老接口前 | 10 行以内局部拼写/文案修正（没必要重型前置调研） | 禁止让主会话直接全仓乱 `grep` 吸进一堆废弃代码；用独立只读探索子代理或先做 30 分钟风险测绘，把结论压进 [`client-context-switch-card.md`](../05-templates/client-context-switch-card.md) |
| **2. 信任倒金字塔（5 层）** | 投入按 **L1 架构/API → L2 静态分析/类型/Lint → L3 运行时/形式化验证 → L4 极简散文 → L5 人工评审** 从上到下收窄 | 从客户项目 Day 2 起贯穿全周期；凡是同一类 AI 失误出现**第 2 次**，立刻往 L1–L3 下沉 | 把 L4 散文当成第一道防线，或每天花 3 小时肉眼逐行审 50 个 AI PR | 强制执行 **Rule Placement Matrix（L1–L7）**（见第四节）；用 [`fde-prose-to-lint`](../03-skills/fde-prose-to-lint/SKILL.md) 把散文编译为 [`ast-grep-rules.yml`](../05-templates/guardrails/ast-grep-rules.yml) 与 [`dependency-cruiser.cjs`](../05-templates/guardrails/dependency-cruiser.cjs) |
| **3. `Loops You Can Trust`（早餐工厂）** | 识别限速步骤（验证）、在最便宜阶段抓缺陷、**每段皆可停线（Stop the Line）**、**造杠杆（Build the Lever）** | 搭建客户仓本地/CI 一键验真闭环；大批量清洗客户旧表/迁移接口（先手做 1 个再写 Codemod + Checker） | 尚未验证业务真伪的 72h PoC 阶段就花一周造复杂自动化流水线 | 优先落单命令 [`verify-loop.sh`](../05-templates/guardrails/verify-loop.sh)；在 Triage/Repro/Fix 三段明确设停线条件，允许 Agent 报告“无法复现/假设失效”直接停手，而非硬凑修复 |
| **4. 用代码做计划（Planning Through Code）** | 不靠 20 页抽象架构 Markdown 扯皮，并行造 2–3 个可运行小原型挂在切换器后，拿真实截图/Trace/指标拍板 | 客户说不清交互或抽取方案（如 RAG 检索策略、前端审核流、数据清洗口径）时 | 涉及不可逆生产库 Migration、权限模型或合规架构（这类必须先锁契约再写代码） | 严禁对抽象 Markdown 计划做对抗式 Review（模型会幻觉出永远不会发生的理论风险）；用 [`fde-boundary-architect`](../03-skills/fde-boundary-architect/SKILL.md) 锁死外边界后在绿区并行做原型对比 |
| **5. 内外双循环 & 三步信任阶梯（Trust Ladder）** | 外循环 AI 同事盯工单/群聊，内循环 Coding Agent 跑隔离验证；授权按 **① 只读 → ② 单任务端到端 → ③ 持续盯 Outcome** 递进 | 客户上线后运营期、高频重复工单分诊、夜间回归巡检 | **切忌一进客户现场就给 Agent 写库/自动合入 PR 权限**（内循环未干净前上工厂 = 批量造屎） | 客户项目强制停在 `merge-ready` 由人类点击合入（继承 `pstack-claude` 安全闸门）；写外部系统必须经 HITL 审批 + 一键降级 Kill Switch |
| **6. 盲法消融评估（Blinded Ablation）** | 7 条盲法防泄漏铁律 + A/B/C × 3 隔离复现 + 预注册剪枝线 + Transcript 真实打开审计 + 异构双遍换序裁判 | 决定保留/删除客户仓 `AGENTS.md`/Skills；对比两套核心 Prompt/检索/重构方案优劣；客户上线前硬核验收 | 日常小 Bug 修复或客观指标一键可分胜负的纯确定性重构（直接跑基准测试即可） | 严格使用 [`ablation-eval-template.md`](../05-templates/guardrails/ablation-eval-template.md) 与 [`fde-adversarial-verify`](../03-skills/fde-adversarial-verify/SKILL.md)，杜绝提示词泄露元词与同源模型自吹自擂 |

### 2.2 12 个高杠杆词汇 + 核心可点名原则（FDE 现场速查）

Lauren Tan 的爆款论断是 **“Vocabulary is capability — you can only ask for what you can imagine.”** 在客户现场，精准吐出一个专业术语或点名一条原则，能把 300 字含糊解释压缩成 2 个词，直接把模型拉入专家分布。

#### A. 12 个原版高杠杆词汇的 FDE 落地场景

| 分类 | 原版词汇 | 在 FDE 客户交付中的真实用法 |
| :--- | :--- | :--- |
| **交互手感与前端体验** | `perceived latency`（感知延迟）<br>`optimistic UI`（乐观更新）<br>`progressive disclosure`（渐进披露）<br>`information scent`（信息气味） | 给客户做 AI 审单/周报工作台时：LLM 推理慢无法压到 100ms，就用流式骨架屏 + 乐观状态降 `perceived latency`；复杂调试参数用 `progressive disclosure` 折叠，不把技术字段糊在业务人员脸上 |
| **微交互与响应反馈** | `coyote time`（土狼时间）<br>`hitstop`（顿帧）<br>`impact frame`（冲击帧） | 借自游戏工程的交互宽容与反馈概念：对客户高频误触操作（如批审撤销、下拉菜单移出容错）给操作宽限窗口，对关键提交给瞬时视觉确认，消除“点了到底生效没”的焦虑 |
| **容错与高可用边界** | `graceful degradation`（优雅降级） | **FDE 生产必考词**：大模型 API 超时、限流或返回非法 JSON 时，系统必须平滑退回规则引擎、缓存结果或人工工单队列，绝不白屏或卡死业务流 |
| **并发与正确性不变量** | `liveness`（活性）<br>`deadlock freedom`（无死锁）<br>`linearizability`（线性一致性） | 多 Agent 协同、异步队列消费、客户 ERP 回调与库存/财务状态机设计时，直接用这三个词要求模型做状态机检查与反例排查 |
| **防假绿测试照妖镜** | `vacuously true`（空真） | 审查 AI 写的测试和 Eval 时直接拷问：“Check whether any of these assertions are **vacuously true**（如空数组 `every()`、被 Mock 绕过的分支、永绿前置条件）。” |

#### B. 从 `pstack` 24 条原则中精选 FDE 最高频「可点名原则」

> **使用铁律**（源自 `pstack/docs/guide/08-principles.md`）：纠偏时不要写长篇大论，直接点名原则，并强制要求 Agent **说明该原则具体改变了哪一项技术决策**——只复读原则名不对应改动即视为假执行。

| 原则原名（直接点名用） | 对应 FDE 战场 | 点名话术示例 |
| :--- | :--- | :--- |
| `principle-subtract-before-you-add` | 战场 2、3、5 | “加新兼容逻辑前，先用 `subtract before you add` 检查能删掉哪块旧胶水。” |
| `principle-redesign-from-first-principles` | 战场 2、3 | “别在脏 PoC 上叠第 4 个 `if`，按 `redesign from first principles` 给出根治方案。” |
| `principle-migrate-callers-then-delete-legacy-apis` | 战场 2、3 | “改完新 ACL 接口立刻迁移全部调用方并删旧壳，不留兼容层给后续 Agent 抄。” |
| `principle-build-the-lever` | 战场 3、4 | “有 40 个客户报表解析器要迁移：先手做 1 个验证配方，再 `build the lever` 写 Codemod + Checker。” |
| `principle-encode-lessons-in-structure` | 战场 2、4 | “这类字段漏校验已经出第 2 次了，用 `encode lessons in structure` 编译成 Schema/Lint 门禁并删掉文档提醒。” |
| `principle-type-system-discipline` & `principle-boundary-discipline` | 战场 2、4 | “在 ACL 出口用判别联合 + Zod/Pydantic 让非法状态不可表示，内部模块严禁出现 `any` 或二次解析。” |
| `principle-test-behavior-not-implementation` | 战场 4 | “删掉那些 Mock 了 5 个内部函数的脆单测，按 `test behavior not implementation` 测真实契约输入输出。” |
| `principle-prove-it-works` & `principle-explain-the-number` | 战场 3、4、6 | “`apply prove it works`：给我真实命令输出/Trace，不看 build log；任何宣称提速必须 `explain the number` 过基准清单。” |
| `principle-guard-the-context-window` & `principle-minimize-reader-load` | 战场 5、6 | “大仓探测派独立只读子代理保护主窗口；`AGENTS.md` 严控在 120 行内，删掉所有可由代码推断的废话。” |

---

## 三、精确映射：Poteto × 社区资产 → FDE 六大核心战场

下表把 **FDE 6 大核心战场** 作为主轴，完整对齐 `@poteto` 一手机制、社区精选项目、适用禁区、防翻车底线与本工作区可直接调用的资产文件。

### 战场 1：客户模糊需求穿透与目标对齐（Discovery & Reverse Interview）

- **映射的 Poteto 一手机制**：
  - 「把目标而非工序交给 AI」（*Automate Anything with Grok Bot*）
  - 反向采访（Reverse Interview）+ 一次一问挖暗默知识（Prompt 3 & 6）
  - 第一高频词 `restate in your own words`（`/in-your-own-words`，藏住自己猜想防带偏）
  - `/sharpen` 四问挖深（顶级专家会做什么、最原始材料是什么、用什么方法工具、除你我之外的外部证据是什么）
  - `/reframe` 补齐专业词汇后再重写需求
- **映射的社区提炼**：
  - `Jasper1277/poteto-matt-entry-router`：**Matt Pocock 前置人类对齐（`/grill-with-docs` + `GLOSSARY.md` + `ADR`）× Poteto 后段执行**的分工思想
  - `Chee-0806/potato-skills`：`potato-reframe` / `potato-restate` / `potato-blindspots` / `potato-interview`
  - `mrtransition/poteto-method`：「最短可用版五句」的前两句（复述 + 采访）
- **何时用**：首次对接客户新需求；收到嘈杂微信/钉钉/Slack 群聊或 10 页含糊标书；任何感觉“好像听懂了但验收标准没定”的任务开工前。
- **何时禁用**：已有明确复现脚本、明确报错堆栈的线上紧急小 Bug 修复（此时直接进复现验证，不要原地采访 20 分钟）。
- **防翻车护栏**：
  - **禁止顺着客户旧工序写自动化**：把“帮我把 Excel A 拷到 Excel B 再发邮件”反问穿透为“最终决策者需要什么状态通知”。
  - **五问门禁未过不写业务代码**：误判代价、真实人工基线、真实脱敏脏样本、写操作半径、Kill Switch 缺一不可。
- **本工作区执行入口**：
  - Skill：[`03-skills/fde-reverse-interview/SKILL.md`](../03-skills/fde-reverse-interview/SKILL.md)
  - Prompts：[`04-prompts/01-poteto-verbatim-prompts.md`](../04-prompts/01-poteto-verbatim-prompts.md)（反向采访 & `/sharpen`）、[`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ① & ②）

---

### 战场 2：系统架构定界与防腐蚀设计（Architecture Boundaries & Anti-Slop Design）

- **映射的 Poteto 一手机制**：
  - 信任倒金字塔 **L1（Codebase Architecture & API Design）**
  - Dune 经验：**消灭需要分寸感的 API**（如业务层禁用 `useEffect`）、**目录即上下文**（物理隔离 `main` vs `renderer`）、**路径即约束**（`.hot.ts`）
  - **Planning Through Code**（并行小原型拍板，不对抽象计划做对抗评审）
  - `/architect`、`/how`（架构拆解与 Gotchas）、`blast-radius`（改动前先核查存量断言影响面）
- **映射的社区提炼**：
  - `epistex-dev/poteto-kit`：`.dependency-cruiser.cjs` 架构边界硬门禁 + `architecture-contract.md`
  - `michael-denyer/pstack-claude`：`blast-radius` 前置触发补丁（简报对存量代码做断言时，先查爆炸半径再设计）
- **何时用**：新客户项目建仓第 1–2 天；接手客户旧仓准备接入新 AI 能力前；发现客户老系统字段丑陋、接口高频变动时。
- **何时禁用**：不可把客户 6 周项目过度设计成“大而全通用平台”——严守红/黄/绿三区隔离，只锁死**红区核心不变量**与**黄区 ACL 契约**，绿区探索代码保持轻薄可抛弃。
- **防翻车护栏**：
  - **物理目录 + 静态依赖禁令**：绝不只在画图软件里画分层，Day 2 就把红/黄/绿依赖边界写进 [`dependency-cruiser.cjs`](../05-templates/guardrails/dependency-cruiser.cjs) 或 Python `import-linter`。
  - **概率与确定性硬切分**：LLM 推理绝不与鉴权、RBAC、资金/库存状态迁移写在同一函数内。
- **本工作区执行入口**：
  - Skill：[`03-skills/fde-boundary-architect/SKILL.md`](../03-skills/fde-boundary-architect/SKILL.md)
  - Prompts：[`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ③）
  - 模板：[`05-templates/guardrails/dependency-cruiser.cjs`](../05-templates/guardrails/dependency-cruiser.cjs)

---

### 战场 3：极限速度原型与 10x 重构（Rapid Prototyping & Delusional Refactoring）

- **映射的 Poteto 一手机制**：
  - **Delusional Prompting**（`make this 100x faster` / `delete half the codebase without breaking anything` / `turn every bug we've ever fixed into a property test` / `find all implicit invariants`）
  - **`empirical(ly)` 实证作弊码** + `/benchmark-checklist`（防虚假提速数字）
  - `Build the Lever`（大重构先手做 1 个样本再写 AST Codemod + Checker）
  - `Migrate Callers Then Delete Legacy APIs`（迁移即删旧，不留兼容尸体）
- **映射的社区提炼**：
  - `DannyMac180/skills/be-delusional`：单轴放大禁加需求（No scope bloat）+ 铁板不变量 + 可证伪数字 + Honest Floor + **改写完立即停机确认**
  - `Chee-0806/potato-skills/potato-delusional`：反妥协四规则（禁给 A/B/C 选项、禁自动降档、禁提前谈退路、仅锁 2–3 条硬底线、无基线先测基线）
  - `kevin25/be-delusional`：**Step 0 真实栈探测**（读真实 `package.json`/`pyproject.toml`/DB 配置，禁止臆测技术栈）+ `[plan|execute|full]` 模式隔离
- **何时用**：
  - 72h 垂直切片跑通后，准备从脏 PoC 迈向生产级模块时；
  - 同一段客户适配逻辑出现 ≥3 处 `if (client_case)` 特判、延迟超 SLA 2 倍、或 Token 成本超预算 3 倍时；
  - 需要系统性清理 PoC 时期遗留的重复胶水或历史 Bug 回归网时。
- **何时禁用（社区 1 号高危翻车禁区）**：
  - ❌ **脆弱遗留系统的紧急线上热修 / 安全补丁**；
  - ❌ **没有自动化契约测试或基准测量脚本兜底的混沌大仓**（极易引发“架构过度重写 + Token 账单破产”）；
  - ❌ **业务真伪尚未被客户验证的前 72 小时**（此时应先冲垂直切片，而非追求 100x 性能）。
- **防翻车护栏（四道闸门缺一不可）**：
  1. Step 0 探测真实技术栈并跑出客观基线数据；
  2. 只锁 2–3 条绝对不变量（对外契约、核心测试零回归、安全红线）；
  3. 输出改写后的 10x/100x Prompt 后**强制停机等人类确认**再动手；
  4. 必须在独立隔离分支执行，任何性能提升须过 `/benchmark-checklist`，不达标一键 `git reset`。
- **本工作区执行入口**：
  - Skill：[`03-skills/fde-delusional-refactor/SKILL.md`](../03-skills/fde-delusional-refactor/SKILL.md)
  - Prompts：[`04-prompts/01-poteto-verbatim-prompts.md`](../04-prompts/01-poteto-verbatim-prompts.md)（妄想式 4 联 & `empirical`）、[`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ④ & ⑤）

---

### 战场 4：高信任自动化护栏建设（Trust Pyramid：类型/Lint/契约测试/运行时验证/CI 门禁）

- **映射的 Poteto 一手机制**：
  - 信任倒金字塔 **L2（Static Analysis / Types / Linters）+ L3（Runtime & Formal Verification）**
  - `/correct`（修环境不骂单个 Agent；老存量采用 ratchet 只禁新增；例外须带原因、过期日与人类批准）
  - **带根因替代写法的 Lint 报错文案**（绝不允许 `eslint-disable` / `@ts-ignore` 成为逃逸舱）
  - `/create-verification-skill`（确定性驱动 CLI + 用户视角 Feature Map）与每日 `/maintain-verification-skill`
  - 形式化方法分层：`/statechart` 核对意图 → TLA+/PBT 验关键状态机 → Lean 仅用于最核心算法
- **映射的社区提炼**：
  - `JakeSwinford/jstack/make-it-impossible`：从 `git log` 反向挖掘重复 `fix|revert|hotfix` 错题 → 按「架构→类型→Lint→集成/形式化测试」单项发 PR 彻底消灭
  - `ast-grep/agent-skill`：多语言（TS/Python/Go/Rust）AST 级 YAML 规则，取代脆弱正则
  - `epistex-dev/poteto-kit`：`guardrail-fixtures/` **违规代码造红夹具** + `review-comment-to-rule.md`
  - `michael-denyer/pstack-claude`（#567 补丁）：门禁首次上线必须完成一次**人工植入故障变红测试**，杜绝“永绿假门禁”
- **何时用**：客户项目进入第 2 周后，每当同一类错误/评审吐槽出现**第 2 次**；以及每周固定错题清零仪式。
- **何时禁用**：绝不把 4 周客户小项目搞成重型形式化证明实验室（不要给普通 CRUD 写 Lean/TLA+）；绝不在尚未验证规则能真正“造红”前删掉原有文档或人工检查。
- **防翻车护栏**：
  - **造红验证铁律**：每条新 Lint / `ast-grep` / 边界规则必须配最小违规样本，亲眼看到命令报红并指向正确替代写法，修复变绿后才算生效。
  - **60 秒一键闭环**：把类型、Lint、AST 规则、契约测试收拢进单条命令 [`verify-loop.sh`](../05-templates/guardrails/verify-loop.sh)，让 Agent 写完自跑自修。
- **本工作区执行入口**：
  - Skill：[`03-skills/fde-prose-to-lint/SKILL.md`](../03-skills/fde-prose-to-lint/SKILL.md)
  - Prompts：[`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ⑥）
  - 模板：[`05-templates/guardrails/verify-loop.sh`](../05-templates/guardrails/verify-loop.sh)、[`ast-grep-rules.yml`](../05-templates/guardrails/ast-grep-rules.yml)、[`dependency-cruiser.cjs`](../05-templates/guardrails/dependency-cruiser.cjs)

---

### 战场 5：多项目切换与上下文卫生管理（Context Hygiene across Customer Repos）

- **映射的 Poteto 一手机制**：
  - **非结构化文本是负债** + **Start with nothing（从零开始长规则）**
  - `/no-prose` 四步审计（逐条三分类：复述代码直删 / 可机械化先落门禁再删文 / 不可约判断进盲测）
  - `/no-comments` + `comment-sicko`（禁用 99% 代码注释，消除 Agent 用注释替 hack 辩护的逃逸舱）
  - `disable-model-invocation: true`（`pstack` 60 个技能中 59 个显式按需触发，严防全局上下文溢出）
  - `/bro` 高并行执行摘要追赶（多项目/多线并行时只读决策摘要）
- **映射的社区提炼**：
  - `DannyMac180/skills/earn-your-tokens`：跨宿主独立扫描 `AGENTS.md`/`CLAUDE.md`/`GEMINI.md`/`.cursorrules`/`.claude/**` + `Done when:` 阶段门禁
  - `Chee-0806/potato-skills/potato-no-prose`：防模型偷懒（不许把能写自定义 Lint 的项推成“只剩判断”）+ 四列全量清淤表 + **改动前停机等人工确认**
  - `michael-denyer/pstack-claude`（`comment-sicko` 关键防误删补丁）：凡声明外部依赖、平台、厂商或协议约束的注释/规则，必须查实引证；无法证实冗余的**一律标 `HOLD` 保留**
- **何时用**：每周五固定清淤；客户架构发生大重构后；接手堆满几百行历史规则的客户旧仓时；跨客户仓库切换的每一天开头与结尾。
- **何时禁用（社区 2 号高危翻车禁区）**：
  - ❌ **绝不可在未审阅强制代码前，凭“纸上计划”删掉客户运维、安全、合规、隐私或第三方平台防坑条款**；
  - ❌ **严禁跨客户复用同一个 AI 会话**（防止客户 A 的表结构、脱敏口径或密钥路径污染客户 B）。
- **防翻车护栏**：
  - **三删一留 + `HOLD` 白名单**：删冗余事实、删已转 Lint 的旧散文、删已死方案尸体；对客户特有业务口径、平台怪癖与安全红线显式标 `HOLD`。
  - **极薄 `AGENTS.md` 硬上限**：严格控制在 **120 行以内**，只放三区路由、一键验证入口、硬红线与文档指针；多仓切换全靠 [`client-context-switch-card.md`](../05-templates/client-context-switch-card.md)。
- **本工作区执行入口**：
  - Skill：[`03-skills/fde-context-hygiene/SKILL.md`](../03-skills/fde-context-hygiene/SKILL.md)
  - 模板：[`05-templates/AGENTS.md.template`](../05-templates/AGENTS.md.template)、[`05-templates/client-context-switch-card.md`](../05-templates/client-context-switch-card.md)

---

### 战场 6：客户现场交付、可观测验收与能力沉淀（Production Handover & Productization）

- **映射的 Poteto 一手机制**：
  - **盲法消融评估（`eval.md` 7 条铁律）** + **验证产物降维评审**（录屏、Trace、性能图、状态图胜过千字自夸）
  - **对 `/interrogate` 对抗式 Review 的清醒修正**：放弃抽象代码口水战，把审查 Token 转向**实证运行 + 形式化/属性验证**；若做对抗审查，只留真跑出复现命令的实锤
  - **内部 PMF 门禁与分级放权**：维护型小修可自动化，核心用户流必须先 Shadow/Dogfooding 达标再放量
  - `samwise`（周期性代码园丁）与持续 `unshipping`（删除无用代码与功能）
- **映射的社区提炼**：
  - `chhoumann/t3-pstack` & `mrtransition/poteto-method`：「搞崩」审查——主线程逐条重跑复现命令，无实锤的猜测全删
  - `Chee-0806/potato-skills/bench/run.py`：客观运行结果硬打分 + 触发准确率 CI 门禁
  - `DannyMac180/skills/harness-audit`：上线前对 Loop / Context / Tools / Guardrails / Evals 五大 Harness 维度做总检
- **何时用**：两套核心方案难分伯仲时；原型转生产的灰度/Shadow Mode 验收期；撤离客户前做交接审计与三次法则（Rule of Three）底座抽离。
- **何时禁用**：绝不用同一个模型既写代码又当裁判自己给自己打满分；绝不把未经过 7 天真实流量/Shadow Mode 验证的写库 Agent 直接全量放开给客户业务方。
- **防翻车护栏**：
  - **异构实证验收**：执行与审查分离，隐藏探针测试对编码 Agent 不可见，防止模型偷看答案或 Mock 掉真实外部依赖。
  - **交接零保姆红线**：Runbook 必须由真实部署脚本/配置反推且不含明文密钥，客户运维按手册能独立完成重启、看 Trace 与触发 Kill Switch。
- **本工作区执行入口**：
  - Skill：[`03-skills/fde-adversarial-verify/SKILL.md`](../03-skills/fde-adversarial-verify/SKILL.md)
  - Prompts：[`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ⑦ & ⑧）
  - 模板：[`05-templates/guardrails/ablation-eval-template.md`](../05-templates/guardrails/ablation-eval-template.md)、[`05-templates/guardrails/fde-stage-gates-checklist.md`](../05-templates/guardrails/fde-stage-gates-checklist.md)

---

## 四、跨战队通用决策武器库（社区精华沉淀）

### 4.1 L1–L7 规则落点决策矩阵（每次想往 `AGENTS.md` 写规则前先查此表）

> 综合 `@poteto` 2026-12-07 七层确定性清单与社区 `no-prose` / `poteto-kit` 实战：越靠上越确定、越省 Token、越不依赖模型“自觉”。

| 层级 | 确定性手段 | 适合承接的 FDE 客户规则 | 原 Prose 处理动作 |
| :---: | :--- | :--- | :--- |
| **L1** | **代码库形态与目录架构** | 红/黄/绿目录物理隔离、ACL 唯一出口、封装高安全原语、删旧 API | 架构成型后**直接删文** |
| **L2** | **静态分析（Type / Lint / AST-grep / 依赖图）** | 禁跨层 import、禁 `any`、禁裸 `catch`、禁日志打印 PII、禁无超时请求、禁 99% 冗余注释（**报错文案必须自带正确替代写法**） | 造红验证通过后**彻底删文** |
| **L3** | **自动化测试（单测 / 契约 / 属性 / 回归）** | 历史 Bug 防复发、ACL 脏字段解析边界、幂等性与状态流转、黄金集抽取准确率 | 造红验证通过后**彻底删文** |
| **L4** | **形式化方法（Statechart / TLA+ / Lean）** | 仅用于客户核心资金、库存、多端并发状态机（避免过度工程） | 状态图存档，删冗余文字解释 |
| **L5** | **运行时检查与可观测护栏** | Zod/Pydantic 入口强校验、Token/步数熔断、RBAC 权限继承、写操作 HITL 审批、Kill Switch | **实测拦截生效后**才可删旧口头警告 |
| **L6** | **反馈闭环与 CI 门禁** | `verify-loop.sh` 单命令自闭环、隐藏探针 Eval、PR 体积/首包预算门禁、Shadow Mode 看板 | 门禁跑通后**只留一条命令入口** |
| **L7** | **极薄 Prose / 按需 Skill（最弱层）** | 客户特有业务口径（如财务冲红定义）、干系人沟通禁忌、第三方无文档平台怪癖（标 `HOLD`） | **仅保留不可约判断**，且重要规则须过盲法消融 |

### 4.2 Poteto `pstack` × Matt Pocock 17 类任务入口路由（FDE 裁剪版）

借鉴 [`Jasper1277/poteto-matt-entry-router`](https://github.com/Jasper1277/poteto-matt-entry-router) 的核心智慧：**前段模糊用对齐工具，后段明确用执行验证工具；执行中途一旦前置假设推翻，立即在检查点停手并重新路由，发现新问题只开新 Ticket 绝不顺手夹带。**

| 阶段大类 | 任务性质（17 类高频情境） | 优先入口（本套 FDE Skills / 对应上游 `pstack` 原语） | 必须交付的真实 Artifact 出口门槛 |
| :--- | :--- | :--- | :--- |
| **一、模糊需求与定界** | 1. 客户愿景模糊 / 群聊噪音多<br>2. 专业术语缺失、说不清需求<br>3. 要把旧人工流程自动化<br>4. 陌生客户旧仓首次考古 | `fde-reverse-interview`（对应 `/in-your-own-words` + `/reframe` + `/sharpen`）<br>考古走 `fde-repo-archaeology`（承接 `poteto/how`）+ 场景 ② Prompt | 1 页纸目标契约 + 老仓地图 `.fde/02-repo-map.md` + 脏数据画像 + 切换卡 |
| **二、架构与方案拍板** | 5. 新建/改造模块划边界与 ACL<br>6. 改动存量核心模块怕连环爆<br>7. 多套架构/检索方案难取舍<br>8. 需要向客户演示原型定方向 | `fde-boundary-architect`（对应 `/architect` + `blast-radius` + `/arena`） | 红/黄/绿边界契约 + `dependency-cruiser` 规则 + 可运行对比原型 |
| **三、高速构建与重构** | 9. 72h 单场景端到端垂直切片<br>10. 性能/延迟/Token 10x 跃迁<br>11. 脏 PoC 砍半精简重构<br>12. 批量迁移几十个老适配器/表 | 切片走场景 ④ Prompt；跃迁与砍半走 `fde-delusional-refactor`（对应 `be-delusional` + `build-the-lever`） | 真实数据运行录屏/输出；重构前后的基线对比 Diff + 全绿测试 |
| **四、护栏与卫生治理** | 13. 同类 Bug/评审吐槽出现第 2 次<br>14. `AGENTS.md`/规则越积越厚<br>15. 历史 `git log` 反复修同一处 | `fde-feedback-flywheel` → `fde-prose-to-lint` + `fde-context-hygiene`（对应 `/correct` + `/no-prose` + `/no-comments` + `make-it-impossible`） | 造红夹具 + `test-guardrails.sh` 通过的 Lint/AST/CI 规则 + 瘦身 Diff + `HOLD` 核查表 |
| **五、验真与生产交付** | 16. 怀疑测试假绿 / 方案 A vs B 盲评<br>17. 上线前总检、Shadow Mode 与底座反哺 | `fde-adversarial-verify`（对应 `/interrogate` 实锤版 + `eval.md` + `/benchmark-checklist`）+ 场景 ⑦⑧ Prompt | 复现实锤报告 + 盲法记分卡 + 生产门禁 Checklist + Runbook |

> **一句话总调度入口**：不知道该选哪一个时，直接触发 [`03-skills/fde-pstack-router/SKILL.md`](../03-skills/fde-pstack-router/SKILL.md)，由路由器按上述 17 类情境自动分发。

### 4.3 社区 6 大真实翻车点与 FDE 专属防线总表

| # | 社区高频翻车模式 | 在 FDE 客户现场的毁灭后果 | 本体系强制防线 |
| :---: | :--- | :--- | :--- |
| **1** | **妄想重构破产（Architecture Destruction & Token Bankruptcy）** | 对无测试兜底的客户旧仓下达 100x 重写，烧光预算且把隐蔽业务特判全改丢 | `fde-delusional-refactor` 强制 **Step 0 栈探测 + 先测基线 + 2–3 条硬不变量 + 改写后停机确认 + 隔离分支**；热修/安全补丁严禁使用 |
| **2** | **清淤误删平台/安全契约（Context Loss）** | 跑完 `/no-prose` 和 `/no-comments`，把客户内网网关怪癖、合规脱敏红线一并删光，次日线上翻车 | 强制执行 **造红验证再删文** + `comment-sicko` **`HOLD` 保护补丁**（外部平台/合规约束查不实一律保留，绝不“存疑即删”） |
| **3** | **跨宿主原语漂移（Harness Drift）** | 把 Cursor 专用技能直接丢进 Claude Code / Codex / Antigravity，子代理悄悄降级偷懒跳过检查门禁 | 全部 9 个 `fde-*` Skills 采用纯标准 `SKILL.md` + 通用 CLI，内置 `.fde/` 缺失优雅降级与 `If X Fails` 失败分支，规避 `/verify`、`/plan` 等宿主保留斜杠词 |
| **4** | **假绿安全感（False Proof Bars / `vacuously true`）** | AI Mock 掉报错的客户接口或写了空断言，给你看一片绿灯，上线第一天真实数据直接炸穿 | 门禁首次上线必须**人工植入故障变红**；验收探针集对编码 Agent 隐藏；用 `fde-adversarial-verify` 逐条命令复现实锤 |
| **5** | **高通量 PR Reviewer Hell** | 未建好 L1–L6 门禁就同时开 8 个 Agent 并行写功能，FDE 沦为通宵审陌生 AI 屎山的肉眼苦力 | 严格践行 **Start with nothing + 先深后广（Depth-First）**：单条验证闭环没跑绿前严禁并行扩张；人工只审验证产物与红区边界 |
| **6** | **模型能力断层（Over-Engineered Skills on Weak Models）** | 客户内网只允许调用弱/小参数私有模型，硬塞 60 个嵌套技能导致注意力崩溃，效果不如裸跑 | 弱模型或受限内网环境**只启用极薄 `AGENTS.md` + 1 个原子 Prompt**（如 `poteto-method` 最短五句），完整多步 Skill 编排仅配前沿强推理模型 |
