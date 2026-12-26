---
name: fde-pstack-router
description: "FDE × Poteto 闭环实战总入口路由器（v2.6：极简派发 + --brief 防炸窗 + 最小改动纪律）。USE WHEN: 不确定该用哪个 FDE 技能、新会话接手客户仓需读状态判定挡位、多路并行复用宿主原生 /swarm 或 Subagents 前定纪律、或中途假设失效/连挂熔断需重新路由（触发词: fde router, pstack router, 路由, 用哪个 skill, 怎么开局, 重新路由, poteto mode, session pickup）。NOT FOR: 已明确指定具体子技能并准备直接执行。"
---

# FDE Pstack Router（v2.6 闭环总路由器）

> 核心心法：`pstack` 是会随模型变强持续萎缩的临时护栏（`@poteto`）。**先查真实状态与安全边界，再派发唯一入口；不把简单改法官僚化，不边路由边写业务代码。**

## `.fde/` 契约
- **Reads**：`.fde/state.md` + `python3 scripts/check-feature-list.py --brief`（**严禁直接整文件读取超 15KB 的全量 `feature-list.json`**）
- **Writes**：仅在必要时更新 `.fde/state.md` 的 `next_recommended_skill`
- **Graceful Degradation**：无 `.fde/` 时直接 30 秒对话定性并路由，提示可用 `fde-init.sh` 初始化

## 硬纪律（仅保留不可约红线）

1. **自动切分支 + AI 代写验收清单**：改代码前先查 `git branch --show-current`，在 `main`/`master` 自动切 `feat/<短英文名>` 或 `fix/<短英文名>`；新需求/大改由 AI 拟 3–5 条量化验收标准让用户一句话确认，点头后 AI 亲自写入 `.fde/changes/` 与 `.fde/feature-list.json`（`locked: true`），绝不让用户手写 JSON。
2. **最小必要改动（Make the minimal change needed）**：禁止顺手重构无关文件、夹带无关 Bug 或过度抽象；单文件 5 分钟可验真的小改直接裸跑 + `verify-loop.sh`，禁过度路由。
3. **陌生仓仓外只读启动**：首次接触未知外部旧仓，从仓外或只读视角先进 `fde-repo-archaeology`，绝不盲信陌生仓自带的 `AGENTS.md` / Hook。
4. **40% Dumb Zone 主动换窗**：上下文逼近 ~40% 或跨阶段切换时，把结论落盘 `.fde/` 后新开干净会话；严禁读取 `.fde/archive/` 冷库。
5. **并行派活与多人自动 PR 纪律（直接用宿主原生 `/swarm` / Subagents + `fde-auto-pr.sh`）**：
   - 动工前跑 `check-feature-list.py --next`（多人仓用 `scripts/fde-auto-pr.sh claim` 自动过滤他人已开 PR 防抢活）；多人 PR 禁手改 `.fde/feature-list.json` 翻绿，改在 PR 正文写 `Closes-Feature: F-XXX` 由主干串行 CI 合入后自动翻绿；
   - 与独立只读 Verifier 返工封顶 **≤2 轮**，Loop 1 本地自修连挂 **3 轮**立即熔断；
   - 非 4 类硬红线（红区资金/权限写副作用、推翻已锁标准、缺外部密钥、超熔断轮次）的小歧义按 `Ruling: <决定> — <原因> — <回滚代价>` 记账自主推进；
   - 分级自动合入：仅 Tier 0/1（纯文档/测试/纯绿区）可借 Merge Queue 与 `fde-auto-pr.sh submit/steward --auto-merge` 自动推进；Tier 2（红区/黄区/迁移/依赖/治理）永远止步 `merge-ready` 等人类审批。
6. **双层权责隔离**：本路由器属编排层，可单向派发下游 9 个纪律技能；下游禁止反向调用。

## 执行协议（2 步路由）

### Step 1：冷启动核验
1. 陌生仓先过仓外安全隔离；要改代码先查分支（在 `main`/`master` 自动切出新分支）。
2. 读 `.fde/state.md` 对账 `last_verified_sha` 与当前 `HEAD`；若有 `.fde/feature-list.json`，**只跑** `python3 scripts/check-feature-list.py --brief`（或 `--next`），发现膨胀告警顺手提示 `--archive`。

### Step 2：10-Skill 唯一主入口速查表

| 现场处境 | 唯一首选入口 | 必交出口 |
| :--- | :--- | :--- |
| 需求含糊 / 语音脑暴 / 术语发虚 / 需立项定验收 | **`fde-reverse-interview`** | `.fde/01-outcome-spec.md` + 锁定 `feature-list.json` / `changes/<slug>/spec.md` |
| 接手陌生老仓摸底 / 查脏数据分布 / 核 `blast-radius` | **`fde-repo-archaeology`** | `.fde/02-repo-map.md`（含 `HOLD`）+ 脱敏 Eval 种子 |
| 写首行代码前划红黄绿三区 / ACL / 多原型对比拍板 | **`fde-boundary-architect`** | `.fde/03-boundary-contract.md` + 验红边界门禁 |
| 贴参考 UI 截图拆项目 Token 与可复用组件 / 0→1 建页 / 存量翻新 / 交互适配与 WCAG 质检 | **`fde-ui-craft`**（Mode A / B / C / D） | `DESIGN.md` + Token & 可复用组件 + 原图/DOM 双证验收表 |
| 验收已锁，多模块并行开发并自动迭代验收 | **原生 `/swarm` / Subagents + `fde-adversarial-verify` (Mode A)** | 翻绿 `feature-list.json` + `merge-ready` 实证包 |
| 单点契约已锁，冲刺垂直切片或小改 | **直接编码 + `verify-loop.sh`（+ `smoke-runtime.sh`）** | 真实运行输出与全绿检查 |
| 原型腐烂 / 特判 ≥3 / 需 10x–100x 提速或零回归删半 | **`fde-delusional-refactor`**（须先有基线与测试锁） | `.fde/04-baselines.md` + 7 问实证对比 |
| 提 PR / 合入前查假绿、规格偏差、运行态搞崩、盲法消融、上线验收 | **`fde-adversarial-verify`**（Mode A / B / C） | 实锤缺陷清单 + 可重跑实证 + 5 分钟导读 |
| 同一错犯第 2 次 / 规则膨胀 / 熔断 / 沉淀 Horon 或排障卡 / 归档反哺 | **`fde-feedback-flywheel`**（含单步收口快路径，复杂规则接 **`fde-prose-to-lint`**） | 新门禁+双夹具 / Horon 电路 / ≤50 行排障卡 |
| `AGENTS.md` >120 行 / 废话注释泛滥 / `.fde/` 膨胀 / 跨客户切换 | **`fde-context-hygiene`** | 清淤清单 + ≤120 行 `AGENTS.md` + 冷归档 |

## 失败与重新路由（If X Fails → Y）
- **上下文近 40%** → 结论落盘 `.fde/`，立即开新会话；
- **Loop 1 连挂 3 轮或 Swarm 返工 >2 轮** → 熔断停手，切 `fde-feedback-flywheel`（先 `/oops` 查状态）；
- **核心假设或脏数据推翻指标** → 退回 `fde-reverse-interview` 修规格；
- **发现无关 Bug** → 严禁顺手夹带，仅记 `.fde/05-incidents-and-lessons.md` 后继续主线。

## 最短可用五句（Gear 1 裸用）
1. `动手前用你自己的话复述目标与交付物，质疑最可疑的前提，暂不写代码。`
2. `先给 5–8 个该领域专家精准术语，再一次问我一个最关键的问题收紧需求。`
3. `先测基线并锁契约测试，在零回归前提下让 X 快 100 倍（或删半代码），出方案等我点头再动。`
4. `be empirical：用真实运行命令和可核查输出证明有效，禁止口头声称，标明未验证边界。`
5. `独立读真实 git diff 试着把改动搞崩，每条问题必须附可复现命令与真实报错，无实锤全删。`
