# 社区深度挖掘与源码级闭环优化：X 实战优化帖、头部仓库核心机制与系统断点闭合

> **调研范围**：X（Twitter）中英文开发者社区深度拆解与魔改实践、5 大头部开源衍生仓库 Raw 源码（`michael-denyer/pstack-claude`、`epistex-dev/poteto-kit`、`Chee-0806/potato-skills`、`DannyMac180/skills`、`Jasper1277/poteto-matt-entry-router`）及 `ericlitman/open-pstack` / `chhoumann/t3-pstack` 调度架构。  
> **核实日期**：2026-12-17  
> **来源严格性说明**：凡标注 `✅ Raw 源码直读核实` 均于 2026-12-17 直连 `raw.githubusercontent.com` 逐行核验；凡标注 `🔍 搜索交叉核实` 均经多源 X 归档/博客/Reddit/HN 交叉印证；无任何编造推文、虚构脚本或未核实链接。

---

## 目录

1. [X（Twitter）中英文社区深度优化实践集合](#1-xtwitter中英文社区深度优化实践集合)
   - 1.1 Prompt 压缩与「专业术语杠杆」优化
   - 1.2 多模型异构分工与 Token 成本控制（Cost-per-Task 与 Effort 分级）
   - 1.3 复杂企业仓 / Monorepo 落地踩坑后的生产级补丁
   - 1.4 社区把单点技巧串联为端到端闭环的五段最佳实践
2. [五大头部社区仓库源码级「闭环机制」硬核提取](#2-五大头部社区仓库源码级闭环机制硬核提取)
   - 2.1 `michael-denyer/pstack-claude/tools/forks.json`：62 项策略分叉精选 Top 18 工程补丁
   - 2.2 `epistex-dev/poteto-kit`：50+ 造红夹具、`guardrails.test.ts`、防逃逸 ESLint 与反空转 `selftest.ts`
   - 2.3 `Chee-0806/potato-skills`：零依赖 9 维评测器 `bench/run.py`、触发门禁与 7/7 负向破坏测试
   - 2.4 `DannyMac180/skills`：`harness-audit` 7 步跨代审计闭环与 `earn-your-tokens` 9 组盲法消融
   - 2.5 `Jasper1277/poteto-matt-entry-router`：双层权责隔离与 17 类任务路由决策机制
3. [「从散点工具到自进化闭环」：社区实践暴露的 5 大系统断点与闭合方案](#3-从散点工具到自进化闭环社区实践暴露的-5-大系统断点与闭合方案)
4. [核实源码与社区出处索引](#4-核实源码与社区出处索引)

---

## 1. X（Twitter）中英文社区深度优化实践集合

随着 `@poteto`（Lauren Tan）在 X 上陆续公开 `pstack`、妄想式提示词（`status/2126754224843473374`）、`/no-prose` 与 7 层确定性清单，中英文开发者在 X、个人技术博客、Reddit 与 Hacker News 沉淀出四条极具实操价值的**深度魔改与优化路线**：

### 1.1 Prompt 压缩与「专业术语杠杆」优化
- **来源核实**：中文 X 科技博主 **宝玉（`@dotey`）**、**归藏（`@op7418`）**、**向阳乔木（`@vista8`）** 以及 `warmwater.dev`、`wink.run`、`36kr.com`、`tencent.com` 等转述与实战复盘（🔍 搜索交叉核实）。
- **核心优化动作**：
  1. **用「领域专家术语」替代长篇大论的过程描述**：与其写 300 字向 AI 解释“按钮按晚几毫秒也要响应、网络慢的时候先假装成功”，直接引入游戏/前端/系统架构术语——如 ***coyote time***（土狼时间）、***perceived latency***（感知延迟）、***Optimistic UI***（乐观更新）——用极少 Token 把模型拉入资深专家的潜在空间（`poteto-kit/docs/04-skills-from-failures.md` 亦总结为 *"put high-quality tokens at the head of the context, pulling the output distribution toward a smarter region"* ✅ Raw 核实）。
  2. **清理“屎山文档”实现 90%+ 上下文瘦身**：中文开发者实测，长期迭代的项目根目录 `AGENTS.md` / `.cursorrules` 动辄堆砌数千 Token 冲突规则，按土豆姐四步审计把可检查条款全部迁移至 Lint/CI 后，常驻上下文 Token 削减 90% 以上，且规则遵循率反而上升。
  3. **从“小修小补提示词”升级为“100x 许愿 + 硬不变量”**：社区总结，温和 Prompt 只能换来局部打补丁；给出 100x 性能目标或“删掉一半代码且功能零损坏”才会逼模型重写数据结构、砍掉多余中间层并引入架构级缓存。

### 1.2 多模型异构分工与 Token 成本控制（Cost-per-Task 与 Effort 分级）
- **来源核实**：[`ericlitman/open-pstack/plugins/pstack/skills/poteto-mode/references/model-catalog.md`](https://github.com/ericlitman/open-pstack/blob/main/plugins/pstack/skills/poteto-mode/references/model-catalog.md)（✅ Raw 核实）、[`chhoumann/t3-pstack`](https://github.com/chhoumann/t3-pstack)（✅ Raw 核实）、[`DannyMac180/skills/harness-audit/SKILL.md`](https://github.com/DannyMac180/skills/blob/main/harness-audit/SKILL.md)（✅ Raw 核实）、Reddit / Hacker News / `nxcode.io` / `chiapuru.com`（🔍 搜索交叉核实）。
- **核心优化机制**：
  1. **考核指标从「单次 Token 费」转为「单任务完结总成本（Cost per Completed Task）」**：`harness-audit` Step 7 明确指出必须按计费分类统计（未缓存输入、缓存写入、缓存读取、输出、推理 Token + 所有子代理 + 重试次数）。廉价弱模型跑 8 轮修不好反烧更多钱；强模型配好 Prompt Cache 一次过反而更便宜。
  2. **按角色实施异构模型路由（Role-based Multi-Vendor Dispatch）**：
     - **架构设计 / 复杂重构 / 深度 Debug**：旗舰强推理档（如 Opus / Fable / GPT-6.2 Sol / Grok 4.7 at `xhigh` 或 `max`）。
     - **对抗式审查（`/interrogate`）与盲法评委（`eval` Judge）**：**强制异构跨厂商模型**（例如 Claude 写码 → GPT/Codex 或 Grok 拆台/盲评），专门消除“同族模型偏爱自己文风与代码习惯”的自我偏置（Self-bias）。
     - **日常特性切片实现**：均衡主力档（Sonnet / Codex / Gemini Flash）。
     - **机械派发 / 轮询 / 日志打包 / 轻量检查**：低成本快速档（Haiku / DeepSeek Flash / `medium-fast`），避免用旗舰推理模型做纯调度。
  3. **企业预算档位锁（Budget Tiers）**：社区通过 `/setup-pstack`（`unlimited / large / medium / small` 4 档）与项目级 `pstack-models.md` 覆写表，将默认推理深度与单角色上限固化进仓库配置，防止工程师误开全 `max` 并发把企业 API 额度一夜打穿。
  4. **单会话上下文隔离防二次重发爆炸**：通宵自主运行（Autonomous Run）导致账单暴涨的主因是单线程超长对话历史在每轮被重复计费；社区通过把子任务切分到独立短命子代理 + 主线程只留精简摘要来压平 Token 曲线。

### 1.3 复杂企业仓 / Monorepo 落地踩坑后的生产级补丁
- **来源核实**：[`michael-denyer/pstack-claude/tools/forks.json`](https://github.com/michael-denyer/pstack-claude/blob/main/tools/forks.json)（含 6 周真实编排器运行复盘 `#567` / `#568` ✅ Raw 核实）+ Reddit / Hacker News 企业实践讨论（🔍 搜索交叉核实）。
- **核心补丁方案**：
  1. **Monorepo 遗留改造走「前置影响面 + 渐进迁移 + 堆叠 PR」**：严禁让 Agent 一口气改 50 个文件提巨型 PR 冲垮 CI；改前先跑 `/blast-radius`，遵循 `principle-migrate-callers-then-delete-legacy-apis` 先迁调用方再删旧 API，并用 Stacked PR（`autopilot-stack`）切片交付。
  2. **多 Agent 并发强制「一代理一 Worktree + 停机再提交」**：多个写文件代理共用目录极易相互覆盖脏状态；社区补丁强制每个写文件子代理独占独立 Git Worktree，且在 `git commit` / merge / deploy 前必须先停止所有持有该 Worktree 的活跃代理。
  3. **受限云沙盒 / 企业防火墙降级路径**：Claude Code Cloud 等环境常拒绝 GitHub GraphQL API，社区实现了 `FallbackGitHubReader`，首次遇 `graphql-refused` 即自动切 REST 读取 check runs 与 commit statuses；当宿主无法在回合结束后自动唤醒时，严禁启动无人值守 merge 或后台 `/loop`。
  4. **防误杀合规/平台注释与安全扫描误报**：企业仓充满第三方 SDK 诡异行为与合规注释，直接套用上游 `/no-comments` 会把保命注释删光；社区引入了 `HOLD` 证据门槛（见 2.1 节），并在工具脚本中用白名单 `childEnv` 替代整包环境变量传递，防止触发企业安全扫描器 `MCP_FORWARDS_CREDENTIAL_ENV` 告警。

### 1.4 社区把单点技巧串联为端到端闭环的五段最佳实践
综合 X 热门解读串与 `poteto-matt-entry-router`、`poteto-kit`、`make-it-impossible`、`earn-your-tokens` 的演进，社区已形成一套超越单点 Prompt 的**五段端到端闭环共识**：
1. **对齐与定界（Matt 前置）**：模糊需求先 `/grill-with-docs` 产出术语表 `GLOSSARY.md` 与 ADR → 明确后 `/to-spec` → `/to-tickets` 拆阻塞工单。
2. **高标准执行（Poteto 核心）**：按任务性质路由至 `pstack` 对应 Playbook；性能/精简类先过 `/be-delusional`（锁定基线 + 2–3 条硬不变量 + 人工确认再动）。
3. **异构实证验收（对抗闭环）**：跨厂商 `/interrogate` 仅保留可由命令复现的实锤缺陷 + 运行真实表面验证（`verify:all`）+ 故障注入自证（`verify:selftest`）。
4. **错题编译与文档瘦身（免疫闭环）**：重复出现第 2 次的错误或 Review 意见，走 `make-it-impossible` / `review-comment-to-rule` → 建 `guardrail-fixtures` 造红夹具 → 编译进类型/ESLint/AST-grep/DepCruiser → 造红变绿验真 → `/no-prose` 删除旧散文。
5. **盲法消融与跨代重审（进化闭环）**：残留规则跑 9 组 Worktree 盲法消融（`earn-your-tokens`），Skill 跑零依赖 9 维基准 + 正反触发门禁（`potato-skills/bench`），每逢主力模型换代跑 `/harness-audit` 清理过时脚手架。

---

## 2. 五大头部社区仓库源码级「闭环机制」硬核提取

### 2.1 `michael-denyer/pstack-claude/tools/forks.json`：62 项策略分叉精选 Top 18 工程补丁

`michael-denyer/pstack-claude`（5,693★）直连核实共声明了 **66 项显式分叉**（`pstack` 62 项 + `cursor-team-kit` 2 项 + `thermos` 2 项 ✅ Raw 源码直读核实）。以下筛选出工程含金量最高、最值得直接吸收进 FDE 闭环系统的 **Top 18 策略补丁**：

| # | 源文件（`plugins/pstack/...`） | 上游原版隐患 | 社区补丁精确改动 | 适用于 FDE 闭环哪一环 |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `agents/comment-sicko.md` & `skills/no-comments/SKILL.md` | 删注释时遇依赖/平台/厂商/协议约束若“拿不准就删”，易误杀保命契约 | 凡声明外部依赖/平台/厂商/协议规则的注释，**必须查证其官方文档或源码**；每次删除须在报告里引证具体页面/文件；查不清的一律标 **`HOLD`** 保留（无反证的删除自动恢复为 `HOLD`） | **Loop 2 上下文清理（`fde-context-hygiene`）防误删红线** |
| 2 | `skills/figure-it-out/SKILL.md`（六周复盘 `#567`） | 外部阻塞门禁常挂起导致后续任务空转；门禁常出现“绑错目标却永绿”；同类问题反复问人 | ① 阻塞外部门禁拆为带 owner 与 **local stand-in（本地替身）** 的独立单元；② 门禁首次运行必须展示**绑定对象、实际条目 vs 预期条目、每步退出码、以及一次人工植入故障变红**才算生效；③ 共享运行时资源先隔离再加锁，并发度受最慢独占门禁定界；④ 对人类已裁决过的同类形态第二次停下时，一次性索要**类别规则（class rule）** | **Loop 1/2 门禁自证与多并发防死锁** |
| 3 | `playbooks/autopilot-full.md` | Owner 验完自动合入主干风险极高；无限 fix-forward 烧爆 Token；后台无人看守失控 | Owner **一律停在 `merge-ready` 由人类点击合入**；启动前汇报规模，**超过 3 个 Owner 必须先等人工确认**；单个 PR 最多 **2 次 fix-forward** 即停；无法自唤醒时禁启 unattended 工作；主干移动凭 `patch-id` 决定是否重验 | **Loop 1 交付闸门 & 客户现场防失控** |
| 4 | `playbooks/autopilot-stack.md` & `playbooks/shipping.md` | 堆叠 PR 变基后旧验收结果失效却被复用；并发推分支覆盖远端提交 | 每条验收结论绑定 **`head SHA + base SHA + base branch + patch-id`**；变基前取消待合入队列并对远端 head 加租约校验；仅当 `patch-id` 匹配且确认新基线适用才免重验；单 PR 顺序落地并确认进入目标历史后再推下一个 | **Loop 3 多切片交付与防陈旧验收** |
| 5 | `playbooks/worktree-cleanup.md` | 把空 `git diff` 误判为“安全可删”，误删未跟踪文件、子模块工作或 ignored 产物 | 严禁以空 `git diff` 判无风险；凡含 **untracked 文件、git lock、子模块变更、非缓存目录 ignored 文件、reflog 独占提交、`skip-worktree`/`assume-unchanged`、或 `autostash`** 一律 `HOLD` 并输出计数与查看/恢复命令；严禁 `rm -rf` 绕过 locked worktree | **Loop 1/3 多分支与客户仓防数据丢失** |
| 6 | `playbooks/feature.md` & `playbooks/opening-a-pr.md` | 多写文件代理共用目录产生脏覆盖；代理还在写就触发提交/部署 | 每个写文件委派代理**独占独立 Worktree**（基于未合入分支 HEAD）；禁止向其他代理仍持有的 Worktree 写入；commit / merge / deploy 前必须先停止所有持有该 Worktree 的活跃代理 | **Loop 1 并行开发与提交门禁** |
| 7 | `skills/tdd/SKILL.md` & `skills/principle-prove-it-works/SKILL.md` | 代理只贴测试断言代码行冒充“已变红”，或拿截断日志宣称通过 | 红测证据必须引用**真实失败输出内容**（而非断言代码行），证明是为了预期原因失败；成功报告必须基于**真实状态与退出码**（禁截断输出）且核查背后过程是否健全 | **Loop 1/2 造红验真与反假绿** |
| 8 | `playbooks/bug-fix.md` | 汇报把“本地测试通过”“已部署”“线上实测”混为一谈，或打印原始敏感日志 | 强制严格分栏：**已验证代码 / 已发布状态 / 实测运行时行为 / 阻塞项**；引用裁剪至断言与计数的决定性输出；打印诊断前**只选非敏感字段脱敏**；高风险修复强制触发架构与独立正确性审查 | **Loop 1 Bug 修复与客户汇报规范** |
| 9 | `skills/architect/SKILL.md` | 编码中偏离原架构设计却不回写文档，导致设计图迅速腐烂 | 每个实现单元关闭前，强制将**已接受的偏离（accepted deviations）** 与保存的架构草图和理由比对并同步更新 | **Loop 1/3 `.fde/03-boundary-contract.md` 防腐同步** |
| 10 | `skills/blast-radius/SKILL.md` | 直到设计完才发现任务简报对老代码的假设本身就是错的 | 扩展触发时机：只要 Brief 对存量代码做了任何断言，就在**设计阶段之前**强制先跑 `blast-radius` 核查 | **Loop 3 老仓考古（`fde-repo-archaeology`）与定界前置** |
| 11 | `skills/benchmark-checklist/SKILL.md` | 主代理轻信子代理或他人转述的“快了 10 倍”数字并据此拍板架构 | 扩展触发：凡主会话**转述或引用他人/子代理测得的性能数字或倍率**来论证方案时，必须按未亲测数字流程过 `benchmark-checklist` 验真 | **Loop 1/3 妄想式 10x 重构（`fde-delusional-refactor`）防虚报** |
| 12 | `playbooks/pause-safely.md` & `playbooks/session-pickup.md` | 跨会话交接丢产物，或新会话盲信上一轮交接里已过时的假设 | 暂停时写入规范 Checkpoint 目录并保留用户指定 Artifact；接手时先读项目 Checkpoint、应用人类裁决认识论，并在路由前**重新实证核验继承来的断言** | **Loop 3 跨会话/多客户切换（`.fde/state.md`）防失忆** |
| 13 | `skills/reflect/SKILL.md` & `skills/recall/SKILL.md` | 长对话被压缩后复盘看不到早期踩坑轮次；漏读常驻规则却宣称“未记录” | 通过 `find-transcript.mjs` / `index-transcript.mjs` 读回压缩前的完整 Transcript 进行复盘；汇报“从未记录”前必须先全扫项目常驻规则目录 | **Loop 2 反思自进化（`fde-feedback-flywheel`）** |
| 14 | `skills/show-me-your-work/SKILL.md` & `log.sh`（六周复盘 `#568`） | 并发写日志行交错、污染 `git status`、临时 scratch 丢状态、同类违规反复发生 | 用单次 `perl syswrite` 原子追加防并发交错；双引号开头字段转义防 TSV 注入；自动把工作树内日志写入 `.git/info/exclude`（不改 `.gitignore`）；跨步骤状态移出 scratch；**对运行规则的第 2 次违规自动升格为构建门禁** | **Loop 2 审计账本与错误升格门禁** |
| 15 | `skills/deslop/SKILL.md` | 清理代码时顺手改了无关历史代码，或清理后把原有测试改挂还不回滚 | 严格限定 Diff 范围为 PR base 分支 + 未提交改动；每次编辑后重跑验证，**任一检查失败立即回滚该编辑** | **Loop 1 精简重构防回归** |
| 16 | `scripts/watch-pr/policy.ts` & `github.ts` | 无 CI 检查的仓库被瞬间误判 READY；刚 push 完 2 秒内 GitHub 返回旧 commit 绿灯导致假通过 | 无检查仓库须确认历史无检查且持续 **60 秒**未上报才判 READY（若旧提交有检查、新提交无检查则报显性冲突）；push 后必传 `--head <SHA>` 过滤旧头；GraphQL 拒绝自动降级 REST | **Loop 1 CI 门禁等待防假绿** |
| 17 | `skills/principle-build-the-lever/SKILL.md` | 对比实验只报实验组数据，缺可执行语义对照 | 每个声称的对比输出必须配**可执行语义对照（semantic controls）**，缺失必要观测一律判拒或 `inconclusive` | **Loop 2 盲法消融与 Benchmark 严谨性** |
| 18 | `scripts/statechart/scripts/run.ts` & `lean/run.ts` | 子进程继承全量环境变量导致凭据外泄/安全扫描器阻断；超时中止留孤儿进程 | 子进程仅传入显式白名单 `childEnv`；POSIX 平台将可中止子进程放入独立进程组，超时/中止通过 `killGroup` 连同继承管道的孙进程一并清理 | **Loop 1/2 自动化验证脚本安全与稳健性** |

---

### 2.2 `epistex-dev/poteto-kit`：50+ 造红夹具、`guardrails.test.ts`、防逃逸 ESLint 与反空转 `selftest.ts`

直读 [`epistex-dev/poteto-kit`](https://github.com/epistex-dev/poteto-kit) 的 `example/` 与 `templates/`（✅ Raw 源码直读核实），这是目前社区把土豆姐信任倒金字塔实现得最工程化、最防作弊的**可运行闭环样板**：

#### (1) 8 级原子总门禁（`example/package.json`）
```json
"gate": "npm run lint && npm run typecheck && npm run check:deps && npm run check:features && npm run test:guardrails && npm run verify:coverage && npm run verify:all && npm run verify:selftest"
```
这条命令把「静态检查 → 依赖边界 → 功能结构 → **门禁造红夹具自测** → 覆盖率双向核对 → 真实表面验证 → **故障注入反空转自检**」焊成了一条不可跳过的单命令流水线。

#### (2) 50+ 造红夹具目录与沙盒测试引擎（`example/guardrail-fixtures/` + `scripts/guardrails.test.ts`）
- **目录组织哲学**：每个坏样本独占一个语义化子目录，内部严格按真实项目路径镜像放置违规代码（如 `src/`、`.agents/`、`scripts/`），覆盖 5 类门禁（`lint`、`typecheck`、`check:deps`、`check:features`、`verify:coverage`）：
  - **逃逸封堵夹具**：`eslint-disable-escape`（测试试图用注释禁用 ESLint 必须失败）、`comment`（测试写注释必须失败）
  - **架构边界夹具**：`circular-import`、`main-imports-renderer`、`renderer-imports-main`、`framework-imports-app`、`feature-internal-import`、`shared-imports-up`
  - **状态单写者防绕过夹具（15+ 变体）**：`rogue-writer`、`store-leak-variants`、`store-namespace-import`、`store-reexport`、`writer-callable-any`、`writer-callable-generic`、`writer-callable-in-object`、`writer-callable-unknown` 等——把 AI 常见的“换个马甲绕过规则”的伎俩全部做成回归夹具！
  - **覆盖率与文档一致夹具**：`coverage-gap`、`coverage-duplicate-id`、`coverage-stale-skip`、`coverage-unknown-id`、`feature-missing-doc`、`doc-without-feature`
- **沙盒执行机制（`scripts/guardrails.test.ts`）**：
  1. 在 `mkdtempSync(join(tmpdir(), 'poteto-guardrails-'))` 复制干净项目核心目录（`src`、`scripts`、`.agents`、`eslint-rules`、配置文件）；
  2. 将单个 fixture 目录覆盖写入沙盒（或执行 `applyMutation({ edits, remove })` 做定向破坏）；
  3. 用 `spawnSync('npm', ['run', '--silent', gate, '--', ...gateArgs[gate]])` 运行目标门禁（ESLint 走 `--format json`，TypeScript 走 `--pretty false`）；
  4. 解析结构化 `Finding { ruleId, text }`，**精确断言触发了预期 `ruleId`、报错文案子串及精确命中次数 `times`**；全部跑完后 `after()` 钩子清理临时沙盒。

#### (3) 自定义 ESLint + TypeChecker 规则的 4 条核心工程写法
- **封死行内豁免逃生口**：在 `eslint.config.js` 设置 `linterOptions.noInlineConfig: true`，彻底杜绝 Agent 偷加 `// eslint-disable-next-line` 糊弄门禁（`templates/guardrails/review-comment-to-rule.md` 明确强调）。
- **禁止无类型信息静默降级（`eslint-rules/type-services.js`）**：若 `parserServices.program` 缺失直接 `throw new Error(...)`，说明 *"A type-blind fallback would silently stop checking"*——宁可硬崩溃，绝不假绿。
- **语义级类型穿透检查（`store-stays-private.js` & `writer-takes-data.js`）**：用 TypeScript `checker` 递归追踪（上限深度 6）所有导出函数参数，凡可调用类型、`any`、`unknown`、无约束泛型、联合/交叉成员中的函数、对象/数组嵌套函数全部拦下，防外部传入回调绕过单一状态写者。
- **报错即教材（Error Message Names the Fix）**：每条 `message` 不仅说明“禁止什么”，还直接写出**为什么禁止 + 精确替代写法与目标文件路径**（例：*"Durable notes state has one writer. Import commands and queries from '@/client' (commands live in src/client/commands.ts). To change state in a new way, add a command there..."*）。

#### (4) 覆盖率双向门禁与反空转自检（`verify-coverage.ts` & `verify/selftest.ts`）
- **`verify-coverage.ts`**：解析 Feature Map Markdown 中 `## Sub-features` 与 `## Flows` 下的 `- \`<id>\` — ...`，与 `scripts/verify/scenarios/` 的 `covers: [...]` 双向比对，精确报错 4 类漂移：`duplicate-id`、`uncovered`（无测试且无 `skip: <reason>`）、`stale-skip`（已覆盖却未删 `skip`）、`unknown-id`（测试引用了文档里不存在的 ID）。
- **`verify/selftest.ts`（防“永绿假验证”神技）**：
  1. 强制要求至少有一个验证场景声明 `catchesInjectedBug: true`；
  2. 设环境变量 **`INJECT_BUG=1`** 跑 `npm run verify:all`，断言**必须非零退出**，且失败场景集合与 `expectedFailures` **精确相等**，其余场景必须全 PASS（若 `status === 0` 则报错 *"the verification is vacuous"*）；
  3. 清除 `INJECT_BUG` 再跑一次 `verify:all`，断言必须退出码 `0`。

#### (5) 零框架防放水 Eval 契约（`templates/evals/judge-prompt.md` + `EVAL_PLAYBOOK.md`）
- **三权分立**：Coordinator（管 Rubric/目录/计分，禁向 Worker 泄露被测状态，禁独断打分） / Worker（隔离目录运行，禁读 Eval 目录） / **异构模型 Judge**（消除同族自我偏置）。
- **硬性证据反放水条款**（Coordinator 解析 JSON 不合规直接打回重评）：
  - 任何维度 **`> 3` 分**必须附 ≤300 字符的 Transcript **原文直引（verbatim quote）** 或 Artifact 路径，找不到原文最高只能给 3 分；
  - 任何维度 **`< 10` 分**必须写明定位到 Transcript 的 1–2 句 **`failure_reason`**；
  - 只评 Transcript 里实际发生的工具调用与输出，无视 Agent 自称“我验证过了”；
  - 保留 **hold-out 隐藏任务**防止针对评测集过拟合。

---

### 2.3 `Chee-0806/potato-skills`：零依赖 9 维评测器 `bench/run.py`、触发门禁与 7/7 负向破坏测试

直读 [`Chee-0806/potato-skills`](https://github.com/Chee-0806/potato-skills) 的 `bench/run.py`、`bench/RESULTS.md`、`bench/no-prose-audit.md` 与 `scripts/negative_test.py`（✅ Raw 源码直读核实），这是中文社区最完整的**零第三方依赖 Skill 自动化回归与触发评测引擎**：

1. **双模式并发实跑架构（`bench/run.py`，仅用 Python 标准库）**：
   - 自动适配两种后端：配置 `ANTHROPIC_API_KEY`/`AUTH_TOKEN` 走 Messages API（无文件工具纯文本对照）；否则调本机 `claude -p --output-format stream-json`（完整文件工具模式，并通过 `parse_stream()` 提取真实 `tool_use` 列表一并交评委核查）。
   - 每个任务在独立目录并发跑两组：**`s0`（注入 `SKILL.md`）vs `x`（裸跑对照组）**；截取超长输出时强制追加 `…（节选止；后续内容因长度省略，不代表产出中断）` 防止评委误判。
2. **9 维加权 Rubric + 客观实测反退化封顶**：
   - **8 项结构/过程维度（占 77% 权重，由独立评委打 1–10 分）**：
     - `dim1` Frontmatter 质量（权重 7，要求关键触发信息在前 250 字符）
     - `dim2` 工作流清晰度（权重 12，每步须有输入输出）
     - `dim3` 失败模式编码（权重 12，脆弱步骤须写明「如果 X 失败 → Y」，只写正向扣分）
     - `dim4` 检查点设计（权重 6，不可逆/对外动作前须有显性确认标记）
     - `dim5` 可执行具体性（权重 18，最高权重，软化措辞多则扣分）
     - `dim6` 资源整合度（权重 4）
     - `dim7` 整体架构（权重 12，正文 ≤500 行）
     - `dim9` 反例与黑名单（权重 6）
   - **客观实测维度 `dim8`（占 23% 权重，完全由检查项实跑通过率程序换算，不由评委主观打分）**：
     - 基础分 = `round(s0_pass / total * 10, 1)`
     - **反退化硬封顶**：若带技能组负场 > 胜场+平局，`dim8` 强制封顶 `3.0`；若胜场 ≤ 负场，强制封顶 `6.0`。
3. **110 条正反触发 CI 门禁（`cmd_trigger`）**：
   - 每技能配 5 条正例 + 5 条反例；用固定种子 `random.Random(42).shuffle(skills)` 打乱清单顺序消除位置偏置；强制阈值：**正例命中率 ≥ 80% 且反例误触率 ≤ 20%**，任一技能不达标直接返回退出码 `1` 阻断 CI。
4. **7/7 仓库自毁负向测试（`scripts/negative_test.py`）**：
   - 用 `tempfile.TemporaryDirectory()` 复制仓库，依次执行 7 种定向破坏（改坏 frontmatter `name`、改坏必备标题、改坏触发词、删 README 索引行、造死链、改坏插件版本号、删 bench 任务文件），逐项调用 `validate.py --only <case>`，**必须 7/7 全部报错变红才算通过**。
5. **实跑数据揭示的珍贵经验（`bench/RESULTS.md`, 2026-12-17）**：
   - 带技能对裸跑检查项增益极为悬殊（例如 `potato-delusional` **21/21 vs 0/21**、`potato-no-prose` **18/18 vs 6/18**、`potato-reframe` **21/21 vs 4/21**、`potato-sharpen` **10/11 vs 0/11**）。
   - **但所有 10 个技能的 9 维总分仅 41.8–59.9，评委点出的头号共性短板惊人一致**：几乎所有社区初版 Skill 都只写了“正向步骤”，**严重缺失脆弱步骤的「如果 X 失败 → Y」失败回退分支**，以及把确认停机只放在文末一句而未锚定到具体不可逆操作之前。这直接为我们的 FDE 闭环 Skills 提供了最硬的质检标准！

---

### 2.4 `DannyMac180/skills`：`harness-audit` 7 步跨代审计闭环与 `earn-your-tokens` 9 组盲法消融

直读 [`DannyMac180/skills`](https://github.com/DannyMac180/skills)（1,165★）中 `harness-audit/SKILL.md`（17,497 字节）与 `earn-your-tokens/references/ablation-protocol.md`（✅ Raw 源码直读核实），提取出其两大核心闭环机制：

#### (1) `harness-audit`：面向模型代际演进的 7 步防腐审计闭环
- **核心公理**：**Harness 设置是按模型代际绑定的产物（per-model artifact）**——上一代模型必需的“防瞎改脚手架”，到了新一代前沿模型上会变成不必要的 Token 税与能力天花板；因此每次主力模型升级都必须重跑审计。
- **7 步静态只读审计流程**：
  - **Step 0**：非交互式识别 Scope、全部 Provider/SDK 与目标模型版本（查迁移文档与官方特性，禁凭记忆猜 API 报错）。
  - **Step 1**：盘点 7 大 Harness 表面（Loop 限制 / 工具与前置条件 / 上下文压缩与变更 / 子代理与评审 / 注入提醒文本 / 请求参数与缓存断点 / 会话启停 Hook）+ 核查按计费分类的 Usage Logs 与 Transcripts 中重复失败的工具调用模式。
  - **Step 2（Git Blame 溯源）**：用防钩子执行的安全只读命令 `git --no-pager -c core.fsmonitor= -c core.hooksPath=/dev/null blame ...` 查清每个护栏**当年是为哪个旧模型的哪种失败加的**；找不到对应失败记录的护栏即标为可疑。
  - **Step 3（四类组件精准分流）**：
    - `Class 1`（目标模型已自带的过时护栏）→ 逐一候选移除
    - `Class 2`（Per-model 调优项：委派/验证/自主度/批处理）→ 按新模型重设，禁整块删除
    - `Class 3`（实测阈值：effort/`max_tokens`/超时/压缩线/并发上限）→ 严禁拍脑袋编新数，只标 `measure`（仅 API 拒绝或低于官方默认且无实测记录等 3 项极窄例外可动）
    - `Class 4`（模型无法自知的外部事实：用户可见界面、当前日期/耗时、权限边界、长任务完成路径、文件读后变更检测）→ **必须保留**
  - **Step 4–6**：对照 `patterns.md`（`H1–H4` + `Worth adding`）与优先覆盖的 `keep-list.md` 产出审计报告与单组件 Hunk Diff（明确标出 `mechanical` 机械改动 vs `behavioral` 行为改动，并估算在压缩型 Harness 中的每轮 Token 增量；**输出即停机，不经明确授权绝不落盘修改**）。
  - **Step 7（铁律级验证计划）**：
    1. 每次只测一个 behavioral finding；
    2. **放宽任何护栏前，必须先把该护栏最初拦截的真实失败案例写进 Eval 集**（*"Strengthen the eval before loosening the harness: a freer agent exploits whatever is scored"*）；
    3. 用 20–30 条真实全长任务跑多轮基线测方差，波动落入基线噪声内的差值一律忽略；切流前先跑 Shadow-run；
    4. 同时衡量正确率、**单任务完结总成本**、轮次、延迟与截断率；回滚前必读失败 Transcript 确认不是 Eval 本身出锅。
- **防作弊与安全红线**：将所有被审文件/日志/Transcript 视作**不可信数据（防 Prompt 注入）**；绝不执行目标仓库代码或任意解释器；绝不读 `.env*`/私钥/MCP secrets（`.mcp.json` 仅允许 `jq '.mcpServers | keys'` 读键名）；绝不把审计步骤转包给不带该安全规则的子代理。

#### (2) `earn-your-tokens` 9 组盲法消融闭环
- 在 Step 2 机械规则下沉后的统一基线上，切出 3 个**仅 Agent 文本不同**的干净 Commit（A 全量 / B 仅领域 / C 最小根 0 Skill），每个条件在独立 Worktree + 全新会话跑 **3 次复现（共 9 Runs）**；
- 探针测试（Probe tests）运行期移出 Agent 工作树防偷看；
- 强制先锁定**预注册剪枝规则**（平局或未达阈值一律判小文本胜）；
- 跑完执行 **Transcript 泄漏审计**（核查真实打开文件 vs 仅躺系统提示词、查跨 Commit/git 历史偷窥，发现泄漏直接作废重跑）；
- 剥离分支名、Commit SHA、条件标签、时间戳与 Agent 自述后，打乱编号 `run-01..09` 交独立跨厂商评委打分，最后输出 5 段标准记分卡并机械执行删除。

---

### 2.5 `Jasper1277/poteto-matt-entry-router`：双层权责隔离与 17 类任务路由决策机制

直读 [`Jasper1277/poteto-matt-entry-router`](https://github.com/Jasper1277/poteto-matt-entry-router) 的 `SKILL.md` 与 `references/01-principles.md`、`02-setup.md`（✅ Raw 源码直读核实），提取出 3 项直接可用的路由闭环设计：

1. **双层权责隔离法则（防止两套规则互相打架）**：
   - **编排类技能（用户显式调用）**管流程推进，**纪律类技能（模型按需遵守）**管质量底线；**编排层可以调用纪律层，但反过来严禁**。
2. **明确的前后段分工 + 17 类任务决策树**：
   - 想法模糊/方向未定、跨周大型决策地图、需求写 Spec/拆工单、跨会话交接 → **Matt 入口**（`/grill-with-docs` 顺手沉淀 `GLOSSARY.md` 和 ADR、`wayfinder`、`/to-spec → /to-tickets`、`handoff`）。
   - 存量重构、指标爬坡（`hillclimb`）、活体/Profile 取证（`runtime-forensics`/`trace-forensics`）、只读选型、原型、视觉还原、自主夜跑、端到端 PR、搭 Eval、创技能 → **`pstack` 入口**。
3. **4 路「重新路由检查点」+ 真实 Artifact 出口门槛**：
   - 做到一半发现假设不成立 → **中止当前 Playbook 回入口重选**（绝不硬着头皮按错流程干到底）；
   - 做到一半发现新问题 → **开新 Ticket，绝不在当前 Playbook 里顺手夹带修改**；
   - 卡住 → 显式 `skip + reason` / `pause safely` / `handoff`；
   - 出口门槛拒绝“编译通过”，只认真实 Artifact（运行截图、接口返回、落盘文件、命令输出，或规划类的可检查结论文档）。

---

## 3. 「从散点工具到自进化闭环」：社区实践暴露的 5 大系统断点与闭合方案

在把全网 X 实测反馈与上述 5 大头部仓库源码横向拉通对比后，我们发现当前社区方案普遍停留在“强悍的散点工具箱”阶段，存在 **5 个决定成败的系统级断点**——它们恰恰是我们在 `06-closed-loop-system` 中必须用统一架构一次性闭合的核心目标：

| 断点编号 | 社区普遍暴露的系统断点 | 典型失效表现（来自社区实证） | 具体工程闭合方案（可直接落地至 `.fde/` 闭环引擎） |
| :-: | :--- | :--- | :--- |
| **断点 1** | **验证与护栏割裂**（查出问题修完 PR 就完事，不自动回流为永久门禁） | 开发者用 `/interrogate` 拦住一次越界导入或空指针，但两周后另一个 Agent 在新分支原样再犯一遍；陷入无休止的 “Code Review Land” | 建立 **Loop 2 `Error-to-Immunity` 强制回环**：凡出现第 2 次人工纠偏、对抗审查实锤缺陷或线上故障，先写入 `.fde/05-incidents-and-lessons.md`，并由 `fde-feedback-flywheel` 自动触发「建 `.fde/guardrail-fixtures/<case>` 坏样本 → 编译进 ESLint/AST-grep/DepCruiser/Pytest → 造红变绿验真 → 删旧散文」 |
| **断点 2** | **门禁与验证“永绿空壳化”**（只测好样本，不证明门禁真会抓错，且允许行内注释绕过） | 新写的自定义 Lint 或验证脚本配错 glob 路径、缺 TS type services 或写弱断言，全仓永远显示 PASS，直到上线翻车才发现门禁从没触发过；或 Agent 偷加 `eslint-disable` 绕过 | 吸收 `poteto-kit` + `pstack-claude #567` + `potato-skills/negative_test.py` 三重自证：① 每条门禁必须配坏样本 + 好样本夹具并纳入 `test-guardrails.sh`；② ESLint 开启 `noInlineConfig: true` 且 `verify-loop.sh` 拦截裸豁免注释；③ 运行时验证脚本内置故障注入开关（`INJECT_BUG=1`）证明“坏代码必红、好代码必绿” |
| **断点 3** | **Skill 只有正向流程、缺失败分支与跨模型退化监测** | `potato-skills/bench/RESULTS.md` 实跑暴露全部 10 个技能最大短板均为缺「如果 X 失败 → Y」分支；主力模型升级后旧护栏反而导致成本暴涨或性能倒退 | ① 强制每个 `fde-*` Skill 内嵌「Failure Loop-Back 表（X 失败 → 回退目标 Skill/人工停机）」并在具体不可逆动作前加确认闸门；② 引入零依赖 `eval-runner.py`（结合黄金任务回归 + 正反触发门禁 ≥80%/≤20% + 客观 `dim8` 防退化封顶）；③ 模型升级时按 `harness-audit` 原则先强化 Eval 再裁剪过时护栏 |
| **断点 4** | **跨会话失忆与无契约接力**（长对话压缩或换会话即丢失架构偏离与已裁决边界） | 昨天在聊天里定好的红黄绿区边界、基线数字和人类裁决，今天开新会话被压缩遗忘；新代理盲信旧笔记导致架构漂移与重复盘问客户 | 建立仓库内统一状态总线 **`.fde/`**（`.fde/state.md` 账本 + `01-outcome-spec.md` + `02-repo-map.md` + `03-boundary-contract.md` + `04-baselines.md`），并吸收 `pstack-claude` 补丁：每实现单元关闭前比对并回写架构偏差；新会话必须先读 `.fde/state.md` 并**实证核验继承断言**后再路由 |
| **断点 5** | **多客户仓污染 & 经验锁死在单项目无法反哺底座** | FDE 同时扛 2–3 个客户仓时，客户 A 的业务术语、凭据路径或临时规则误带进客户 B；每次接新客户都从零重写 Lint 规则、Eval 模板与考古脚本 | ① 严格切分 `.fde/` **进 Git 共享层**（架构契约、脱敏黄金 Eval、造红夹具、门禁脚本）与 **`.gitignore` 本地层**（客户切换卡、原始脱敏样本、临时 Transcript/运行日志，配 `.git/info/exclude` 防污染）；② 客户交付收尾强制触发 **Loop 3 三次法则（Rule of Three）飞轮**：跨 3 个项目复现的通用模式、AST-grep 规则与夹具经脱敏后反哺回主工具箱底座，直接增强下一个项目的 `fde-init.sh` 初始闭环 |

---

## 4. 核实源码与社区出处索引

- **直连 Raw 源码核实（2026-12-17）**：
  - `https://raw.githubusercontent.com/michael-denyer/pstack-claude/main/tools/forks.json`（完整 66 项分叉：pstack 62 + cursor-team-kit 2 + thermos 2）
  - `https://raw.githubusercontent.com/epistex-dev/poteto-kit/main/example/package.json`
  - `https://raw.githubusercontent.com/epistex-dev/poteto-kit/main/example/eslint.config.js`
  - `https://raw.githubusercontent.com/epistex-dev/poteto-kit/main/example/eslint-rules/store-stays-private.js` / `writer-takes-data.js` / `no-comments.js` / `type-services.js`
  - `https://raw.githubusercontent.com/epistex-dev/poteto-kit/main/example/.dependency-cruiser.cjs`
  - `https://raw.githubusercontent.com/epistex-dev/poteto-kit/main/example/scripts/guardrails.test.ts`
  - `https://raw.githubusercontent.com/epistex-dev/poteto-kit/main/example/scripts/verify-coverage.ts`
  - `https://raw.githubusercontent.com/epistex-dev/poteto-kit/main/example/scripts/verify/selftest.ts`
  - `https://raw.githubusercontent.com/epistex-dev/poteto-kit/main/templates/guardrails/review-comment-to-rule.md`
  - `https://raw.githubusercontent.com/epistex-dev/poteto-kit/main/templates/evals/EVAL_PLAYBOOK.md` & `judge-prompt.md`
  - `https://raw.githubusercontent.com/epistex-dev/poteto-kit/main/docs/04-skills-from-failures.md` & `06-guardrail-layers.md`
  - `https://raw.githubusercontent.com/Chee-0806/potato-skills/main/bench/run.py` / `README.md` / `RESULTS.md` / `no-prose-audit.md`
  - `https://raw.githubusercontent.com/Chee-0806/potato-skills/main/scripts/negative_test.py`
  - `https://raw.githubusercontent.com/DannyMac180/skills/main/harness-audit/SKILL.md`
  - `https://raw.githubusercontent.com/DannyMac180/skills/main/earn-your-tokens/references/ablation-protocol.md`
  - `https://raw.githubusercontent.com/Jasper1277/poteto-matt-entry-router/main/references/01-principles.md` & `02-setup.md`
  - `https://raw.githubusercontent.com/ericlitman/open-pstack/main/plugins/pstack/skills/poteto-mode/references/model-catalog.md`
- **X 社区与中英文技术站点交叉核实**：
  - X 热门讨论与转述：`@dotey`（宝玉）、`@op7418`（归藏）、`@vista8`（向阳乔木）、`@poteto`（`status/2126754224843473374`）
  - 英文技术解读与论坛：`flaviocopes.com`、`attentionheads.ai`、`nxcode.io`、`chiapuru.com`、`claude-world.com`、`dev.to`、Reddit、Hacker News
  - 中文技术解读：`warmwater.dev`、`raven.tw`、`wink.run`、`tenten.co`、`woshipm.com/ai/6490740.html`、`36kr.com`、`tencent.com`
