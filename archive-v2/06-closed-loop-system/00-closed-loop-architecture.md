# FDE × Poteto 三层嵌套闭环系统架构与工件契约规范

> **文档定位**：本规范是「FDE × Poteto 闭环工程系统（v2.0）」的**统一架构总纲与接口契约（Architecture & Interface Spec）**。它定义了 **`.fde/` 状态工件总线**、**三层嵌套闭环（Loop 1 / Loop 2 / Loop 3）**、**9 个闭环联动 Skills（`03-skills/`）** 以及 **可执行闭环工程引擎（`05-templates/closed-loop-kit/` + `verify-loop.sh` v2.0）** 的目录契约、Schema、状态机 I/O 与 CLI 接口标准。

---

## 一、为什么必须从「工具箱」升级为「三层嵌套自免疫闭环」

首版工具箱已经覆盖了需求穿透、架构定界、10x 重构、规则编译与对抗验真，但在真实 FDE 多客户高压交付中仍存在 **4 个结构性断点**：

1. **状态只活在聊天上下文里（Context Amnesia）**：换会话、上下文压缩或跨客户切换后，上一步产出的目标契约、基线数字与禁碰红区立刻丢失，Skill 之间无法自动接力。
2. **验证与护栏脱节（Verify Without Immunity）**：今天靠 `fde-adversarial-verify` 或人工审查抓出一个 Bug，修完就合入了——没有强制把它变成「造红夹具 → 硬门禁 → 回归 Eval」，下周换个 Agent 照犯不误。
3. **门禁缺乏“造红自证”（Unproven Guardrails）**：写进 `ast-grep` / `dependency-cruiser` 的规则如果没有成对的 `bad/` & `good/` 夹具自动跑通“坏必红、好必绿”，极易沦为永远报绿的假门禁（`vacuously true`）。
4. **单项目做完即归零（Zero Cross-Client Compounding）**：撤离客户 A 后，踩出来的通用防坑规则、ACL 模板与 Eval 用例没有机制回流到 `fde-init.sh` 初始底座，进客户 B 时又要从零踩坑。

**解法**：在目标客户仓库中建立统一的 **`.fde/` 状态工件总线（Artifact Bus）**，用**三层嵌套闭环（Loop 1 / Loop 2 / Loop 3）**把 9 个 Skills 与可执行工程引擎咬合为一台会随运行越变越强的自免疫机器。

---

## 二、三层嵌套闭环架构（Three-Tier Nested Closed Loops）

### 2.1 闭环全景拓扑图

```mermaid
flowchart TB
    subgraph BUS[".fde/ 统一状态工件总线 (Artifact Bus)"]
        ST[".fde/state.md<br/>全局状态账本 + Gear 挡位"]
        S1[".fde/01-outcome-spec.md<br/>目标契约 & 五问门禁"]
        S2[".fde/02-repo-map.md<br/>老仓考古 & 脏数据画像"]
        S3[".fde/03-boundary-contract.md<br/>红黄绿三区 & ACL 契约"]
        S4[".fde/04-baselines.md<br/>实测基线 & 消融对比"]
        S5[".fde/05-incidents-and-lessons.md<br/>错题 & 免疫状态账本"]
        EV[".fde/evals/golden-cases.json<br/>脱敏黄金回归集"]
        FX[".fde/guardrail-fixtures/<br/>bad/ + good/ 造红自证夹具"]
    end

    subgraph L1["Loop 1 · 微闭环（分钟级 Build-Verify Loop）"]
        L1A["意图复述 & 任务路由<br/>fde-pstack-router"]
        L1B["红黄绿边界内编码<br/>或受控 10x 重构"]
        L1C["一键机器验真<br/>verify-loop.sh"]
        L1D{"全绿 PASS?"}
        L1E["输出实证产物<br/>Trace / 录屏 / Diff"]
        L1F["失败自修<br/>(≤3 轮熔断)"]
        L1A --> L1B --> L1C --> L1D
        L1D -->|"PASS"| L1E
        L1D -->|"FAIL (第 1–2 次)"| L1F --> L1C
    end

    subgraph L2["Loop 2 · 中闭环（天级 Error-to-Immunity 自免疫环）"]
        L2A["触发信号:<br/>Loop 1 连续 3 轮熔断 / 第 2 次人工纠偏 /<br/>异构搞崩实锤 / 线上缺陷 / Git 高频 fix"]
        L2B["构造造红夹具<br/>bad/ 违规 + good/ 合规"]
        L2C["编译硬门禁<br/>fde-prose-to-lint<br/>(Type/Lint/AST/Dep/Eval)"]
        L2D["门禁自证<br/>test-guardrails.sh<br/>坏必红 + 好必绿"]
        L2E["清淤删旧散文<br/>fde-context-hygiene<br/>(严守 HOLD 红线)"]
        L2F["盲法消融确认<br/>eval-runner.py<br/>(仅残留 Prose/关键改动)"]
        L2A --> L2B --> L2C --> L2D --> L2E --> L2F
    end

    subgraph L3["Loop 3 · 宏闭环（周/项目级 Client-to-Platform 复利飞轮）"]
        L3A["Day-1 反向采访<br/>fde-reverse-interview"]
        L3B["30m 老仓考古<br/>fde-repo-archaeology"]
        L3C["架构定界锁边<br/>fde-boundary-architect"]
        L3D["72h 垂直切片 +<br/>受控 10x 重构"]
        L3E["异构验真 +<br/>Shadow Mode 失败聚类"]
        L3F["生产交接 Runbook +<br/>三次法则反哺 FDE 底座"]
        L3A --> L3B --> L3C --> L3D --> L3E --> L3F
    end

    L1D -->|"FAIL ≥3 次熔断"| L2A
    L1E -->|"异构搞崩发现实锤"| L2A
    L2F -->|"写入免疫记录 + 更新门禁"| BUS
    BUS <-->|"读写状态工件"| L1
    BUS <-->|"驱动阶段跃迁"| L3
    L3E -->|"线上失败自动回灌"| EV
    L3E -->|"高频故障触发免疫"| L2A
    L3F -->|"强化下一客户 fde-init.sh 底座"| L3A
```

### 2.2 三层闭环的精确运转规格

| 闭环层级 | 时间尺度 | 核心驱动目标 | 入口触发器 | 强制退出条件（Exit Criteria） | 熔断 / 回环机制 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Loop 1：微闭环**<br>（Build-Verify） | **5–60 分钟** | 单任务高置信交付，消除“口头宣称已修好” | 任意开发/修复/重构任务经 `fde-pstack-router` 派发 | `verify-loop.sh` 全绿 + 附真实运行输出/Trace/Diff（非 build log） | **3 轮自修熔断器**：同一错误连续自修 3 轮仍未过 → 立即停手，登记 `.fde/05-incidents-and-lessons.md`，升格入 Loop 2 或退回 `fde-pstack-router` 重审前置假设 |
| **Loop 2：中闭环**<br>（Error-to-Immunity） | **半天 – 1 天**（每周五兜底批处理） | 把重复错题与软规则编译成永久确定性门禁，让同类错误物理上不可能再发生 | ① Loop 1 熔断；② 第 2 次同类人工纠偏；③ `fde-adversarial-verify` 复现实锤；④ 线上故障；⑤ 周五 `git log` 高频 fix 扫描 | ① `bad/` 造红 + `good/` 变绿自证通过；② 规则编译落地；③ 已替代散文彻底删除且 `HOLD` 项完好；④ 错题账本状态更新为 `enforced` / `prose_deleted` | 若 `test-guardrails.sh` 坏样本未变红（假门禁）或好样本误报 → **禁止删旧散文**，退回规则编写直至双断言全绿 |
| **Loop 3：宏闭环**<br>（Client-to-Platform） | **4–8 周**（跨客户复利） | 从客户模糊愿景走到无人值守生产交付，并沉淀跨客户复利资产 | 接手新客户项目或启动新核心子系统（运行 `fde-init.sh`） | 通过 Gate 1–5 全部门禁：Shadow Mode 达标 + 客户按 Runbook 独立演练 + 三次法则筛选出底座反哺项 | 任意阶段核心业务假设失效 → 触发重新路由检查点回到 `fde-reverse-interview` 修订 `.fde/01-outcome-spec.md`；绝不在错方向上硬堆代码 |

---

## 三、统一 `.fde/` 状态工件总线契约（Artifact Bus Spec）

### 3.1 客户仓 `.fde/` 目录标准布局与 Git 隔离策略

> **铁律**：`.fde/` 是工程状态与验证基础设施目录，**严禁被客户业务源码 `import`**（由 `dependency-cruiser.cjs` / `ast-grep-rules.yml` 强制拦截），也**严禁把客户真实明文 PII、密钥或原始生产脏数据提交进 Git**。

```text
<client-repo>/
├── AGENTS.md                              # [入 Git] 极薄总入口（严格 ≤120 行，指向 .fde/ 与 verify-loop.sh）
├── scripts/
│   └── verify-loop.sh                     # [入 Git] 单命令本地 + CI 验证闭环入口
└── .fde/
    ├── state.md                           # [入 Git] 全局闭环状态账本（当前 Gear/阶段/SHA/流水）
    ├── 01-outcome-spec.md                 # [入 Git] 目标契约、五问门禁、量化 KPI 与 Non-goals
    ├── 02-repo-map.md                     # [入 Git] 30 分钟老仓考古地图、脏数据画像与 HOLD 平台怪癖
    ├── 03-boundary-contract.md            # [入 Git] 红/黄/绿三区目录映射、ACL/Schema 契约与禁令
    ├── 04-baselines.md                    # [入 Git] 客观性能/成本/复杂度基线与重构前后实测台账
    ├── 05-incidents-and-lessons.md        # [入 Git] 错题免疫账本（含 repeat_count 与 rule_of_three_count）
    ├── evals/
    │   ├── eval-runner.py                 # [入 Git] 零依赖黄金集回归 & 盲法消融记分引擎
    │   ├── golden-cases.json              # [入 Git] 彻底脱敏/合成的黄金回归测试用例集
    │   └── baseline-report.json           # [入 Git] 最近一次冻结的黄金集基准分数快照
    ├── guardrail-fixtures/
    │   ├── test-guardrails.sh             # [入 Git] 坏必红 + 好必绿门禁自证引擎
    │   ├── manifest.json                  # [入 Git] 夹具与 rule_id 映射清单
    │   ├── bad/                           # [入 Git] 必须被门禁拦截的最小违规样本（<rule-id>.<ext>）
    │   └── good/                          # [入 Git] 必须通过门禁的正确替代写法样本（<rule-id>.<ext>）
    └── local/                             # [强制 .gitignore] 绝不提交到客户 Git 远端
        ├── client-context-switch-card.md  # FDE 个人多客户切换卡（含内部沟通备注/干系人信息）
        ├── raw-samples/                   # 客户本地脱敏前/半脱敏原始样本与探查临时输出
        ├── traces/                        # 本地运行 Trace、录屏、Shadow Mode 原始日志
        └── blind-runs/                    # 盲法消融临时 Worktree 输出与 Transcript 审计文件
```

#### Git 共享 vs `.gitignore` 严格边界表

| 路径 | Git 策略 | 归属与安全红线 |
| :--- | :---: | :--- |
| `.fde/state.md`、`.fde/01–05*.md` | **入 Git** | 仅允许脱敏后的架构事实、量化指标与工程契约；严禁出现真实密码、Token、客户人员隐私或未脱敏业务原文 |
| `.fde/evals/eval-runner.py`、`golden-cases.json`、`baseline-report.json` | **入 Git** | 供团队与 CI 共享回归；`golden-cases.json` 必须 100% 脱敏或结构化合成 |
| `.fde/guardrail-fixtures/**` | **入 Git** | 供 CI 持续验证规则未失效；必须被业务编译/打包脚本（如 `tsconfig.json` `exclude` / `pytest` 默认发现）排除，仅由 `test-guardrails.sh` 扫描 |
| `.fde/local/**` | **强制 `.gitignore`** | 存放个人切换卡、原始客户数据切片、盲法消融临时产物与运行 Trace；`fde-init.sh` 自动写入 `.gitignore` 受控区块 |

### 3.2 各状态工件最小 Schema 规范

#### 1. `.fde/state.md`（全局闭环状态账本）
采用 YAML Frontmatter（供脚本与 Agent 零歧义读取）+ 极简正文（严格控制在 60 行以内）：

```markdown
---
project: "<client-project-slug>"
gear: 1                          # 1 | 2 | 3（渐进启动挡位）
stage: "discovery"               # discovery | archaeology | boundary | slice | hardening | shadow | handover
active_gate: "Gate-1"            # Gate-1 | Gate-2 | Gate-3 | Gate-4 | Gate-5
last_verified_sha: "unverified"  # 最近一次 verify-loop.sh 全绿的 git short SHA
last_verified_status: "PENDING"  # PASS | FAIL | PENDING
agents_md_lines: 0               # 根 AGENTS.md 当前行数（红线 <=120）
open_incidents: 0                # 未免疫的错题数量
next_recommended_skill: "fde-reverse-interview"
updated_at: "YYYY-MM-DD"
---

# FDE 闭环状态账本

## 当前目标与活跃阻塞
- **当前聚焦**：[一句话当前最小可验证目标]
- **活跃阻塞**：[无 / 具体阻塞项]

## 最近闭环流水（仅保留最近 5 条，旧记录归档到对应工件）
| 日期 | Loop | 动作 / Skill | 结果 | Commit SHA |
| :--- | :--- | :--- | :--- | :--- |
```

#### 2. `.fde/01-outcome-spec.md`（目标契约）
- **必备章节**：`## 1. 一句话业务终态（Goal, Not Process）`、`## 2. 五问门禁裁决表`（误判代价 / 人工基线 / 真实脏样本 / 写操作半径 / Kill Switch）、`## 3. 量化验收 KPI`（指标名 / 人工基线 / 上线门槛 / 测量方法）、`## 4. 明确不做（Non-goals，≥3 条）`、`## 5. 干系人确认记录`。

#### 3. `.fde/02-repo-map.md`（老仓考古与脏数据画像）
- **必备章节**：`## 1. 实测技术栈与真实命令`（构建/测试/启动命令，均经实跑核验）、`## 2. 目录拓扑与核心入口`、`## 3. Git 热点与历史脆弱区`（高频 `fix/revert` Top 10 文件）、`## 4. 脏数据画像摘要`（样本数、空值/异常编码/非标字段率）、`## 5. 外部平台与合规怪癖（HOLD 清单）`（显式标记 `HOLD`，后续清淤严禁误删）。

#### 4. `.fde/03-boundary-contract.md`（三区架构与 ACL 契约）
- **必备章节**：`## 1. 红/黄/绿三区物理目录映射表`、`## 2. 黄区 ACL 与强类型 Schema 契约`、`## 3. 显式禁止清单`（跨层导入禁令 + 业务层禁用高风险 API）、`## 4. 配套静态门禁索引`（指向 `dependency-cruiser.cjs` / `ast-grep-rules.yml` / `import-linter`）。

#### 5. `.fde/04-baselines.md`（客观基线与重构消融台账）
- **必备章节**：`## 1. 冻结基准表`（指标 / 基线值 / 测量命令 / Commit SHA / 环境）、`## 2. 10x 重构与消融实验记录`（每次实验含：目标轴、锁定不变量、前后实测对比、7 问基准核查结论、Go/Reset 裁决）。

#### 6. `.fde/05-incidents-and-lessons.md`（错题免疫与底座反哺账本）
核心结构化表格（`fde-feedback-flywheel` 与 `fde-prose-to-lint` 共同读写）：

```markdown
| incident_id | 来源 (Source) | 错因摘要 | 重复次数 | 落点层 (L1–L7) | 门禁/规则 ID | 夹具路径 | 状态 (Status) | 跨客户复用计数 (Rule of 3) |
| :--- | :--- | :--- | :---: | :---: | :--- | :--- | :--- | :---: |
| INC-001 | verify-loop / review / shadow / git-log | 绿区直连客户 DB | 2 | L2 | fde-ts-no-cross-layer-db-in-green | .fde/guardrail-fixtures/bad/bad-cross-layer.ts | prose_deleted | 1 |
```
- **合法 `status` 状态机流转**：`open` → `fixture_ready` → `enforced` → `prose_deleted` → `productized`（若属外部平台/合规不可机械化项，标为 `hold_documented`）。

#### 7. `.fde/evals/golden-cases.json`（脱敏黄金评测集 Schema）
```json
{
  "schema_version": "1.0",
  "suite_name": "client-core-golden-eval",
  "min_pass_rate": 0.90,
  "cases": [
    {
      "id": "CASE-001",
      "category": "dirty-input-boundary",
      "description": "残缺日期与编码异常字段仍须产出合法 JSON Schema",
      "input": { "payload": "..." },
      "assertions": {
        "type": "json_keys",
        "required_keys": ["status", "normalized_date", "confidence"],
        "contains_all": [],
        "regex": null,
        "must_not_contain": ["Traceback", "NaN", "undefined"]
      },
      "source_incident": "INC-001",
      "hidden_probe": false
    }
  ]
}
```

#### 8. `.fde/guardrail-fixtures/manifest.json`（造红自证清单 Schema）
```json
{
  "schema_version": "1.0",
  "fixtures": [
    {
      "rule_id": "fde-ts-no-cross-layer-db-in-green",
      "tool": "ast-grep",
      "bad": "bad/bad-cross-layer.ts",
      "good": "good/good-acl-service.ts",
      "expect_pattern": "禁止在绿区"
    }
  ]
}
```

---

## 四、9 个闭环联动 Skills 精确状态机 I/O 契约

### 4.1 9-Skill 全量状态机 I/O 契约表

| # | Skill Slug | 所属闭环 | 前置依赖工件 (Reads) | 核心产出工件 (Writes) | 通过出口 (Next Skill) | 失败回环出口 (Loop-Back Target) | 硬停机门禁 (Stop Gate) |
| :-: | :--- | :---: | :--- | :--- | :--- | :--- | :--- |
| **1** | **`fde-pstack-router`** | Loop 1–3 总控 | `.fde/state.md` + 用户任务输入 | 更新 `.fde/state.md`（`next_recommended_skill`） | 精准派发至 #2–#9 中唯一主 Skill | 执行中若假设失效，强制停手回本路由器重选 | 严禁边路由边写业务代码；发现无关新 Bug 只记入 `.fde/05-incidents-and-lessons.md`，绝不顺手夹带 |
| **2** | **`fde-reverse-interview`** | Loop 3（战场 1） | `.fde/state.md` + 客户原始材料/群聊/会议纪要 | `.fde/01-outcome-spec.md`<br>更新 `.fde/state.md`（`stage: archaeology`） | 有老仓 → `fde-repo-archaeology`<br>纯新仓 → `fde-boundary-architect` | 五问门禁任一未清 → 继续下一轮单问追问，绝不跳过 | **五问门禁 + 客户复述确认未过，禁止写任何业务代码** |
| **3** | **`fde-repo-archaeology`** *(新增)* | Loop 3（战场 1/2 桥接） | `.fde/01-outcome-spec.md` + 目标客户仓 + 本地脱敏样本 | `.fde/02-repo-map.md`<br>`.fde/evals/golden-cases.json` (v0)<br>`.fde/local/client-context-switch-card.md`<br>更新 `.fde/state.md` | `fde-boundary-architect` | 发现真实脏数据/旧系统约束推翻原 KPI → 退回 `fde-reverse-interview` 修订契约 | **必须独立只读探索（禁改业务代码），禁止把原始脏数据写进 Git 入库文件** |
| **4** | **`fde-boundary-architect`** | Loop 1 & 3（战场 2） | `.fde/01-outcome-spec.md`<br>`.fde/02-repo-map.md` | `.fde/03-boundary-contract.md`<br>更新 `dependency-cruiser.cjs` / `ast-grep-rules.yml`<br>更新 `.fde/state.md`（`stage: slice`） | 进入 72h 垂直切片（Loop 1）；若需首次固化边界自证 → `fde-prose-to-lint` | `blast-radius` 发现影响面超出契约范围 → 退回 `fde-reverse-interview` 调整 Non-goals | 开放方案必须用可运行小原型拍板；**边界门禁未造红验证通过，不算完成定界** |
| **5** | **`fde-delusional-refactor`** | Loop 1 & 3（战场 3） | `.fde/03-boundary-contract.md`<br>`.fde/04-baselines.md`<br>既有测试与 `verify-loop.sh` | 更新 `.fde/04-baselines.md`（前后实测对比）<br>隔离分支重构代码 | `fde-adversarial-verify`（实证验收） | 无基线或无契约测试锁 → **拒绝重构**，先补基线/测试；重构指标未达标 → `git reset` 并记入 `.fde/05-incidents-and-lessons.md` | **两道硬停机**：① 无基线/无锁停机；② 输出改写后的 10x/100x Prompt 后**必须停机等人类确认**才准改代码 |
| **6** | **`fde-prose-to-lint`** | Loop 2（战场 4） | `.fde/05-incidents-and-lessons.md`<br>`AGENTS.md` / 规则文档 / `git log` | 新规则（`ast-grep-rules.yml` / `dependency-cruiser.cjs` / Lint / 测试）<br>`.fde/guardrail-fixtures/{bad,good}/*` + `manifest.json`<br>更新 `.fde/05-incidents-and-lessons.md`（`enforced`） | `fde-context-hygiene`（删已替代旧散文） | `test-guardrails.sh` 未证明“坏必红+好必绿” → 停留在规则修正，**严禁删旧散文** | **先造红验证再删文**；平台/安全/运维/合规规则未落代码门禁前强制 `HOLD`；改动前输出迁移表停机等确认 |
| **7** | **`fde-context-hygiene`** | Loop 2（战场 5） | `AGENTS.md` / 规则文档 / 注释<br>`.fde/02-repo-map.md`（`HOLD` 清单）<br>`.fde/05-incidents-and-lessons.md` | 瘦身后的 `AGENTS.md`（**≤120 行**）<br>更新 `.fde/local/client-context-switch-card.md`<br>更新 `.fde/state.md`（`agents_md_lines`） | 若残留重要判断需证伪 → `fde-adversarial-verify`（Mode B 盲法消融）；否则回 Loop 1 | 发现外部平台/协议约束无法查实冗余 → 标 `HOLD` 回写 `.fde/02-repo-map.md`，绝不误删 | **输出删改清单 + `HOLD` 保护表后强制停机等人工确认**；严禁跨客户复用会话 |
| **8** | **`fde-adversarial-verify`** | Loop 1 & 2 & 3（战场 6） | 待审 Diff / 候选方案 A&B<br>`.fde/01-outcome-spec.md`<br>`.fde/04-baselines.md`<br>`.fde/evals/golden-cases.json` | 实锤缺陷报告 / 盲法消融记分卡 / 生产验收单<br>更新 `.fde/state.md`（`last_verified_sha`） | 通过且无实锤缺陷 → 停在 `merge-ready` 或进入生产交接；发现实锤缺陷 → `fde-feedback-flywheel` | 任一可复现实锤缺陷或盲测未过预注册剪枝线 → 打回修复并把错题送入 `fde-feedback-flywheel` | **无真实复现命令与报错输出的风格猜测一律丢弃**；盲测严禁元词泄漏；终点强制停在 `merge-ready` 由人类合入 |
| **9** | **`fde-feedback-flywheel`** *(新增)* | Loop 2 & 3 中枢（自免疫与反哺） | Loop 1 熔断记录 / 人工第 2 次纠偏 / #8 实锤报告 / Shadow Mode 失败日志<br>`.fde/05-incidents-and-lessons.md` | 更新 `.fde/05-incidents-and-lessons.md`<br>生成最小 `bad/` & `good/` 夹具草案<br>追加脱敏用例至 `.fde/evals/golden-cases.json`<br>生成三次法则脱敏反哺包草案 | 需编译硬门禁 → `fde-prose-to-lint`<br>需清理旧散文 → `fde-context-hygiene`<br>项目结案达三次法则 → 输出底座 PR 清单 | 属于偶发一次性笔误（`repeat_count == 1` 且非高危安全项）→ 仅登记观察，**禁止过度造规则** | **防过度免疫闸门**：仅对 `repeat_count >= 2`、红区安全事故或线上 Shadow 失败簇触发规则编译；任何跨客户底座反哺前**强制停机做 PII/客户专有名词脱敏审计** |

### 4.2 两个新增核心 Skills 的精确设计规格

#### 新增 Skill A：`03-skills/fde-repo-archaeology/SKILL.md`
- **渊源融合**：承接 `@poteto/how`（深度代码库架构拆解与 Gotchas 挖掘，保护主上下文窗口不被老仓垃圾污染）+ FDE 战场 1 的「30 分钟老仓考古 + 真实脏数据探测脚本」。
- **核心 4 步协议**：
  1. **只读隔离巡检**：严禁修改任何业务文件；依次核验构建配置（`package.json` / `pyproject.toml` / `Cargo.toml` / `go.mod` / `Dockerfile` / CI）、实跑构建与测试命令（记录真实耗时与报错，不猜）。
  2. **Git 脆弱区挖掘**：执行 `git log --no-merges -n 200` 统计高频改动与 `fix|bug|revert|hotfix` 热点文件，标出“一碰就炸”的雷区。
  3. **脏数据画像探测**：针对用户提供的脱敏样本（存放于 `.fde/local/raw-samples/`），生成只读一次性探查脚本统计空值率、编码/日期异常与离群字段，严禁将明文样本写入 Git 追踪文件。
  4. **双工件落盘**：写出结构化 `.fde/02-repo-map.md`（含显式 `HOLD` 平台怪癖表）、脱敏后的 `.fde/evals/golden-cases.json` v0 草案，以及 `.fde/local/client-context-switch-card.md`，并更新 `.fde/state.md`。

#### 新增 Skill B：`03-skills/fde-feedback-flywheel/SKILL.md`
- **渊源融合**：承接 `@poteto/brainmaxxing`（极简持久化自改进防腐烂）+ `poteto/noodle`（反馈循环编排）+ `JakeSwinford/jstack/make-it-impossible`（Git 错题自动化消灭）+ `epistex-dev/poteto-kit`（`review-comment-to-rule` + `guardrail-fixtures`）+ FDE 三次法则（Rule of Three）。
- **核心 5 步协议**：
  1. **信号摄取与去重聚类**：读取失败来源（Loop 1 第 3 轮熔断日志、人工第 2 次纠偏、`fde-adversarial-verify` 实锤缺陷、Shadow Mode 失败 Trace 或本周 `git log`），在 `.fde/05-incidents-and-lessons.md` 中检索是否已有同类记录并递增 `repeat_count`。
  2. **免疫资格判定（防过度工程化）**：
     - 满足「`repeat_count >= 2`」或「红区安全/数据完整性事故」或「线上高频失败簇」→ **进入 Step 3 强制免疫**；
     - 否则仅记录观察，不盲目造新 Lint。
  3. **最小复现双夹具 + Eval 回灌**：为每条达标错题同时生成最小违规样本（`.fde/guardrail-fixtures/bad/`）与正确替代写法（`.fde/guardrail-fixtures/good/`），并将彻底脱敏的回归用例追加进 `.fde/evals/golden-cases.json`（标记 `source_incident`）。
  4. **闭环派发**：按 L1–L7 规则落点矩阵，将可机械化项派发给 `fde-prose-to-lint`（编译规则 + 跑 `test-guardrails.sh` 双断言自证），随后派发 `fde-context-hygiene` 清理被替代的旧散文并同步 `.fde/state.md`。
  5. **三次法则底座反哺（Macro Flywheel）**：在项目收尾或某通用模式 `rule_of_three_count >= 3`（或跨项目明显共性）时，触发**脱敏抽离停机门禁**——逐行核查零客户名词、零业务私有口径、零凭据后，输出可直接合入个人 FDE 底座（`05-templates/closed-loop-kit/` 或新 Skill）的反哺清单。

### 4.3 原有 7 个 Skills 接入 `.fde/` 总线的增量升级要点

原有 7 个 Skills 的核心协议与停机门禁全部保留，已完成**轻量标准化接口接入**（每份增加约 10–15 行，严禁膨胀破坏高信噪比）：
- 每个 Skill 增加标准 `## 工件总线契约（.fde/ I/O）` 小节，明确写出上表中的 `Reads`、`Writes`、`Next Skill` 与 `Loop-Back Target`；
- 若目标仓库尚未初始化 `.fde/`（例如 Gear 1 极简模式或临时裸跑），优雅降级为在对话中直接输出对应结构化 Markdown，**绝不因缺少 `.fde/` 而报错卡死**；
- `fde-pstack-router` 同步纳入 `fde-repo-archaeology` 与 `fde-feedback-flywheel`（升级为 **9-Skill 总调度表**），并在进入时优先读取 `.fde/state.md` 的 `gear` 与 `stage` 自动判断当前档位与下一步路由。

---

## 五、可执行闭环工程引擎规格与实测 CLI 契约

全部闭环引擎脚本与基础夹具已交付在 **`05-templates/closed-loop-kit/`**，同时 **`05-templates/guardrails/verify-loop.sh`** 已向后兼容升级至 v2.0。全部 Bash 脚本兼容 **macOS Bash 3.2+** 与 Linux（不用关联数组），全部 Python 脚本 **零第三方依赖（仅 Python 3.9+ 标准库）**。

### 5.1 `05-templates/closed-loop-kit/` 精确目录清单（共 14 个文件）

```text
05-templates/closed-loop-kit/
├── fde-init.sh                          # 一键闭环初始化引擎（chmod +x）
├── test-guardrails.sh                   # 坏必红 + 好必绿门禁自证引擎（chmod +x，初始化时落盘至 scripts/ 与 .fde/guardrail-fixtures/）
├── eval-runner.py                       # 零依赖黄金集回归 & 盲法消融记分引擎（chmod +x，初始化时落盘至 scripts/ 与 .fde/evals/）
├── state.md.template                    # .fde/state.md 标准初始模板
├── incidents-and-lessons.md.template    # .fde/05-incidents-and-lessons.md 初始模板
├── sample-golden-cases.json             # 脱敏黄金集示例（可直接被 eval-runner.py run 跑通）
├── sample-ablation-input.json           # 盲法消融评分示例（可直接被 eval-runner.py score-ablation 跑通）
└── guardrail-fixtures/
    ├── manifest.json                    # 夹具规则映射清单
    ├── bad/                             # 最小违规样本（TS + Python，覆盖跨层导入/裸catch/无超时/硬编码密钥）
    │   ├── bad-cross-layer.ts
    │   ├── bad-swallow-catch.ts
    │   ├── bad-no-timeout.py
    │   └── bad-hardcoded-secret.py
    └── good/                            # 成对合规样本
        ├── good-acl-service.ts
        └── good-timeout-client.py
```

### 5.2 四大核心引擎 CLI 与退出码契约

#### 引擎 1：`fde-init.sh`（一键在目标客户仓初始化闭环骨架）
- **CLI 接口**：
  ```bash
  ./fde-init.sh --target <client-repo-dir> [选项]
    --target <dir>       目标客户仓库根目录（必填）
    --gear <1|2|3>       启动挡位：1=极简PoC / 2=标准闭环(默认) / 3=全量飞轮
    --client <slug>      客户/项目标识（默认取 --target 目录名）
    --stack <type>       技术栈：auto(默认) | ts | py | python | mixed
    --dry-run            仅预览将创建的目录与文件，不写入磁盘
    --force              允许覆盖已存在的模板文件（永不覆盖客户业务源码）
    -h, --help           显示中文帮助
  ```
- **核心行为契约**：
  1. **防覆盖安全**：目标已存在 `AGENTS.md`、`.fde/state.md` 或 `scripts/verify-loop.sh` 时默认跳过并告警，仅 `--force` 覆盖；**绝不修改客户业务源码文件**。
  2. **按 Gear 分层初始化**：
     - `Gear 1`：仅落 `AGENTS.md`（≤120 行）、`scripts/verify-loop.sh`、`.fde/state.md`、`.fde/01-outcome-spec.md`、`.fde/local/client-context-switch-card.md` 与 `.gitignore` 规则。
     - `Gear 2`（默认）：在 Gear 1 基础上落齐 `.fde/02-repo-map.md`、`03-boundary-contract.md`、`04-baselines.md`、`05-incidents-and-lessons.md`、`guardrails/ast-grep-rules.yml`、`guardrails/dependency-cruiser.cjs`（TS/mixed）、`scripts/test-guardrails.sh` 与 `.fde/guardrail-fixtures/`（同步保留 `.fde/guardrail-fixtures/test-guardrails.sh` + 成对样本）。
     - `Gear 3`：在 Gear 2 基础上再落齐 `scripts/eval-runner.py`、`.fde/evals/eval-runner.py`、`.fde/evals/golden-cases.json`、`guardrails/ablation-eval-template.md`、`guardrails/fde-stage-gates-checklist.md`。
  3. **幂等 `.gitignore` 注入**：检查目标 `.gitignore`，使用定界注释 `# >>> fde-closed-loop >>>` … `# <<< fde-closed-loop <<<` 追加 `.fde/local/`，重复执行绝不产生重复行。
- **退出码**：`0` 成功；`1` 运行错误；`2` 参数错误。

#### 引擎 2：`test-guardrails.sh`（造红自证引擎：证明门禁不是假绿）
- **CLI 接口**：
  ```bash
  ./test-guardrails.sh [选项]
    --root <dir>          仓库根目录（默认当前目录）
    --rules <yml>         ast-grep 规则 YAML 路径（兼容别名: --ast-rules）
    --fixtures <dir>      夹具目录（含 manifest.json、bad/、good/，默认 .fde/guardrail-fixtures）
    --require-sg          要求必须安装 sg/ast-grep，缺失时直接 FAIL（兼容别名: --strict）
    --inject-bug          启用故障注入反空转自检（等价环境变量 INJECT_BUG=1）
    -h, --help            显示中文帮助
  ```
- **双断言自证逻辑（必须全部成立才 exit 0）**：
  1. 逐项读取 `manifest.json`（装有 `sg` 时跑真 `sg scan`，未装 `sg` 时在非 `--require-sg` 下走内置零依赖结构校验引擎）：
     - **BAD 断言（必须造红）**：对 `bad/<file>` 扫描**必须命中预期 `rule_id`**；若零命中 → 判定 `FAIL (FALSE_GREEN: 门禁漏拦)`！
     - **GOOD 断言（必须放行）**：对 `good/<file>` 扫描**必须零命中预期 `rule_id`**；若命中 → 判定 `FAIL (FALSE_POSITIVE: 门禁误杀)`！
     - **`--inject-bug` 反空转自检**：主动注入假绿/误杀故障，验证测试引擎本身能准确捕获并返回 `[SELFTEST: PASS]`。
  2. 汇总输出每条规则的 `RULE_ID | BAD(RED?) | GOOD(GREEN?) | RESULT` 结构化表格。
- **退出码**：`0` 全部自证（及 `--inject-bug` 反空转自检）通过；`1` 存在假绿、误杀、缺必需 `sg` 或自检失败；`2` 参数/清单/规则文件缺失。

#### 引擎 3：`eval-runner.py`（零依赖黄金集回归 + 盲法消融记分引擎）
- **CLI 接口**：
  ```bash
  python3 eval-runner.py run \
    --cases .fde/evals/golden-cases.json \
    [--cmd "python3 app_cli.py" | --predictions preds.jsonl] \
    [--baseline .fde/evals/baseline-report.json] \
    [--min-pass-rate 0.90] \
    [--timeout 30] \
    [--out .fde/local/eval-latest.json]     # 兼容别名: --output

  python3 eval-runner.py score-ablation \
    --input blind-scores.json \             # 兼容别名: --scores
    [--min-delta 2.0] \                     # 兼容别名: --min-median-delta
    [--max-verbosity-ratio 1.35] \
    [--fail-on-prune] \
    [--out .fde/local/ablation-scorecard.md] # 兼容别名: --output
  ```
- **核心算法契约**：
  1. **`run` 子命令**：
     - 支持 `--predictions <jsonl>`（离线评判）、`--cmd "<command>"`（stdin JSON 驱动外部命令）或内置 `sample_output` 自检；
     - 内置 4 类确定性断言：`exact`、`contains_all`、`regex`、`json_keys` + 全局 `must_not_contain` 负向拦截 + P50/P95 延迟统计；
     - 若传入 `--baseline`：检测「基线 PASS 但本次 FAIL」的回归项（**Regression Guard**）；通过率低于 `min_pass_rate` 或出现回归即 `exit 1`。
  2. **`score-ablation` 子命令（严格编码土豆姐 7 条盲法铁律 + `poteto-kit` 强证据契约）**：
     - 读取成对双遍评测数据（`forward_winner` / `reversed_winner`、`scores_by_arm`、`probe_regressions`、`token_or_char_lengths`、`transcript_leaks`、`itt_total_assigned` 与证据字段）；
     - **抗位置偏置**：顺逆两遍胜者翻转 → 自动记为 `TIE`；
     - **防泄漏与强证据校验**：存在禁用元词（`eval/judge/rubric/score/compare`）或 `transcript_leaks > 0` → 判 `INVALID (LEAK_DETECTED)` 并 `exit 1`；强制校验 `score > 3` 必附 ≤300 字原文直引或产物路径、`score < 10` 必附定位 `failure_reason`；
     - **冗长偏置告警**：胜出臂平均长度超过对照臂 `max_verbosity_ratio`（默认 1.35x）时在记分卡标 `WARNING: VERBOSITY_BIAS`；
     - **预注册剪枝裁决**：按 ITT 全量计算各臂中位数；大文本/复杂方案仅在 `median_delta >= min_delta`（默认 `2.0`）**且** `probe_regressions == 0` 时判 `GO (KEEP)`，否则判 `NO-GO (PRUNE)`（搭配 `--fail-on-prune` 返回 `exit 1`）。

#### 引擎 4：`05-templates/guardrails/verify-loop.sh`（v2.0 对接契约）
在 100% 保留 v1 全部 flags（`--root`、`--ci`、`--strict-git`、`--skip-tests`、`--with-eval`、`--ast-rules`、`--dep-config`）的基础上，已落地 4 项闭环对接能力：
1. **`AGENTS.md` 行数红线检查**：自动统计根 `AGENTS.md` 行数（阈值可用 `FDE_AGENTS_MAX_LINES` 覆盖，默认 `120`）；超过 120 行时，本地模式输出 `WARN` 提示运行 `fde-context-hygiene`，**`--ci` 严格模式直接 `FAIL` 拦截**。
2. **门禁造红自证接入（`--with-guardrail-self-test`）**：显式传入该参数、或在 `--ci` 模式下探测到 `scripts/test-guardrails.sh` / `.fde/guardrail-fixtures/test-guardrails.sh` 时，自动执行造红自证并纳入总 PASS/FAIL 统计。
3. **`--with-eval` 自动发现 `.fde/evals/`**：若未设置 `FDE_EVAL_CMD`，自动探测 `.fde/evals/eval-runner.py`（或 `scripts/eval-runner.py`）+ `.fde/evals/golden-cases.json` + `.fde/evals/baseline-report.json`（可选配合 `FDE_EVAL_TARGET_CMD` / `FDE_EVAL_PREDICTIONS`）。
4. **状态账本回写（`--update-state`）**：执行完毕后安全更新 `.fde/state.md` frontmatter 中的 `last_verified_sha`、`last_verified_patch_id`（`git diff | git patch-id`）、`last_verified_status`、`agents_md_lines` 与 `updated_at`，并向流水表顶部追加 1 行（自动裁剪保留最近 5 行），实现 Loop 1 → Artifact Bus 自动闭合。

---

## 六、防“过度工程化”的渐进启动挡位（Gear 1 / Gear 2 / Gear 3）

严格践行 `@poteto` 的 **“Start with nothing — 先裸跑观察失败模式，同错犯两次再固化，绝不让 1 天 PoC 背上 6 个月大厂基建”**。FDE 在客户现场按项目阶段与客观信号换挡，**严禁一进门就强开 Gear 3**。

| 维度 | **Gear 1：极简闭环**<br>（1 天探路 / 弱模型 / 首次接触客户） | **Gear 2：标准闭环（默认）**<br>（72h 垂直切片 → 2–4 周核心开发） | **Gear 3：全量自免疫飞轮**<br>（生产上线 / 高危写操作 / 多客户并发） |
| :--- | :--- | :--- | :--- |
| **适用场景** | 需求极度模糊、1–2 天验证想法真伪、或客户内网仅允许弱推理模型 | 方向已对齐，开始在客户真实脏数据上开发核心模块并持续迭代 | 准备接真实生产流量（Shadow Mode）、涉及核心库写入/资金权限、或同时并行 ≥2 个客户仓 |
| **启用的 `.fde/` 工件** | `state.md`<br>`01-outcome-spec.md`<br>`local/client-context-switch-card.md` | Gear 1 全部 +<br>`02-repo-map.md`<br>`03-boundary-contract.md`<br>`04-baselines.md`<br>`05-incidents-and-lessons.md`<br>`guardrail-fixtures/` | Gear 2 全部 +<br>`evals/golden-cases.json`<br>`evals/eval-runner.py`<br>`evals/baseline-report.json` |
| **启用的硬门禁** | `AGENTS.md`（≤120 行）+ `verify-loop.sh` 基础类型/Lint/Git 卫生 | + 红/黄/绿依赖边界 + `ast-grep` 防 Slop + `test-guardrails.sh` 造红自证 | + 黄金集回归 Eval + 盲法消融记分卡 + 异构搞崩实锤 + 5 阶段 Gate Checklist & Shadow Mode |
| **建议启用 Skills** | `fde-reverse-interview` + 原子短 Prompt（最短可用五句） | 加上 `fde-pstack-router`、`fde-repo-archaeology`、`fde-boundary-architect`、`fde-prose-to-lint`、`fde-context-hygiene` | 全量 9 个闭环联动 Skills（含 `fde-delusional-refactor`、`fde-adversarial-verify`、`fde-feedback-flywheel`） |
| **升挡硬信号**（不靠感觉，满足任一即升挡） | → **升 Gear 2 信号**：① 客户签字认可方向准备做多周开发；② 同一类 AI 失误出现**第 2 次**；③ 代码开始接入客户旧系统/脏数据 | → **升 Gear 3 信号**：① 准备接客户真实生产流量或写操作；② 需做 10x 重构/两套核心方案难分胜负；③ 同一 FDE 同时维护 ≥2 个客户仓 | → **底座反哺信号**：同一类防护规则、ACL 适配器或 Eval 模式在第 2–3 个客户复现（触发 Rule of Three 脱敏抽离） |
| **严禁动作** | 禁止花半天写复杂 AST 规则或搭盲法消融框架 | 禁止在无基线、无测试锁的情况下触发 `fde-delusional-refactor` | 禁止未经 Shadow Mode 连续达标和 Kill Switch 演练就放开自动写库/自动合入 |

---

> **v2.0 落地状态**：本规范定义的 9 个闭环联动 Skills（`03-skills/`）、14 文件闭环引擎（`05-templates/closed-loop-kit/`）与 `verify-loop.sh` v2.0 均已全部落地并完成跨文件对账。延伸阅读：[`01-x-optimizations-and-pstack-synthesis.md`](01-x-optimizations-and-pstack-synthesis.md)（源码与 X 推文吸收清单）与 [`02-closed-loop-walkthrough.md`](02-closed-loop-walkthrough.md)（端到端实战推演）。
