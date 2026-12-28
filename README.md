# FDE 精简交付工具箱（v3.0）

> 去掉大厂特供、流量口号和重型脚手架，只保留能直接提升日常 FDE 交付效率的最小骨架。**完全工具无关，可跨机器、跨团队直接复用。**
>
> 新手 3 分钟上手请直接打开 [**《大白话使用手册.md》**](大白话使用手册.md)。

---

## 一、目录结构（三层分流，好钢用在刀刃上）

```text
fde-toolkit/
├── README.md                              # 本文件：总入口与快速命令
├── 大白话使用手册.md                        # 零黑话日常速查手册
├── 03-skills/                             # 【默认核心】4 个通用 Agent Skills + 安装脚本
│   ├── install-skills.sh                  # 跨宿主安装（支持 --prune-legacy 清理旧版软链）
│   ├── fde-kickoff/SKILL.md               # 开工对齐：自动切分支、只读摸底、脏样本、3–5 条验收与样板
│   ├── fde-verify/SKILL.md                # 交付验收：独立读真实 diff、运行态/E2E 搞崩、≤2 轮返工
│   ├── fde-shift-left/SKILL.md            # 错题左移：仓库规则进原生 Lint/测试、5 白名单除注释、AGENTS ≤50 行
│   └── fde-ui-craft/SKILL.md              # UI 工程：参考图拆解→Token & 组件→原图/DOM 双证验收
├── 05-templates/
│   ├── starter/                           # 【默认核心】新项目开局即用的极轻模板
│   │   ├── fde-init-lite.sh               # 一键落盘（可选 --with-ui / --with-team）
│   │   ├── AGENTS.md.template             # ≤50 行极薄项目说明
│   │   ├── acceptance.md.template         # 单文件轻验收单（取代重型 JSON 账本）
│   │   ├── check.sh.template              # ≤80 行项目原生一键验收脚本
│   │   ├── smoke-runtime.sh               # 运行态冒烟（Compose 校验 + 健康接口 + E2E 命令）
│   │   ├── check-commit-msg.sh            # 中文 Conventional Commits 校验
│   │   ├── DESIGN.md.template             # 通用设计规范模板（--with-ui）
│   │   └── githooks/                      # pre-commit（禁直提 main）+ commit-msg
│   └── extras/                            # 【按需扩展】多人并行或踩坑第 2 次再取用，不默认盲塞
│       ├── README.md                      # 扩展件使用时机与接入说明
│       ├── team-github/                   # REVIEW.md、CODEOWNERS、精简 pr-check.yml、分支保护、PR 模板、fde-auto-pr.sh
│       ├── static-rules/                  # ast-grep-rules.yml、dependency-cruiser.cjs 参考素材
│       └── personal-rsi/                  # 个人离线 CoT/轨迹信号扫描脚本与 RSI 复盘协议（绝不塞客户仓）
├── 01-raw-sources/                        # 一手研究与 X 实查底稿（含 v3.0 减法依据）
├── 04-prompts/                            # 双语 Prompt 参考库
└── archive-v2/                            # 旧版 v2.x 重型资产留档（零物理删除，需要时可查）
```

---

## 二、1 分钟安装 4 个通用 Skills

```bash
# 在本仓库根目录执行（首次换机先克隆：git clone https://github.com/782042369/fde-toolkit.git && cd fde-toolkit）
# 查看 4 个核心技能
bash 03-skills/install-skills.sh --list

# 安装到各宿主（若从旧版 9/10 技能升级，加 --prune-legacy 安全清理旧软链）
bash 03-skills/install-skills.sh --target antigravity --mode symlink --prune-legacy
bash 03-skills/install-skills.sh --target claude --mode symlink --prune-legacy
bash 03-skills/install-skills.sh --target codex --mode symlink --prune-legacy
bash 03-skills/install-skills.sh --target path --path ~/.cursor/skills --mode symlink --prune-legacy
```

---

## 三、1 分钟新项目轻装初始化

```bash
# 预览将创建的文件（不写盘）
bash 05-templates/starter/fde-init-lite.sh --target /path/to/repo --dry-run

# 正式落盘极轻骨架（按需追加 --with-ui 放 DESIGN.md，追加 --with-team 放精简多人 CI）
bash 05-templates/starter/fde-init-lite.sh --target /path/to/repo --name my-project
```

落盘后只需做两件事：
1. 在目标仓运行 `git config core.hooksPath .githooks`；
2. 打开 `AGENTS.md` 和 `scripts/check.sh`，把占位命令改成项目真实启动/类型/Lint/测试命令。

---

## 四、4 个技能速查表

| 技能 | 什么时候用 | 核心交付 |
| :--- | :--- | :--- |
| **`fde-kickoff`** | 接新需求、摸底陌生旧仓、新仓开局 | 自动切分支、只读摸底、脏样本风险、`.fde/acceptance.md` 3–5 条验收、先立 1 个样板 |
| **`fde-verify`** | 提 PR 或交付前验收 | 独立读真实 `git diff`、跑 `scripts/check.sh` + 运行态/E2E 搞崩、实锤分级、≤2 轮返工 |
| **`fde-shift-left`** | 同类错第 2 次、安全事故、`AGENTS.md` 膨胀、注释过多 | 仓库坑左移进原生类型/Lint/测试，个人习惯放各自宿主全局配置，注释守 5 白名单 |
| **`fde-ui-craft`** | 参考截图拆 Token 与组件、存量翻新、交互适配与 WCAG 质检 | `DESIGN.md`、项目 Token 与可复用组件、原图/DOM 双证验收表 |

---

## 五、v3.0 做了哪些克制减法？（为什么这么改）

1. **砍掉噱头与中间层**：移除流量口号化的 `fde-delusional-refactor` 和多余的 `fde-pstack-router`，将 10 个技能收束为 4 个高频直白入口。
2. **告别千行万能脚本**：用贴合项目的 `scripts/check.sh`（≤80 行）和 `.fde/acceptance.md` 替代 1,091 行 `verify-loop.sh`、753 行 `check-feature-list.py`、634 行 `eval-runner.py` 与 448 行造红夹具套件。
3. **高价值组件改为按需取用**：`REVIEW.md`、`CODEOWNERS`、数据库迁移防撞库 CI（`pr-check.yml`）、`setup-branch-protection.sh` 和静态规则素材保留在 `05-templates/extras/`，开局不盲塞、上规模再取。
4. **通用与个人解耦**：本工具箱不绑定任何特定个人记忆库；跨项目个人习惯统一提示放到各自 AI 宿主的全局规则、Hooks 或个人记忆工具。
5. **实证依据**：见 [`01-raw-sources/x-dec2026-poteto-restrained-audit.md`](01-raw-sources/x-dec2026-poteto-restrained-audit.md) 与 [`01-raw-sources/x-dec2026-deep-workflows-audit.md`](01-raw-sources/x-dec2026-deep-workflows-audit.md)。旧版全部文件完好留档于 `archive-v2/`，零物理删除。
