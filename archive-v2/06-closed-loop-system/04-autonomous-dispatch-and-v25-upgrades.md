# v2.5 升级指南：人类定验收标准 → Agent 自助派发闭环

> **升级定位**：本指南沉淀了基于 2026-12-20 全球顶级工程团队（OpenAI / Stripe / Vercel / Cloudflare / Anthropic / HumanLayer）与 27 个前沿开源标杆（`superpowers` / `gstack` / `OpenSpec` / `ponytail` / `compound-engineering` / `knip` / `gh-aw`）横向对标后拍板的 **方案 A（v2.5 极轻高质升级）**。所有新增能力均坚持**零重型运行时依赖、按需渐进开启**，核心突破在于真正打通**「人类只给并锁定验收标准 → Agent 自助派发多子代理自动迭代验收 → 止步 `merge-ready` 交人类一键拍板」**的本地自治闭环。
>
> **上游对标实证档案**：[`01-raw-sources/frontier-x-and-industry-benchmark-2026.md`](../01-raw-sources/frontier-x-and-industry-benchmark-2026.md) & [`01-raw-sources/frontier-oss-workflows-comparison.md`](../01-raw-sources/frontier-oss-workflows-comparison.md)。

---

## 一、核心解构：「#2 + #6」如何实现人类只给验收标准、Agent 自助派发？

过去多 Agent 协作容易退化成两种极端：**要么人类当全职微操保姆（每一步都要手工贴提示词给子代理）**，**要么放任 Agent 无限自由发挥（偷删难用例、改松验收线、多代理互相覆盖文件、烧穿账单）**。

v2.5 通过 **两大机械构件的咬合**彻底破解这一困局：
- **构件 A（防篡改验收契约）**：`.fde/feature-list.json` + 零依赖校验器 [`check-feature-list.py`](../05-templates/closed-loop-kit/check-feature-list.py)（吸收 Anthropic 长程 Harness 实证：结构化 JSON 比 Markdown 显著抗模型偷改/跳用例）；
- **构件 B（宿主原生编排 + 3 条核心铁律内化）**：践行 `subtract-before-you-add`，**刻意不新增冗余的独立编排 Skill**（避免与 Claude Code / Cursor / Antigravity / Codex 原生 `/swarm` 和 Subagents 重叠），直接复用宿主原生多子代理能力，并将最核心的 3 条铁律（`--next` 领活 + 未过独立验收禁翻 `passing`、与 Verifier 返工硬封顶 ≤2 轮、非 4 类硬红线记 `Ruling` 自主推进）直接并入 [`03-skills/fde-pstack-router/SKILL.md`](../03-skills/fde-pstack-router/SKILL.md)、[`03-skills/fde-adversarial-verify/SKILL.md`](../03-skills/fde-adversarial-verify/SKILL.md) 与 [`05-templates/AGENTS.md.template`](../05-templates/AGENTS.md.template)。

### 1.1 人类定验收 → Agent 自助派发与迭代验收全链路拓扑

```mermaid
flowchart TB
    H["人类架构师 / FDE<br/>在 .fde/feature-list.json 写明<br/>acceptance_criteria + verify_cmd + locked: true"]

    subgraph COORD["Coordinator（宿主原生 /swarm 或 Subagents · 遵循 AGENTS.md 与 fde-pstack-router）"]
        C0["Step 0 预检:<br/>1. check-feature-list.py --next 拉取依赖就绪 todo<br/>2. 检查当前上下文 < 40% (Dumb Zone 红线)<br/>3. 划分零碰撞文件归属 / Worktree (.worktreeinclude)"]
        C1["Step 1 自助拆包派发 1–4 个 Builder<br/>首行强注入 AGENTS.md + acceptance_criteria + verify_cmd"]
    end

    subgraph BUILD["并行 Builder 子代理（独立上下文 / 独立 Worktree）"]
        B1["Builder-1: 模块/特性 A<br/>本地 verify-loop.sh (≤3 轮自修熔断)"]
        B2["Builder-2: 模块/特性 B<br/>本地 verify-loop.sh (≤3 轮自修熔断)"]
    end

    subgraph VERIFY["独立只读 Verifier（建议异构厂商模型 · 双阶段审查）"]
        V1["Stage 1 · 规格符合度审查<br/>逐条对照 feature-list.json / .fde/changes/<slug>/<br/>查漏做、查私自夹带"]
        V2["Stage 2 · 代码质量与实证搞崩<br/>3 行替代反过度工程测试 + 真实命令复现实锤"]
        V1 --> V2
    end

    G["机械防作弊门禁:<br/>1. verify-loop.sh PASS<br/>2. check-feature-list.py --base HEAD<br/>(严禁 Builder 删特性/改松标准/空证据写 passing)"]

    DONE["Coordinator 回填:<br/>status: passing + verified_patch_id + 可重跑证据<br/>止步 merge-ready 交人类一键拍板"]
    FB["超 ≤2 轮 Fix-Forward / 3 轮熔断:<br/>自动止损转 fde-feedback-flywheel 登记错题"]

    H --> C0 --> C1
    C1 --> B1 & B2
    B1 & B2 --> VERIFY
    V2 -->|"实锤缺陷 (≤2 轮 Fix-Forward)"| B1 & B2
    V2 -->|"超 2 轮熔断"| FB
    V2 -->|"双阶段 PASS"| G
    G -->|"防作弊校验 PASS"| DONE
    G -->|"检测到偷改标准/空证据"| FB
```

### 1.2 四道防失控铁律：为什么它既高度自治又绝不作弊？

1. **权力三权分立**：
   - **人类**负责锁定 `.fde/feature-list.json` 的 `acceptance_criteria`、`verify_cmd` 与 `locked: true`；
   - **Builder** 只在分配的目录/Worktree 写代码、跑 `verify-loop.sh`，**物理禁止修改 `acceptance_criteria`、`verify_cmd`、删除特性或自行填写 `status: "passing"`**（由 `check-feature-list.py --base HEAD` 机械拦截）；
   - **独立只读 Verifier** 严禁改业务代码，强制按 **Stage 1（规格符合度）→ Stage 2（代码质量、3 行替代反过度工程测试与实证搞崩）** 两阶段串行验收；
   - **Coordinator** 不写一行业务代码，仅负责派发、汇总双阶段结论、回填 `passing` 与 `verified_patch_id`，终点**严格止步 `merge-ready`**。
2. **Stripe Minions 级确定性止损封顶**：
   - 单个 Builder 本地自修上限 **≤3 轮**；Verifier 打回点对点修复上限 **≤2 轮 Fix-Forward**。超过上限立即熔断止损，将根因写入 `.fde/05-incidents-and-lessons.md` 转 `fde-feedback-flywheel`，杜绝通宵无效烧 Token。
3. **`Rulings, not stalls`（自主裁决而非频停问人）**：
   - 吸收 `obra/superpowers` 精华：多特性连续自动推进时，遇到低风险局部实现歧义（例如内部辅助函数命名、非公开错误处理细节、局部目录拆分），**严禁停下问人类“请问我该选 A 还是 B”**！Coordinator 以已锁 Spec 为最高权威自主决策，按固定格式写入该特性的 `rulings[]` 数组后继续推进：
     ```text
     Ruling: <决定> — <依据原因> — <若错的回滚代价>
     ```
   - **仅 4 类硬红线允许打断人类**：
     1. 触碰红区安全/资金/权限/不可逆写副作用；
     2. 需要推翻或改松已锁定的 `.fde/01-outcome-spec.md` / `feature-list.json` 契约；
     3. 缺少外部真实账号、密钥或客户脱敏脏样本；
     4. 触发 ≤2 轮 Fix-Forward 或 ≤3 轮自修熔断。
4. **40% Dumb Zone 上下文防火墙**：
   - Coordinator 与每个 Builder 均在干净短命上下文中运行；一旦主上下文逼近 **40% 占用率**，强制将状态落盘 `.fde/` 并开启全新会话续接，防止掉入推理退化与谄媚附和区。

---

## 二、v2.5 方案 A 六项极轻高质升级总账

| # | 升级项与一手实证出处 | 补齐的 v2.0 真实短板 | 本系统精确落点文件（零重型依赖） |
| :-: | :--- | :--- | :--- |
| **1** | **被动常驻压缩索引 × 按需技能黄金切分**<br>出处：[Vercel Agent Evals](https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals)（2026-01：按需 Skill 在 56% 案例中未被主动调用仅 53%，压缩索引进 `AGENTS.md` 达 **100%**） | v2.0 `AGENTS.md` 仅放外部文档指针，面对客户私有 SDK、奇葩字段与平台风控怪癖时，Agent 经常不读子文档直接凭猜测写错 | [`05-templates/AGENTS.md.template`](../05-templates/AGENTS.md.template)（仍严守 **≤120 行**，新增极简「私域压缩事实索引」区块，重流程仍留按需 Skills） |
| **2** | **防篡改 JSON 特性账本 + 棕地 Delta-Spec 增量变更包**<br>出处：[Anthropic Long-Running Harnesses](https://www.anthropic.com/research/effective-harnesses-for-long-running-agents) + [`Fission-AI/OpenSpec`](https://github.com/Fission-AI/OpenSpec)（77.4k★） | 纯 Markdown 清单在长程迭代中易被模型改松口径或跳过边缘用例；多轮迭代时单文件 `01-outcome-spec.md` 易臃肿膨胀 | [`feature-list.json.template`](../05-templates/closed-loop-kit/feature-list.json.template)、[`check-feature-list.py`](../05-templates/closed-loop-kit/check-feature-list.py)、[`delta-spec.md.template`](../05-templates/closed-loop-kit/delta-spec.md.template)、[`fde-reverse-interview`](../03-skills/fde-reverse-interview/SKILL.md)、[`verify-loop.sh`](../05-templates/guardrails/verify-loop.sh)、[`fde-pr-gate.yml`](../05-templates/team-github-kit/.github/workflows/fde-pr-gate.yml) |
| **3** | **40% Dumb Zone 止损 + 陌生仓外部只读启动 + 本地破坏性命令守卫**<br>出处：[HumanLayer FIC](https://github.com/humanlayer/advanced-context-engineering-for-coding-agents) + [`cloudflare/security-audit-skill`](https://github.com/cloudflare/security-audit-skill)（89k★）+ [`garrytan/gstack`](https://github.com/garrytan/gstack)（145k★） | 缺单会话上下文止损阀；陌生客户仓内直接启动 Agent 易中恶意 `AGENTS.md`/Hook 注入；缺本地拦截 `rm -rf`/`--force`/`--no-verify`/`DROP` 的物理守卫 | [`check-dangerous-cmd.sh`](../05-templates/guardrails/check-dangerous-cmd.sh)（兼容 `PreToolUse` Hook 与 `--cmd`）、[`AGENTS.md.template`](../05-templates/AGENTS.md.template)、[`fde-pstack-router`](../03-skills/fde-pstack-router/SKILL.md)、[`fde-repo-archaeology`](../03-skills/fde-repo-archaeology/SKILL.md) |
| **4** | **双阶段审查 & `Rulings, not stalls` + 3 行替代测试 + `.fde/solutions/` 经验卡**<br>出处：[`obra/superpowers`](https://github.com/obra/superpowers)（340.9k★）+ [`DietrichGebert/ponytail`](https://github.com/DietrichGebert/ponytail)（216.6k★）+ [`EveryInc/compound-engineering-plugin`](https://github.com/EveryInc/compound-engineering-plugin)（26.5k★） | 单次审查易漏规格偏差；局部歧义频繁卡死问人；缺事前反过度工程检查；不可编码为 Lint 的排障经验缺可检索卡片形态 | [`solution-card.md.template`](../05-templates/closed-loop-kit/solution-card.md.template)（≤50 行 YAML 卡片）、[`fde-adversarial-verify`](../03-skills/fde-adversarial-verify/SKILL.md)、[`fde-feedback-flywheel`](../03-skills/fde-feedback-flywheel/SKILL.md) |
| **5** | **宿主原生多子代理自助派发纪律 + 原生 Worktree 本地共享白名单**<br>出处：[Stripe Minions P1/P2](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2) + Claude Code 原生 Worktree `.worktreeinclude` | 缺少“人类锁验收 → 宿主原生 `/swarm`/Subagents 自助派发并发迭代验收”的精简纪律与多 Worktree 本地共享白名单（刻意不增冗余独立编排 Skill，防与宿主原生能力重叠） | [`03-skills/fde-pstack-router/SKILL.md`](../03-skills/fde-pstack-router/SKILL.md)（并入 3 条核心纪律）、[`05-templates/AGENTS.md.template`](../05-templates/AGENTS.md.template)、[`worktreeinclude.template`](../05-templates/closed-loop-kit/worktreeinclude.template)、[`fde-init.sh`](../05-templates/closed-loop-kit/fde-init.sh) |
| **6** | **确定性死代码熵减（`knip`/`vulture`）+ 文档路径漂移周检 + 可选跨厂商 PR 二审**<br>出处：[`webpro-nl/knip`](https://github.com/webpro-nl/knip)（12.9k★）+ [OpenAI Harness Engineering](https://openai.com/index/harness-engineering/) + `gstack`（跨模型二审 +10–14pp 实证） | 周五巡检未扫孤儿死代码与文档死链；缺少零阻断的可选异构跨厂商 CI 二审骨架 | [`verify-loop.sh`](../05-templates/guardrails/verify-loop.sh)（`--with-dead-code`）、[`fde-weekly-hygiene.yml`](../05-templates/team-github-kit/.github/workflows/fde-weekly-hygiene.yml)、[`fde-pr-gate.yml`](../05-templates/team-github-kit/.github/workflows/fde-pr-gate.yml)（`vars.FDE_ENABLE_CROSS_MODEL_REVIEW == 'true'`） |

> **继续坚持的反臃肿底线**：我们明确拒绝引入 Gas Town 式 20–40 并发狂热蜂群、无确定性背压的裸 Ralph 无限循环、19-Agent 拟人角色扮演戏台、常驻全量未裁剪 MCP 工具表以及重型默认 Docker 编排平台。

---

## 三、1 分钟上手实操命令

### Step 1：初始化（或升级）客户仓，填写并锁定 `.fde/feature-list.json`

使用 `fde-init.sh --gear 2`（或 `--gear 3 --team`）后，目标仓库会自动落盘 `.fde/feature-list.json`、`scripts/check-feature-list.py`、`scripts/check-dangerous-cmd.sh` 与 `.worktreeinclude`。人类只需在 `.fde/feature-list.json` 写清验收标准并将 `locked` 设为 `true`：

```json
{
  "project": "my-client",
  "features": [
    {
      "id": "F-001",
      "title": "达人主页分档监控与飞书幂等通知",
      "zone": "red",
      "priority": "P0",
      "depends_on": [],
      "acceptance_criteria": [
        "支持 3h / 6h / 12h 三档调度，抖音与小红书限频独立配置",
        "同一作品更新重复触发时飞书群零重复推送",
        "超过 7 天无更新账号支持一键清理"
      ],
      "verify_cmd": "bash scripts/verify-loop.sh --with-guardrail-self-test",
      "locked": true,
      "status": "todo",
      "verified_patch_id": "",
      "evidence": "",
      "rulings": []
    }
  ]
}
```

### Step 2：用 `check-feature-list.py` 查询就绪特性 & 校验防篡改

```bash
# 1. 拉取所有前置 depends_on 已 passing 的就绪 todo 特性（供人或 Coordinator 一键调度）
python3 scripts/check-feature-list.py --file .fde/feature-list.json --next
python3 scripts/check-feature-list.py --file .fde/feature-list.json --next --json

# 2. 对照 Git 基线执行防篡改校验（拦截偷删特性、改松 acceptance_criteria/verify_cmd 或空证据写 passing）
python3 scripts/check-feature-list.py --file .fde/feature-list.json --base HEAD

# 3. 合法调整需求规格时（由人类批准或 PR 贴 governance-allowed 标签），显式放行规格变更
python3 scripts/check-feature-list.py --file .fde/feature-list.json --base HEAD --allow-spec-edit

# 4. 定期防膨胀冷归档（仅迁移带完整 verified_patch_id + evidence 的 passing 条目至 .fde/archive/）
python3 scripts/check-feature-list.py --file .fde/feature-list.json --archive --dry-run
python3 scripts/check-feature-list.py --file .fde/feature-list.json --archive --keep-recent 0

# 5. 归档已完成的需求增量变更目录（迁入 .fde/archive/changes/YYYY-MM/<slug>）
python3 scripts/check-feature-list.py --archive-change <slug> --dry-run
python3 scripts/check-feature-list.py --archive-change <slug>
```

> **`.fde/archive/` 冷归档防作弊放行规则**：
> - `.fde/archive/` 是历史冷库，AI 平时**严禁主动读取**（防历史上下文膨胀污染）；
> - 当 `--base <ref>` 检测到某条 `locked: true` 特性从活跃 `feature-list.json` 移除时，**只有同时满足「基线中原为 `status == "passing"`（含有效 `verified_patch_id` 与 `evidence`），且在 `.fde/archive/feature-list-*.json` 中以完全一致的 `acceptance_criteria`、`verify_cmd`、`locked: true`、`verified_patch_id` 与 `evidence` 完整留存」才会合法放行**；试图删除或假归档 `todo`/`in_progress`/`blocked` 项，或归档后篡改内容，一律硬拦截（`exit 1`）；
> - 活跃 `todo` 特性的 `depends_on` 若引用已归档的 `passing` ID，`check-feature-list.py --next` 会跨归档自动识别依赖已满足。

### Step 3：一键触发宿主原生 `/swarm` / Subagents 按清单自助派发与迭代验收

安装全部 9 个 Skills（`bash 03-skills/install-skills.sh --target <antigravity|claude|codex>`）后，在新会话中直接发一句即可（由宿主原生 `/swarm` 或 Subagents 调度，核心防作弊与返工封顶铁律已在 `AGENTS.md` 与 `fde-pstack-router` 生效）：

```text
/swarm 读取 .fde/feature-list.json 中所有就绪的 todo 特性（先跑 check-feature-list.py --next），
按模块/Worktree 自助派发 Builder 子代理并发实现，并派独立只读 Verifier 走 fde-adversarial-verify 完成双阶段审查与 ≤2 轮修复闭环。
非 4 类硬红线局部歧义按 Rulings 自主推进，全部通过 verify-loop.sh 与 check-feature-list.py 后翻绿并停在 merge-ready 等我确认。
```

### Step 4：本地破坏性命令守卫 & 死代码熵减自测

```bash
# 测试本地破坏性命令守卫（支持直接传 --cmd，也可作为 Agent PreToolUse Hook 读取 stdin JSON）
bash scripts/check-dangerous-cmd.sh --cmd "git push --force origin main"   # 拦截并返回非零
bash scripts/check-dangerous-cmd.sh --cmd "git status -sb"                 # 安全放行 exit 0

# 本地运行带确定性死代码检查（knip/vulture）与防篡改校验的闭环
bash scripts/verify-loop.sh --with-guardrail-self-test --with-dead-code
```

### Step 5：在 GitHub Actions 中开启可选跨厂商 PR 二审（按需）

`fde-pr-gate.yml` 默认不强依赖外部大模型 Key，零配置即可全绿通过；当团队需要引入异构跨厂商模型做 PR 二审（`gstack` 实证可额外提升 +10–14pp 缺陷捕获率）时：
1. 在 GitHub 仓库 **Settings → Secrets and variables → Actions → Variables** 新增变量 **`FDE_ENABLE_CROSS_MODEL_REVIEW`** = `true`；
2. 按需在 **Secrets** 中配置对应异构厂商 API Key（推荐优先使用 OIDC 免静态密钥模式，配合 `persist-credentials: false` 防注入）。
