# 2026-12 X 登录态一手检索与实证增补归档（截至 2026-12-24）

> **采信口径**：全部推文均为 2026-12-24 登录态下在 `https://x.com` 实测展开全文（Show more）核验的原帖，重点聚焦 2026-12-04 至 2026-12-24 期间 `@poteto` 的最新演进、开发者实证消融实验与中英文社区批判反思，用于直接驱动本工具箱 **v2.6 减法提纯与运行态升级**。

---

## 一、`@poteto`（Lauren Tan）2026-12 核心演进原帖台账

| 日期 | 互动量级 | 核心主张与对我方 v2.6 的直接启示 | 原帖 URL |
| :--- | :--- | :--- | :--- |
| **2026-12-24** | 17,063★ / 4,379 书签 | 回应 `@valyala`：今年对抗的大量漏洞原本就来自人类专家代码；重写更高质量软件的关键是**新语言 + 对测试与形式化验证的极高投入 + 大量 Agent**。 | `https://x.com/poteto/status/2135926240011817284` |
| **2026-12-20** | 17,357★ / 6,234 书签 | **“whenever you find yourself correcting your agent, tell it to 'shift left'”**——每次纠偏直接把约束左移到编译器/Lint/AST/Hook/测试，而非补写散文。 | `https://x.com/poteto/status/2134680206749352047` |
| **2026-12-16** | 3,246★ / 2,359 书签 | **`embrace the slop`**：探索 UI/架构分歧时，可让 Agent 群发生成 5 个避开前 10 种默认套路、差异最大的粗糙一次性原型挂在同一开关下，再挑矿脉精炼。 | `https://x.com/poteto/status/2132991639727849748` |
| **2026-12-13** | 14,315★ / 8,402 书签 | **`rageprompt like a super overlord`**：并发探索留 1 删 4、无头 Bot 压测保存 replay seed、历史 Bug 全转 property test、压力达标后“零回归删半”、严禁口头 `it works`。 | `https://x.com/poteto/status/2131783153215766591` |
| **2026-12-10** | 9,164★ / 5,520 书签 | **`the language you choose is a form of agent harness`**：语言级约束强于库/框架，正探索将 `pstack` 验证内嵌语言与形式化验证。 | `https://x.com/poteto/status/2130810986537885779` |
| **2026-12-08** | 15,394★ / 27,319 书签 | **弃用 `software factory` 黑话，发布 7 层确定性清单**：强调 **Testing 重集成与 E2E（少单测）/PBT/Fuzz/Contract/Mutation**、**Runtime 重断言/DST/Record&Replay/可观测**、**Agent judgment 仅兜底前 6 层做不到的极少数事项且必过 Eval**；代码库本身才是团队共享记忆。 | `https://x.com/poteto/status/2130046873268334977` |
| **2026-12-07** | 3,277★ / 1,598 书签 & 回复 | **`pstack is a disappearing plugin`**（临时补丁，应随模型变强持续缩水直至消失）；反对管理层中心化工厂，主张连 ADR 也做 Eval 验证。 | `https://x.com/poteto/status/2129623012693725272` |
| **2026-12-06** | 6,824★ / 7,293 书签 | 发布代码园丁 Bot `samwise`；**把护栏下沉为确定性检查是省 Token 的最佳方式**，远比堆 rules/skills 便宜。 | `https://x.com/poteto/status/2129302748898484386` |
| **2026-12-04** | 24,494★ / 61,153 书签 | **非结构化文本负债论 + 4 步盲测审计 Prompt**（Inventory → Prune & enforce → Blinded ablation eval 预注册剪枝 → Report & iterate）。 | `https://x.com/poteto/status/2128595523787431957` |

---

## 二、X 社区高价值实证与批判反思台账

1. **`@marcos_placona`（2026-12-04，272★ / 380 书签）** — `https://x.com/marcos_placona/status/2128823884699062446`
   - **53 次隔离沙盒实测（总计 \$7.76）**：将 **27.8 KB `AGENTS.md`** 压成 **192 bytes（3 句话）** + 10 条 linter + 1 个 `PreToolUse` Hook + 27 个测试。
   - **震撼发现**：读 27.8 KB 长文档的 Agent **从未主动跑 `make check`**，而 3 句话极简版（含 `run make check before calling it done`）**每次都执行了检查**；把最后两条有效规则转 Hook 后，3 句话版得分 17.5/20（与全量 19.0 在误差内且每轮省 ~7k Token）。
2. **`@LiEvancool`（2026-12-09，1,236★ / 2,078 书签）** — `https://x.com/LiEvancool/status/2130567924712980596`
   - **防裸跑放大 Slop**：没有真实压测、类型和回归底座时盲喊“提速 100 倍”或开高并发，模型只会删边界条件交假基准；堆几十个 Skill 和几百行 `AGENTS.md` 只会吃光窗口让模型更晕。
3. **`@RayFernando1337`（2026-12-23，436★）& `@AdrianPunk115`（2026-12-24）** — `https://x.com/RayFernando1337/status/2135544232941322662`
   - **高推理模型防过度束缚**：现成冗长 Skills 往往与新一代强推理模型（Opus 5.6 等）的自主规划打架，必须做激进瘦身与定期减法审计（Disappearing Skills）。
4. **`@0xTrackmind`（2026-11-18，895★ / 1,455 书签）** — `https://x.com/0xTrackmind/status/2122767213417619691`
   - **6 层 Harness 铁律**：少工具 + 极简上下文 + 强权限 + `PreToolUse`/编后 Hook + **全新 Reviewer 必须读真实 Diff（禁信作者 Summary）并重跑测试** + 每次改 Harness 必跑 Eval 留赢家。
5. **学术与评测侧佐证**：
   - **ETH Zurich 2026（*Evaluating AGENTS.md*）**：冗长/自动生成的仓库上下文文件平均推高推理成本 **20%+**，且使任务成功率下降 **~3%**（过度服从效应）。
   - **SkillsBench 2026**：聚焦 2–3 短模块增益最大（+18.6pp），大而全长 Skill 反降分（-2.9pp）；即使 Skill 触发率 >95%，长步骤真实遵循率仅 ~60%。
