# 从项目选型到上线迭代与多人 GitHub Actions 协作落地指南

> **文档定位**：本指南将 [`00-closed-loop-architecture.md`](00-closed-loop-architecture.md) 定义的三层嵌套闭环，完整延展到**真实项目全生命周期（选型 → 开发上线 → 迭代防腐）与多人团队 GitHub Actions 协同场景**。配套可直接初始化的团队治理与 CI 模板位于 [`05-templates/team-github-kit/`](../05-templates/team-github-kit/)，通过 `fde-init.sh --team` 一键部署。

---

## 一、全生命周期挂挡应用地图（选型 → 上线 → 迭代 → 团队协同）

严格遵循 `@poteto`「**Start with nothing，按真实失败与团队规模升挡**」原则，绝不在 1 天探路期强上重型 CI，也不在多人并行期裸奔合代码。

| 阶段与推荐挡位 | 核心目标 | 关键命令 | 优先触发 Skill | 核心产出物 | 升挡 / 切换硬信号 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Stage 0：项目选型与 1 天探路**<br>（**Gear 1** 极简闭环） | 24h 内证伪业务假设、穿透模糊需求、防把旧工序当目标 | `bash .../fde-init.sh --target . --gear 1 --client <slug> --stack mixed` | `fde-reverse-interview`（或原子五句 Prompt） | 1 页纸 `.fde/01-outcome-spec.md`、极薄 `AGENTS.md`（≤120 行）、本地切换卡 | ① 客户签字准备多周开发；② 接入老仓/脏数据；③ 同错出现第 2 次 → **升 Gear 2** |
| **Stage 1：进场定界与 72h 垂直切片**<br>（**Gear 2** 标准闭环） | 摸清老仓暗礁、锁死红/黄/绿三区与 ACL、72h 跑通真实脏数据端到端切片 | `bash .../fde-init.sh --target . --gear 2 --client <slug> --stack mixed`<br>`bash scripts/test-guardrails.sh --inject-bug`<br>`bash scripts/verify-loop.sh --update-state` | `fde-repo-archaeology` → `fde-boundary-architect` → `fde-pstack-router` | `.fde/02-repo-map.md`（含 `HOLD`）、`.fde/03-boundary-contract.md`、造红通过的边界门禁与端到端切片 | ① 准备接真实生产流量或写库操作；② 需做 10x 重构/方案消融；③ 多客户并发 → **升 Gear 3** |
| **Stage 2：加固重构与上线验收**<br>（**Gear 3** 全量飞轮） | 基线锁定下的 10x 性能优化、异构搞崩验真、黄金集回归与 Shadow Mode 7 天灰度 | `bash .../fde-init.sh --target . --gear 3 --client <slug> --stack mixed`<br>`python3 scripts/eval-runner.py run --cases .fde/evals/golden-cases.json --out .fde/evals/baseline-report.json`<br>`bash scripts/verify-loop.sh --ci --with-guardrail-self-test --with-eval` | `fde-delusional-refactor` → `fde-adversarial-verify` | `.fde/04-baselines.md`、黄金集回归报告、盲法消融记分卡、Kill Switch 演练与零明文密钥 Runbook | 上线稳定后进入周度防腐循环；出现第 2 位协同开发者 → **开启 `--team`** |
| **Stage 3：上线后迭代与周度防腐**<br>（**Loop 2** 自免疫循环） | 持续把线上失败、评审吐槽与 `git log` 热点编译进硬门禁，防止仓库熵增回腐 | `bash scripts/test-guardrails.sh --root .`<br>`bash scripts/verify-loop.sh --with-guardrail-self-test --with-eval --update-state` | `fde-feedback-flywheel` → `fde-prose-to-lint` → `fde-context-hygiene` | 成对 `bad/`+`good/` 夹具、新 `ast-grep`/Lint 规则、瘦身回 ≤120 行的 `AGENTS.md` | 同一类通用模式/护栏跨 3 个客户复现 → 触发 **Rule of Three** 脱敏反哺底座 |
| **Stage 4：多人协同与 CI 闭环**<br>（**Gear 2/3 + `--team`**） | 多人 + 多 AI Agent 并发开发零冲突、分级评审不爆仓、周五自动巡检驱动自免疫 | `bash .../fde-init.sh --target . --gear 3 --team --client <slug> --stack mixed`<br>`bash scripts/setup-branch-protection.sh --repo <org/repo> --branch main --apply` | 全量 9 Skills + GitHub Actions 三件套 + `CODEOWNERS` | 强制门禁主干、自动同步的 `.fde/state.md`、每周自动开出的 `fde-hygiene` Issue | 团队每升级主力编码模型 → 跑一轮 `harness-audit` 原则（先扩 Eval 再松护栏） |

---

## 二、多人共同开发 4 道硬锁架构

当多个工程师各自驾驭 AI Agent 在同一个客户仓库高频提交 PR 时，单兵工作流会瞬间撞上 4 堵墙：**`.fde/state.md` 天天合并冲突、红区核心被误改、业务与治理混在一个巨型 PR 没法审、主干无人盯防逐渐腐烂**。以下 4 道硬锁从机制上彻底根治这些问题。

```mermaid
flowchart TB
    subgraph DEV["多人并发开发层（一任务一 Worktree / 短分支）"]
        D1["开发者 A + AI<br/>绿区业务 PR"]
        D2["开发者 B + AI<br/>红区核心 PR"]
        D3["开发者 C + AI<br/>独立治理/护栏 PR"]
    end

    subgraph PRGATE["锁 3 & 锁 4 · fde-pr-gate.yml（PR 统一裁判长）"]
        G1["1. verify-loop.sh --ci<br/>--with-guardrail-self-test --with-eval"]
        G2["2. 业务 vs 治理分离门禁<br/>(混改默认拦截 / governance-allowed 例外)"]
        G3["3. .fde/state.md 防冲突拦截<br/>(禁 PR 手改 / state-sync-override 例外)"]
        G4["4. 红/黄/绿三区识别 + patch_id<br/>自动贴 PR 分层审查汇总评论"]
    end

    subgraph REVIEW["锁 2 · CODEOWNERS 分级审批（破解 PR Reviewer Hell）"]
        R1["绿区 PR: CI 全绿 + 验证产物 -> 快合"]
        R2["黄区 ACL PR: 契约/Schema 审查"]
        R3["红区 / 治理 PR: 架构师签字 + Kill Switch / 造红夹具"]
    end

    subgraph MAIN["锁 1 & 锁 4 · main 主干保护（setup-branch-protection.sh）"]
        M1["合并入 main"]
        M2["fde-main-state-sync.yml<br/>concurrency 串行跑验证 -> 自动 [skip ci] 更新 .fde/state.md"]
    end

    subgraph WEEKLY["每周五自动自免疫巡检 · fde-weekly-hygiene.yml"]
        W1["查 AGENTS.md ≤120 + test-guardrails --inject-bug<br/>+ 扫 7 天 git log 高频 fix/revert 热点"]
        W2["自动开/更新 fde-hygiene Issue<br/>(衔接 bug-to-guardrail.md -> fde-feedback-flywheel)"]
    end

    D1 & D2 & D3 --> PRGATE
    G1 --> G2 --> G3 --> G4
    PRGATE --> REVIEW --> M1 --> M2
    M2 -.->|"每周五定时巡检"| W1 --> W2 -.->|"认领拆治理 PR"| D3
```

### 锁 1：Git 共享资产 vs `.fde/local/` 隔离 + 主干 CI 单写者同步 `.fde/state.md`
- **共享与私有硬切分**：架构契约（`01–05*.md`）、造红夹具、脱敏黄金集与门禁脚本入 Git 团队共享；个人多客户切换卡、原始脱敏前样本、本地 Trace 与盲法消融临时目录强制锁在 `.fde/local/`（`.gitignore` 屏蔽）。
- **根治 `.fde/state.md` 并发冲突**：多人同时在本地跑 `verify-loop.sh --update-state` 并提交，会导致每个 PR 都抢改同一个 `.fde/state.md` 行而连环冲突。
  - **规则**：开启 `--team` 后，**个人分支禁止提交 `.fde/state.md` 改动**（本地仍可不带 `--update-state` 跑验证）；`fde-pr-gate.yml` 会在 PR 阶段自动拦截对 `.fde/state.md` 的手工修改；
  - **单写者同步**：只有 PR 合入 `main` 后，由 [`fde-main-state-sync.yml`](../05-templates/team-github-kit/.github/workflows/fde-main-state-sync.yml) 通过 `concurrency` 串行运行全量验证，并以 `[skip ci]` 自动提交更新 `.fde/state.md`（最小权限 `contents: write` + 防死循环保护）。极少数必须人工在 PR 调整挡位/阶段的例外，需由维护者显式贴上 **`state-sync-override`** 标签放行。

### 锁 2：红/黄/绿三区 + `.github/CODEOWNERS` 分级审批（破解 PR Reviewer Hell）
团队不再对所有 AI PR 做同等深度的逐行肉眼审查，而是靠 [`CODEOWNERS`](../05-templates/team-github-kit/.github/CODEOWNERS) + [`pull_request_template.md`](../05-templates/team-github-kit/.github/pull_request_template.md)（Proof-First 验证产物优先模板）把架构师精力集中到最高杠杆处：

| 触碰区域 | 典型路径 | `CODEOWNERS` 审批要求 | PR 强制必交产物 |
| :--- | :--- | :--- | :--- |
| **红区（RED）** | `src/core/`、`migrations/`、`**/auth/`、`**/rbac/`、`**/billing/` | `@your-org/fde-architects` 签字 | 边界单测全绿 + 幂等与回滚/Kill Switch 检查 + 真实运行 Trace |
| **黄区（YELLOW）** | `src/acl/`、`schemas/`、`**/adapters/` | `@your-org/fde-domain-owners` 审批 | 脏数据边界测试 + Schema 向后兼容性说明 |
| **绿区（GREEN）** | `src/features/`、`src/workflows/`、`src/prompts/`、`src/ui/` | `@your-org/fde-engineers` 轻量核验产物快合 | CI 全绿 + 真实运行截图/录屏/接口输出（拒绝仅贴 build log） |
| **治理区（GOV）** | `AGENTS.md`、`.fde/`、`guardrails/`、`.github/`、`scripts/` 闭环脚本 | `@your-org/fde-platform-maintainers` 签字 | 新增规则须附成对 `bad/`+`good/` 夹具；放宽规则须先附新增 Eval 用例 |

### 锁 3：一任务一 Worktree / 短分支 + Stacked PR + 业务/治理 PR 强制分离
- **一任务一 Worktree**：每名开发者（及每个写文件 AI 子代理）独占独立分支或 Git Worktree；`commit`/`push` 前先停掉该 Worktree 上的活跃 Agent，严禁以空 `git diff` 判定 Worktree 可安全删除（继承 `pstack-claude` 补丁）。
- **小步 Stacked PR**：大改造按「契约 PR → ACL PR → 绿区切片 PR」堆叠切分，每次只验证单步增量并绑定 `patch_id`。
- **业务 PR vs 治理 PR 强制分离**：继承 `@poteto`「严禁功能任务中途顺手改 Skill/规则」铁律。[`fde-pr-gate.yml`](../05-templates/team-github-kit/.github/workflows/fde-pr-gate.yml) 自动扫描变更文件——若同一 PR 既改了业务源码又改了治理文件（`AGENTS.md`、`guardrails/`、`.fde/guardrail-fixtures/`、`.github/workflows/`、`*/skills/`），默认拦截并给出拆分指引；仅在紧急线上事故必须同批加门禁时，由评审人贴上 **`governance-allowed`** 标签显式放行。
- **中文 Conventional Commits 三端硬门禁**：零外部依赖（不需 Node/husky/commitlint），统一由 `scripts/check-commit-msg.sh` 在 **本地 `.githooks/commit-msg` + `verify-loop.sh` + `fde-pr-gate.yml`（同时校验 PR 标题与 `base..head` 全部提交）** 三端强制拦截。格式严格要求 `<type>(<scope>): <中文简述>`（`type` 为 `feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert`，半角冒号加空格，描述必须含至少 1 个中文汉字且长 2–72 字符；自动豁免 `Merge ` / `Revert "`）。

### 锁 4：GitHub Actions 三件套闭环 + 分支保护锁定
- **[`fde-pr-gate.yml`](../05-templates/team-github-kit/.github/workflows/fde-pr-gate.yml)**（`pull_request` + `workflow_dispatch`）：跑 `verify-loop.sh --ci --with-guardrail-self-test`（检测到 `.fde/evals/golden-cases.json` 或 `FDE_EVAL_CMD` 时自动追加 `--with-eval`）、校验 **PR 标题与全部提交符合中文 Conventional Commits**、校验业务/治理分离、拦截手改 `.fde/state.md`、自动识别 `RED`/`YELLOW`/`GREEN`/`GOV` 影响面与 `patch_id` 并回贴分层审查汇总评论。
- **[`fde-main-state-sync.yml`](../05-templates/team-github-kit/.github/workflows/fde-main-state-sync.yml)**（`push` to `main` + `workflow_dispatch`）：`concurrency` 串行执行闭环验证（按需挂载 `--with-eval`），安全回写 `.fde/state.md` 并以符合规范的 `chore(fde): 同步主干闭环验证状态 [skip ci]` 自动提交（支持 `FDE_STATE_SYNC_TOKEN` Secret 以兼容受保护主干推送）。
- **[`fde-weekly-hygiene.yml`](../05-templates/team-github-kit/.github/workflows/fde-weekly-hygiene.yml)**（每周五 `schedule` + `workflow_dispatch`）：自动检查 `AGENTS.md ≤120 行`、跑 `test-guardrails.sh --inject-bug` 反空转自检、扫描过去 7 天 `git log` 高频 `fix|bug|revert|hotfix` 热点文件，自动创建或更新带 `fde-hygiene` 标签的周度巡检 Issue，直接衔接 [`.github/ISSUE_TEMPLATE/bug-to-guardrail.md`](../05-templates/team-github-kit/.github/ISSUE_TEMPLATE/bug-to-guardrail.md) 驱动团队 Loop 2 自免疫。
- **[`setup-branch-protection.sh`](../05-templates/team-github-kit/setup-branch-protection.sh)**：基于 `gh api` 锁定 `main` 分支保护——必过 `FDE PR Gate`、强制 `CODEOWNERS` 审查、新推送自动作废旧批准、禁止 force-push 与删分支（默认 `--dry-run` 安全预览，确认后加 `--apply` 生效）。

---

## 三、10 分钟团队上线部署手册（Step-by-Step）

### Step 1（2 min）：用 `fde-init.sh --team` 一键初始化团队闭环套件
```bash
# 先预览全部将创建的文件（含 .fde/、guardrails/、.github/ 三件套与 setup-branch-protection.sh）
bash ~/fde-toolkit/05-templates/closed-loop-kit/fde-init.sh \
  --target /path/to/client-repo \
  --gear 2 \
  --team \
  --client acme-recon \
  --stack mixed \
  --dry-run

# 确认无误后正式初始化（已有客户源码与已有 .fde/ 文件默认跳过不覆盖；如需 Gear 3 全量 Eval 换 --gear 3）
bash ~/fde-toolkit/05-templates/closed-loop-kit/fde-init.sh \
  --target /path/to/client-repo \
  --gear 2 \
  --team \
  --client acme-recon \
  --stack mixed
```

### Step 2（2 min）：配置 `.github/CODEOWNERS` 与真实目录映射
1. 打开目标仓 `.github/CODEOWNERS`，将 4 组团队占位符——`@your-org/fde-architects`（红区）、`@your-org/fde-domain-owners`（黄区）、`@your-org/fde-engineers`（绿区）、`@your-org/fde-platform-maintainers`（治理区）——替换为真实 GitHub Team 或成员用户名；
2. 核对红/黄/绿区路径与 `.fde/03-boundary-contract.md` 及 `guardrails/dependency-cruiser.cjs` 保持 100% 一致。

### Step 3（2 min）：配置 GitHub 仓库 Actions 权限与协作标签
1. 打开 GitHub 仓库 **Settings → Actions → General → Workflow permissions**，确认允许工作流读写内容并可创建/更新 Issue（对应 `fde-main-state-sync.yml` 的 `contents: write` 与 `fde-weekly-hygiene.yml` 的 `issues: write`）；
2. **受保护主干自动推送兼容**：若启用经典 Branch Protection 后 GitHub 拦截 `GITHUB_TOKEN` 直接推送 `main`（`GH006: Protected branch update failed`），请二选一处理——使用 **GitHub Rulesets** 将 GitHub Actions / GitHub App 加入 Bypass list，或在仓库 Secrets 配置具备 bypass 权限的 **`FDE_STATE_SYNC_TOKEN`**（`fde-main-state-sync.yml` 会优先使用该 Secret）；
3. 在 **Issues → Labels** 中创建 3 个标准治理标签：
   - `governance-allowed`（允许紧急 PR 混改业务与治理文件）
   - `state-sync-override`（允许维护者在 PR 手工调整 `.fde/state.md`）
   - `fde-hygiene`（每周五自动清淤与错题巡检 Issue 专用标签）

### Step 4（2 min）：激活本地提交规范 Hook、推送首版闭环底座并触发 `FDE PR Gate`
```bash
cd /path/to/client-repo
git config core.hooksPath .githooks
bash scripts/verify-loop.sh --ci --with-guardrail-self-test
git checkout -b chore/init-fde-closed-loop
git add .github .githooks .fde AGENTS.md .gitignore guardrails scripts
git commit -m "chore(fde): 初始化多人闭环工作流与 GitHub Actions 门禁骨架"
git push -u origin chore/init-fde-closed-loop
```
在 GitHub 上创建首个 PR（贴上 `governance-allowed` 与 `state-sync-override` 放行初始化提交），待 `FDE PR Gate` 变绿并合入 `main`（使 GitHub 分支保护能识别该 Check 名称）。

### Step 5（2 min）：配置主干分支保护（先预览、后应用）
```bash
# 1. 安全预览即将发送给 GitHub API 的分支保护 JSON 载荷（绝不改动线上配置）
bash scripts/setup-branch-protection.sh \
  --repo <owner>/<repo> \
  --branch main \
  --check-name "FDE PR Gate" \
  --dry-run

# 2. 确认 gh 已登录且具备仓库 Admin 权限后正式应用
bash scripts/setup-branch-protection.sh \
  --repo <owner>/<repo> \
  --branch main \
  --check-name "FDE PR Gate" \
  --apply
```

---

## 四、新人 Day-1 上手卡片与团队高频冲突排障表

### 4.1 团队新人 Day-1 极速上手卡片（15 分钟跑通首个合规 PR）

1. **安装 9 个 FDE Skills（2 min）**：执行 `bash /path/to/fde-toolkit/03-skills/install-skills.sh --target <antigravity|claude|codex>`（Cursor 用户请用 `--target path --path <repo>/.cursor/skills --mode copy`）。
2. **只读掌握全局上下文（5 min）**：按序通读仓库根 `AGENTS.md`（≤120 行）→ `.fde/state.md` → `.fde/01-outcome-spec.md` → `.fde/03-boundary-contract.md`。**绝不靠问老同事或全仓乱翻开始写代码**。
3. **建本地私有切换卡（1 min）**：填写 `.fde/local/client-context-switch-card.md`（已自动 `.gitignore`，不会污染团队 Git）。
4. **激活提交 Hook 并验证基线全绿（2 min）**：在仓库根执行 `git config core.hooksPath .githooks` 启用中文提交规范 Hook → `git worktree add ../wt-task-01 -b feat/task-01 main` → 进新 Worktree 运行 `bash scripts/verify-loop.sh --with-guardrail-self-test`。
5. **走 Proof-First 提首个 PR（5 min）**：通过 `fde-pstack-router` 领绿区切片任务，提交信息与 PR 标题均遵循 `<type>(<scope>): <中文简述>`（如 `feat(ui): 新增对账异常筛选面板`），完成自修后按 `.github/pull_request_template.md` 附上**真实运行输出/截图与本地 `verify-loop.sh` 摘要**，**不要在业务 PR 中修改 `.fde/state.md` 或 `guardrails/`**。

### 4.2 团队高频冲突与门禁拦截排障表

| 高频卡点 / CI 拦截现象 | 根因说明 | 正确处理步骤（严禁绕过） |
| :--- | :--- | :--- |
| **本地 `git commit` 或 `fde-pr-gate.yml` 报中文提交规范拦截** | 提交信息或 PR 标题未按 `<type>(<scope>): <中文简述>` 书写（例如纯英文、缺 type、误用中文全角冒号 `：` 或超 72 字符） | 本地用 `bash scripts/check-commit-msg.sh --msg "feat(scope): 中文简述"` 自测；最近一条提交用 `git commit --amend -m "feat(scope): 中文简述"` 修正；历史多条提交用 `git rebase -i origin/main` 改写后 `--force-with-lease` 重推，并同步把 GitHub PR 标题改为中文 Conventional Commits 格式。 |
| **`fde-pr-gate.yml` 报业务与治理文件混改拦截** | 同一个 PR 同时动了业务代码与 `AGENTS.md`/`guardrails/`/`.fde/guardrail-fixtures/`/`.github/`/`skills/` | **标准解法**：拆为两个短 PR——先合治理/门禁 PR，再合业务 PR；<br>**紧急例外**：仅 P0 线上修复必须同批加护栏时，由架构师核验后在 PR 贴 `governance-allowed` 标签重跑。 |
| **`fde-pr-gate.yml` 拦截 `.fde/state.md` 修改** | 开发者本地跑了 `verify-loop.sh --update-state` 并把 `state.md` 一起 commit 了 | 执行 `git checkout origin/main -- .fde/state.md && git commit --amend --no-edit && git push --force-with-lease`；合入 `main` 后 `fde-main-state-sync.yml` 会自动串行更新。若确需在 PR 调 Gear 挡位，由维护者贴 `state-sync-override`。 |
| **需要放宽或删除一条过时护栏/Lint 规则** | 模型升级或业务演进导致旧规则误伤较多，想直接删规则 | 严格遵守 `harness-audit` 铁律：**放宽任何护栏前，必须先把该护栏最初拦过的真实失败场景扩充进 `.fde/evals/golden-cases.json`** → 单独提治理 PR → 跑通 `eval-runner.py run` 与（必要时）`score-ablation` 确认零退化后才准合入。 |
| **周五 `fde-weekly-hygiene.yml` 自动开出 `fde-hygiene` Issue** | 过去 7 天某文件高频 `fix/revert`，或 `AGENTS.md >120 行`，或造红自检异常 | 团队轮值园丁认领 Issue，按 `.github/ISSUE_TEMPLATE/bug-to-guardrail.md` 触发 `fde-feedback-flywheel` → 建成对 `bad/good` 夹具 → 提独立治理 PR 编译入 `ast-grep-rules.yml`/`dependency-cruiser.cjs` 并删旧散文。 |
| **`AGENTS.md` 超过 120 行导致 CI 红灯** | 有人不断往 `AGENTS.md` 堆软规则、接口说明或踩坑流水账 | 单独开治理 PR，依次运行 `fde-prose-to-lint`（能转代码门禁的先造红编译）+ `fde-context-hygiene`（删冗余与过时尸体，对外部平台怪癖标 `HOLD`），将 `AGENTS.md` 压回 ≤120 行。 |
| **Stacked PR 变基后旧审查被清空** | 分支保护开启了 `dismiss_stale_reviews`，保护主干不被陈旧绿灯穿透 | 核对新旧 Diff 的 `git diff main...HEAD \| git patch-id`；若 `patch_id` 未变仅纯变基，在 PR 评论贴出 `patch_id` 一致证明请审阅人快速重新 Approve；若改动了红区逻辑则重新补实证产物。 |
| **`fde-main-state-sync.yml` 推送 `main` 报 `GH006: Protected branch update failed`** | 经典 Branch Protection 开启了 `required_pull_request_reviews`，拒绝默认 `GITHUB_TOKEN` 直接向受保护主干 `git push` | 改用 **GitHub Rulesets** 将 GitHub Actions / App 加入 bypass list，或在仓库 Secrets 中配置带主干绕过权限的 **`FDE_STATE_SYNC_TOKEN`**。 |
| **本地并发跑多 AI Agent 出现文件互相覆盖** | 多个写文件 Agent 共享同一工作目录或清理 Worktree 时误删 untracked 样本 | 强制「一写文件 Agent 一独立 Worktree」；`git commit`/清理前先停止活跃 Agent；清理前检查 untracked/ignored/lock 状态，严禁仅凭空 `git diff` 执行 `rm -rf`。 |
