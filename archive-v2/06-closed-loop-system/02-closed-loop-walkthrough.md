# FDE 端到端闭环实战推演手册（Acme 企业财务对账系统全景示范）

> **推演目标**：用一套高度贴近真实企业交付现场的端到端案例，把 [`00-closed-loop-architecture.md`](00-closed-loop-architecture.md) 中的 **三层嵌套闭环（Loop 1 / Loop 2 / Loop 3）**、**`.fde/` 状态工件总线**、**9 个闭环联动 Skills** 以及 **`05-templates/closed-loop-kit/` 可执行引擎** 完整串起来——让你一眼看清「每个阶段敲什么命令、读/写哪个 `.fde/` 工件、遇到报错和反复犯错时系统如何自动免疫并最终反哺底座」。

---

## 一、实战场景设定：Acme 制造集团财务/合同自动对账系统

- **客户原始模糊需求**：*“我们财务部每月要人工核对 5,000 份采购合同 PDF、入库单和 ERP 发票，经常出错又加班，你们用 AI 帮我们全自动对账并自动回写 ERP 付款审批吧。”*
- **真实技术环境**：混合栈（`mixed`）——已有 TypeScript 前端审核台 + BFF（Node/TS），新接 Python 财务抽取与对账管线；客户旧 ERP 导出存在 GBK 乱码、残缺日期、跨月冲红单（退货负数发票）以及第三方税控网关每周二凌晨维护限流。
- **交付周期目标**：6 周内从零进场走到生产 Shadow Mode 验收与客户运维接管。

---

## 二、Minute 0：一键初始化 `.fde/` 闭环骨架（Gear 2 起步）

不要花两天手搭工程脚手架，也不要一进门就强开重型全套消融框架。既然已确定要做多周开发且接入旧 ERP，直接以 **Gear 2（标准闭环）** 初始化：

```bash
# 假设本工具箱位于 ~/fde-toolkit，当前位于客户项目根目录 ~/work/acme-recon
bash ~/fde-toolkit/05-templates/closed-loop-kit/fde-init.sh \
  --target . \
  --gear 2 \
  --client acme-recon \
  --stack mixed
```

**初始化完成后自动落盘的闭环基础设施**（零侵入客户业务源码）：
- 根目录极薄 `AGENTS.md`（**≤120 行**，仅含红/黄/绿区表、一键验证入口与核心指针）；
- `scripts/verify-loop.sh`（单命令本地 + CI 验证入口）与 `scripts/test-guardrails.sh`（门禁造红自证引擎）；
- `.fde/state.md`（全局闭环状态账本，`gear: 2`, `stage: discovery`, `active_gate: Gate-1`）；
- `.fde/01-outcome-spec.md` ～ `.fde/05-incidents-and-lessons.md` 骨架与 `.fde/guardrail-fixtures/`；
- `.fde/local/` 自动幂等写入 `.gitignore`（`# >>> fde-closed-loop >>>` 区块），隔离个人切换卡、原始脱敏前账单与运行 Trace。

---

## 三、Loop 3 启程（Day 1–2）：需求穿透 → 老仓考古 → 红/黄/绿三区定界

### 3.1 Step 1：需求穿透（`fde-reverse-interview`）
1. **触发技能**：在干净会话中调用 `fde-reverse-interview`，贴入客户会议纪要，**隐藏你自己的技术方案猜想**。
2. **`Attack the Premise` 穿透伪目标**：反向采访直接挑战「全自动回写 ERP 付款审批」这一高危前提——经五问门禁核实：
   - **误判代价**：放过一张错误付款单（FP）直接造成资金损失，代价极高 → **禁止全自动写库，必须走 HITL 财务一键复核**；
   - **人工基线**：当前人工核对 1 份耗时 6 分钟、错漏率 3.2%；
   - **真实脏样本**：要求财务部导出 **30 份真实生产脱敏账单+合同**（存入 `.fde/local/raw-samples/`，绝不进 Git）；
   - **写操作半径**：一期只产出带证据链的对账差异单，确认写入仅允许经财务点击审批按钮触发幂等接口；
   - **Kill Switch**：任何 AI 异常或超时，工单自动回退至原 ERP 人工审核队列。
3. **工件落盘**：写入 `.fde/01-outcome-spec.md`（1 页纸目标契约 + 3 条明确 Non-goals），并更新 `.fde/state.md`（`stage: archaeology`）。

### 3.2 Step 2：30 分钟老仓考古与脏数据画像（`fde-repo-archaeology`）
1. **触发技能**：调用 `fde-repo-archaeology`（承接 `poteto/how` 思路，用独立只读探索保护主上下文零污染）。
2. **执行动作**：
   - 核验客户既有 BFF 的 `package.json`、测试命令与 `git log --no-merges -n 200` 热点文件，标出“一碰就炸”的旧权限中间件；
   - 生成只读探测脚本扫描 `.fde/local/raw-samples/` 中的 30 份真实样本，暴露出业务方没提过的 **3 个暗礁**：23% 账单含跨月冲红负金额、14% 日期格式混用 `2026.03.1` 与中文日期、第三方税控网关每周二 02:00–03:00 返回 429/503。
3. **工件落盘**：
   - 写入 `.fde/02-repo-map.md`（将税控网关维护窗口与冲红单财务口径显式标为 **`HOLD`**，防止后续文档清淤误删）；
   - 生成彻底脱敏的 `.fde/evals/golden-cases.json` v0 种子（覆盖冲红单、乱码日期等边界）；
   - 填写本地 `.fde/local/client-context-switch-card.md`（不入 Git）。

### 3.3 Step 3：红/黄/绿架构定界与首次造红自证（`fde-boundary-architect`）
1. **触发技能**：调用 `fde-boundary-architect`（读取 `.fde/01-outcome-spec.md` + `.fde/02-repo-map.md`，先跑 `blast-radius` 核查旧权限影响面）。
2. **锁定物理三区边界**并写入 `.fde/03-boundary-contract.md`：
   - **红区 `src/core/`（确定性、严审查）**：财务金额核对状态机、幂等写入 ERP Adapter、RBAC 权限校验、脱敏与熔断器；
   - **黄区 `src/acl/`（防腐层与强类型契约）**：ERP 脏字段/GBK/非标日期清洗、税控网关限流重试、Pydantic/Zod 出口强校验；
   - **绿区 `src/agent/` & `src/ui/`（可抛弃探索区）**：LLM 合同条款抽取 Prompt、对账异常归因编排、财务 HITL 审单前端。
3. **首次门禁自证（防止“永绿假门禁”）**：
   ```bash
   # 验证全部 bad/ 违规样本必红 + 全部 good/ 合规样本必绿
   bash scripts/test-guardrails.sh \
     --root . \
     --rules guardrails/ast-grep-rules.yml \
     --fixtures .fde/guardrail-fixtures

   # 注入故障验证测试脚本本身不会空转放水（反空转自检成功捕获注入故障后返回 exit 0）
   bash scripts/test-guardrails.sh \
     --root . \
     --rules guardrails/ast-grep-rules.yml \
     --fixtures .fde/guardrail-fixtures \
     --inject-bug
   ```

---

## 四、Loop 1 微闭环（Day 3–5）：72h 垂直切片 + 自修 + 3 轮失败熔断演练

### 4.1 正常微闭环节奏（72 小时打通真实脏数据切片）
每天进仓先跑 `fde-pstack-router` 读取 `.fde/state.md`，委托 Agent 在红/黄/绿边界内实现「30 份脱敏账单 → ACL 清洗 → 异常归因 → 审单界面」单条端到端切片。每次提交前由 Agent 自行循环运行：

```bash
bash scripts/verify-loop.sh --update-state
```
- 只要输出存在 `FAIL`，Agent 根据结构化报错自修并重跑，直到全绿并交出**真实运行输出 + 审单截图**（拒绝只看 build log）。

### 4.2 实战演练：Loop 1「3 轮失败熔断器」触发与自救
- **故障现场**：在实现“跨月冲红单税额四舍五入容差”时，Agent 连续 3 轮修改仍导致红区状态机单测 `test_storno_rounding` 报 `FAIL`。
- **禁止的错误动作**：继续在同一条已经充满试错噪音的会话里追加“再仔细想想，换个写法试试”。
- **闭环强制熔断动作**：
  1. **立即停手**，执行 `git diff` 归档失败尝试；
  2. 按 `poteto/noodle` 的 `/oops` 铁律**先查状态/数据/配置再查业务代码**：检查 `.fde/02-repo-map.md` 发现原冲红单口径写的是“按税前价汇总后再算税额”，而 Agent 默认按单行含税价四舍五入——**前提本身错了（`Attack the Premise`）**；
  3. 登记进 `.fde/05-incidents-and-lessons.md`（`INC-001`, `repeat_count: 1`）；
  4. **开启全新干净会话**（Fresh Subagent），把准确前提与最小失败用例喂给新会话，1 轮根因修复，跑通 `bash scripts/verify-loop.sh --update-state` 写回新 `commit_sha` 与 `patch_id`。

---

## 五、Loop 2 自免疫中闭环（Week 2–3）：同类错第 2 次出现 → 永久编译为硬门禁

### 5.1 触发信号
第 2 周做抽样审查时发现：**AI 第 2 次**在绿区 `src/agent/` 里为了“图省事让代码不崩”，写了裸 `catch (e) {}` 静默吞掉税控网关超时异常，并且试图直接从绿区 `import` 红区底层的 ERP DB Client。

### 5.2 五步 Error-to-Immunity 自免疫流水线
严禁只在 `AGENTS.md` 里追加一句“请务必不要吞异常、不要跨层导入”，而是完整走完 Loop 2：

1. **步骤 1（信号登记与夹具生成）**：触发 **`fde-feedback-flywheel`**
   - 核查 `.fde/05-incidents-and-lessons.md` 发现同类错误 `repeat_count = 2`（达到免疫门槛），登记 `INC-002`；
   - 在 `.fde/guardrail-fixtures/bad/` 与 `good/` 确认或补齐成对最小样本（如 `bad-cross-layer.ts` / `bad-swallow-catch.ts` 与 `good-acl-service.ts`），同步更新 `manifest.json`。
2. **步骤 2（编译硬门禁）**：派发 **`fde-prose-to-lint`**
   - 将规则固化进 `guardrails/ast-grep-rules.yml` 与 `guardrails/dependency-cruiser.cjs`，确保报错信息直接写出**正确替代写法**（例如：“请通过 `src/acl/erp-client.ts` 的受控方法调用，禁止绿区直连 DB”）。
3. **步骤 3（双断言造红自证）**：运行 `test-guardrails.sh`
   ```bash
   bash scripts/test-guardrails.sh \
     --root . \
     --rules guardrails/ast-grep-rules.yml \
     --fixtures .fde/guardrail-fixtures
   ```
   - 必须亲眼确认 **所有 `bad/` 样本精确报红、所有 `good/` 样本全绿放行**；若任一坏样本未红，严禁进入下一步删文！
4. **步骤 4（清淤删旧散文 + `HOLD` 防误删）**：派发 **`fde-context-hygiene`**
   - 彻底删除 `AGENTS.md` 中已被上述规则替代的口头提醒，将 `AGENTS.md` 压回 **≤120 行**（本例瘦身至 68 行）；
   - 审计过程中遇到“税控网关每周二凌晨维护”与“财务冲红单口径”，依据 `HOLD` 白名单完整保留，**输出删改清单并停机等人类确认后再执行**。
5. **步骤 5（总闭环验真并回写状态账本）**：
   ```bash
   bash scripts/verify-loop.sh --with-guardrail-self-test --update-state
   ```
   - `.fde/05-incidents-and-lessons.md` 中 `INC-002` 状态推进为 `prose_deleted`，`.fde/state.md` 同步更新 `last_verified_sha`、`patch_id` 与 `agents_md_lines: 68`。从此之后，任何新开的 AI 会话在绿区写裸 catch 或越界导入，60 秒内立刻被机器拦死并引导自修。

---

## 六、受控 10x 重构跃迁（Week 4）：升挡 Gear 3 + TSV 决策日志

- **瓶颈暴露**：用 500 份脱敏账单压测垂直切片，推算 5,000 份月度账单总耗时 **18 分钟**、单次月结 Token 成本超客户预算 **3.5 倍**。
- **客观信号达标 → 升挡 Gear 3**（幂等补齐 Eval 与消融工具链，不覆盖已有业务契约）：
  ```bash
  bash ~/fde-toolkit/05-templates/closed-loop-kit/fde-init.sh \
    --target . \
    --gear 3 \
    --client acme-recon \
    --stack mixed
  ```
- **触发 `fde-delusional-refactor`（四道闸门防破坏）**：
  1. **Step 0 真实栈探测 + 先测基线**：实测当前吞吐与 Token 消耗，写入 `.fde/04-baselines.md`（绑定当前 Commit SHA）；
  2. **只锁 3 条硬不变量**：① 金额对账零误差；② 既有单测 + 黄金集 `golden-cases.json` 零回归；③ 红区 HITL 审批契约不动；
  3. **单轴 100x 改写并强制停机确认**：Agent 输出唯一改写 Prompt（“在不违反上述 3 条不变量前提下，将 5,000 份账单对账耗时压低 100x、Token 成本压低 90%”），**立即停机等待人类拍板**；
  4. **隔离分支 + 1 改 1 验 1 TSV 日志**：人类批准后在独立分支执行——先用确定性规则（哈希+精确金额/单号匹配）前置过滤 88% 无歧义常规账单，仅将 12% 复杂异常单批量送入 LLM 结构化归因。每步记 1 行 TSV 决策日志，最终 5,000 份耗时降至 **14 秒**、Token 成本降 **91%**，逐项通过 7 问性能核查并回写 `.fde/04-baselines.md`。

---

## 七、上线前验真、盲法消融、Shadow Mode 与底座反哺（Week 5–6）

### 7.1 异构“搞崩”审查与黄金集/盲法消融验真（`fde-adversarial-verify`）
1. **Mode A（异构“搞崩”审查）**：派与主力编码不同厂商的模型尝试搞崩系统，仅保留带真实复现命令与报错输出的实锤。审查者用并发重复提交命令实锤复现出 **1 条幂等键未覆盖“作废重开同号发票”的边缘漏洞**（其余 4 条纯风格猜测全部丢弃）。
   - 该实锤立即送入 **`fde-feedback-flywheel`** → 补红区幂等单测 + 追加脱敏回归用例 `CASE-031` 到 `.fde/evals/golden-cases.json`！
2. **运行零依赖黄金集回归与盲法消融记分**：
   ```bash
   # 1a. 首次运行先冻结黄金集基线报告（如尚未生成 .fde/evals/baseline-report.json）
   python3 scripts/eval-runner.py run \
     --cases .fde/evals/golden-cases.json \
     --out .fde/evals/baseline-report.json

   # 1b. 后续每次改动对照基线跑回归（低于阈值或相对基线出现任一回归，立即 exit 1）
   python3 scripts/eval-runner.py run \
     --cases .fde/evals/golden-cases.json \
     --baseline .fde/evals/baseline-report.json \
     --out .fde/local/eval-latest.json

   # 2. 对两套异常归因 Prompt 候选方案跑盲法消融裁决（自动校验泄漏词、双遍换序、强证据直引与冗长偏置）
   python3 scripts/eval-runner.py score-ablation \
     --input .fde/local/ablation-scores.json \
     --min-delta 2.0 \
     --out .fde/local/ablation-scorecard.md

   # 3. 跑 CI 级全量闭环门禁（含 AGENTS.md ≤120 行、造红自证、Eval 与状态回写）
   bash scripts/verify-loop.sh \
     --ci \
     --with-guardrail-self-test \
     --with-eval \
     --update-state
   ```
3. **权力分立闸门**：全绿后严格停在 **`merge-ready`**，由 FDE 人类核对验证产物（黄金集报告 + 消融记分卡 + 审单录屏）后亲自合入。

### 7.2 Shadow Mode 灰度与数据飞轮（Week 5–6）
1. 在客户生产环境旁路开启 **Shadow Mode 连续运行 7 天**（仅读真实单据产出对比报告，不触发自动写库）；
2. 每日将低置信度样本与财务人员的人工修正记录聚类出 Top-3 失败模式，脱敏后追加进 `.fde/evals/golden-cases.json`；
3. 第 7 天实测准确率 99.4%（人工基线 96.8%）、单份耗时从 6 分钟降至 18 秒、P95 延迟 3.1s，演练 1 分钟 Kill Switch 回退成功，交付由真实部署脚本反推的**零明文密钥 Runbook**（对照 `fde-stage-gates-checklist.md` Gate 4 & 5 全勾通过）。

### 7.3 Loop 3 终极闭合：三次法则底座反哺（`fde-feedback-flywheel`）
撤离前最后 30 分钟，触发 `fde-feedback-flywheel` 盘点 `.fde/05-incidents-and-lessons.md`：
- 发现「非标中文日期/冲红负金额 ACL 清洗契约」与「外部第三方网关强制超时+熔断 `ast-grep` 规则」已在 3 个企业客户项目中反复出现（`rule_of_three_count >= 3`）；
- 经**强制停机脱敏审查**（确认零 `Acme` 专有名词、零客户表名、零内网域名与密钥）后，抽离为通用规则与造红夹具回流进主工具箱 `05-templates/closed-loop-kit/`。
- **复利达成**：下一个客户项目执行 `fde-init.sh` 的第 1 分钟起，就已经天生免疫了前三个客户踩过的所有深坑。
