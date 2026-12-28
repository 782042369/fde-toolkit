# 按需扩展包（Extras）

> **原则：不默认盲塞进每个新项目。** 只有当项目进入多人并行、上了规模或同类问题踩到第 2 次时，才从这里按需取用。

## `team-github/` — 多人协作与 PR 保护套件

| 文件 | 什么时候拿出来用 | 怎么接入 |
| :--- | :--- | :--- |
| `REVIEW.md.template` | 多人或 AI 审 PR 口径不一致、爱纠结风格细枝末节 | `fde-init-lite.sh --with-team` 自动落盘为 `REVIEW.md`（或手动复制） |
| `CODEOWNERS` | 团队有明确负责人，需锁住红区/迁移/依赖变更的人工审批 | 落盘为 `.github/CODEOWNERS`，把 `@your-org/...` 换成真实 GitHub 账号 |
| `pr-check.yml` | 接 GitHub Actions + Merge Queue（防 DB 迁移撞库 + 跑 `scripts/check.sh`） | 落盘为 `.github/workflows/pr-check.yml` |
| `pull_request_template.md` | 统一 PR 描述，提醒贴运行验证证据与红区影响 | 落盘为 `.github/pull_request_template.md` |
| `setup-branch-protection.sh` | 用 GitHub CLI 一键锁主干分支规则（支持 `--dry-run` 预览） | 按需复制到 `scripts/` 运行 `--repo owner/repo --dry-run` |
| `fde-auto-pr.sh` | 多人 + 多 Agent 高并发抢活、自动分级提 PR、盯 CI（**依赖旧版 `.fde/feature-list.json` 与 `verify-loop.sh`，仅大仓启用旧版特性账本时使用**） | 大仓按需配合 `archive-v2/old-templates/` 启用 |

## `static-rules/` — 静态跨层规则参考素材

| 文件 | 什么时候拿出来用 | 注意事项 |
| :--- | :--- | :--- |
| `ast-grep-rules.yml` | 第 2 次踩到跨层直连 DB、裸 `catch`、硬编码密钥或无超时请求 | **先改成项目真实目录路径**，并在本地/CI 装好 `ast-grep`（注意避开 Ubuntu `/usr/bin/sg` 撞名） |
| `dependency-cruiser.cjs` | TS/JS 单仓或前后端分离仓需要硬锁模块依赖方向 | **先改成项目真实目录正则**，优先集成进项目原生 ESLint/CI 命令 |

## `personal-rsi/` — 个人离线 RSI 复盘（绝不塞进客户仓）

| 文件 | 什么时候拿出来用 | 注意事项 |
| :--- | :--- | :--- |
| `scan-transcript-signals.py` | 每周或大需求收尾，想从高摩擦会话的 CoT/工具轨迹里挖隐式摩擦与误报噪音 | 零外部依赖，只读扫描 Antigravity / Claude Code / Codex 本地日志，默认只出计数不吐原文 |
| `README.md` | 需要一套带「减法预算 + 硬验真门」的个人离线 RSI 复盘协议与 `/schedule` 口令 | 仅输出只读 diff 提案，人工确认后再分别落进项目 Lint、工具箱 Skill 或个人记忆工具 |
