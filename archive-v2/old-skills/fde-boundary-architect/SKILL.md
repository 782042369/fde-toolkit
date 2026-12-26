---
name: fde-boundary-architect
description: "FDE 架构定界、路径编码约束与防 Slop 设计技能（v2.6）。USE WHEN: 准备写第一行业务代码前、需为单仓或前后端分离仓设计红黄绿三区与 ACL/Schema 契约、落地依赖边界门禁、或用并行可运行原型而非抽象文档拍板架构分歧（触发词: boundary architect, 架构定界, 防腐层, ACL, 三区隔离, Schema 契约, 防 slop, blast radius, 路径编码）。NOT FOR: 需求未对齐或单函数微调。"
---

# FDE Boundary Architect（v2.6 架构定界与防 Slop 设计）

> 核心原则：落地 `@poteto` 信任倒金字塔顶层 **L1（代码库形态即约束）**。让“最短编译路径 = 正确路径”，靠目录边界、强类型与运行原型而非长篇文档消灭 Slop。

## `.fde/` 契约
- **Reads**：`.fde/01-outcome-spec.md` + `.fde/02-repo-map.md` + `.fde/state.md`
- **Writes**：`.fde/03-boundary-contract.md`（必须写真实物理路径，严禁留虚假占位）+ 更新 `AGENTS.md` 三区表 + 静态边界门禁（`dependency-cruiser.cjs` / `ast-grep-rules.yml` / `import-linter`）
- **Next**：进入 Loop 1 垂直切片；新边界规则首次验红 → `fde-prose-to-lint`
- **Graceful Degradation**：无 `.fde/` 时直接输出三区映射、核心 Schema 骨架与门禁片段

## 硬停机门禁
1. **存量断言先查 `blast-radius`**：动既有模块前先追踪真实调用方与状态写者。
2. **红区契约未经人类确认禁落码**：权限 RBAC、计费/熔断、外部写操作与脱敏的 🔴 红区接口签名必须先拍板。
3. **三区路径必须贴合真实目录结构**：单仓用 `src/{core,acl,workflows,ui}`，前后端分离仓用 `backend/src/{core,acl,features}` + `frontend/src/`，并同步更新 `AGENTS.md`（严禁留错位模板路径误导 Agent）。
4. **边界门禁须过 `test-guardrails.sh` 双断言**：只画在 Markdown 里的架构边界 3 个 PR 内必穿。
5. **用运行原型拍板分歧，拒绝对抽象计划辩论**：已批准偏离必须回写 `.fde/03-boundary-contract.md`。

## 执行协议（4 步定界法）

1. **三区划分 + 路径编码约束**：
   - **🔴 红区（Core）**：确定性核心（RBAC、幂等写状态机、费用熔断、脱敏）；零 LLM、100% 边界单测，变更须人工审。
   - **🟡 黄区（ACL / Schemas）**：客户老系统/外部 API 适配、限流重试、出口强 Zod/Pydantic 校验（脏数据在此终结）。
   - **🟢 绿区（Disposable）**：Prompt 编排、功能切片、前端 UI；仅经红/黄区公开入口，严禁直连底层 DB/老接口，随时可重写。
   - **路径后缀编码**：热路径用 `*.hot.ts`、高危写边界用 `*.write.ts`/`*_writer.py` 直接绑定静态规则。
2. **让非法状态不可表示 & 消灭高风险底层 API**：用判别联合、Branded Types 与单一 Schema 派生类型；在黄/红区封装唯一安全原语（统一超时 HTTP 客户端、统一错误体），单波迁完删净旧入口。
3. **落盘静态门禁 + 定义 `doctor`/运行态冒烟**：配齐 `dependency-cruiser.cjs` / `ast-grep-rules.yml`（报错点名替代路径），配置 `scripts/smoke-runtime.sh`（Compose 语法 + 健康检查 + 关键路径探针）防陈旧构建假验证。
4. **探索分歧用 `embrace the slop`（`@poteto` 2026-12）**：面对开放 UI 布局或架构选型，不写长文档空谈——挂同一 Feature Flag 让 Agent 并行生成 **2–5 个刻意避开常规默认套路、差异最大的一次性粗糙原型**，跑真实脱敏样本/截屏实测挑出矿脉后再精炼删其余；大规模迁移先手工迁完 1 个叶子验证配方，再写 Codemod 批量替换。

## 失败分支（If X Fails → Y）
- **`blast-radius` 远超契约** → 停手退回 `fde-reverse-interview` 缩范围；
- **边界门禁跑 `test-guardrails.sh` 漏拦** → 修正路径/AST 规则直至坏必红、好必绿全通；
- **原型对比全不达标** → 退回 `Attack the Premise` 核查根瓶颈或转 `fde-delusional-refactor`。
