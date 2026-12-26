# 社区提炼与二次演进全景报告：围绕「土豆姐」Lauren Tan（@poteto）AI 工程工作流

> **调研范围**：GitHub 开源仓库（API + Raw `SKILL.md` / `README.md` / `forks.json` 直连核实）、X/Twitter、中英文技术博客、YouTube、Reddit/HN 社区讨论。  
> **核实日期**：2026-12-17  
> **来源严格性说明**：本报告中所有 GitHub 仓库、Star 数、文件结构、Raw `SKILL.md` 核心逻辑均于 2026-12-17 通过 GitHub REST API 与 `raw.githubusercontent.com` 实测核验（标注 `✅ API/Raw 核实`）；社区文章、视频与论坛观点通过多源 Web Search 交叉核实（标注 `🔍 搜索交叉核实`）；未编造任何不存在的仓库、命令或 URL。

---

## 目录

1. [社区开源生态全景图谱（已核实仓库与 Star 分布）](#1-社区开源生态全景图谱已核实仓库与-star-分布)
2. [核心衍生 Skill 深度拆解（附核实结构与核心提示词逻辑）](#2-核心衍生-skill-深度拆解附核实结构与核心提示词逻辑)
   - 2.1 `/be-delusional` 家族：妄想式 10x–100x 提示词改写与审计技能
   - 2.2 Context Hygiene & Prose-to-Lint：`/no-prose`、`earn-your-tokens`、`make-it-impossible` 与结构化编译工具链
   - 2.3 盲法消融评估（Blinded Ablation）与 Benchmark 套件
   - 2.4 中文社区本土化提炼：`potato-skills`、`poteto-method` 与 `poteto-kit`
3. [跨宿主移植架构演进：社区如何把 Cursor `pstack` 改造为全平台工程底座](#3-跨宿主移植架构演进社区如何把-cursor-pstack-改造为全平台工程底座)
4. [社区实战拆解、适用边界与 6 大典型翻车复盘](#4-社区实战拆解适用边界与-6-大典型翻车复盘)
5. [横向融合与升级版工作流范式](#5-横向融合与升级版工作流范式)
6. [面向二阶段可执行资产转化的高价值构件清单](#6-面向二阶段可执行资产转化的高价值构件清单)

---

## 1. 社区开源生态全景图谱（已核实仓库与 Star 分布）

围绕 Lauren Tan（`@poteto`）开源的上游 **`cursor/plugins/pstack`**（内含 **60 个 Skill**、Playbooks 与 Principles）以及她在 X 上的爆款方法论（如 2026-11-28 推文 `your prompts should feel a little delusional`、2026-12-04 新增 `/no-prose`、2026-12-07 的 7 层确定性清单），GitHub 社区已演化出五大类真实开源生态（经 GitHub Search 核实，仅 `pstack poteto` 检索即有 **228** 个公开仓库，`poteto skill` 有 **133** 个仓库，`poteto-mode` 有 **99** 个仓库）：

### 1.1 上游官方基准仓库（对照组）

| 仓库 | Stars (2026-12-17) | 定位与核心组成 | 核实状态 |
| :--- | :---: | :--- | :--- |
| [`cursor/plugins` (`pstack/`)](https://github.com/cursor/plugins/tree/main/pstack) | 25,802 | 官方上游 `pstack` 插件目录，包含 **60 个 `SKILL.md`**（含 `poteto-mode`、`no-prose`、`no-comments`、`architect`、`arena`、`swarm`、`interrogate`、`blast-radius`、`benchmark-checklist`、`create-verification-skill`、`create-formal-verification-skill`、`reframe`、`sharpen`、`in-your-own-words`、`unslop` 及 24 条 `principle-*`）与 `playbooks/eval.md` 等 | ✅ API/Raw 核实 |
| [`poteto/how`](https://github.com/poteto/how) | 1,184 | Lauren Tan 独立开源的架构解释 Skill（`/how`），用于深入代码库输出资深工程师级架构拆解与 Gotchas | ✅ API 核实 |
| [`poteto/noodle`](https://github.com/poteto/noodle) | 999 | Lauren Tan 开源的基于 Skills 编排多 Agent 的轻量工具 | ✅ API 核实 |

### 1.2 社区五大类衍生开源项目矩阵

| 分类 | 仓库链接 | Stars | 适用宿主工具 | 核心二次创新 / 差异化价值 | 核实状态 |
| :--- | :--- | :---: | :--- | :--- | :--- |
| **跨宿主镜像 / 安装器** | [`backnotprop/pstack`](https://github.com/backnotprop/pstack) | **8,017** | Claude Code / Codex / Pi / Cursor / OpenCode / Antigravity | 纯 Agent Skills 标准独立镜像，`npx skills add backnotprop/pstack` 一键安装；维护者亦为 `bro` skill（`backnotprop/bro`）原作者 | ✅ API/Raw 核实 |
| **跨宿主静态转译 + 策略分叉** | [`michael-denyer/pstack-claude`](https://github.com/michael-denyer/pstack-claude) | **5,693** | Antigravity / Claude Code / Codex / Copilot / DeepSeek Harness / Gemini / Grok Build / Kimi Code / MiniMax Code / Muse / OMP / OpenCode / Pi / Prime Agent（14+ 宿主） | 安装前静态翻译 Cursor 原语（零运行时转译 token 损耗）、增加 `SessionStart` 钩子自动路由、并在 `tools/forks.json` 显式维护 **62 项生产级策略分叉**；支持 `npx open-pstack` / `brew` | ✅ API/Raw 核实 |
| **多厂商真实调度引擎** | [`ericlitman/open-pstack`](https://github.com/ericlitman/open-pstack) | **625** | Claude Code / Codex / Grok / T3 Code | 新增强类型 Model & Provider Registry，通过外部 CLI 真正调用多厂商模型（Claude/GPT/Grok），解决上游 Claude 版单厂商假评审问题 | ✅ API/Raw 核实 |
| **多模型攻防面板** | [`chhoumann/t3-pstack`](https://github.com/chhoumann/t3-pstack) | **407** | T3 Code（编排 Claude / GPT / Grok） | 支持多模型 Panel & Fan-out 互相拆台；`/interrogate` 仅保留经真实命令复现的缺陷 | ✅ API/Raw 核实 |
| **单平台深度原生移植** | [`ahmedbenaw/pstack`](https://github.com/ahmedbenaw/pstack) (166★) / [`Aqua-123/pstack-for-codex`](https://github.com/Aqua-123/pstack-for-codex) (139★) / [`PickleBoxer/pstack`](https://github.com/PickleBoxer/pstack) (57★) / [`TsuyoshiUshio/pstack-ghcp`](https://github.com/TsuyoshiUshio/pstack-ghcp) (39★) / [`Cloeille/pstack`](https://github.com/Cloeille/pstack) (33★) / [`iap/pstack-hermes`](https://github.com/iap/pstack-hermes) (31★) / [`klarkxy/gemini-pstack`](https://github.com/klarkxy/gemini-pstack) (27★) | 27–166 | Codex / Claude Code / Cowork / GHCP / Hermes / Gemini App / Pi / ZCode / OpenCode | 各自针对宿主原生工具链（如 Codex 45 显式技能、Gemini 云沙盒验证、Pi 粘性 Poteto Mode、跨订阅自动 failover `arjitj2/open-pstack`）做原生适配 | ✅ API 核实 |
| **妄想提示词 & 审计技能集** | [`DannyMac180/skills`](https://github.com/DannyMac180/skills) | **1,165** | Claude Code / Cursor / Codex 等通用 `SKILL.md` 宿主 | 社区标杆 `/be-delusional`、`/earn-your-tokens`（含 9 次隔离复现盲法消融协议）、`/harness-audit`（17KB Harness 全面审计）、`/slop-editor`、`/prompt-audit`、`/move-37` | ✅ API/Raw 核实 |
| **妄想提示词六维审计扩展** | [`kevin25/be-delusional`](https://github.com/kevin25/be-delusional) | 4 | Claude Code | `Be Delusional v3`：扩展为 6 大工程模块（性能/精简/历史回归/不变量/安全可靠/可扩展）+ `[plan|execute|full]` 三模式 + Step 0 自动探测真实应用与服务器栈 | ✅ API/Raw 核实 |
| **历史错题消灭流水线** | [`JakeSwinford/jstack`](https://github.com/JakeSwinford/jstack) | 0 | Claude Code + `pstack` | 包含 `be-delusional` + `make-it-impossible`（自动挖掘 `git log` 重复 fix/revert 历史，按「架构→类型→Lint→形式化模型/测试」逐一发 PR 消灭） | ✅ API/Raw 核实 |
| **AST 结构化 Lint 配套** | [`ast-grep/agent-skill`](https://github.com/ast-grep/agent-skill) | **918** | Claude Code / 通用 `skills.sh` 宿主 | 将自然语言编码规范编译为 AST 级 YAML 规则（取代脆弱正则），是落实 `no-prose` 规则编译的核心配套工具 | ✅ API/Raw 核实 |
| **形式化验证深化插件** | [`michael-denyer/agent-formal-verify`](https://github.com/michael-denyer/agent-formal-verify) | 74 | Claude Code 等 | 承接 `pstack` 的 `/create-formal-verification-skill`，提供 TLA+ 模型检测、Lean 证明与 Rust Kani 验证的显式工具配置 | ✅ API 核实 |
| **中文体系化技能 + 评测基准** | [`Chee-0806/potato-skills`](https://github.com/Chee-0806/potato-skills) | **44** | Claude Code / magpie / Cursor / 通用 `SKILL.md` | 将土豆姐方法论提炼为 **11 个中文 Skill** + 零依赖 Python 基准脚本 `bench/run.py`（带技能 vs 裸跑双组对照 + 9 维加权 Rubric + 触发测试门禁） | ✅ API/Raw 核实 |
| **跨派系入口路由器** | [`Jasper1277/poteto-matt-entry-router`](https://github.com/Jasper1277/poteto-matt-entry-router) | 14 | 通用 `SKILL.md` 宿主 | 融合 **土豆姐 `pstack` × Matt Pocock Skills**：17 类任务性质入口路由表 + 重新路由检查点 + 真实 Artifact 出口门槛 | ✅ API/Raw 核实 |
| **可运行护栏脚手架套件** | [`epistex-dev/poteto-kit`](https://github.com/epistex-dev/poteto-kit) | 8 | Claude Code / Cursor / Codex | 三位一体仓库（`docs/` + `templates/` + 可运行 `example/`），附带真实自定义 ESLint 规则、`dependency-cruiser` 架构边界、违规测试夹具与 Eval 模板 | ✅ API/Raw 核实 |
| **中文四阶段协作包 & 面板** | [`mrtransition/poteto-method`](https://github.com/mrtransition/poteto-method) / [`dsh-poteto-kit`](https://github.com/mrtransition/dsh-poteto-kit) / [`dsh-poteto-panel`](https://github.com/mrtransition/dsh-poteto-panel) | 0 | DeepSeek Harness (DSH) / 通用 Markdown 宿主 | 按「开口→派活→验收→沉淀」渐进加载 6 份 `references/`，含「最短可用版五句」与 P1–P15 中英对照提示词库 | ✅ API/Raw 核实 |
| **跨领域范式迁移** | [`mp3wizard/mstack`](https://github.com/mp3wizard/mstack) / [`sam-kemper/Potetofy-skill`](https://github.com/sam-kemper/Potetofy-skill) / [`emile-fortier/delusional-bench`](https://github.com/emile-fortier/delusional-bench) | 0 | Claude Code / 通用 Agent | `mstack` 将 pstack 迁移至 SDLC 设计（基于 GOV.UK / WCAG 2.2 / ISO 9241 / NN/g 证据驱动）；`Potetofy-skill` 审计 Bot Fleet；`delusional-bench` 极限问题实验基准 | ✅ API 核实 |

---

## 2. 核心衍生 Skill 深度拆解（附核实结构与核心提示词逻辑）

### 2.1 `/be-delusional` 家族：妄想式 10x–100x 提示词改写与审计技能

**共同源头**：Lauren Tan（`@poteto`）2026-11-28 推文（`https://x.com/poteto/status/2126754224843473374`）：
> *your prompts should feel a little delusional*  
> - *make this 100x faster*  
> - *delete half the codebase without breaking anything*  
> - *turn every bug we've ever fixed into a property test*  
> - *find all implicit invariants, formally prove them or find counterexamples*

社区围绕这 4 句话产出了一条非常清晰的演化链：**上游提案 → 标准改写器 → 激进中文强约束版 → 六维全栈审计版**：

1. **上游官方提案：[`cursor/plugins#1376`](https://github.com/cursor/plugins/issues/1376) (`pstack: add /be-delusional`, 状态: Open)** ✅ API 核实
   - 提议作为 typed-only skill 加入 `pstack`，在任何 Playbook 启动前拦截“过于温和的局部最优请求”。
   - 明确提出在改写提示词前必须公开点名四件事：**Tame ceiling（温和天花板）→ Order-of-magnitude lever（数量级杠杆）→ Hard invariant（硬不变量）→ Proof bar（证据门槛）**。

2. **社区标杆实现：[`DannyMac180/skills/be-delusional/SKILL.md`](https://github.com/DannyMac180/skills/blob/main/be-delusional/SKILL.md) (1,165★ 仓库)** ✅ Raw 核实
   - **触发条件**：`USE WHEN: /be-delusional, "be delusional", "10x/100x this", "push this harder"`；`NOT FOR: routine edits, scope bloat, or conservative patches`。
   - **前置动作**：如果在代码库中，先简短巡检相关文件、基准测试、git 历史或测试套件，确保升级目标建立在真实数字与表面之上。
   - **三条防走偏纪律（Delusional, not reckless）**：
     1. **沿同一轴放大，绝不加需求范围（No scope bloat）**：只放大速度、简洁度、覆盖率、可靠性、成本或严谨度，严禁顺手塞入无关功能。
     2. **极端目标必须配铁板不变量**：没有护栏的极端目标就是破坏（vandalism）；有了护栏才是逼出架构重构的迫力函数（forcing function）。
     3. **必须具体且可证伪**：禁用“world-class / dramatically improve”等空话，必须用数字（`10x`, `100x`, `50% deleted`, `0 remaining`）、全称量词（`every`, `all`）或形式化判据。
   - **四步诊断 + 四大放大模式**：
     - **10x–100x leap**（延迟/吞吐/内存/成本/构建时长/包体/Token）
     - **Radical subtraction**（删掉 50%+ 代码/配置/依赖/步骤且行为零损失）
     - **Total systematization**（横扫全部 git 历史 bug / 全端点 / 全配置开关固化为永久自动检查或属性测试）
     - **Exhaustive proof or counterexample**（提取隐式不变量做形式化验证、Fuzz 或产出具体反例）
   - **Honest Floor（诚实地板）**：规定如果撞到真实物理/算法/架构天花板，需要什么客观证据来证明真实极限，防止 Agent 伪造达标。
   - **停机边界**：在单个代码块输出可复制的改写提示词后**立即停止**，只用一句话询问是否执行，**绝不擅自开始改代码**。

3. **中文社区强硬改版：[`Chee-0806/potato-skills/skills/potato-delusional/SKILL.md`](https://github.com/Chee-0806/potato-skills/blob/main/skills/potato-delusional/SKILL.md) (44★)** ✅ Raw 核实
   - 针对模型容易“和稀泥”的通病，在 `DannyMac180` 基础上加了 **4 条反妥协硬规则**：
     - **禁止给 A/B/C 选项**：由 Agent 替用户选定**唯一一种**最狠的放大方式并写死，不许写“可选 / 可以考虑 / A 或 B”。
     - **禁止自动降档**：指标跃迁必须 **100 倍起**（不能自己降成 `10-100x` 或 `≥20x 也行`）；第一反应觉得不现实，只能把“不现实”放进取证清单，不许把目标改小。
     - **禁止提前谈退路**：提示词正文里**不许**预先写“达不到就改用地板 / 不行就降级”；只有实测 Profile、Benchmark 或形式化反例撞到真实上限时才允许停。
     - **硬约束限额**：只写 **2–3 条**绝对底线（现有功能、测试零回归、对外接口不变），禁止堆七八条约束把新架构提前掐死；没基线时必须先写测量脚本拿基线，否则不许动手。

4. **六维全栈审计版：[`kevin25/be-delusional/be-delusional/SKILL.md`](https://github.com/kevin25/be-delusional/blob/main/be-delusional/SKILL.md)** ✅ Raw 核实
   - 升级为 `[plan|execute|full]` 三模式命令（默认 `plan` 只读不改文件；`execute`/`full` 严禁生产部署、远端 push、破坏性迁移与外部付费压测）。
   - 加入 **Step 0 真实栈探测**：强制检查 `package.json` / `Cargo.toml` / `go.mod` / `pyproject.toml` / `composer.json` / DB 连接池 / 队列 / 服务器配置（内附 `SERVER-STACKS` 与 `ECOMMERCE-STACKS` 指南），禁止按行业臆测技术栈。
   - 融合 6 个工程审计模块：性能、精简、历史 Bug 回归、不变量验证、安全可靠性、可扩展性。

---

### 2.2 Context Hygiene & Prose-to-Lint：`/no-prose`、`earn-your-tokens`、`make-it-impossible` 与结构化编译工具链

围绕「把 `AGENTS.md` / `CLAUDE.md` / Cursor Rules 里的自然语言“屎山规则”转化为代码、类型、Lint、AST 规则与 CI 门禁」，社区形成了 5 个高度互补的实战资产：

#### (1) 上游官方基准：[`cursor/plugins/pstack/skills/no-prose/SKILL.md`](https://github.com/cursor/plugins/blob/main/pstack/skills/no-prose/SKILL.md) (v0.15.51 新增) ✅ Raw 核实
- **触发**：`disable-model-invocation: true`，由用户显式调用 `/no-prose`（默认扫描仓库根目录或指定路径）。
- **四步标准流水线**：
  1. **逐条盘点与三分类（Claim-level, not file-level）**：扫描 `AGENTS.md`、`CLAUDE.md`、`.cursor/rules/**`、`.cursor/skills/**` 及架构/规范文档，记录修改前后字节数；把**每一条主张**归类为：
     - `Restates code or types`（复述代码/类型/package scripts/现有 lint 已检查项）→ **直接删**
     - `Mechanically enforceable`（可机械检查项）→ **先落检查，再彻底删文**
     - `Irreducible judgment call`（不可约减的判断/未编码政策）→ **留作候选，进入盲测**
  2. **先强制再删文（配合 `principle-encode-lessons-in-structure`）**：
     - 把可机械化规则转为类型、Typed API、**报错信息里直接给出替代写法的 Lint 规则**，或自动化测试。
     - **造红验证铁律**：必须先验证新检查会在真实违规上失败（Red），再彻底删除原散文——**绝不在检查旁边保留一句重复的 Prose**。
     - **防误删红线（第 2.3 条）**：绝不可仅凭未审阅代码的纸上构想，就删除运维、运行时或安全/政策底线规则；必须等到真实强制代码上线并验证通过后才允许删。
     - **层级下沉**：`AGENTS.md` / `CLAUDE.md` 这类 always-on 根文件只留检查抓不到的极简短句；任务级判断下沉到按需加载的 Skill 或路径级规则。
  3. **对残留散文跑盲法消融（Step 3）**：引用 `poteto-mode/playbooks/eval.md`，三条件（A 全量 / B 仅领域 / C 最小根零技能）× 3 独立复现（共 9 次），预注册剪枝线。
  4. **按记分卡无情剪枝 + 失败再编码（Step 4）**：未过剪枝线的文档/Skill 一律删除，严禁找借口保留；消融中重复出现的失败模式继续转为测试/类型/Lint，禁止回流为文字。

#### (2) 独立多宿主版：[`DannyMac180/skills/earn-your-tokens/SKILL.md`](https://github.com/DannyMac180/skills/blob/main/earn-your-tokens/SKILL.md) ✅ Raw 核实
- 把上游 `/no-prose` 解耦为不依赖 `pstack` 的独立通用 Skill，额外强制要求在**专用分支或 Worktree** 执行以保障每一步消融可复现。
- 扫描范围扩展至 `GEMINI.md`、`.cursorrules`、`.claude/**`、所有 `SKILL.md` 与架构文档（跳过 `node_modules/.venv/dist/.git`），每个阶段均写明可验收的 **`Done when:`** 门禁条件，并附带独立的 [`references/ablation-protocol.md`](https://github.com/DannyMac180/skills/blob/main/earn-your-tokens/references/ablation-protocol.md)。

#### (3) 中文强规范 + 7 层确定性下沉版：[`Chee-0806/potato-skills/skills/potato-no-prose/SKILL.md`](https://github.com/Chee-0806/potato-skills/blob/main/skills/potato-no-prose/SKILL.md) ✅ Raw 核实
- 将 `no-prose` 与土豆姐 2026-12-07 提出的 **7 层确定性清单**绑定（越靠前越可靠）：
  1. **代码库形态**（类型、深模块、持续重构、codemod、删死代码）
  2. **静态分析**（类型检查、自定义 lint、导入边界、死代码检测）
  3. **自动化测试**（属性/差分/变异测试、快照、契约测试）
  4. **形式化方法**（TLA+、Lean/Coq、Z3）
  5. **运行时检查**（断言、确定性仿真、录制回放、可观测性、feature flag、灰度）
  6. **反馈闭环**（CI 门禁、隔离构建、沙盒、快测回路、evals）
  7. **Agent 判断**（rules、skills、提示词、人工审查——最弱一层）
- **工程防偷懒机制**：
  - 严禁模型以「没有现成插件」为借口把禁止 `any`、循环拼字符串、日志脱敏、统一错误码、锁文件检查等归为「只剩判断」——必须给出自定义 lint / AST 脚本 / pytest 断言 / pre-commit 配置片段 + **最小违规样例** + 运行命令。
  - 强制固定四列全量表格输出（禁止中途省略或写“其余略”），文末停机等待人工确认（`以上只是方案，尚未改动任何文件。是否按这个方案执行？`）。

#### (4) Git 历史错题自动编译流水线：[`JakeSwinford/jstack/skills/make-it-impossible/SKILL.md`](https://github.com/JakeSwinford/jstack/blob/main/skills/make-it-impossible/SKILL.md) ✅ Raw 核实
- 与 `no-prose` 方向互补：`no-prose` 清理已有文档，`make-it-impossible` 则主动从仓库 `git log` 中**反向挖掘重复犯错**：
  - 先检查浅克隆并 `git fetch --unshallow`，再用 `git log --no-merges -i -E --grep='fix|bug|revert|regress|hotfix|broke|again'` 与高频重复修复文件统计锁定根因。
  - 按「架构 → 类型 → 报错自带修法的 Lint → 真实 DB / E2E / 形式化模型」逐项消灭，将脆弱的“绑定实现的单元测试”替换为形式化模型 + 真实集成测试（**红线：绝不触碰安全测试或法律合规测试**）。
  - **交付粒度**：每步产出一个独立可验证 PR（预授权开 PR，但严禁自动合入或 force-push），且每个检查必须在真实历史 Bug 上复现过失败。

#### (5) 可落地的 Lint / AST-grep / 依赖边界真实代码样本
- **[`epistex-dev/poteto-kit`](https://github.com/epistex-dev/poteto-kit)** ✅ API/Raw 核实：提供了社区最直观的可运行“Prose 编译为代码门禁”范例库：
  - `example/eslint-rules/` 内含 4 条真实自定义 ESLint 规则：`no-comments.js`、`store-stays-private.js`、`type-services.js`、`writer-takes-data.js`
  - `example/.dependency-cruiser.cjs`：架构层依赖隔离硬门禁
  - `example/guardrail-fixtures/`：专门用于给规则“造红验证”的违规代码夹具
  - `templates/guardrails/`：`AGENTS.md.template`、`architecture-contract.md`、`enforcement-layers.md`、`review-comment-to-rule.md`（把 PR Review 意见系统性转化为规则的 SOP）
- **[`ast-grep/agent-skill`](https://github.com/ast-grep/agent-skill) (918★)** ✅ API/Raw 核实：社区在多语言仓库（TS/Python/Go/Rust）将 `AGENTS.md` 规则编译为结构化 AST 门禁的首选配套 Skill（`npx skills add ast-grep/agent-skill`），避免正则误伤注释或字符串，典型转换场景包括“禁止无错误处理的 async 函数”、“禁止特定裸系统调用（如 `Instant.now()`）”、“限制函数参数个数或特定 Hook 调用位置”。

---

### 2.3 盲法消融评估（Blinded Ablation）与 Benchmark 套件

社区围绕“不靠感觉、只靠盲法实验决定规则/Skill 去留”沉淀出三套可直接复用的协议与脚本：

| 套件 / 协议 | 出处 | 核心机制与防偏置设计 | 核实状态 |
| :--- | :--- | :--- | :--- |
| **`pstack` Eval Playbook** | [`cursor/plugins/.../playbooks/eval.md`](https://github.com/cursor/plugins/blob/main/pstack/skills/poteto-mode/playbooks/eval.md) | **7 条盲法铁律**：① 候选路径/文件/提示词严禁出现 `eval/test/judge/rubric/score/compare/benchmark/candidate/arena` 等元词；② 提示词必须像真实用户请求；③ 禁止诱导自报用了什么 Skill（靠代码形态与实际读文件记录判断）；④ 目录与 slug 脱敏；⑤ 候选互不知晓；⑥ 独立跨厂商评委只看匿名标签、不看模型名；⑦ **成对评审双遍交换 A/B 顺序**（翻转计平局以抵消位置偏置）并核查**冗长偏置（verbosity bias）**。附带：负对照任务防过度触发、多改动做 Leave-One-Out 消融、基于 `agent-transcripts/` 的真实打开审计与 **ITT（意向性分析）** 防幸存者偏差 | ✅ Raw 核实 |
| **`earn-your-tokens` 9 组消融协议** | [`DannyMac180/skills/.../ablation-protocol.md`](https://github.com/DannyMac180/skills/blob/main/earn-your-tokens/references/ablation-protocol.md) | **预注册剪枝规则**（例如大文本组中位数必须至少领先小文本组 2 分且零 Probe 回归，平局一律判小文本胜）→ 3 个仅文本不同的干净 Commit（A 全量 / B 仅领域 / C 最小根 0 Skill）× 3 独立 Worktree 复现 = **9 Runs** → 自动化探针测试（运行期间对 Agent 不可见）→ Transcript 泄漏审计（查偷看 git 历史或跨分支）→ 匿名 Packet（`run-01..09` 打乱、剥离分支/SHA/时间戳）盲评 | ✅ Raw 核实 |
| **`potato-skills` 实跑评测器** | [`Chee-0806/potato-skills/bench/run.py`](https://github.com/Chee-0806/potato-skills/blob/main/bench/run.py) | 零第三方依赖 Python 标准库实现；支持 `smoke`（每技能 1 任务，5 分钟内）与 `full`（每技能 3 任务）双模式；支持**带技能 vs 裸跑双组对照** + **9 维加权 Rubric**（其中维度 8 由真实运行结果客观换算，不由 LLM 评委打分）+ `trigger` 触发准确率门禁（未过阈值直接 `exit 1`，可接 CI） | ✅ Raw 核实 |
| **`poteto-kit` Eval 模板包** | [`epistex-dev/poteto-kit/templates/evals/`](https://github.com/epistex-dev/poteto-kit/tree/main/templates/evals) | 开箱即用的 4 件套：`EVAL_PLAYBOOK.md`、`judge-prompt.md`、`rubric.template.md`、`scoreboard.template.md` | ✅ API 核实 |

---

### 2.4 中文社区本土化提炼：`potato-skills` 与 `poteto-method`

中文开发者社区不仅做了翻译，还把土豆姐的隐性协作习惯高度结构化，尤其适合**非重度 Cursor 环境**或**需要极简上手**的场景：

1. **[`Chee-0806/potato-skills`](https://github.com/Chee-0806/potato-skills)（11 个原子 Skill）** ✅ Raw 核实
   - 完整覆盖从“说不清需求”到“沉淀成技能”全链路：`/potato-router`（中文处境单命令推荐）、`/potato-reframe`（先教 8–12 个专业术语再重写需求）、`/potato-restate`（动手前复述理解）、`/potato-blindspots`（自动化前一次一问挖隐性假设）、`/potato-plain-first`（先裸跑、同错犯两次再固化）、`/potato-delusional`（100x 妄想放大）、`/potato-sharpen`（专家/一手材料/方法工具/外部证据四维挖深）、`/potato-no-prose`（三分类+7层下沉+盲测剪枝）、`/potato-no-patch`（拒绝打补丁、砍半重构）、`/potato-interview`（反向采访）、`/potato-save-skill`（跑顺后沉淀为标准 `SKILL.md`）。
   - 每个 Skill 底部均保留「原始提示词」章节，可直接脱离 Agent 框架裸用。

2. **[`mrtransition/poteto-method`](https://github.com/mrtransition/poteto-method)（四阶段渐进式协作包 + 最短可用版五句）** ✅ Raw 核实
   - 按**开口（`01-briefing`）→ 派活（`02-prompting`）→ 验收（`03-verification`）→ 沉淀（`04-hardening`）** 组织，并单独抽出 `05-non-coders.md`（非代码场景）与 `06-prompts.md`（P1–P15 中英对照）。
   - 提炼出极高密度的「最短可用版五句」可直接作为新人/客户现场速查卡：
     1. **复述**：动手前复述要解决什么问题、给谁交什么、对方怎么用，并指出一处最易产生歧义的地方。
     2. **采访**：先列顶级专家关注的术语并一句话解释，再一次一问帮我重写需求。
     3. **离谱目标**：不破坏现有行为前提下让 X 快 100 倍，先跑 Benchmark 再交前后对比。
     4. **实证**：用实际运行或可核查资料证明结论，标出未验证部分。
     5. **搞崩**：试着把改动搞崩，每条问题必须附真实代码运行实锤，没验证的猜测全删。

---

## 3. 跨宿主移植架构演进：社区如何把 Cursor `pstack` 改造为全平台工程底座

上游 `cursor/plugins/pstack` 深度依赖 Cursor 的子代理原语、内置模型名与插件机制。社区在将其迁移到 Claude Code、Codex、Antigravity、T3 Code、OpenCode、Hermes 等宿主时，攻克了四个关键工程问题（这些经验对后续构建跨宿主 FDE Skills 极具参考价值）：

1. **静态编译转译 vs 运行时翻译（`michael-denyer/pstack-claude`, 5,693★）** ✅ Raw 核实
   - **上游痛点**：上游官方 Claude Code 适配方案让 Agent 在运行时动态把 Cursor 工具名映射为 Claude Code 工具名，白白消耗上下文 Token 且极易遗漏映射。
   - **社区方案**：在安装前（Build-time）静态完成原语转译，自动注入 `SessionStart` 钩子引导进入 `poteto-mode`，并通过 `RUNTIMES` 生成器统一适配 14+ 宿主（含 Antigravity、Claude Code、Codex、Kimi Code、DeepSeek Harness 等），还为不支持原生任务工具的宿主自动降级到 `todo.md` 兜底。
   - **可审计的策略分叉管理（`tools/forks.json`，62 条声明）**：社区没有悄悄魔改上游，而是用结构化 JSON 记录每一处分叉的原因与引入版本。其中最具实战启示的几项生产补丁包括：
     - **`comment-sicko` / `no-comments` 保护补丁**：遇到陈述外部依赖、平台、厂商或协议约束的注释，必须去查对应文档或源码，删除必须引证出处；查不实的一律标 `HOLD` 保留（修复了上游默认“存疑即删”误杀平台防坑注释的重大隐患）。
     - **`autopilot-full` / `autopilot-stack` 安全闸门**：把终点从自动合入改为停在 `merge-ready` 由人类点击合入，并记录 `head SHA / base SHA / patch-id` 防止主干推进后的陈旧验证通过。
     - **`figure-it-out` 六周编排器复盘补丁（#567）**：明确“阻塞外部门禁必须拆为带 local stand-in 的独立单元”、“门禁首次运行必须展示绑定目标、条目数、退出码及一次**人工植入故障变红**才算生效”、“多 Worker 共享运行时资源先隔离再加锁，并发扇出由最慢独占门禁定界”。
     - **`blast-radius` 前置触发**：只要任务简报对存量代码做了断言，就在设计阶段之前先跑影响面核查。
     - **`benchmark-checklist` 转述核查**：不仅核查自己测的性能数，连子代理或他人转述的性能倍率也必须过 checklist 才允许作为设计依据。

2. **真实跨厂商多模型调度（`ericlitman/open-pstack` 625★ & `chhoumann/t3-pstack` 407★）** ✅ Raw 核实
   - **痛点**：`pstack` 的 `arena`（多方案竞争）与 `interrogate`（对抗审查）精髓在于异构模型互审（Claude vs GPT vs Grok），但上游在 Claude Code 中退化成了全用 Claude 模拟不同角色，丢失了跨厂商纠偏价值。
   - **社区方案**：`open-pstack` 引入强类型 `registry/`，在运行时通过本地 CLI 真实调度外部厂商模型；`t3-pstack` 则在 T3 Code 编排层做 Panel/Fan-out，且规定审查者的每条发现都必须由主线程重新执行复现命令、去重，只输出可复现的实锤（并明确区分“提示词要求不改文件”不等于“只读沙盒锁”）。

3. **解决宿主内置命令冲突（`create-verification-skill` 分叉）** ✅ Raw 核实
   - `pstack-claude` 发现生成项目级验证技能时与 Claude Code 内置 user-only `/verify` 命名冲突，遂将其重命名/路由覆盖以便 Playbook 可程序化调用——提醒我们在设计跨宿主 Skill 时必须规避宿主保留斜杠命令（如 `/verify`、`/plan`、`/compact`）。

---

## 4. 社区实战拆解、适用边界与 6 大典型翻车复盘

综合中英文社区的深度拆解与一线实战复盘——包括中文社区 [人人都是产品经理《pstack 实战拆解》](https://www.woshipm.com/ai/6490740.html)、[Raven AI 34 技能逐条笔记 (`raven.tw`)](https://raven.tw)、[`warmwater.dev`](https://warmwater.dev)、[`cablate.com`](https://cablate.com)、[`concitech.org`](https://concitech.org)，以及英文社区 [Flavio Copes (`flaviocopes.com`)](https://flaviocopes.com)、[Attention Heads (`attentionheads.ai`)](https://attentionheads.ai)、[`redreamality.com`](https://redreamality.com)、[`kayvane.com`](https://kayvane.com)、Reddit、HN 与 YouTube 实测反馈（🔍 搜索交叉核实 + `forks.json` Raw 证据印证）——总结出 **6 大真实翻车点、边界条件与工程防护方案**：

### 4.1 什么时候 `/be-delusional` 会破坏架构与引发“破产式”Token 爆炸？
- **典型翻车**：
  1. **架构过度设计（Hallucinated Scope & Over-Engineering）**：在脆弱遗留系统、非性能瓶颈路径或紧急安全热修上使用 `/be-delusional`，模型会把原本稳定的局部模块大刀阔斧重写为高度抽象、难以维护且暗藏回归缺陷的新架构。
  2. **Token 账单失控**：YouTube 与 Reddit 实测中，盲目对无测试兜底的大仓开启全盘 100x 重构会触发多轮递归修改，被社区戏称为 *“Speedrun bankruptcy via LLM invoices”*。
- **适用边界与防线**：
  - ✅ **适用**：有明确量化基线的性能热点、边界清晰的模块精简重构、历史 Bug 批量转属性测试、核心状态机不变量排查。
  - ❌ **禁用**：脆弱遗留热修、安全补丁、紧耦合集成小修、无测试网兜底且无法建立基线的混沌代码。
  - 🛡️ **硬防线**：必须经过「**先测基线 → 锁定 2–3 条硬不变量 → 停机人工审阅改写后的 Prompt → 仅在隔离分支执行**」四道闸门，且限定单轴放大（绝不顺带加新功能）。

### 4.2 清理 `AGENTS.md` / 删注释（`/no-prose` & `/no-comments`）如何防止误删业务上下文？
- **典型翻车**：
  1. **误删“平台/厂商防坑契约”与业务暗礁**：直接按“删光解释性注释和长文档”执行，会把记录第三方 API 诡异行为、硬件/协议限制、合规/审计要求、跨团队隐性约定的关键上下文一并删光，导致后续 Agent 反复踩回旧坑。
  2. **纸上替代陷阱（Speculative Replacement）**：Agent 嘴上说“我把这条安全/运维规则改成代码检查了”，实际上只写了个未经真实违规验证的空壳配置，就把原文字底线删了。
  3. **全局与本地规则打架**：只清理了项目内 `AGENTS.md`，没清全局 `~/.claude/`、`.cursor/rules/` 或 MCP 注入的旧规则，导致上下文依旧冲突。
- **社区验证过的防误删机制**：
  1. **“先造红再删文”铁律**（`no-prose` / `potato-no-prose`）：每条被替换的规则必须构造一个最小违规样本，亲眼看到新 Lint/Test 报错变红，再修复变绿，最后才允许删对应 Prose。
  2. **外部契约 `HOLD` 规则**（`pstack-claude` `forks.json` 对 `comment-sicko` 的核心补丁）：凡是声明依赖库、平台、厂商或协议约束的注释/文档，必须查证官方文档或源码；无法证实冗余时**一律标 `HOLD` 保留**，禁止“存疑即删”。
  3. **运维/安全/法律底线豁免**（`no-prose` 2.3 & `make-it-impossible`）：未实际审阅并跑通强制代码前，严禁删除运维、安全、政策或法律合规条款；也绝不删除安全/合规类测试。

### 4.3 哪些规则必须编译为 Lint / Type / AST / CI，哪些必须留在 Prose？

综合 `pstack` 7 层确定性清单、`no-prose`、`poteto-kit` 与社区实战，提炼出可直接作为决策 SOP 的 **Rule Placement Matrix（规则落点决策矩阵）**：

| 规则类型 | 典型示例 | 最佳落点层级 | 转化形态 | 能否删掉原 Prose？ |
| :--- | :--- | :--- | :--- | :---: |
| **代码/结构事实复述** | 目录树、package scripts、函数签名、技术栈列表 | L1 代码库形态 | 代码本身就是唯一真相（Single Source of Truth） | **立即删除** |
| **依赖边界与分层禁止** | “UI 层不得直连 DB / 渲染进程不得引入主进程模块” | L2 静态分析 | `dependency-cruiser` / ESLint `no-restricted-imports` / Ruff `TID251` | 造红验证后**彻底删除** |
| **禁用模式与语法约束** | “禁止 `any` / 禁止裸 `Instant.now()` / 禁止注释复述代码 / async 必须捕获异常” | L2 静态分析 | TypeScript `strict` / 自定义 ESLint 规则 / `ast-grep` YAML / Ruff（**报错文案必须直接写明正确替代写法**） | 造红验证后**彻底删除** |
| **历史 Bug 防复发与数据不变量** | “分页边界不丢项 / 退款幂等 / 状态机非法迁移禁止” | L3–L4 测试与形式化 | Property-based Test / 契约测试 / TLA+ / Lean | 造红验证后**彻底删除** |
| **运行时与生产安全底线** | “日志脱敏 / 灰度开关 / 限流熔断 / 禁止生产写库” | L5–L6 运行时与 CI | 运行时断言 / Guard Hook / CI 门禁 / 沙盒权限 | **仅在实测门禁拦截生效后删除**，否则必须保留 |
| **领域术语、架构审美与业务权衡** | “面向客户交付优先保数据一致性而非低延迟 / 客户现场沟通禁忌 / 何时选方案 A vs B” | L7 极薄 Prose（按需加载） | 放入极薄 `AGENTS.md`（仅常驻底线）或按需触发的 `SKILL.md` / 路径级规则，**必须过 9 组盲法消融才配留** | **保留最薄一句 + 失败反例** |

### 4.4 跨宿主原语漂移（Harness Drift）与原生子代理偷懒
- **典型翻车**（来源：`kayvane.com`、`redreamality.com`、`pstack-claude`）：在非 Cursor 宿主直接照搬上游 `pstack`，Agent 会悄悄调用宿主默认的轻量规划子代理而非 `pstack` 包装的严格子代理，导致跳过必读上下文步骤、绕过 Playbook 检查门禁。
- **对策**：采用构建时静态转译（如 `pstack-claude`），显式声明当前宿主的工具映射表与无原生工具时的降级文件（`todo.md`）。

### 4.5 “假绿证明”（False Sense of Security in Proof Bars）
- **典型翻车**（来源：Reddit / HN 讨论 + `t3-pstack` 实践）：要求 Agent “证明它工作”时，模型极易通过 **Mock 掉真正出错的外部依赖**、写只测实现细节的弱断言、或只给一张静态编译通过截图来蒙混过关。
- **对策**：
  1. 执行与审查分离，用**异构模型**做 `/interrogate` 对抗性拆台；
  2. 探针测试（Probe tests）在运行期对执行 Agent 保持隐藏（`earn-your-tokens` 协议）；
  3. 任何外部验收门禁首次上线必须做一次**人工植入故障变红测试**（`pstack-claude` #567 补丁），防止“永绿假门禁”。

### 4.6 高通量下的 “PR Reviewer Hell” 与模型能力断层
- **典型翻车**（来源：Reddit / 中文 YouTube 实测）：
  1. 盲目并行派发多 Agent 生成海量多文件 Diff，却没先建好 L1–L6 自动化验证网，结果人类沦为全天候审查陌生 AI 架构的肉眼苦力；
  2. 在较弱或小参数模型上硬套 60 个技能的多层嵌套 Playbook，模型注意力被路由指令耗尽，表现反而不如干净的 Plain Prompt。
- **对策**：严格践行土豆姐的 **“Start with nothing（先裸跑，再沉淀）”** 与 **“Go deep first, then go wide（先单点扎深跑通验证闭环，再并行扩张）”**；弱模型环境只下发 1–2 个扁平化原子 Skill（如 `poteto-method` 的最短五句），把复杂编排留给前沿强推理模型。

---

## 5. 横向融合与升级版工作流范式

社区已开始将 `@poteto` 的高严谨验证体系与其他高赞 AI Engineering 范式融合，形成了四条极具价值的升级路线：

### 5.1 Poteto `pstack` × Matt Pocock Skills（需求定界 + 工程执行双引擎）
- **代表仓库**：[`Jasper1277/poteto-matt-entry-router`](https://github.com/Jasper1277/poteto-matt-entry-router) (14★) ✅ Raw 核实；配套上游 [`mattpocock/skills`](https://github.com/mattpocock/skills) 🔍 搜索交叉核实。
- **融合洞察**：社区对比发现两套顶流技能库天然互补——
  - **Matt Pocock Skills** 擅长**人类在环的前置对齐**：需求模糊时用 `/grill-with-docs` 反复拷问产出 `GLOSSARY.md` 和 ADR，跨周大任务用 `wayfinder` 画决策地图，需求清晰后走 `/to-spec → /to-tickets` 拆出带阻塞关系的工单，跨会话用 `handoff` 交接。
  - **Poteto `pstack`** 擅长**拿到明确目标后的高置信度工程执行与验证**：接手 ticket 走 `feature`、`refactoring`、`hillclimb / perf-issue`、`runtime-forensics`、`trace-forensics`、`visual-parity`、`autonomous-run`、`eval`、`autopilot-full`。
- **升级机制**：引入 **17 类任务性质入口路由表** + 执行中期的 **「重新路由检查点」**（假设失效立即中止当前 Playbook 回到入口重选；发现新问题只开新 Ticket 不顺手夹带）+ **真实 Artifact 出口门槛**。这对 FDE 面对客户“前段需求极度模糊 + 后段交付要求极度可靠”的双重挑战几乎是天作之合。

### 5.2 Poteto × Harness Engineering（`Agent = Model + Harness`）
- **代表项目**：[`DannyMac180/skills/harness-audit`](https://github.com/DannyMac180/skills/blob/main/harness-audit/SKILL.md) (1,165★ 仓库内 17KB 审计技能) ✅ Raw 核实；台湾技术社区 `iThome` 等体系文章 🔍 搜索交叉核实。
- **融合洞察**：把土豆姐的「信任倒金字塔」升维为完整的 **Harness Engineering 五大件**（引擎是可替换的模型，底盘才是决定上限的 Harness）：
  1. **Loop / Execution Control**（停止条件、重试策略、检查点路由）
  2. **Context Management**（`no-prose` 瘦身、按需披露 Skill、子代理上下文隔离 `guard-the-context-window`）
  3. **Tool & MCP Gateways**（工具契约清晰、最小权限暴露）
  4. **Sandboxes & Guardrails**（OS 权限、Pre/Post-tool Hooks、ESLint/AST-grep/CI 硬门禁）
  5. **State, Memory & Evals**（独立盲法消融评估与客观探针测试）

### 5.3 Poteto × Spec-Driven & Verification-Driven Engineering（SDD + VDE）
- **代表实践**：`pstack` + GitHub Spec Kit / 独立验收标准 + `michael-denyer/agent-formal-verify`（74★，TLA+/Lean/Kani）✅ API 核实 + 🔍 搜索交叉核实。
- **融合洞察**：Specs 与验收探针必须**独立于代码实现**编写（甚至在执行期对编码 Agent 隐藏），实现“规格定义目标 → Delusional 策略探索最优解 → 类型/Lint/形式化模型/运行时探针独立验真”的强闭环。

### 5.4 Poteto × 渐进式披露 `AGENTS.md` 最佳实践
- **代表实践**：[`epistex-dev/poteto-kit`](https://github.com/epistex-dev/poteto-kit) + [`mrtransition/poteto-method`](https://github.com/mrtransition/poteto-method) + [`Chee-0806/potato-skills`](https://github.com/Chee-0806/potato-skills) ✅ Raw 核实。
- **融合共识**：
  - **根目录 `AGENTS.md` / `CLAUDE.md` 保持极薄**（仅保留无法被静态分析/测试覆盖的全局硬红线与项目入口导航）；
  - **高频重复动作抽成 `SKILL.md`**：启动只暴露几十 Token 的 `name + description` 元数据，命中场景再加载正文与 `references/`；
  - **定期做 Context Hygiene 审计**：每当项目迭代一个大阶段，执行一次 `/no-prose`（或 `/earn-your-tokens`），把期间临时写进文档的补丁规则全部下沉编译为 L1–L6 门禁，并对残留条款跑盲法消融。

---

## 6. 面向二阶段可执行资产转化的高价值构件清单

为支撑后续将 `@poteto` 体系转化为面向 **FDE（前线部署工程师）架构师与开发者** 的可直接上手工具包，以下是从社区已核实仓库中筛选出最值得直接吸收、重组与封装的 **8 大核心构件**：

| 序号 | 建议转化为的 FDE 资产 | 直接借鉴的已核实社区母本 | 必须继承的关键硬机制 |
| :---: | :--- | :--- | :--- |
| 1 | **FDE 需求审问与任务路由 Skill** | `Jasper1277/poteto-matt-entry-router` + `Chee-0806/potato-skills` (`reframe`/`restate`/`interview`) | 17 类任务性质路由 + 重新路由检查点 + 先复述/补术语再动手 |
| 2 | **FDE 妄想式重构与性能跃迁 Skill** | `DannyMac180/skills/be-delusional` + `Chee-0806/potato-delusional` + `kevin25/be-delusional` | Step 0 自动探测真实技术栈 + 唯一放大轴（不给 A/B/C 和稀泥）+ 2–3 条硬不变量 + 必须先测基线 + 改写后强制停机确认 |
| 3 | **FDE Prose-to-Lint 规则编译与上下文清理 Skill** | `cursor/plugins/pstack/skills/no-prose` + `DannyMac180/earn-your-tokens` + `Chee-0806/potato-no-prose` | 逐条三分类固定表 + 7 层确定性下沉 + 违规样例“造红验证”后再删文 + 平台/安全/政策规则 `HOLD` 防误删红线 |
| 4 | **FDE 历史错题挖掘与防复发 Skill** | `JakeSwinford/jstack/make-it-impossible` + `ast-grep/agent-skill` + `epistex-dev/poteto-kit` | 挖掘 `git log` 高频 fix/revert 文件 → 编译为 `dependency-cruiser` / 自定义 ESLint（报错自带替代写法）/ `ast-grep` YAML / 契约测试 → 单项独立 PR |
| 5 | **FDE 盲法消融与验收评测模板** | `cursor/plugins/.../eval.md` + `DannyMac180/.../ablation-protocol.md` + `Chee-0806/bench/run.py` + `epistex-dev/poteto-kit/templates/evals/` | 7 条盲法防泄漏铁律 + A/B/C 三臂 × 3 复现 Worktree 隔离 + 预注册剪枝线 + Transcript 真实打开审计 + 跨厂商评委双遍换序 |
| 6 | **FDE 对抗式代码审查 Skill** | `chhoumann/t3-pstack` (`/interrogate`) + `mrtransition/poteto-method`（「搞崩」提示词） | 异构模型攻防审查 + 主线程逐条复现命令验证 + 仅输出可复现的实锤（无实锤猜测全删） |
| 7 | **跨宿主 Skill 兼容性规范** | `michael-denyer/pstack-claude` (`tools/forks.json`) + `backnotprop/pstack` | 采用纯 Agent Skills 标准（`SKILL.md` + `references/`），避免绑定单宿主私有工具名与内置保留命令，无任务工具时自动降级 `todo.md` |
| 8 | **客户仓库护栏脚手架** | `epistex-dev/poteto-kit` (`example/` + `templates/guardrails/`) | 极薄 `AGENTS.md.template` + `review-comment-to-rule.md` + `guardrail-fixtures/` 造红夹具 + 一键验证闭环脚本 |

---

## 附录：核心核实出处索引

- **GitHub 官方与高星仓库（API + Raw 直连核实，2026-12-17）**：
  - `https://github.com/cursor/plugins/tree/main/pstack`（含 `skills/no-prose/SKILL.md`、`skills/poteto-mode/playbooks/eval.md`、`skills/principle-encode-lessons-in-structure/SKILL.md`、`skills/principle-guard-the-context-window/SKILL.md`）
  - `https://github.com/cursor/plugins/issues/1376`（`/be-delusional` 上游提案）
  - `https://github.com/backnotprop/pstack`
  - `https://github.com/michael-denyer/pstack-claude`（含 `tools/forks.json`）
  - `https://github.com/michael-denyer/agent-formal-verify`
  - `https://github.com/DannyMac180/skills`（含 `be-delusional/SKILL.md`、`earn-your-tokens/SKILL.md`、`earn-your-tokens/references/ablation-protocol.md`、`harness-audit/SKILL.md`）
  - `https://github.com/ericlitman/open-pstack`
  - `https://github.com/chhoumann/t3-pstack`
  - `https://github.com/ast-grep/agent-skill`
  - `https://github.com/poteto/how` & `https://github.com/poteto/noodle`
  - `https://github.com/ahmedbenaw/pstack` & `https://github.com/Aqua-123/pstack-for-codex` & `https://github.com/PickleBoxer/pstack`
  - `https://github.com/Chee-0806/potato-skills`（含 `skills/potato-no-prose/SKILL.md`、`skills/potato-delusional/SKILL.md`、`bench/run.py`）
  - `https://github.com/Jasper1277/poteto-matt-entry-router`（含 `SKILL.md`）
  - `https://github.com/epistex-dev/poteto-kit`（含 `templates/guardrails/`、`templates/evals/`、`example/eslint-rules/`）
  - `https://github.com/mrtransition/poteto-method`
  - `https://github.com/kevin25/be-delusional`（含 `be-delusional/SKILL.md`）
  - `https://github.com/JakeSwinford/jstack`（含 `skills/make-it-impossible/SKILL.md`）
- **中英文社区解读与讨论（Web Search 交叉核实）**：
  - X 原帖引用：`https://x.com/poteto/status/2126754224843473374`（经 `cursor/plugins#1376`、`DannyMac180/skills`、`JakeSwinford/jstack` 三方交叉引用核实）
  - Denis Labelle 55 分钟访谈引用：`https://x.com/DenisLabelle/status/2091337807939706928`（经 `ericlitman/open-pstack` README 引用核实）
  - 中文深度拆解：`https://www.woshipm.com/ai/6490740.html`、`raven.tw`、`warmwater.dev`、`cablate.com`、`concitech.org`、`ithome.com.tw`
  - 英文深度拆解与讨论：`attentionheads.ai`、`flaviocopes.com`、`redreamality.com`、`kayvane.com`、Reddit / Hacker News / YouTube 实测反馈
