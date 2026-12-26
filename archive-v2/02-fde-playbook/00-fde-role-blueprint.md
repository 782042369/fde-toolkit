# FDE（Forward Deployed Engineer）架构师与开发者能力蓝图及高频工作流地图

> 本文档是「FDE × AI-Native 工程化实战体系」的**核心能力与架构蓝图**。它定义现代 FDE（前线部署工程师）的工程本质、全生命周期六大核心战场、日常高频作战节奏，以及已与 Lauren Tan（`@poteto`）一手方法论及开源社区提炼融合落地的全套可执行工具资产规格（详见 [`01-poteto-to-fde-mapping.md`](01-poteto-to-fde-mapping.md) 与 [`02-daily-and-project-sop.md`](02-daily-and-project-sop.md)）。

---

## 1. FDE 的本质定位：为什么不是外包、售前、纯研发或咨询

### 1.1 现代 FDE 范式的演化（Palantir → OpenAI / Anthropic）

2025–2026 年，企业级 AI 落地的核心瓶颈已从「模型智力上限」彻底转移到「**部署鸿沟（Deployment Gap）**」：基础模型和 Agent 框架迅速商品化，但超过 90% 的企业 PoC 死在通往生产的路上——因为通用模型一旦撞上客户现场的脏数据、无文档旧系统、复杂权限体系和零容错业务流程，立刻失灵。

为了填平这道鸿沟，Palantir 首创的 FDE（Forward Deployed Engineer）模式被 OpenAI、Anthropic 及头部企业 AI 团队全面吸收并演化出新的工程范式：

| 范式来源 | 核心分工/定位 | 工程发力点 | 对本体系的核心启发 |
| :--- | :--- | :--- | :--- |
| **Palantir（Echo / Delta 模型）** | **Echo**（部署战略师）穿透业务痛点、对齐干系人；**Delta**（前线工程师）深入现场写生产代码、建模 Ontology | 脏数据治理、统一本体层（Ontology）、把客户现场部署视为 **R&D 而非交付成本（COGS）** | FDE 必须身兼半个 Echo 与完整的 Delta：既能反向审问需求，又能把一次性的现场补丁抽象回通用底座 |
| **OpenAI（Enterprise FDE）** | 嵌入头部企业核心业务流，将高价值人工瓶颈转化为规模化 LLM/Agent 流水线 | **Eval-Driven Development（评测驱动开发）**、批量异步管线、延迟/Token 成本治理、向核心研发反哺失败案例 | 面对概率性系统，「感觉效果不错」毫无意义；评测集（Eval Suite）就是新一代的集成测试 |
| **Anthropic（Applied AI / FDE）** | 在封闭企业环境中构建高可靠、受控权限的 Agentic 系统 | **MCP 工具边界设计**、结构化输出/强类型约束、防御性 Agent 架构（熔断器、权限继承、HITL 人工审批门禁） | 永远不要信任模型自觉遵守自然语言规则；必须用确定性代码护栏包住概率性模型 |

**AI-Native 时代的超级个体 FDE 定义**：
在 AI 编程工具（Claude Code / Cursor / Codex / Antigravity）把「代码生成边际成本」压到接近零之后，一名高阶 FDE 架构师+开发者的本质是：

> **直面客户模糊痛点 → 现场快速架构定界 → 驾驭 AI 高速原型与重构 → 用确定性护栏建立高信任验证闭环 → 生产级可观测交付并反哺通用底座。**

### 1.2 边界辨析：FDE 与相邻岗位的硬核差异

如果岗位边界不清，FDE 极易退化成「背锅驻场外包」或「只画 PPT 的售前」。下表用硬性交付指标划清边界：

| 对比维度 | 传统外包 / 驻场实施 | 售前 SE（Solutions Engineer） | 纯后端 / 平台研发 | 管理咨询 / 业务分析师 | **现代 FDE（架构师 + 开发者）** |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **核心产出物** | 按 SRS 写出的定制代码 | 演示 Demo、标书、PoC PPT | 高并发/高可用内部抽象服务 | 调研报告、流程改造建议 | **运行在客户真实数据上的生产级系统 + 可复用平台抽象** |
| **面对模糊需求** | 等需求文档签字，签啥做啥 | 顺着客户胃口做漂亮 Demo | 拒绝模糊需求，等 PRD 评审 | 产出更长的文档和访谈纪要 | **现场反向穿透（Reverse Interview），48 小时内用可运行切片反证需求真伪** |
| **技术债态度** | 验收完就跑，不管死活 | Demo 跑完即扔 | 追求完美设计，排期按季度 | 不碰代码 | **分层治理：核心契约与防腐层零妥协，外围胶水可快速推翻重写** |
| **客户关系** | 甲乙方指令服从 | 促单与技术背书 | 几乎不见客户 | 汇报与建议 | **对真实业务结果（Outcome）负责的嵌入式联合工程负责人** |
| **项目结束后** | 人走茶凉，代码烂在客户仓 | 移交给交付团队 | 长期维护同一代码库 | 交付 PPT 结案 | **完成可观测交接 + 提炼 20%-40% 共性模式反哺内部底座/工具箱** |

### 1.3 为什么 FDE 天然需要「Anti-Slop / Trust Pyramid」工程哲学

AI 编码赋予了 FDE 过去无法想象的单兵吞吐量（1 个人一周写出过去 5 人团队一个月的原型），但也放大了 FDE 最致命的职业风险：**AI 生成垃圾代码（AI Slop）在高压交付期引发的系统性雪崩**。

* **传统交付的死法**：写代码太慢，客户等不及，项目被砍。
* **AI 时代 FDE 的新死法**：写代码太快，前三天 Demo 惊艳全场，第两周业务规则一改、客户脏数据一灌，整个仓库全是 AI 堆出来的隐式耦合、重复逻辑、脆弱 Prompt 和过时的 Markdown 规则说明，人类已经完全看不懂自己交付的代码，连修一个字段都会引发连锁雪崩。

因此，FDE 引入 `@poteto`（Lauren Tan）所代表的 **Trust Pyramid（信任倒金字塔）、Reverse Interview（反向采访）、Delusional Refactoring（极限目标重构）、Context Hygiene（上下文卫生）** 方法论，不是为了「玩转最新 AI 技巧」，而是为了解决一个生死命题：**如何在按周计的极限交付周期内，让 AI 高速产出的代码具备生产级可信度与长期可维护性。**

---

## 2. FDE 全生命周期 6 大核心战场

一个典型的企业级 AI FDE 交付周期通常为 **4–8 周**（从首次进场到生产验收与能力回流）。其全部高价值工作可严格收束为以下 **6 大核心战场**。

```mermaid
flowchart LR
    B1["战场 1: 模糊需求穿透<br/>Discovery & Reverse Interview"]
    B2["战场 2: 架构定界与防腐<br/>Boundaries & Anti-Slop"]
    B3["战场 3: 极限原型与 10x 重构<br/>Rapid Proto & Delusional Refactor"]
    B4["战场 4: 自动化信任护栏<br/>Trust Pyramid & CI Gates"]
    B5["战场 5: 多项目上下文卫生<br/>Context Hygiene"]
    B6["战场 6: 生产交接与沉淀<br/>Handover & Productization"]

    B1 -->|"目标契约 + 验收基线"| B2
    B2 -->|"模块边界 + ACL 契约"| B3
    B3 -->|"垂直切片 + 架构重塑"| B4
    B4 -->|"可信变更 + 回归门禁"| B6
    B5 -.->|"全程贯穿: 防止上下文腐烂"| B2
    B5 -.->|"全程贯穿: 隔离多客户仓污染"| B3
    B5 -.->|"全程贯穿: 文档规则降维为门禁"| B4
    B6 -->|"失败案例与底座抽象反哺"| B1
```

---

### 战场 1：客户模糊需求穿透与目标对齐（Discovery & Reverse Interview）

> **核心任务**：把客户一句含糊的愿望（“用 AI 帮我们自动审合同/做周报/查工单”），在 24–72 小时内拆解为**有边界、可量化、可证伪的工程目标契约**，并挖出客户自己都没说出口的暗数据与隐性审批流。

| 维度 | 具体工程定义 |
| :--- | :--- |
| **输入（Input）** | 客户高层口头愿景、散落的 Excel/PDF/邮件样例、历史遗留系统权限、充满矛盾的多部门访谈记录 |
| **输出（Output）** | 1. **1 页纸目标契约（Outcome Spec）**：明确做与不做（Non-goals）、端到端成功指标（准确率/耗时/人工介入率）<br>2. **数据与系统考古清单（Archaeology Map）**：真实数据源、字段脏度报告、鉴权与网络隔离约束<br>3. **黄金样例集 v0（Golden Dataset，至少 15–30 条真实脱敏样本，含边界/刁钻案例）** |
| **最大痛点** | 1. 客户自己也说不清验收标准，只说「先做出来看看」<br>2. 业务方给的是「理想样例」，真实生产环境里 40% 是残缺字段、非标命名和例外流程<br>3. 工程师过早陷入「怎么实现（How）」，没对齐「业务终态（What）与失败代价（Cost of Error）」 |
| **AI 杠杆点** | 1. **反向采访（Reverse Interview）**：让 AI 扮演尖锐架构师，在写第一行代码前先向你（和通过你向客户）连续追问架构盲区、数据异常和回退路径，直到歧义清零<br>2. **快速数据考古脚本**：用 AI 10 分钟生成只读探测脚本，对客户给的 CSV/DB/API 做分布统计、空值率、编码异常和脏格式扫描，用真实数据反拍客户假设<br>3. **样例驱动规格反推**：把 20 条真实客户工单/文档丢给 AI，反推出结构化 Schema 与隐性业务规则清单，拿去给业务方打勾确认 |

**关键决策框架：需求穿透「五问门禁」（未答清不写业务代码）**
1. **误判代价矩阵**：假阳性（放过错误）和假阴性（误杀正确）哪个代价更高？决定系统必须用「自动执行」还是「HITL 人工复核」。
2. **真实基线（Baseline）**：目前人类做这件事耗时多久、出错率多少？没有基线就无法验收。
3. **脏数据真相**：拿到了**真实生产脱敏样本**还是业务方手编的 Demo 数据？没看到真实脏数据前，绝不承诺准确率。
4. **写操作半径**：系统是只读分析，还是会写入客户核心数据库/ERP/发外部消息？只要涉及写操作，必须提前设计幂等与审批门禁。
5. **Kill Switch（紧急回退）**：AI 挂了、超时了或胡说八道时，业务流程怎么 1 分钟切回人工？

**已落地的 Poteto / 社区方法论接口**：承接 `@poteto` 的「把目标而非工序交给 AI」与「Reverse Interview（反向采访）」原始工作流，已固化为 [`fde-reverse-interview`](../03-skills/fde-reverse-interview/SKILL.md) 与 [`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ①②）。

---

### 战场 2：系统架构定界与防腐蚀设计（Architecture Boundaries & Anti-Slop Design）

> **核心任务**：在 AI 开始大规模生成代码之前，由人类架构师先划定**硬边界**——决定哪些部分是必须严防死守的核心域与契约层，哪些部分允许 AI 快速试错甚至整块重写，防止客户遗留系统的腐烂结构反噬新代码库。

| 维度 | 具体工程定义 |
| :--- | :--- |
| **输入（Input）** | 战场 1 产出的目标契约、数据考古清单、客户现有技术栈与合规/网络边界 |
| **输出（Output）** | 1. **架构边界图（System Boundary & ACL Spec）**：明确核心域、防腐层（Anti-Corruption Layer）、工具/MCP 接口契约、外部副作用边界<br>2. **数据结构/本体契约（Typed Schema / Ontology）**：强类型的请求/响应/领域对象定义（TypeScript/Zod、Python/Pydantic、OpenAPI/JSON Schema）<br>3. **可抛弃 vs 不可妥协分层清单（Core vs Disposable Map）** |
| **最大痛点** | 1. 让 AI 直接在无边界的空白仓里自由发挥，3 天后代码长成一团跨层调用、状态散落的意大利面<br>2. 客户老系统命名混乱、接口朝令夕改，直接把旧结构耦合进核心业务逻辑，导致后期牵一发而动全身<br>3. 把概率性逻辑（LLM 推理）与确定性逻辑（鉴权、计费、状态机流转、权限校验）搅在同一个函数里 |
| **AI 杠杆点** | 1. **边界方案快速推演**：给定约束，让 AI 并行输出 2–3 套架构切分方案并做「变更爆炸半径」压力测试<br>2. **契约优先脚手架生成**：人类锁死 Schema / Interface / Directory Layout 后，由 AI 自动生成类型定义、Mock Server 和契约测试骨架<br>3. **依赖边界静态扫描**：借助依赖图工具 / Lint 规则（如 `eslint-plugin-boundaries` / `import-linter`），从第一天就物理禁止 AI 写出跨层非法引用 |

**关键决策框架：FDE 架构三区隔离原则（防 Slop 铁律）**
1. **红色核心区（确定性、强类型、严审查）**：权限 RBAC、计费/交易状态机、写入外部系统的 Adapter、数据脱敏与安全护栏。——*原则：人类定契约，AI 实现必须附带 100% 边界单测，禁止 AI 擅自绕过类型检查。*
2. **黄色防腐层（ACL / Ontology / MCP 工具层）**：专门吸收客户老系统的丑陋字段、奇葩编码、不稳定分页与限流重试。——*原则：所有脏数据在 ACL 出口处被清洗、校验并转换为统一领域对象，严禁泄漏进内部逻辑。*
3. **绿色探索区（Prompt / Agent 编排 / 前端交互切片）**：业务工作流编排、Prompt 策略、UI 展示层。——*原则：强解耦、低耦合度、随时可整块删除重写（Disposable），靠 Eval 和端到端契约保护。*

**已落地的 Poteto / 社区方法论接口**：承接 Poteto 信任倒金字塔最底层 **Codebase Architecture（代码库架构是最强护栏）**，已固化为 [`fde-boundary-architect`](../03-skills/fde-boundary-architect/SKILL.md) 与 [`dependency-cruiser.cjs`](../05-templates/guardrails/dependency-cruiser.cjs)。

---

### 战场 3：极限速度原型与 10x 重构（Rapid Prototyping & Delusional Refactoring）

> **核心任务**：以**垂直切片（Vertical Slice）**在 3–5 天内打通「真实数据 → 核心处理 → 客户可见界面/输出」全链路验证价值；在原型跑通、需求真伪被证实后，立刻果断启动 **10x 级重构与消融清理**，绝不带着 PoC 的屎山直接上生产。

| 维度 | 具体工程定义 |
| :--- | :--- |
| **输入（Input）** | 锁定的接口契约、黄金样例集 v0、明确的垂直切片目标（端到端单场景闭环） |
| **输出（Output）** | 1. **可运行的垂直切片（Vertical Slice PoC）**：跑在真实脱敏数据上，客户可直接点击/验证<br>2. **重构后的生产级模块**：消除 PoC 阶段的补丁堆叠、重复胶水与性能/Token 瓶颈<br>3. **盲法对比/消融报告（Ablation / Benchmark Diff）**：证明新架构/新策略在准确率、延迟、成本或代码复杂度上显著优于旧版 |
| **最大痛点** | 1. **水平分层陷阱**：前两周都在搭“通用底座”和“抽象框架”，客户什么都看不到，方向错了都不知道<br>2. **增量打补丁诅咒**：原型通过后，迫于进度在脏原型上不停叠 `if/else` 和特殊兜底，陷入局部最优陷阱<br>3. **盲目重构翻车**：让 AI 大刀阔斧重构时没有测试和消融基准，结果代码变“优雅”了，隐蔽的业务边缘逻辑全丢了 |
| **AI 杠杆点** | 1. **目标导向委托（Goal-Oriented Delegation）**：只给 AI 终态验收标准和契约，不微操每一步代码实现，最大化模型规划能力<br>2. **Delusional Prompting（妄想式极限压迫重构）**：在原型跑通并建好测试锁之后，用 10x 性能/极简代码量/零冗余等极限目标逼迫 AI 跳出渐进式小修小补，提出彻底的架构简化或算法跃迁<br>3. **多分支并行探索与消融（Parallel Worktrees + Blind Eval）**：用 git worktree 并行跑 2–3 套方案，在同一套黄金集和客观指标下盲测优胜者，丢弃败者 |

**关键决策框架：「何时该冲刺 PoC vs 何时该 Delusional Refactoring」**
* **冲刺模式（Sprint Mode）触发条件**：业务假设尚未被客户用真实数据验证。此时追求 **TTFV（Time to First Value）< 72 小时**，允许硬编码次要配置，但**绝不破坏战场 2 划定的核心契约与 ACL 边界**。
* **重构门禁（Refactor Gate）触发条件**：以下任一信号出现，必须停下加新功能，执行一次受控的 Delusional Refactoring：
  1. 同一段业务逻辑为了适配客户新规则，已经出现 3 处以上的 `if (client_case_x)` 特判；
  2. 单次 Agent 执行链延迟 > SLA 的 2 倍，或 Token 成本超预算 3 倍；
  3. AI 改一个 Bug 引入一个新 Bug（回归震荡）。
* **反翻车保险栓**：启动极限重构前，**必须先冻结外部契约测试 + 黄金集 Eval 基线**；重构方案必须通过全部既有测试且指标不退化，否则一键 `git reset`。

**已落地的 Poteto / 社区方法论接口**：承接 `@poteto` 的 **Delusional Prompting**、社区 `/be-delusional` 技能及 **盲法消融评估（Ablation Evaluation）**，已附带「测试锁与边界防破坏护栏」固化为 [`fde-delusional-refactor`](../03-skills/fde-delusional-refactor/SKILL.md)。

---

### 战场 4：高信任自动化护栏建设（Trust Pyramid：类型/Lint/契约测试/运行时验证/CI 门禁）

> **核心任务**：把人类工程师的审查精力和经验教训，最大限度地**下沉为机器自动执行的确定性门禁**，建立一条让 AI 自己能「写代码 → 跑检查 → 看报错 → 自修复」的闭环流水线（Closing the Loop），把人工 Code Review 从「找拼写和低级 Bug」解放到「只审架构、安全与业务逻辑」。

| 维度 | 具体工程定义 |
| :--- | :--- |
| **输入（Input）** | 架构边界规范、客户高频踩坑规则、黄金评测集、安全与合规要求 |
| **输出（Output）** | 1. **五层自动化信任金字塔配置**：强类型检查（Strict TS / Pyright / Mypy）+ 自定义 Lint / AST-grep 规则 + 契约与集成测试 + AI Eval 回归套件 + CI/Pre-commit 门禁<br>2. **AI 自闭环验证命令（One-Command Verify Loop）**：单条命令（如 `make verify` / `pnpm verify`）在 60 秒内返回机器可读的结构化报错，供 Agent 自动修复<br>3. **确定性运行时护栏（Runtime Guardrails）**：Schema 校验、最大步数/预算熔断、敏感信息脱敏、写操作 HITL 审批拦截 |
| **最大痛点** | 1. 团队把所有规范都写在越来越长的 `CLAUDE.md` / `AGENTS.md` 里，指望 LLM 每次自觉遵守——结果模型上下文一长就开始无视软规则<br>2. 客户现场节奏太快，没有自动化测试，每次发版靠「人工点一遍」，越到后期越不敢改代码<br>3. LLM 输出具有概率性，传统 `assert a == b` 测不住幻觉、格式漂移和准确率退化 |
| **AI 杠杆点** | 1. **Prose-to-Lint 自动编译**：定期审计项目里的自然语言规范（Markdown Rules），凡是能被 AST、正则、类型系统或脚本判定的规则，直接让 AI 编译成 ESLint / Ruff / AST-grep 自定义规则或 CI 脚本，并删除原文<br>2. **高覆盖边界测试生成**：由 AI 针对 ACL 解析器、状态机、异常输入自动批量生成属性测试/契约测试与 Mock Fixture<br>3. **LLM-as-a-Judge + 确定性断言混合 Eval**：对结构化抽取/分类任务用确定性指标（F1/Exact Match/JSON Schema Valid），对生成类任务用固定 Rubric 的评测集自动化跑回归 |

**关键决策框架：规则归属决策表（该写进代码门禁，还是留在 Prose 文档？）**

| 规则特征 | 正确落点（Trust Pyramid 层级） | 典型 FDE 实例 |
| :--- | :--- | :--- |
| 涉及模块依赖方向、禁止跨层调用、数据流边界 | **L1 架构与目录隔离 + 依赖 Lint** | 禁止前端/Prompt 层直接导入客户底层 DB Client，必须经由 ACL/Service 层 |
| 涉及字段类型、必填/可选、命名约定、禁止 `any`、禁用危险 API | **L2 静态类型与自定义 Lint / AST-grep** | 禁止在日志中打印原始客户 Token/身份证号；所有外部 API 响应必须经过 Zod/Pydantic 校验 |
| 涉及业务正确性、API 兼容性、Agent 准确率与延迟 | **L3 自动化验证（单测 + 契约测试 + Eval）** | 30 条真实脱敏工单的抽取字段完整率 ≥ 95%，且 P95 延迟 < 8s |
| 涉及高层次设计品味、业务背景权衡、难以用静态规则表达的协作约定 | **L4 极简 Prose（AGENTS.md / CLAUDE.md）** | 「该客户财务部口径下“冲红单”不计入退货率，遇到歧义优先询问业务接口人」 |
| 涉及不可逆生产写操作、安全架构变更、商业风险取舍 | **L5 人类审查（Human Review）** | 生产库 Migration、权限模型改动、对客户外部系统自动发单开关 |

**已落地的 Poteto / 社区方法论接口**：落地 `@poteto` 的 **Trust Pyramid** 倒金字塔与社区 Markdown→ESLint/Ruff/AST-grep 规则编译实践，已固化为 [`fde-prose-to-lint`](../03-skills/fde-prose-to-lint/SKILL.md)、[`verify-loop.sh`](../05-templates/guardrails/verify-loop.sh) 与 [`ast-grep-rules.yml`](../05-templates/guardrails/ast-grep-rules.yml)。

---

### 战场 5：多项目切换与上下文卫生管理（Context Hygiene across Customer Repos）

> **核心任务**：FDE 经常在 2–3 个客户环境、内部底座仓、历史遗留仓之间高频切换。本战场的目标是消除「上下文腐烂（Context Rot）」——确保无论是你本人还是 AI Agent，在切进任意客户仓库后 **5 分钟内获得精准、无噪音、无过时误导的上下文**，且严防跨客户敏感信息与规则串味。

| 维度 | 具体工程定义 |
| :--- | :--- |
| **输入（Input）** | 多个异构客户代码仓、持续演进的 `AGENTS.md` / `CLAUDE.md` / `.cursor/rules`、会议纪要、历史踩坑记录、跨客户复用组件 |
| **输出（Output）** | 1. **精简高信噪比仓库入口文件**：每个客户仓严格受控的 `AGENTS.md` / `CLAUDE.md`（核心指令严格控制在 **≤120 行**，只放“不可由代码/Lint 推断”的硬事实）<br>2. **客户仓库切换卡（Customer Repo Context Card）**：标准化的环境入口、脱敏约定、当前阶段、活跃阻塞与验证命令清单<br>3. **定期上下文清淤报告（Hygiene Diff）**：列出被删掉的过期文档、被降维转成 Lint 的软规则、被归档的废弃实验分支 |
| **最大痛点** | 1. **屎山文档累积**：每踩一次坑就往 `CLAUDE.md` 追加一段“千万不要……”，两周后规则长达 2000 行且前后矛盾，直接毒害 AI 推理质量并白烧 Token<br>2. **切仓失忆与误操作**：上午在客户 A（内网脱敏+PostgreSQL），下午切客户 B（公有云+MySQL+不同分支流），AI 带着旧记忆或人脑混淆直接发错命令/污染配置<br>3. **文档与代码脱节**：架构改了三次，README 和设计文档还停留在第一周，AI 读了过期文档按旧架构写出一堆幻觉代码 |
| **AI 杠杆点** | 1. **自动化上下文审计（Context Hygiene Audit）**：定期运行 AI 审计脚本，对照当前真实代码库逐条核查 `AGENTS.md`/Rules/README——标记「已过期」「与代码冲突」「可转为 Lint」「重复废话」四类垃圾并生成删除 PR<br>2. **增量式切换快照（Handoff Snapshot）**：每次离开某客户仓超过 24 小时前，用 1 条指令生成极简结构化交接快照（当前提交、未决假设、下一步最小验证动作），下次进仓零冷启动<br>3. **分层加载上下文（Progressive Disclosure）**：根文档只留全局铁律与路由表，特定子模块规则下沉到子目录或按需触发的 Skill，绝不把全仓历史塞进每次对话 |

**关键决策框架：上下文卫生「三删一留」原则**
* **删冗余**：代码、类型定义、`package.json` / `pyproject.toml` 里已经明明白白写出的事实，删！
* **删可机械化规则**：能写成 ESLint / Ruff / Pre-commit / CI Check 的规范，先编译成工具门禁，再删掉自然语言描述！
* **删历史尸体**：已被推翻的 PoC 方案、废弃 API 路径、已解决的临时 Workaround，立刻删（Git 历史里有，别留在活文档里误导 AI）！
* **只留不可推断的硬上下文**：客户特有业务口径、非显而易见的运行/测试命令、环境/安全红线、外部依赖的诡异行为（Quirks）。

**已落地的 Poteto / 社区方法论接口**：承接 `@poteto` 的 **Context Hygiene（屎山文档清理）** 与社区防误删 `HOLD` 审计机制，已固化为 [`fde-context-hygiene`](../03-skills/fde-context-hygiene/SKILL.md)、[`AGENTS.md.template`](../05-templates/AGENTS.md.template) 与 [`client-context-switch-card.md`](../05-templates/client-context-switch-card.md)。

---

### 战场 6：客户现场交付、可观测验收与能力沉淀（Production Handover & Productization）

> **核心任务**：跨越「在我电脑/测试环境跑通了」到「客户生产环境无人值守稳定跑 3 个月」的最后一公里，并用**可观测数据完成硬核验收**；同时在撤离前完成**能力反哺（Productization）**——把本次踩出的坑和通用模块沉淀回个人/团队底座，让下一个客户项目快 2 倍。

| 维度 | 具体工程定义 |
| :--- | :--- |
| **输入（Input）** | 通过全套 CI 门禁与离线 Eval 的系统、客户生产环境约束（SSO/RBAC/内网部署/数据驻留）、客户运维与业务接口人 |
| **输出（Output）** | 1. **影子运行/灰度验收报告（Shadow / Pilot Scorecard）**：对照战场 1 目标契约的量化数据（准确率、延迟 P50/P95、Token 单次成本、异常拦截率、人工节省工时）<br>2. **生产可观测面板与告警基线**：全链路 Trace（Prompt/Tool Call/耗时/错误码）、漂移监控、预算告警与一键降级开关<br>3. **运维交接手册（Runbook）**：部署/回滚步骤、常见故障排错树、客户团队接手清单（不含明文密钥）<br>4. **反哺底座资产包（Productization PR / Playbook Update）**：剥离客户私有信息后的通用 MCP/ACL 模板、新 Eval 边界用例、新 Lint 规则与复盘记录 |
| **最大痛点** | 1. **离线 Eval 漂亮、线上翻车**：真实用户提问风格、并发峰值、上游接口抖动与离线测试集差异巨大<br>2. **交不出去，沦为终身保姆**：没有 Runbook、没有可观测日志、客户团队看不懂代码，导致项目结束后 FDE 永远被拉去修线上小问题<br>3. **永远在做一次性手工活**：每个客户从零写一遍类似的鉴权、文档解析、重试与评测代码，无法形成复利 |
| **AI 杠杆点** | 1. **自动化 Trace 失败聚类**：每天拉取影子运行/生产日志中的低置信度或人工修正样本，让 AI 自动聚类出 Top-5 失败模式，并一键追加进回归 Eval 集（形成数据飞轮）<br>2. **代码驱动 Runbook 生成与演练校验**：直接从 Docker/K8s/CI/Env 模板反推运维文档与排错树，避免手写文档与实际部署脱节<br>3. **脱敏抽离与底座抽象**：用 AI 协助剥离客户特定名词和硬编码逻辑，把本次验证成功的通用模式封装为可复用库或新的 Agent Skill |

**关键决策框架：「定制留客户 vs 抽象回底座」的三次法则（Rule of Three）**
* **第 1 次遇到**：写在客户仓的防腐层/模块里，保持结构清晰但不过度提前抽象。
* **第 2 次在另一个客户遇到相似模式**：记录差异点，在个人/团队资产库建模板草案。
* **第 3 次遇到（或明显属于行业共性，如企业 SSO 接入、PDF 表格解析、LLM 成本熔断、Eval 脚手架）**：必须抽离成无客户依赖的标准组件/脚手架/Skill，纳入底座资产并回写文档。

---

## 3. FDE 日常高频工作流地图（项目周期节奏 × 单日作战节拍）

光有宏观战场不够，FDE 架构师+开发者必须有一套可重复执行的**作战节拍（Cadence）**。

### 3.1 4–8 周标准 FDE 交付周期地图

```mermaid
flowchart TD
    W1["Week 1: 考古与定界<br/>战场1 + 战场2"]
    W2["Week 2–3: 垂直切片冲刺<br/>战场3 + 战场5"]
    W4["Week 4–5: 10x 重构与护栏加固<br/>战场3 + 战场4 + 战场5"]
    W6["Week 6–7: 影子运行与灰度验收<br/>战场4 + 战场6"]
    W8["Week 8: 生产交接与底座反哺<br/>战场5 + 战场6"]

    W1 -->|"门禁1: 目标契约签字 + 30条真实脏数据 + ACL边界锁定"| W2
    W2 -->|"门禁2: 端到端可演示切片 + 客户真实反馈"| W4
    W4 -->|"门禁3: Trust Pyramid全绿 + 消融达标 + 文档清淤完成"| W6
    W6 -->|"门禁4: Shadow Mode 指标连续7天超过人工基线"| W8
```

| 阶段 | 时间跨度 | 主导战场 | 必过阶段门禁（Exit Gate） | 严禁动作（Anti-Pattern） |
| :--- | :--- | :--- | :--- | :--- |
| **Phase A：考古与定界** | 第 1 周 | 战场 1、2 | 1 页纸目标契约 + 真实脱敏数据分布报告 + 强类型边界 Schema + 黄金集 v0 | 没看真实脏数据就开始画大而全架构或写业务代码 |
| **Phase B：垂直切片** | 第 2–3 周 | 战场 3、5 | 跑通 1 条端到端核心链路并让客户用真实业务场景试用 | 埋头做 2 周底座，客户看不到任何可运行结果 |
| **Phase C：加固与重构** | 第 4–5 周 | 战场 3、4、5 | 至少完成 1 次受控重构；`make verify` 全自动闭环通过；Eval 达标；完成首次 Context Hygiene 清淤 | 在脏 PoC 上无限叠补丁；往 `AGENTS.md` 狂塞几百行规则而不写 Lint |
| **Phase D：影子运行与验收** | 第 6–7 周 | 战场 4、6 | Shadow Mode / HITL 真实流量跑通；Trace 可观测上线；量化验收单达标 | 无监控、无熔断、无回滚开关直接全量切换写操作 |
| **Phase E：交接与反哺** | 第 8 周 | 战场 5、6 | 客户团队能按 Runbook 独立重启与排错；提炼 ≥1 个脱敏通用组件/Skill 反哺底座 | 留下烂尾文档，人被客户长期绑定做手工运维 |

### 3.2 FDE 单日 AI 协同高频工作流（Daily Execution Loop）

每一天的开发不再是「打开编辑器一行行敲代码」，而是按**5 段确定性节拍**驾驭 AI：

1. **进仓冷启动（10 min｜战场 5）**
   - 读取当前客户仓的 `Context Card` 与精简版 `AGENTS.md`，跑一遍 `git status` + `make verify` 确认基线全绿。
   - 若跨客户切换，开启全新的 AI 会话，**严禁复用上一个客户仓的对话上下文**。
2. **需求/任务反问定界（15 min｜战场 1 + 2）**
   - 把今日要交付的单一目标（而非实现步骤）喂给 AI，触发「反向采访」：明确输入输出契约、边界异常、验证标准。
   - 锁定今天涉及的 Schema / Interface 改动，确认是否触碰红色核心区。
3. **委托实现与机器自闭环（1–3 h｜战场 3 + 4）**
   - 让 AI 在独立分支或 worktree 中朝着验收目标实现代码，并强制要求 AI 在交付前自行循环运行 `typecheck + lint + test + eval` 直到全绿（Closing the Loop）。
   - 遇到架构丑陋或性能瓶颈时，在测试锁保护下触发一次 Delusional Refactoring，并对候选方案跑盲法消融对比。
4. **高价值人类审查与规则下沉（30 min｜战场 2 + 4）**
   - 人类只审 4 件事：**架构边界是否被击穿、安全/权限/副作用是否受控、业务逻辑是否符合客户口径、是否产生了可抛弃的冗余代码**。
   - 一旦发现自己对 AI 纠正了同一类低级错误第 2 次：立刻停止口头提醒，花 5 分钟把这条教训编译成 **Lint / AST-grep / Type 规则或单测**，并从 Prose 文档里删掉废话。
5. **日终上下文清淤与快照（10 min｜战场 5 + 6）**
   - 检查今日改动是否让 README / `AGENTS.md` 过时，顺手删掉废话。
   - 更新 `Context Card` 的「当前进度 + 明日最小验证点」，确保明天早上或下次切回该仓时 0 摩擦续接。

---

## 4. 已落地的可执行工具资产清单（v2.0 闭环体系）

本蓝图已与 4 份研究底稿（[`poteto-primary-sources.md`](../01-raw-sources/poteto-primary-sources.md)、[`community-distillations.md`](../01-raw-sources/community-distillations.md)、[`poteto-deep-dive-pstack-and-x.md`](../01-raw-sources/poteto-deep-dive-pstack-and-x.md)、[`community-x-and-deep-optimizations.md`](../01-raw-sources/community-x-and-deep-optimizations.md)）深度融合，并升级为**三层嵌套闭环系统**（总纲见 [`06-closed-loop-system/00-closed-loop-architecture.md`](../06-closed-loop-system/00-closed-loop-architecture.md)），落地为三类**拿来即用、零虚构、跨宿主兼容**的 FDE 工程资产。

### 4.1 资产架构与跨宿主兼容规范

* **A 类：可安装的闭环联动 Agent Skills（[`03-skills/`](../03-skills/)，标准 `SKILL.md` 格式，共 9 个）**
  - 全部遵循标准 YAML Frontmatter（`name`、`description`）+ `.fde/` 工件总线 I/O 契约（无 `.fde/` 时优雅降级）+ 显式 `If X Fails → Y` 失败分支 + 停机门禁（Stop Gates）。
  - 兼容 **Antigravity、Claude Code、Cursor、Codex** 等主流 Agent 宿主，配套安全一键安装脚本 [`03-skills/install-skills.sh`](../03-skills/install-skills.sh)。
* **B 类：可复制即用的双语 Prompt 模板库（[`04-prompts/`](../04-prompts/)）**
  - 面向不走 Skill 加载、直接粘贴对话的场景；统一使用 `[占位变量]` 槽位，覆盖 10 大 FDE 场景与 X 推文进阶闭环 Prompt。
* **C 类：工程护栏与可执行闭环引擎（[`05-templates/`](../05-templates/) + [`06-closed-loop-system/`](../06-closed-loop-system/)）**
  - 一键按 Gear 1/2/3 初始化客户仓的 `fde-init.sh`、坏必红/好必绿 `test-guardrails.sh`、零依赖 `eval-runner.py`、≤120 行极薄 `AGENTS.md`、多客户切换卡与 `verify-loop.sh` v2.0。

### 4.2 A 类资产清单：9 个闭环联动 Agent Skills + 一键安装器（[`03-skills/`](../03-skills/)）

| 序号 | Skill Slug & 路径 | 覆盖战场 / 闭环 | 融合的一手/社区来源 | 核心功能与 `.fde/` 工件契约 |
| :--- | :--- | :--- | :--- | :--- |
| **S1** | [`fde-reverse-interview`](../03-skills/fde-reverse-interview/SKILL.md) | 战场 1（需求穿透） | `@poteto`「目标导向 + 反向采访 + `Attack the Premise` + `/sharpen`」 | **读/写**：读客户原始需求 → 写 `.fde/01-outcome-spec.md`。<br>**动作**：先止写代码，执行一次一问反向采访 + 五问门禁核查，输出 1 页纸目标契约与 Non-goals。 |
| **S2** | [`fde-repo-archaeology`](../03-skills/fde-repo-archaeology/SKILL.md) | 战场 1/2 桥接（老仓考古） | `poteto/how`（Simple/Complex 并行只读 Explorer）+ `/blast-radius` + 脏数据探测 | **读/写**：读 `01-outcome-spec.md` → 写 `.fde/02-repo-map.md`（含 `HOLD` 怪癖）+ 脱敏 `golden-cases.json` v0 + 本地切换卡。 |
| **S3** | [`fde-boundary-architect`](../03-skills/fde-boundary-architect/SKILL.md) | 战场 2（架构定界） | `@poteto` Trust Pyramid L1 + 路径编码（`.hot.ts`）+ `doctor` + Palantir ACL | **读/写**：读 `01`+`02` → 写 `.fde/03-boundary-contract.md` + 边界规则。<br>**动作**：划定红/黄/绿三区物理边界与 ACL/Schema 契约，以可运行小原型拍板。 |
| **S4** | [`fde-delusional-refactor`](../03-skills/fde-delusional-refactor/SKILL.md) | 战场 3（极限重构） | `@poteto` 妄想式提示词 + `DannyMac180` / `potato-delusional` / `kevin25` + TSV 日志 | **读/写**：读 `03` → 写 `.fde/04-baselines.md`。<br>**动作**：Step 0 探测真实栈 → 测基线 → 锁 2–3 条硬不变量 → 单轴 100x 改写并**停机确认** → 隔离分支 1 改 1 验 1 TSV 日志。 |
| **S5** | [`fde-prose-to-lint`](../03-skills/fde-prose-to-lint/SKILL.md) | 战场 4（护栏下沉） | `no-prose` + `make-it-impossible` + `poteto-kit` + `#567/#568` + `ast-grep` | **读/写**：读 `05-incidents-and-lessons.md`/规则/`git log` → 写门禁规则与 `bad/good` 夹具。<br>**动作**：编译至 L1–L7 门禁，`test-guardrails.sh` 双断言通过才删散文，放宽护栏前必先扩 Eval。 |
| **S6** | [`fde-context-hygiene`](../03-skills/fde-context-hygiene/SKILL.md) | 战场 5（上下文卫生） | `earn-your-tokens` + `brainmaxxing` Durability + `comment-sicko` 5 白名单 & `HOLD` | **读/写**：审全仓文档/注释 → 保持 `AGENTS.md ≤120 行`、单篇 ≤50 行，更新 `.fde/state.md` 与本地切换卡，删改前强制停机确认。 |
| **S7** | [`fde-adversarial-verify`](../03-skills/fde-adversarial-verify/SKILL.md) | 战场 3、4、6（验真与验收） | `/interrogate` 实锤版 + `eval.md` 7 铁律 + `verification-skill-example` Proof Bar | **读/写**：审 Diff/候选方案 → 产出实锤缺陷报告/盲法记分卡/验收单，实锤回写 `05-incidents-and-lessons.md`，终点停在 `merge-ready`。 |
| **S8** | [`fde-feedback-flywheel`](../03-skills/fde-feedback-flywheel/SKILL.md) | Loop 2/3 自免疫与反哺 | `brainmaxxing` 三频次学习环 + `noodle` `/oops` + `poteto-kit` + 三次法则 | **读/写**：消费熔断/第 2 次纠偏/线上故障 → 更新 `05-incidents-and-lessons.md` + 造夹具 + 追加黄金 Eval + 派发 `prose-to-lint`/`context-hygiene` + 结案脱敏反哺底座。 |
| **S9** | [`fde-pstack-router`](../03-skills/fde-pstack-router/SKILL.md) | 全局总调度（战场 1–6） | `cursor/plugins/pstack` + `poteto-matt-entry-router` 17 类路由 + `Trust as a Dial` + `Rulings` | **读/写**：读 `.fde/state.md` 判定 Gear 1/2/3 与阶段 → 路由至唯一主 Skill，并承载 `--next` 领活、≤2 轮返工封顶与 `Ruling` 自主推进纪律（多路并发直接复用宿主原生 `/swarm` 或 Subagents）。 |
| **脚本** | [`install-skills.sh`](../03-skills/install-skills.sh) | 跨宿主分发 | `pstack-claude` / `backnotprop/pstack` 跨宿主实践 | 一键安装全部 9 个 Skills，支持 `--target antigravity|claude|cursor|codex|path`、`--path`、`--mode symlink|copy`、`--skills`、`--list`、`--dry-run`、`--force`。 |

### 4.3 B 类资产清单：2 套即拷即用双语 Prompt 库（[`04-prompts/`](../04-prompts/)）

面向快速对话场景（无需安装 Skill 也能 10 秒复用，统一采用 `[占位变量]` 格式）：
1. **[`04-prompts/01-poteto-verbatim-prompts.md`](../04-prompts/01-poteto-verbatim-prompts.md)**：忠实收录 `@poteto` 原版英文 Prompt + X 推文进阶闭环 Prompt（`/oops`、`Attack the Premise`、过夜 4 准入 + TSV + 跨厂商晨审、`/reflect`+`/meditate`、Critique Mode、放宽护栏前先扩 Eval）+ 中文 FDE 改写版 +「12 词 & 24 原则速查卡」。
2. **[`04-prompts/02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)**：面向 FDE 架构师与开发者的 **10 套即拷即用场景 Prompt 模板**（全部带 `.fde/` 读写契约）——① 需求穿透采访；② 30m 老仓考古；③ 红/黄/绿三区与 ACL 契约；④ 72h 垂直切片；⑤ 测试锁 10x 重构；⑥ 事故转 Lint/AST/CI 门禁；⑦ 盲法消融与 Shadow Mode；⑧ 三次法则底座抽离；⑨ 失败/纠偏自免疫飞轮；⑩ 过夜/长程受控闭环与跨厂商晨审。

### 4.4 C 类资产清单：工程护栏、可执行闭环引擎与系统总纲（[`05-templates/`](../05-templates/) & [`06-closed-loop-system/`](../06-closed-loop-system/)）

1. **基础护栏与脚手架（`05-templates/`）**：
   - [`AGENTS.md.template`](../05-templates/AGENTS.md.template)（≤120 行极薄入口）、[`client-context-switch-card.md`](../05-templates/client-context-switch-card.md)（多客户切换卡）；
   - [`guardrails/verify-loop.sh`](../05-templates/guardrails/verify-loop.sh)（v2.0 单命令闭环）、[`ast-grep-rules.yml`](../05-templates/guardrails/ast-grep-rules.yml)、[`dependency-cruiser.cjs`](../05-templates/guardrails/dependency-cruiser.cjs)、[`ablation-eval-template.md`](../05-templates/guardrails/ablation-eval-template.md)、[`fde-stage-gates-checklist.md`](../05-templates/guardrails/fde-stage-gates-checklist.md)。
2. **可执行闭环引擎（[`05-templates/closed-loop-kit/`](../05-templates/closed-loop-kit/)，14 个文件）**：
   - [`fde-init.sh`](../05-templates/closed-loop-kit/fde-init.sh)（按 Gear 1/2/3 一键初始化 `.fde/` 状态总线与幂等 `.gitignore`）；
   - [`test-guardrails.sh`](../05-templates/closed-loop-kit/test-guardrails.sh) + [`guardrail-fixtures/`](../05-templates/closed-loop-kit/guardrail-fixtures/)（全部 `bad/` 必红 + `good/` 必绿 + `--inject-bug` 反空转自检）；
   - [`eval-runner.py`](../05-templates/closed-loop-kit/eval-runner.py) + 样本 JSON（零依赖黄金集回归 `run` 与 7 铁律盲法消融裁决 `score-ablation`）。
3. **v2.0 闭环系统文档（[`06-closed-loop-system/`](../06-closed-loop-system/)）**：
   - [`00-closed-loop-architecture.md`](../06-closed-loop-system/00-closed-loop-architecture.md)（架构与契约总纲）、[`01-x-optimizations-and-pstack-synthesis.md`](../06-closed-loop-system/01-x-optimizations-and-pstack-synthesis.md)（源码与 X 推文吸收清单）、[`02-closed-loop-walkthrough.md`](../06-closed-loop-system/02-closed-loop-walkthrough.md)（端到端实战推演）。

---

## 5. 六大战场 × 已落地工具资产 × 上游素材追溯矩阵

以下矩阵将 FDE 六大核心战场与全部已落地资产精确对齐，便于按战场直达对应工具与原始依据：

| FDE 核心战场 | 对应 Agent Skill | 对应 Prompt 模板 | 对应模板与闭环引擎 | 核心融合素材来源 |
| :--- | :--- | :--- | :--- | :--- |
| **战场 1：需求穿透与考古** | [`fde-reverse-interview`](../03-skills/fde-reverse-interview/SKILL.md)<br>[`fde-repo-archaeology`](../03-skills/fde-repo-archaeology/SKILL.md) | [`01-poteto-verbatim-prompts.md`](../04-prompts/01-poteto-verbatim-prompts.md)<br>[`02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ①②） | [`fde-init.sh`](../05-templates/closed-loop-kit/fde-init.sh)<br>[`fde-stage-gates-checklist.md`](../05-templates/guardrails/fde-stage-gates-checklist.md)（Gate 1） | `@poteto` 反向采访、`Attack the Premise`、`poteto/how` 只读考古；`poteto-matt-entry-router` |
| **战场 2：架构定界** | [`fde-boundary-architect`](../03-skills/fde-boundary-architect/SKILL.md) | [`02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ③） | [`dependency-cruiser.cjs`](../05-templates/guardrails/dependency-cruiser.cjs)<br>[`ast-grep-rules.yml`](../05-templates/guardrails/ast-grep-rules.yml) | `@poteto` Trust Pyramid L1、`.hot.ts` 路径编码与 Dune；`blast-radius`；`poteto-kit` 边界门禁 |
| **战场 3：原型与 10x 重构** | [`fde-delusional-refactor`](../03-skills/fde-delusional-refactor/SKILL.md) | [`01-poteto-verbatim-prompts.md`](../04-prompts/01-poteto-verbatim-prompts.md)<br>[`02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ④⑤⑩） | [`fde-stage-gates-checklist.md`](../05-templates/guardrails/fde-stage-gates-checklist.md)（Gate 2 & 3） | `@poteto` Delusional Prompting & 过夜 TSV 日志；`DannyMac180`/`potato-delusional`/`kevin25` |
| **战场 4：自动化护栏与免疫** | [`fde-prose-to-lint`](../03-skills/fde-prose-to-lint/SKILL.md)<br>[`fde-feedback-flywheel`](../03-skills/fde-feedback-flywheel/SKILL.md) | [`02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ⑥⑨） | [`verify-loop.sh`](../05-templates/guardrails/verify-loop.sh)<br>[`test-guardrails.sh`](../05-templates/closed-loop-kit/test-guardrails.sh) | `@poteto` Trust Pyramid L2–L3 & `/correct`；`pstack-claude` #567/#568；`poteto-kit` 造红与反空转 |
| **战场 5：上下文卫生** | [`fde-context-hygiene`](../03-skills/fde-context-hygiene/SKILL.md) | [`01-poteto-verbatim-prompts.md`](../04-prompts/01-poteto-verbatim-prompts.md)（文档审计 & `/no-comments`） | [`AGENTS.md.template`](../05-templates/AGENTS.md.template)<br>[`client-context-switch-card.md`](../05-templates/client-context-switch-card.md) | `@poteto` Context Hygiene & `brainmaxxing` Durability；`earn-your-tokens`；`comment-sicko` `HOLD` |
| **战场 6：验真、交接与反哺** | [`fde-adversarial-verify`](../03-skills/fde-adversarial-verify/SKILL.md)<br>[`fde-feedback-flywheel`](../03-skills/fde-feedback-flywheel/SKILL.md)<br>（总路由：[`fde-pstack-router`](../03-skills/fde-pstack-router/SKILL.md)） | [`02-fde-scenario-prompts.md`](../04-prompts/02-fde-scenario-prompts.md)（场景 ⑦⑧⑨） | [`eval-runner.py`](../05-templates/closed-loop-kit/eval-runner.py)<br>[`ablation-eval-template.md`](../05-templates/guardrails/ablation-eval-template.md)<br>[`fde-stage-gates-checklist.md`](../05-templates/guardrails/fde-stage-gates-checklist.md)（Gate 4 & 5） | `@poteto` 7 条盲法铁律与 `verification-skill-example` Proof Bar；`t3-pstack` 实锤审查；`harness-audit` |

---

> **下一步阅读**：继续查看 [`01-poteto-to-fde-mapping.md`](01-poteto-to-fde-mapping.md) 掌握「何时用 / 何时禁用 / 防翻车红线」，或进入 [`06-closed-loop-system/00-closed-loop-architecture.md`](../06-closed-loop-system/00-closed-loop-architecture.md) 与 [`02-daily-and-project-sop.md`](02-daily-and-project-sop.md) 直接启动客户实战闭环。
