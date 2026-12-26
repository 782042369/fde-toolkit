---
name: fde-reverse-interview
description: "FDE 模糊需求反向采访、挑战前提与验收账本初始化技能（v2.6）。USE WHEN: 客户需求含糊、口头愿景/语音脑暴、Slack/工单线程嘈杂、把旧手工工序当目标、准备写代码前做五问门禁穿透并生成 .fde/feature-list.json 或棕地 .fde/changes/<slug>/spec.md（触发词: reverse interview, 反向采访, 复述需求, in your own words, attack the premise, 需求模糊, 目标对齐, 五问门禁）。NOT FOR: 验收标准已锁定且仅需常规编码的任务。"
---

# FDE Reverse Interview（v2.6 反向采访与验收立项）

> 核心原则：AI 时代瓶颈是意图清晰度。交付**业务终态（Goal）**而非**旧手工工序（Process）**；先质疑前提，过五问门禁后由 AI 直接落盘锁定机器可校验验收账本。

## `.fde/` 契约
- **Reads**：`.fde/state.md` + 客户原始材料（语音、群聊、工单、样例）
- **Writes**：`.fde/01-outcome-spec.md` + `.fde/feature-list.json`（用户确认后由 AI 设 `locked: true`）+ 棕地迭代写 `.fde/changes/<日期-slug>/spec.md`
- **Next**：陌生旧仓 → `fde-repo-archaeology`；新仓定边界 → `fde-boundary-architect`；边界已稳 → 直接开发/原生 `/swarm`，收口走 `fde-adversarial-verify`
- **Graceful Degradation**：无 `.fde/` 时输出 1 页纸目标契约与 JSON 种子块

## 硬停机门禁
1. **未对齐禁写代码**：完成「复述确认 + 五问门禁」前禁止改业务源码，只做只读探测。
2. **藏住假设，一次只问 1–2 个高杠杆问题**：严禁甩十几个问卷题或诱导性提问。
3. **未见真实脏数据不签准确率 SLA**：仅有手编理想 Demo 时标红 `BLOCKER: 缺真实脱敏脏样本`。
4. **用户一句话点头，AI 全权代写上锁**：由 AI 提炼 3–5 条最易翻车的量化验收标准与 `verify_cmd`，用户回“行/锁定”或微调后，**AI 亲自写入 `spec.md` 与 `feature-list.json` 并设 `locked: true`**，绝不让用户手改 JSON。

## 执行协议（4 步闭环）

1. **挑战前提（`Attack the Premise`）+ 原话复述**：拆穿“把旧手工补丁当目标”的假前提，用大白话复述终态目标、消费对象、Non-goals 与 1–2 处最大歧义，**等用户确认再继续**。
2. **术语校准与暗默知识挖掘（按需 `/reframe` + 3 样例演练）**：若期望模糊，给 5–8 个专家精准词收紧指标；单问挖出隐性规则，并用**常规 / 脏数据残缺 / 高危冲突** 3 个具体例子让用户拍板期望行为。
3. **穿透 FDE 五问门禁**：
   - **误判代价矩阵**（FP vs FN 谁更贵？未清默认降级 `HITL`）
   - **真实基线**（当前人工耗时/出错率/成本？无基线不签 SLA）
   - **脏数据真相**（是否已有 15–30 条真实脱敏样本放 `.fde/local/raw-samples/`？）
   - **写操作半径**（只读还是写库/外发？写操作必配幂等键 + `dry-run` + 审批）
   - **Kill Switch**（AI 挂掉/胡说时如何 1 分钟无损切回人工？）
4. **草案确认 → AI 落盘上锁**：呈现 3–5 条可证伪 `acceptance_criteria` + 可执行 `verify_cmd` 草案；用户点头后，AI 立即写入 `.fde/01-outcome-spec.md`（或棕地 `.fde/changes/<日期-slug>/spec.md`）并更新 `.fde/feature-list.json`（`locked: true`, `status: "todo"`）。

## 失败分支（If X Fails → Y）
- **无真实脏数据** → 标 `BLOCKER`，仅限 Gear 1 探路原型，禁承诺生产指标；
- **客户坚持“先做个看看”** → 锁 1 条 ≤72h 最小垂直切片 + Non-goals 反证需求；
- **特性写不出 `verify_cmd`** → 拆为可客观验证子项或标 `HITL` 人工验收；
- **连问 3 轮写操作仍有高危歧义** → 强制熔断降级为「纯只读建议 + 人工确认执行」。
