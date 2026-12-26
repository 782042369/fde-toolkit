# FDE 架构师与开发者端到端作战 SOP（从接手客户到生产交接）

> **文档定位**：本手册是面向 FDE（前线部署工程师）架构师+开发者的**可执行标准作业程序（Standard Operating Procedure）**。拒绝原则空谈，每一步都明确写出**触发时机、精确动作、调用的 Skill / Prompt / 模板路径、停线门禁（Stop Gate）与必须产出的客观交付物**。
>
> **总入口提示**：实战中若拿不准当前该调用哪个 Skill，直接触发 [`03-skills/fde-pstack-router/SKILL.md`](../03-skills/fde-pstack-router/SKILL.md) 读取 `.fde/state.md` 并执行 17 类任务路由；如需查看完整三层嵌套闭环架构与端到端案例推演，详见 [`06-closed-loop-system/00-closed-loop-architecture.md`](../06-closed-loop-system/00-closed-loop-architecture.md) 与 [`06-closed-loop-system/02-closed-loop-walkthrough.md`](../06-closed-loop-system/02-closed-loop-walkthrough.md)。

---

## 一、作战全景节奏图（4–8 周标准交付 × 资产调用地图）

```mermaid
flowchart TD
    S1["Stage 1: Day-1 客户接手与考古<br/>fde-init.sh + fde-reverse-interview + fde-repo-archaeology"]
    S2["Stage 2: 72h 架构定界与垂直切片<br/>fde-boundary-architect + test-guardrails.sh + verify-loop.sh"]
    S3["Stage 3: 单日 5 段作战节拍 (Loop 1)<br/>日常交付 + 3 轮熔断 + fde-delusional-refactor"]
    S4["Stage 4: 每周五固定自免疫扫除 (Loop 2)<br/>fde-feedback-flywheel + fde-prose-to-lint + fde-context-hygiene"]
    S5["Stage 5: 上线前消融、Shadow Mode 与反哺 (Loop 3)<br/>fde-adversarial-verify + eval-runner.py + Runbook"]

    S1 -->|"Gate 1: 目标契约 + 30条真脏样本 + 切换卡"| S2
    S2 -->|"Gate 2: 红黄绿边界锁定 + 端到端切片跑通"| S3
    S3 <-->|"每周闭环反哺护栏"| S4
    S3 -->|"Gate 3: Trust Pyramid 全绿 + 核心重构达标"| S5
    S5 -->|"Gate 4 & 5: 7天 Shadow 达标 + 客户接管 + 底座抽离"| END["撤离结案 / 复利沉淀"]
```

---

## 二、SOP 1：Day-1 客户接手与需求穿透（前 24 小时）

> **目标**：严禁进场第一天就写业务代码。24 小时内完成**目标穿透 + 老仓考古 + 黄金样本收集 + 上下文初始化**，把客户的一句愿望压实为可验收的工程契约。

### Step 1.1 客户需求反向采访（避免把旧工序当目标）
- **调用资产**：
  - 优先 Skill：[`03-skills/fde-reverse-interview/SKILL.md`](../03-skills/fde-reverse-interview/SKILL.md)
  - 直接复制 Prompt：[`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ①）或原版 Prompt [`04-prompts/01-poteto-verbatim-prompts.md`](../04-prompts/01-poteto-verbatim-prompts.md)（Reverse Interview + `restate in your own words` + `/sharpen`）
- **精确动作**：
  1. 将客户会议纪要、群聊原文或 5 分钟语音口述草稿喂给 Agent，**先隐藏你自己的技术方案猜想**，防止把模型带偏。
  2. 执行一次一问反向采访，逐项打通**五问门禁**：误判代价矩阵（FP vs FN）、当前人工基线（耗时/错误率）、是否拿到真实脱敏脏样本、是否存在外部写操作半径、紧急人工回退 Kill Switch。
  3. 强制 Agent 用大白话复述「客户真正要的终态（Goal）而非现有步骤（Process）」，并列出至少 3 条明确不做的 **Non-goals**。
- **交付物**：1 页纸《目标契约（Outcome Spec）》（写入 `.fde/01-outcome-spec.md`，并发给客户业务接口人书面确认）。

### Step 1.2 30 分钟客户老仓考古与脏数据测绘
- **调用资产**：
  - 优先 Skill：[`03-skills/fde-repo-archaeology/SKILL.md`](../03-skills/fde-repo-archaeology/SKILL.md)（承接 `poteto/how` 独立只读探索管道，零主上下文污染）
  - 直接复制 Prompt：[`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ②：30 分钟老旧客户仓代码考古与风险测绘）
- **精确动作**：
  1. 派独立只读子代理/新会话做仓库考古（遵循 `guard-the-context-window`，不把旧仓屎山吸进主力开发会话），扫描真实技术栈（`package.json` / `pyproject.toml` / `Dockerfile` / CI 配置）、构建与测试命令、核心入口与高频改动热点文件（`git log --stat`），落盘 `.fde/02-repo-map.md`（含外部平台怪癖 `HOLD` 清单）。
  2. 索取 **15–30 条真实生产脱敏样本**（放本地 `.fde/local/raw-samples/`，严禁进 Git），用 10 分钟生成只读探测脚本统计空值率、奇葩编码、非标日期与异常边界，沉淀脱敏 **`.fde/evals/golden-cases.json` v0**。

### Step 1.3 一键初始化 `.fde/` 闭环骨架、极薄入口与切换卡
- **调用资产**：
  - 一键闭环初始化引擎：[`05-templates/closed-loop-kit/fde-init.sh`](../05-templates/closed-loop-kit/fde-init.sh)（按 Gear 1/2/3 渐进部署 `.fde/` 状态总线、≤120 行 `AGENTS.md`、`scripts/verify-loop.sh`、造红夹具与 `.gitignore` 忽略块）
  - 独立手动模板（如不跑初始化脚本）：[`05-templates/AGENTS.md.template`](../05-templates/AGENTS.md.template)（**严格 ≤120 行**）+ [`05-templates/client-context-switch-card.md`](../05-templates/client-context-switch-card.md)
- **精确动作**：
  1. 在客户仓根目录执行 `bash /path/to/05-templates/closed-loop-kit/fde-init.sh --target . --gear 2 --client <name> --stack mixed`（1 天探路用 `--gear 1`，生产/多客户用 `--gear 3`）。
  2. 遵循土豆姐 **Start with nothing** 原则：`AGENTS.md` 第一天只写 4 样东西——项目一句话边界、红/黄/绿目录约定、一键验证命令入口、已确认的客户安全/脱敏红线。
  3. 填好 `.fde/local/client-context-switch-card.md` 的环境入口、禁碰红区、干系人 KPI 与当前阻塞项（已自动 `.gitignore` 防外泄）。

### ⛔ Gate 1 停线门禁（对照 [`05-templates/guardrails/fde-stage-gates-checklist.md`](../05-templates/guardrails/fde-stage-gates-checklist.md)）
- [ ] 目标契约含可量化验收指标与 Non-goals，且已和客户接口人对齐；
- [ ] 手里已有 ≥15 条真实生产脱敏样本（非手编理想数据）；
- [ ] 客户仓 `AGENTS.md`（≤120 行）与个人 `client-context-switch-card.md` 已就位。
- **未满足任何一项 → 禁止进入代码编写阶段。**

---

## 三、SOP 2：72 小时架构定界与端到端垂直切片（Day 2–4）

> **目标**：拒绝“前两周搭通用底座、客户啥也看不见”的水平分层陷阱；也拒绝“无边界裸写三天长出意大利面”。在 72 小时内**先锁硬边界，再跑通一条带真实脏数据的端到端垂直切片**。

### Step 2.1 划定红/黄/绿三区与 ACL 防腐契约（半天）
- **调用资产**：
  - 优先 Skill：[`03-skills/fde-boundary-architect/SKILL.md`](../03-skills/fde-boundary-architect/SKILL.md)
  - 直接复制 Prompt：[`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ③）
  - 护栏模板：[`05-templates/guardrails/dependency-cruiser.cjs`](../05-templates/guardrails/dependency-cruiser.cjs)（TS/JS 仓）、[`05-templates/guardrails/ast-grep-rules.yml`](../05-templates/guardrails/ast-grep-rules.yml)
- **精确动作**：
  1. 物理划分三区目录：
     - **红区（Core / Deterministic）**：RBAC 权限、状态机、计费/交易逻辑、写外部系统 Adapter、脱敏与熔断；
     - **黄区（ACL / Ontology / MCP Tools）**：客户脏系统适配、字段清洗、强类型 Schema（Zod / Pydantic）出入口校验；
     - **绿区（Disposable Exploration）**：Prompt 编排、Agent 工作流、前端交互展示切片。
  2. 立刻落入最小边界检查与 [`05-templates/guardrails/verify-loop.sh`](../05-templates/guardrails/verify-loop.sh)，运行 [`05-templates/closed-loop-kit/test-guardrails.sh`](../05-templates/closed-loop-kit/test-guardrails.sh)（含 `--inject-bug` 反空转自检），确认全部 `bad/` 样本必红、`good/` 样本必绿（落实 `pstack-claude` #567 补丁与 `poteto-kit` 反空转机制，防永绿假门禁），并将三区映射写入 `.fde/03-boundary-contract.md`。

### Step 2.2 端到端垂直切片冲刺（2 天）
- **调用资产**：
  - 直接复制 Prompt：[`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ④：72 小时端到端垂直切片原型）
- **精确动作**：
  1. 挑 1 个最具代表性的核心业务路径，贯通「真实脱敏样本 → 黄区 ACL 清洗 → 核心处理/LLM 推理 → 客户可见输出/界面」。
  2. 遇到客户对交互或策略犹豫不决时，践行 **Planning Through Code**：在绿区并行做 2 个轻量可运行变体，直接拿真实输出/录屏给客户拍板，**不写长篇方案 PPT**。
  3. 要求 Agent 在每次提交前自行跑通 `bash scripts/verify-loop.sh` 直到全绿（Closing the Loop）。

### ⛔ Gate 2 停线门禁
- [ ] 端到端切片已在**真实脱敏数据**上跑通，并向客户演示拿回真实反馈；
- [ ] 红/黄/绿边界未被击穿，`verify-loop.sh` 可在 60 秒内完成全量本地验证；
- [ ] 若演示发现核心业务假设有误，立即触发**重新路由检查点**回到 SOP 1 修正目标契约，绝不硬着头皮往下叠功能。

---

## 四、SOP 3：单日 5 段作战节拍（日常开发核心循环）

垂直切片跑通后，进入高通量迭代与生产加固期。每天严格按以下 **5 段确定性节拍**运作，彻底告别“与 AI 漫无边际拉扯”。

### 时段 1：进仓冷启动（10 分钟｜防跨客户串味）
1. **必开新会话**：切换客户项目时强制新开干净 AI 会话，绝不沿用上一客户的上下文。
2. 读取该项目的 `.fde/state.md`、本地切换卡 `.fde/local/client-context-switch-card.md` 与根目录 `AGENTS.md`。
3. 跑 `git status && bash scripts/verify-loop.sh`，确认昨日基线全绿再开工。

### 时段 2：任务路由与反问定界（15 分钟｜意图对齐）
1. 将今日单一目标投入 [`03-skills/fde-pstack-router/SKILL.md`](../03-skills/fde-pstack-router/SKILL.md) 确认所属任务类别与对应 Skill。
2. 对任何有歧义的子需求，用一句原版金句兜底：
   > `restate in your own words what you think my goals are and what the problem i'm trying to solve is. don't change any code yet.`（出处见 [`04-prompts/01-poteto-verbatim-prompts.md`](../04-prompts/01-poteto-verbatim-prompts.md)）
3. 锁定今日是否触碰红区；若触碰红区，先定好契约测试再允许写实现。

### 时段 3：委托执行、机器自闭环与受控 10x 重构（1–3 小时）
- **常规功能 / 修复**：把终态验收标准与契约交给 Agent，要求它循环执行 `verify-loop.sh` 自修复，直到交出**真实运行输出/Trace/录屏**（点名 `principle-prove-it-works`）。
- **触发 10x 受控重构（当出现以下任一信号时停下加新功能）**：
  - 同一客户规则已叠出 ≥3 处 `if/else` 特判；
  - 延迟 > SLA 2 倍或单次 Token 成本超预算 3 倍；
  - 修一个 Bug 引入一个新 Bug（回归震荡）。
- **重构调用资产**：
  - Skill：[`03-skills/fde-delusional-refactor/SKILL.md`](../03-skills/fde-delusional-refactor/SKILL.md)
  - Prompt：[`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ⑤）
- **重构硬纪律**：先在隔离分支测出客观基线 → 锁定 2–3 条硬不变量 → 审阅改写后的极限 Prompt 人工点确认 → 改完拿真实 Benchmark 前后对比（禁止接受未经复测的“预计提速 50%”）。
- **中途重新路由检查点**：执行中若发现原架构假设崩溃，立即停手回退并重走路由器；顺手看到的无关小 Bug **只记进待办清单，绝不在当前 PR 里夹带私货**。

### 时段 4：验证产物降维审查 & “二次犯错即下沉”（30 分钟）
1. **人类只审 4 件事**（退出逐行肉眼扫低级语法 Diff）：
   - ① 验证产物是否真实（真实数据输出、Trace、录屏，排除 `vacuously true` 空真测试）；
   - ② 红区安全/权限/写副作用是否受控；
   - ③ 黄区 ACL 契约是否干净、无脏字段泄漏；
   - ④ 是否产生重复胶水或该删未删的旧代码（点名 `principle-subtract-before-you-add`）。
2. **二次犯错即进 Loop 2 自免疫铁律**：只要发现你今天对 AI 纠正了同一类问题第 2 次（或 Loop 1 连续 3 轮自修熔断），**立刻禁止往 `AGENTS.md` 加一句软提醒**——触发 [`03-skills/fde-feedback-flywheel/SKILL.md`](../03-skills/fde-feedback-flywheel/SKILL.md) 登记 `.fde/05-incidents-and-lessons.md` 并生成 `bad/`+`good/` 夹具，再经 [`03-skills/fde-prose-to-lint/SKILL.md`](../03-skills/fde-prose-to-lint/SKILL.md) 编译进 [`ast-grep-rules.yml`](../05-templates/guardrails/ast-grep-rules.yml) / Lint / 契约测试并跑通 `test-guardrails.sh`。

### 时段 5：日终清理与切换快照（10 分钟）
1. 检查今日改动是否让现有文档或注释过时，随手删除过期描述与解释性废话注释。
2. 跑 `bash scripts/verify-loop.sh --update-state` 将今日最新 `commit_sha` 与 `patch_id` 写回 `.fde/state.md`，并更新 `.fde/local/client-context-switch-card.md` 的**明日最小验证动作**，保证明天 0 摩擦续接。

---

## 五、SOP 4：每周固定仪式——上下文卫生与 Git 错题扫除（每周五 45–60 分钟）

> **目的**：防止高流速 AI 迭代在两周后把客户仓库变成“文档屎山 + 重复踩坑”的高熵泥潭。

### Step 4.1 仓库级上下文清淤（25 分钟）
- **调用资产**：[`03-skills/fde-context-hygiene/SKILL.md`](../03-skills/fde-context-hygiene/SKILL.md)
- **精确动作**：
  1. 盘点仓库所有 `AGENTS.md`、`CLAUDE.md`、`.cursor/rules/**`、本地 Skills 与架构 Markdown，统计总字节数。
  2. 执行「三删一留」逐条分类：
     - 复述代码/类型/脚本的废话 → **标记删除**；
     - 可机械检查的规则 → **转入 Step 4.2 编译为硬门禁后再删文**；
     - 已废弃 PoC 尸体与无证据注释 → **标记删除**；
     - 客户特有业务口径、外部平台/网关怪癖、未落代码门禁的安全合规红线 → **显式标 `HOLD` 严禁误删**。
  3. 人工逐条审阅清淤清单后确认执行，确保根 `AGENTS.md` 始终回归 **≤120 行**。

### Step 4.2 Git 历史错题挖掘 + 自免疫飞轮规则编译（25 分钟）
- **调用资产**：
  - 闭环联动 Skills：[`03-skills/fde-feedback-flywheel/SKILL.md`](../03-skills/fde-feedback-flywheel/SKILL.md) → [`03-skills/fde-prose-to-lint/SKILL.md`](../03-skills/fde-prose-to-lint/SKILL.md)
  - Prompt：[`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ⑥ & ⑨）
  - 规则与自证引擎：[`05-templates/guardrails/ast-grep-rules.yml`](../05-templates/guardrails/ast-grep-rules.yml)、[`05-templates/guardrails/dependency-cruiser.cjs`](../05-templates/guardrails/dependency-cruiser.cjs)、[`05-templates/closed-loop-kit/test-guardrails.sh`](../05-templates/closed-loop-kit/test-guardrails.sh)
- **精确动作**：
  1. 扫描本周 `git log --no-merges -i -E --grep='fix|bug|revert|hotfix|regress'` 与 `.fde/05-incidents-and-lessons.md`，揪出 `repeat_count >= 2` 的重复错因。
  2. 结合 Step 4.1 筛出的可机械化规则，按 L1–L6 优先级编译为强类型、依赖禁令、`ast-grep` YAML 规则（**报错文案必须带正确替代写法**）或属性/契约测试。
  3. **每条规则必须配成对 `bad/`+`good/` 夹具并跑通 `test-guardrails.sh`**，随后立刻删除原散文规则，合入本周护栏 PR。

### Step 4.3 维护本地验证基建（10 分钟）
- 跑一遍 `bash scripts/verify-loop.sh --with-guardrail-self-test --with-eval --update-state` 与 [`eval-runner.py`](../05-templates/closed-loop-kit/eval-runner.py) 黄金集回归，修复任何因接口演进而漂移的测试夹具，保证下周验证回路依然 <60 秒且 100% 可信。

---

## 六、SOP 5：上线前盲法消融、异构验真、Shadow Mode 与底座反哺（上线前 1–2 周至撤离）

> **目的**：杜绝“离线演示完美、线上真实流量暴雷”与“交不出去沦为终身保姆”两大 FDE 终极惨案。

### Step 5.1 异构对抗“搞崩”审查 & 盲法消融验收
- **调用资产**：
  - Skill：[`03-skills/fde-adversarial-verify/SKILL.md`](../03-skills/fde-adversarial-verify/SKILL.md)
  - 记分卡模板：[`05-templates/guardrails/ablation-eval-template.md`](../05-templates/guardrails/ablation-eval-template.md)
  - Prompt：[`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ⑦）
- **精确动作**：
  1. **实锤“搞崩”审查**：选用与主力编码**不同厂商的模型**（或干净隔离会话），把真实运行环境交给它尝试搞崩系统；强制规定**每条缺陷必须附真实复现命令与报错输出，无实锤的抽象风格猜测一律丢弃**。
  2. **盲法消融对比**（当需要评估核心 Prompt/架构方案或裁撤冗余 Skills 时）：
     - 严格遵守 7 条盲法铁律（严禁提示词与目录出现 `eval/judge/rubric/score/compare` 等元词）；
     - 预注册剪枝线（如大方案中位数须至少领先 ≥2 分且零回归）；
     - 独立隔离运行 + 隐藏探针测试 + 剥离分支/SHA/模型名交异构裁判双遍换序打分 + 审计 Transcript 防泄漏。

### Step 5.2 Shadow Mode（影子运行）与 HITL 灰度门禁
- **精确动作**：
  1. 在开启任何客户核心库写入权限前，先上线 **Shadow Mode（影子旁路）** 或 **HITL（人工确认提交）** 连续运行 **5–7 天**真实业务流量。
  2. 上线全链路可观测 Trace（输入脱敏摘要、Prompt 版本、Tool Call 参数与耗时、错误码、单次 Token 成本）与预算/步数硬熔断。
  3. 每天把线上低置信度样本与人工修正记录聚类成 Top-5 失败模式，直接追加进黄金回归 Eval 集（数据飞轮）。
  4. 实测演练 **Kill Switch**：确认客户运维可在 1 分钟内切回纯人工/旧系统。

### Step 5.3 生产交接 Runbook 与三次法则底座反哺
- **调用资产**：
  - 闭环 Skill：[`03-skills/fde-feedback-flywheel/SKILL.md`](../03-skills/fde-feedback-flywheel/SKILL.md)（扫描 `.fde/05-incidents-and-lessons.md` 执行脱敏停机审查）
  - 门禁与 Runbook 模板：[`05-templates/guardrails/fde-stage-gates-checklist.md`](../05-templates/guardrails/fde-stage-gates-checklist.md)
  - 沉淀 Prompt：[`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ⑧ & ⑨）
- **精确动作**：
  1. **代码驱动生成 Runbook**：从真实 `Dockerfile` / `compose` / 环境变量样例（绝不含明文密钥）与 `verify-loop.sh` 反推部署步骤、常见故障排错树与告警响应手册，并让客户方工程师按文档现场演练一次重启与排错。
  2. **撤离前底座反哺（Productization）**：对照「三次法则（Rule of Three）」盘点 `.fde/05-incidents-and-lessons.md` 中具备行业共性的模块（如通用 MCP 鉴权壳、脏表格解析 ACL、新 `ast-grep` 规则、新造红夹具与 Eval 边界用例），彻底脱敏剥离客户名词后回流到个人 FDE 底座（`05-templates/closed-loop-kit/` 或新 Skill），直接增强下一个客户项目的初始闭环。

### ⛔ Gate 4 & Gate 5 终极放行门禁（完整项见 [`fde-stage-gates-checklist.md`](../05-templates/guardrails/fde-stage-gates-checklist.md)）
- [ ] Shadow Mode / Pilot 量化验收单连续达标，全面超越 Day-1 目标契约中的人工基线；
- [ ] 全链路 Trace、Token/步数熔断、RBAC 权限隔离与 Kill Switch 均经真实演练验证；
- [ ] 客户团队已按 Runbook 独立跑通一次部署/排错，文档零明文密钥；
- [ ] 已完成 ≥1 项脱敏底座资产（模板 / Lint 规则 / Skill / Eval 用例）反哺回流。

---

## 七、快速故障自救索引（现场卡壳 10 秒查表）

| 现场突发状况 | 立即停止的错误动作 | 正确的 10 秒补救动作 |
| :--- | :--- | :--- |
| AI 越改越乱，连续 3 轮修不好一个 Bug | 继续在同一个污染会话里骂它或喂更多日志 | 立刻停手 → `git diff` 归档现场 → 开全新会话执行 `restate in your own words` + 最小复现脚本 |
| 怀疑 AI 跑出来的“全部测试通过”是假的 | 直接看绿字合入 PR | 触发 [`fde-adversarial-verify`](../03-skills/fde-adversarial-verify/SKILL.md)，重点查 `vacuously true` 断言与过度 Mock，人工植入 1 个故障看测试会不会变红 |
| `AGENTS.md` 涨到 400 行，AI 开始无视规则 | 继续往顶部加粗 `IMPORTANT: MUST` | 立即跑 [`fde-context-hygiene`](../03-skills/fde-context-hygiene/SKILL.md) + [`fde-prose-to-lint`](../03-skills/fde-prose-to-lint/SKILL.md)，先造红转 Lint 再把文档砍回 120 行内 |
| 客户突然提出大改方向，原假设全失效 | 在旧原型里硬塞特判兼容 | 触发重新路由检查点 → 回到 [`fde-reverse-interview`](../03-skills/fde-reverse-interview/SKILL.md) 更新 1 页纸目标契约，该删的绿区代码直接 `subtract before you add` |
| 跨客户切换时记不清这个仓的红线与命令 | 靠脑子回忆直接跑迁移/部署脚本 | 先读该客户 [`client-context-switch-card.md`](../05-templates/client-context-switch-card.md) 并跑 `verify-loop.sh`，确认环境与分支无误再动键盘 |
