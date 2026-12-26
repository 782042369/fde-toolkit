---
name: fde-adversarial-verify
description: "FDE 反自欺双阶段审查、运行态实证搞崩、盲法消融与生产交付验收技能（v2.6）。USE WHEN: PR/重构/Swarm 切片完成需执行双阶段审查（独立读真实 diff → 3 行替代测试与运行态搞崩）、跑 smoke-runtime.sh/Browser-E2E/Oracle 下界裁决、做 INJECT_BUG 自检、跑 7 条盲法铁律消融、或准备 Shadow Mode 生产交接（触发词: interrogate, 搞崩, adversarial verify, 双阶段审查, 盲法消融, empirical, 实证验收, 防假绿, benchmark checklist）。NOT FOR: 需求未明或尚无运行代码的纯抽象计划评审。"
---

# FDE Adversarial Verify（v2.6 双阶段审查、运行态搞崩与实证验收）

> 核心原则：`@poteto`「70% 投入验证」「`be empirical`」+ `@0xTrackmind`「**全新 Reviewer 必读真实 Diff、不信作者 Summary、重跑真实测试**」+ 真实项目教训：**静态 Lint 只是底线，真抓大 Bug 靠运行态 E2E、服务验活与领域 Oracle。**

## `.fde/` 契约
- **Reads**：真实 `git diff`（绝不仅看作者总结）+ `check-feature-list.py --brief` + `.fde/changes/<slug>/spec.md` + `.fde/04-baselines.md`
- **Writes**：实证报告（含 5 分钟线性导读）+ **任何可复现实锤立即写入 `.fde/05-incidents-and-lessons.md`**
- **Next**：0 实锤 + `check-feature-list.py --base` 通过 → 翻 `passing` 止步 `merge-ready`；有实锤 → 打回修复（封顶 **≤2 轮**）并触发 `fde-feedback-flywheel`
- **Graceful Degradation**：无 `.fde/` 时直接输出实证报告与线性导读

## 模式路由与硬停机门禁
- **Mode A（双阶段搞崩审查）**：PR / 重构 / Swarm 切片完成后，查规格符合度 + 最小改动 + 运行态搞崩；
- **Mode B（盲法消融评估）**：文档/Skill 去留或 A/B 方案盲法打分（`eval-runner.py score-ablation`）；
- **Mode C（生产交付验收）**：黄金集回归、Shadow Mode 对照、7 问性能核查、Runbook 交接与反哺。

1. **反自欺 Proof Bar、只读独立裁决与 `REVIEW.md`**：验证前先核构建新鲜度；评审视角严禁带文件编辑权，绝不轻信作者 Summary，必须直读真实 `git diff` 并重跑命令；团队仓遵循单一主审（参照 `REVIEW.md`，单轮报全、`[BLOCKER]`/`[NIT]`/`[PRE-EXISTING]` 三档防多机器人互怼）；前端/服务改动必走真实运行态验证（禁写死 `sleep`）。
2. **无真实复现输出一律丢弃 + `INJECT_BUG` 反空转**：Mode A 禁止输出抽象风格猜测；每条缺陷须附可复现命令与真实报错；新门禁必过 `test-guardrails.sh --inject-bug`，否则判 `VACUOUS_GATE`。
3. **领域 Oracle 物理下界 + 人工微调兜底范式**（适用于算法/几何/脏数据极限场景）：若实测撞到输入数据或算法的真实物理下界（经可复现 Oracle/样本证明无法 100% 自动消除歧义），严禁为凑指标造假数据或硬编码特判，改为验收**「自动高准基线 + 显式告警高亮 + 一键人工微调闭环」**并由人类拍板结项。
4. **`Rulings, not stalls` + 返工 ≤2 轮 + 止步 `merge-ready`**：非 4 类硬红线局部取舍记 `Ruling` 放行；打回返工硬封顶 **≤2 轮**；每份验收绑定 `base SHA + head SHA + patch-id`，终点强制等人类合并。

## Mode A：双阶段实证审查

1. **Stage 1（规格符合度 + 防作弊 — 先查对不对）**：逐条核对 `acceptance_criteria[]` 与 `verify_cmd`，抓漏做、偷降级与 Scope Creep；跑 `python3 scripts/check-feature-list.py --base <merge-base>` 验证未篡改已锁标准。**未过直接打回，不进 Stage 2。**
2. **Stage 2（质量、3 行替代测试、运行态搞崩）**：
   - **最小改动与 3 行替代测试**：每个新增抽象层/工具类/依赖，若能用 3 行直白代码或标准库替代，标过度工程；
   - **运行态验活与边界攻击**：跑 `scripts/verify-loop.sh --with-runtime-smoke`（Docker compose 验活、健康探针、前端 Browser-E2E / API 契约）；优先用异构只读视角测试空值、脏噪声、204 响应体/表单步进、并发幂等、上游超时与红区穿刺；
   - **实锤回流**：主线程重跑确认每条复现命令——实锤写入 `05-incidents` 触发 `fde-feedback-flywheel`，不可复现或嘴炮全丢弃（仅报 Dropped 计数）；附 **5 分钟线性代码导读** 抗认知债。

## Mode B：盲法消融（7 条铁律）
① 路径/Prompt 禁含 `eval/test/judge/benchmark/candidate/arena` 等暴露词；② 日常口吻下达；③ 查 Transcript 是否真打开文件；④ 剥离分支/SHA/模型名打乱编号；⑤ 独立 Worktree + 全新会话隔离；⑥ 隐藏客观探针 + 跨厂商单盲评委（>3 分必附 ≤300 字原文直引，<10 分必附 `failure_reason`）；⑦ 成对双遍换序（翻转计 `TIE`），调 `eval-runner.py score-ablation` 按预注册剪枝线裁决。

## Mode C：生产交付验收
跑 `eval-runner.py run` + `verify-loop.sh --with-guardrail-self-test --with-runtime-smoke --with-eval --update-state`；性能数字全过 Brendan Gregg 7 问；核验 Kill Switch 1 分钟回退演练与 Runbook 零明文密钥；附诚实的 `Unverified Gaps` 并止步 `merge-ready`。

## 失败分支（If X Fails → Y）
- **Stage 1 规格漏项或篡改账本** → 直接打回不进 Stage 2；
- **Stage 2 复现 ≥1 实锤或 Mock 假绿** → 阻断合入，入 `05-incidents` 打回修复；
- **`--inject-bug` 仍 PASS** → 判假门禁退回 `fde-prose-to-lint`；
- **主干推进致 `patch-id` 失配或返工超 2 轮** → 作废旧验收或熔断转 `fde-feedback-flywheel`。
