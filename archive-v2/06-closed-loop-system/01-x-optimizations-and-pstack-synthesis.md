# X 推文演化 × `pstack` 60 技能 × 社区源码级闭环优化综合吸收清单

> **文档定位**：本手册系统综合两份第二轮源码级深挖档案——[`01-raw-sources/poteto-deep-dive-pstack-and-x.md`](../01-raw-sources/poteto-deep-dive-pstack-and-x.md) 与 [`01-raw-sources/community-x-and-deep-optimizations.md`](../01-raw-sources/community-x-and-deep-optimizations.md)，回答一个核心架构问题：**我们从 `@poteto` 官方 60 技能、4 大实验源码仓、X 推文自我修正轨迹与 5 大社区头部仓库中，究竟吸收了哪些硬核机制、刻意裁剪了哪些重基建，以及每一条机制精确落在本 FDE 闭环系统的哪个文件中。**

---

## 一、官方 `cursor/plugins/pstack` 60 技能（8 组）→ FDE 9-Skill 闭环映射全景

官方 `pstack` 面向 SpaceX SI / Grok Bot 这类长期演进的单一超大内部产品仓，而 FDE 面临的是**4–8 周快周期、多客户异构仓、高安全写库红线**。因此我们采用「**全盘吸收底层闭环机理 + 精准收束为 9 个高内聚 FDE 闭环 Skills**」的架构策略，严格遵守 Matt Palmer 提出的单环境 Skill 上限纪律与 59/60 按需触发原则。

### 1.1 `pstack` 8 组（60 技能）映射与裁剪矩阵

| `pstack` 原生分组（数量） | 代表技能 / 机制 | 映射至本 FDE 9-Skill 闭环精确落点 | 面向 FDE 场景的吸收与刻意裁剪说明 |
| :--- | :--- | :--- | :--- |
| **A. 总控入口与预算（3）** | `poteto-mode`、`setup-pstack`、`poteto-help` | [`03-skills/fde-pstack-router/SKILL.md`](../03-skills/fde-pstack-router/SKILL.md)<br>[`06-closed-loop-system/00-closed-loop-architecture.md`](00-closed-loop-architecture.md) | **吸收**：读取 `.fde/state.md` 判定 Gear 1/2/3 与阶段；按模型预算分级；显式按需调用防上下文污染。<br>**裁剪**：去除 Cursor 专属 Custom Mode 绑定，改用纯标准 `SKILL.md`。 |
| **B. 意图对齐与词汇放大（6）** | `in-your-own-words`、`reframe`、`sharpen`、`bro`、`ketchup`、`ketchup-video` | [`03-skills/fde-reverse-interview/SKILL.md`](../03-skills/fde-reverse-interview/SKILL.md)<br>[`04-prompts/01-poteto-verbatim-prompts.md`](../04-prompts/01-poteto-verbatim-prompts.md) | **吸收**：把 `restate` + `reframe` + `sharpen` + `Attack the Premise` 焊死在 Day-1 需求穿透与五问门禁前。<br>**裁剪**：`ketchup-video` 视客户汇报需求按需扩展，不作为默认必装技能。 |
| **C. 代码库考古与记忆（5）** | `how`、`why`、`teach`、`recall`、`blast-radius` | [`03-skills/fde-repo-archaeology/SKILL.md`](../03-skills/fde-repo-archaeology/SKILL.md)<br>[`03-skills/fde-boundary-architect/SKILL.md`](../03-skills/fde-boundary-architect/SKILL.md) | **吸收**：独立出 `fde-repo-archaeology` 承接 `how`+`why`+脏数据画像；`blast-radius` 前置到架构定界前；`recall` 落入 `.fde/state.md` 与切换卡。 |
| **D. 架构设计、演武与扇出（4）** | `architect`、`arena`、`swarm`、`figure-it-out` | [`03-skills/fde-boundary-architect/SKILL.md`](../03-skills/fde-boundary-architect/SKILL.md)<br>[`03-skills/fde-delusional-refactor/SKILL.md`](../03-skills/fde-delusional-refactor/SKILL.md) | **吸收**：`architect` 双方案比选 + Planning Through Code + 实现单元关闭前同步架构偏差；长程任务接入 `figure-it-out` 科学假设循环。<br>**裁剪**：不盲目鼓励低信任仓并发 `/swarm`，坚持「先深后广」。 |
| **E. 编码实施与除草（5）** | `tdd`、`typescript-best-practices`、`no-comments`、`unslop`、`technical-writing` | [`03-skills/fde-context-hygiene/SKILL.md`](../03-skills/fde-context-hygiene/SKILL.md)<br>[`05-templates/guardrails/ast-grep-rules.yml`](../05-templates/guardrails/ast-grep-rules.yml) | **吸收**：`tdd` 仅在低成本真实路径先写红测（禁脆 Mock）；`no-comments` 引入 5 条白名单 + `HOLD` 防误删；类型纪律下沉进静态门禁。 |
| **F. 实证、形式化与审计（8）** | `create/maintain-verification-skill`、`create/maintain-formal-verification-skill`、`statechart`、`benchmark-checklist`、`interrogate`、`show-me-your-work` | [`03-skills/fde-adversarial-verify/SKILL.md`](../03-skills/fde-adversarial-verify/SKILL.md)<br>[`05-templates/guardrails/verify-loop.sh`](../05-templates/guardrails/verify-loop.sh)<br>[`05-templates/closed-loop-kit/eval-runner.py`](../05-templates/closed-loop-kit/eval-runner.py) | **吸收**：`benchmark-checklist` 7 问核查、实锤版 `interrogate`（无命令复现全删）、TSV 决策日志 + 跨厂商晨审、`verify-loop.sh` 单命令自闭环。<br>**裁剪**：TLA+/Lean 仅保留给客户核心资金/并发状态机，禁止给普通 CRUD 过度形式化。 |
| **G. 自我进化与环境治理（5）** | `correct`、`no-prose`、`reflect`、`automate-me`、`make-bot-ui` | [`03-skills/fde-prose-to-lint/SKILL.md`](../03-skills/fde-prose-to-lint/SKILL.md)<br>[`03-skills/fde-feedback-flywheel/SKILL.md`](../03-skills/fde-feedback-flywheel/SKILL.md)<br>[`03-skills/fde-context-hygiene/SKILL.md`](../03-skills/fde-context-hygiene/SKILL.md) | **吸收**：`correct` + `no-prose` + `reflect` 升级为 **Loop 2 自免疫闭环**，新增 `fde-feedback-flywheel` 驱动「失败 → 造红夹具 → 硬门禁 → 删旧文 → 跨项目反哺」。 |
| **H. 24 条工程原则（24）** | `principle-*`（Core 10 / Arch 6 / Verify 5 / Delegation 2 / Meta 1） | [`04-prompts/01-poteto-verbatim-prompts.md`](../04-prompts/01-poteto-verbatim-prompts.md)<br>[`02-fde-playbook/01-poteto-to-fde-mapping.md`](../02-fde-playbook/01-poteto-to-fde-mapping.md) | **吸收**：完整保留 24 条原则速查卡与**原则归因审计锁**（Agent 必须说出该原则具体改变了哪一项技术决策，光报原则名判假执行）。 |

### 1.2 `pstack` 5 大隐藏自转底层机制在本系统的落点

| `pstack` 底层闭环机制 | 解决的真实痛点 | 在本 FDE 闭环系统中的精确落点 |
| :--- | :--- | :--- |
| **1. 子代理首行强注入规范（`worker.md` Kickoff）** | 按需技能（`disable-model-invocation: true`）不会自动穿透到派生子代理，导致子代理漂移失控 | [`03-skills/fde-pstack-router/SKILL.md`](../03-skills/fde-pstack-router/SKILL.md)（要求派生子代理首行先读 `AGENTS.md` 与 `.fde/state.md`） |
| **2. 默认新建干净子代理（Fresh Subagents by Default）** | 在同一污染上下文里反复修 Bug，越修越糊涂、陷入局部死循环 | [`06-closed-loop-system/00-closed-loop-architecture.md`](00-closed-loop-architecture.md)（Loop 1 3 轮熔断器：连续 3 次失败必须停手、写错题账本并起全新会话） |
| **3. 权力分立（`Babysit` 止步 `merge-ready` × 作者与裁判分离）** | 写代码的 Agent 自审自合并导致漏放严重缺陷，甚至把断裂主干拉进生产 | [`03-skills/fde-adversarial-verify/SKILL.md`](../03-skills/fde-adversarial-verify/SKILL.md)（强制异构验真 + 终点停在 `merge-ready` 由人类合入） |
| **4. 过夜闭环 4 准入 + 谓词终点 + 1 改 1 验 1 TSV** | 长程自主运行按“干几小时”收尾，导致模型卡死后偷偷放宽验收线假装完成 | [`03-skills/fde-delusional-refactor/SKILL.md`](../03-skills/fde-delusional-refactor/SKILL.md) & [`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ⑩） |
| **5. 严禁功能任务中途顺手改 Skill** | 技能变更混入功能 PR，既无法独立评审又无法做盲法消融 | [`03-skills/fde-feedback-flywheel/SKILL.md`](../03-skills/fde-feedback-flywheel/SKILL.md) & [`03-skills/fde-context-hygiene/SKILL.md`](../03-skills/fde-context-hygiene/SKILL.md) |

---

## 二、四大 `poteto/*` 核心源码仓精确工程吸收清单

| 深挖来源 | 解决的真实痛点 / 失效模式 | 在本 FDE 闭环系统中的精确落点文件 |
| :--- | :--- | :--- |
| **`poteto/how`**（1,186★）：Simple 1-pass vs Complex 2–4 并行只读 Explorer → Explainer 对账复核 → 6 维 Critique | 接手客户老仓时主会话直接乱 `grep`，把上万行历史债吸进主窗口导致严重上下文腐烂与按文件名猜架构的幻觉 | [`03-skills/fde-repo-archaeology/SKILL.md`](../03-skills/fde-repo-archaeology/SKILL.md)（复刻复杂度分流、只读探索、`Files Read` & `Open Questions` 诚实声明，落盘 `.fde/02-repo-map.md`） |
| **`poteto/verification-skill-example`**（319★）：`test -f .git` 隔离防错连 + `doctor` 构建新鲜度门禁 + `wait-settle` 取代 `sleep` + 反自欺 Proof Bar（禁 `eval` 绕过 UI、校验 reload 持久化） | 对着过期构建包录假视频、用 `sleep 5` 写出脆弱慢测、用内部 `eval` 绕过真实业务路径蒙混验收 | [`03-skills/fde-boundary-architect/SKILL.md`](../03-skills/fde-boundary-architect/SKILL.md)（`doctor` 新鲜度检查）<br>[`03-skills/fde-adversarial-verify/SKILL.md`](../03-skills/fde-adversarial-verify/SKILL.md)（反自欺 Proof Bar 与真实副作用往返核验） |
| **`poteto/noodle`**（1,001★）：`.noodle/mise.json` 透明态势总线 + **Trust as a Dial**（`manual/supervised/auto`）+ `/oops`「先查状态再查代码」排障法 | 任务状态散落在聊天记录里无法交接；一刀切全自动风险过高；报错时盲改业务代码忽略环境/锁文件/配置根因 | [`06-closed-loop-system/00-closed-loop-architecture.md`](00-closed-loop-architecture.md)（`.fde/state.md` 工件总线 + Gear 1/2/3）<br>[`03-skills/fde-pstack-router/SKILL.md`](../03-skills/fde-pstack-router/SKILL.md)（`Trust as a Dial`）<br>[`03-skills/fde-feedback-flywheel/SKILL.md`](../03-skills/fde-feedback-flywheel/SKILL.md) & [`04-prompts/01-poteto-verbatim-prompts.md`](../04-prompts/01-poteto-verbatim-prompts.md)（`/oops` 排障协议） |
| **`poteto/brainmaxxing`**（531★）：零 LLM 确定性索引 + 单篇 ≤50 行与 Durability Test + 三频次学习环（`/reflect` → `/ruminate` → `/meditate`，`<3` 项早退门禁 + ≥2 证据提炼原则 + 结构化优先分流） | 长期记忆与项目笔记越攒越脏、LLM 自动生成摘要不断漂移、偶发一次性琐事污染未来所有会话 | [`03-skills/fde-context-hygiene/SKILL.md`](../03-skills/fde-context-hygiene/SKILL.md)（Durability Test、≤50 行切片、极薄 `AGENTS.md ≤120 行`）<br>[`03-skills/fde-feedback-flywheel/SKILL.md`](../03-skills/fde-feedback-flywheel/SKILL.md)（三频次反思与 `<3` 项早退/≥2 证据门槛） |

---

## 三、社区五大头部仓库源码级补丁精确工程吸收清单

| 深挖来源（全部 Raw 源码核实） | 解决的真实痛点 / 失效模式 | 在本 FDE 闭环系统中的精确落点文件 |
| :--- | :--- | :--- |
| **`michael-denyer/pstack-claude`**（5,693★，`tools/forks.json` Top 18 补丁）：<br>① `comment-sicko` 外部契约 `HOLD` 补丁<br>② 六周复盘 `#567`/`#568`（门禁首次须植入故障变红 + 第 2 次违规自动升格构建门禁）<br>③ `autopilot-full` 停 `merge-ready` + 单 PR 最多 2 次 fix-forward<br>④ 验收绑定 `head SHA + base SHA + patch-id`<br>⑤ `worktree-cleanup` 禁以空 `git diff` 判安全<br>⑥ `session-pickup` 路由前重验继承断言<br>⑦ `benchmark-checklist` 核查转述倍率 | 删注释误杀客户第三方 SDK/合规保命契约；门禁绑错路径永绿；无限 fix-forward 烧穿配额；变基后复用过期绿灯；误删 untracked 客户样本；盲信昨日过期假设与子代理虚报“提速 10x” | ① [`03-skills/fde-context-hygiene/SKILL.md`](../03-skills/fde-context-hygiene/SKILL.md)<br>② [`03-skills/fde-prose-to-lint/SKILL.md`](../03-skills/fde-prose-to-lint/SKILL.md) & [`03-skills/fde-feedback-flywheel/SKILL.md`](../03-skills/fde-feedback-flywheel/SKILL.md)<br>③④ [`03-skills/fde-adversarial-verify/SKILL.md`](../03-skills/fde-adversarial-verify/SKILL.md) & [`05-templates/guardrails/verify-loop.sh`](../05-templates/guardrails/verify-loop.sh)（`--update-state` 写入 `commit_sha` + `patch_id`）<br>⑥ [`03-skills/fde-pstack-router/SKILL.md`](../03-skills/fde-pstack-router/SKILL.md)<br>⑦ [`03-skills/fde-delusional-refactor/SKILL.md`](../03-skills/fde-delusional-refactor/SKILL.md) |
| **`epistex-dev/poteto-kit`**（8★）：<br>① `guardrail-fixtures/` 成对造红夹具 + `guardrails.test.ts` 精确 `ruleId` 断言<br>② ESLint `noInlineConfig: true` 封死行内豁免<br>③ **`verify/selftest.ts`（`INJECT_BUG=1` 故障注入反空转自检）**<br>④ `judge-prompt.md` 强证据契约（`>3` 必附 ≤300 字原文直引、`<10` 必附定位 `failure_reason`） | 门禁配置错误导致永绿空转；Agent 偷写 `// eslint-disable` 绕过检查；评审模型打人情分不看真实 Transcript | ①②③ [`05-templates/closed-loop-kit/test-guardrails.sh`](../05-templates/closed-loop-kit/test-guardrails.sh)（含 `--inject-bug`）& [`guardrail-fixtures/`](../05-templates/closed-loop-kit/guardrail-fixtures/) & [`03-skills/fde-prose-to-lint/SKILL.md`](../03-skills/fde-prose-to-lint/SKILL.md)<br>④ [`05-templates/closed-loop-kit/eval-runner.py`](../05-templates/closed-loop-kit/eval-runner.py)（`score-ablation` 硬校验）& [`03-skills/fde-adversarial-verify/SKILL.md`](../03-skills/fde-adversarial-verify/SKILL.md) |
| **`Chee-0806/potato-skills`**（44★）：<br>① 零依赖 Python `bench/run.py`（客观实测维度 + 反退化封顶）<br>② `RESULTS.md` 揭露的社区头号短板：Skill 缺失「如果 X 失败 → Y」失败回退分支<br>③ `scripts/negative_test.py` 自毁负向测试 | 缺少零依赖回归评测工具；Skill 只写理想正向路径导致实战一报错就卡死或瞎改 | ① [`05-templates/closed-loop-kit/eval-runner.py`](../05-templates/closed-loop-kit/eval-runner.py)（纯标准库 `run` + 基线防回归）<br>② **全部 9 个 `03-skills/fde-*/SKILL.md`**（全部强制内嵌显式 `if X fails → Y` 失败分支与 Loop 1 三轮熔断器） |
| **`DannyMac180/skills`**（1,165★）：<br>① `harness-audit` 7 步跨代审计（**放宽任何护栏前必须先将该护栏拦过的失败写进 Eval 集** + Class 1–4 分类 + 防 Prompt 注入只读红线）<br>② `earn-your-tokens` 9 组 Worktree 隔离盲法消融 | 主力模型升级后盲目删光旧护栏导致 Agent 钻空子；或永远不删过时脚手架白交 Token 税 | ① [`03-skills/fde-feedback-flywheel/SKILL.md`](../03-skills/fde-feedback-flywheel/SKILL.md)、[`03-skills/fde-prose-to-lint/SKILL.md`](../03-skills/fde-prose-to-lint/SKILL.md) & [`04-prompts/01-poteto-verbatim-prompts.md`](../04-prompts/01-poteto-verbatim-prompts.md)<br>② [`05-templates/guardrails/ablation-eval-template.md`](../05-templates/guardrails/ablation-eval-template.md) & [`eval-runner.py`](../05-templates/closed-loop-kit/eval-runner.py) |
| **`Jasper1277/poteto-matt-entry-router`**（14★）：<br>双层权责隔离（编排层可调纪律层，反向严禁）+ 17 类任务决策树 + 4 路重新路由检查点 + Artifact 出口门槛 | 多技能互调死循环、假设已破产仍按错剧本干到底、在当前 PR 里顺手夹带无关新 Bug | [`03-skills/fde-pstack-router/SKILL.md`](../03-skills/fde-pstack-router/SKILL.md) & [`02-fde-playbook/01-poteto-to-fde-mapping.md`](../02-fde-playbook/01-poteto-to-fde-mapping.md) |

---

## 四、X（Twitter）中英文推文与自我修正深度优化吸收清单

| 深挖来源（X 原帖 / 社区优化共识） | 解决的真实痛点 / 失效模式 | 在本 FDE 闭环系统中的精确落点文件 |
| :--- | :--- | :--- |
| **`@poteto` 2026-11-03 自我修正**（[`status/2117437607940681849`](https://x.com/poteto/status/2117437607940681849) ♥ 11.2K）：减少抽象对抗式 Review，将 Token 投向**实证运行 + 形式化/属性验证** | 多模型在抽象代码评审里打 YAGNI 口水战、白烧 Token 却抓不到真实运行时故障 | [`03-skills/fde-adversarial-verify/SKILL.md`](../03-skills/fde-adversarial-verify/SKILL.md)（无真实复现命令与报错输出的发现一律丢弃，主预算转向 `verify-loop.sh` + `eval-runner.py`） |
| **`@poteto` 2026-11-14**（[`status/2121646643124809848`](https://x.com/poteto/status/2121646643124809848) ♥ 5.4K *Quick fixes considered harmful*）+ **`Attack the Premise`**（[`status/2097380152703615396`](https://x.com/poteto/status/2097380152703615396)） | 习惯性要求 `quick fix / minimal change` 导致创可贴补丁被后续 Agent 病毒式复制；同一前提连挂两次还在堆第 3 个补丁 | [`03-skills/fde-reverse-interview/SKILL.md`](../03-skills/fde-reverse-interview/SKILL.md)（前置 `Attack the Premise`）<br>[`03-skills/fde-delusional-refactor/SKILL.md`](../03-skills/fde-delusional-refactor/SKILL.md) & [`06-closed-loop-system/00-closed-loop-architecture.md`](00-closed-loop-architecture.md)（3 轮失败熔断） |
| **`@poteto` 2026-11-01 `tibo.dog` 路径编码约束**（[`status/2117043478140276847`](https://x.com/poteto/status/2117043478140276847) ♥ 4K）+ **7 道反自欺验证锁** | 性能/架构红线写在文档里总被遗忘；假性能数字、假测试、假原则执行糊弄过关 | [`03-skills/fde-boundary-architect/SKILL.md`](../03-skills/fde-boundary-architect/SKILL.md)（红/黄/绿物理路径编码 + `.hot.ts` 范式）<br>[`05-templates/guardrails/ast-grep-rules.yml`](../05-templates/guardrails/ast-grep-rules.yml) & [`dependency-cruiser.cjs`](../05-templates/guardrails/dependency-cruiser.cjs) |
| **`@poteto` 2026-10-31 / 12-01 多 Bot 成本护栏**（[`2116576229319233596`](https://x.com/poteto/status/2116576229319233596) + [`2127826975704088770`](https://x.com/poteto/status/2127826975704088770)）：事件驱动取代高频轮询、重复步骤写成确定性脚本、Coordinator `"never do work on your own"` | 高频轮询烧光配额；反复让 LLM 推理做确定性校验；协调会话被细节撑爆 | [`05-templates/closed-loop-kit/`](../05-templates/closed-loop-kit/)（全部初始化、造红自证、Eval 记分均由零 LLM 确定性脚本执行）<br>[`02-fde-playbook/02-daily-and-project-sop.md`](../02-fde-playbook/02-daily-and-project-sop.md) |
| **`@poteto` 2026-10-13 / 12-03 禁注释与删文档精准边界**（`comment-sicko` 5 条白名单 + `no-prose` 2.3 安全阀 + `samwise` 园丁除草） | 机械一刀切清淤误删外部平台怪癖与未落代码的安全底线；清完一次不定期维护又反弹成屎山 | [`03-skills/fde-context-hygiene/SKILL.md`](../03-skills/fde-context-hygiene/SKILL.md)（5 条白名单 + `HOLD` 保护表 + 每周五固定园丁除草仪式） |
| **X 中文社区（`@dotey`/`@op7418`/`@vista8`）× 英文社区（`open-pstack` / `t3-pstack`）**：专业术语杠杆（12 词）、90%+ 上下文瘦身、**`Cost-per-Completed-Task` + 异构多模型角色分级**、Monorepo 堆叠 PR & 白名单 `childEnv` | 写几百字白话不如 2 个专家词精准；廉价模型修 8 轮比强模型一次过更贵；同源模型自审盲区；企业环境安全扫描拦截环境变量透传 | [`04-prompts/01-poteto-verbatim-prompts.md`](../04-prompts/01-poteto-verbatim-prompts.md)（12 词速查 + 双语改写）<br>[`02-fde-playbook/01-poteto-to-fde-mapping.md`](../02-fde-playbook/01-poteto-to-fde-mapping.md)（异构分工与弱模型降级）<br>[`05-templates/guardrails/verify-loop.sh`](../05-templates/guardrails/verify-loop.sh)（敏感凭据与裸豁免检查） |

---

## 五、社区 5 大系统断点 → 本 FDE 闭环系统闭合总对账

| 社区暴露的系统断点（源自 `#26`） | 过去为什么会断 | 本系统如何用可执行构件彻底闭合 |
| :--- | :--- | :--- |
| **断点 1：验证与护栏割裂** | 查出 Bug 修完即结束，两周后换个 Agent 原样复发 | **Loop 2 自免疫环**：`fde-adversarial-verify` / 人工第 2 次纠偏 → 登记 `.fde/05-incidents-and-lessons.md` → `fde-feedback-flywheel` 生成 `bad/`+`good/` 夹具 → `fde-prose-to-lint` 编译硬门禁 → 追加 `.fde/evals/golden-cases.json` |
| **断点 2：门禁与验证“永绿空壳化”** | 只测好代码、不证坏代码必红，且允许行内注释豁免 | `test-guardrails.sh` 双断言（全 `bad/` 必红 + 全 `good/` 必绿）+ `--inject-bug` 反空转自检 + `verify-loop.sh` 拦截裸 `eslint-disable`/`@ts-ignore` 豁免 |
| **断点 3：Skill 缺失败分支 & 跨代退化** | 只写正向步骤，一出错就瞎改；模型升级后旧护栏成负资产 | 全部 9 个 `fde-*` Skills 内置 `if X fails → Y` 回环分支与 3 轮熔断器；`eval-runner.py` 自动化回归与盲法消融；放宽护栏前强制先扩 Eval |
| **断点 4：跨会话失忆 & 盲信旧假设** | 上下文压缩或换会话后丢失边界、基线与架构偏离 | 仓库内统一 **`.fde/` 工件总线**（`state.md` + `01–05*.md`）；`verify-loop.sh --update-state` 绑定 `commit_sha` + `patch_id`；`fde-pstack-router` 接手必重验继承断言 |
| **断点 5：多客户仓污染 & 无法反哺底座** | 客户 A 的规则/样本串台进客户 B；每接新客户重造轮子 | `.fde/local/` 强制 `.gitignore`（由 `fde-init.sh` 幂等注入），隔离切换卡与原始样本；结案触发 `fde-feedback-flywheel` **三次法则（Rule of Three）** 脱敏反哺主工具箱，直接强化下一客户 `fde-init.sh` 底座 |

---

> **下一步实操**：阅读 [`02-closed-loop-walkthrough.md`](02-closed-loop-walkthrough.md)，通过一个完整的企业财务/合同对账 FDE 客户项目，逐条命令看清三层闭环如何从 Minute 0 一路运转到生产交接与底座反哺。
