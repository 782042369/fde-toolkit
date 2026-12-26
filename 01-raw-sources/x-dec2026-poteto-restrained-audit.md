# 2026-12 `@poteto` X 回复区克制实操审核归档（v3.0 减法依据）

> **采信口径**：2026-12-25 登录态实查 `https://x.com/poteto` 近期帖子与 `with_replies` 回复区（剔除流量口号与大厂特供，只留可指导日常工程交付的克制一手表述）。

| 日期 | 原帖 URL | 核心原话 / 事实 | 对 v3.0 瘦身的直接决策 |
| :--- | :--- | :--- | :--- |
| 2026-12-25 | `https://x.com/poteto/status/2136254383751098786` | "sometimes you need to build the same thing a hundred times before you really figure out what the core of it is" | 支持大幅削减外围脚手架，只保留被真实项目证明有用的核心 |
| 2026-12-20 | `https://x.com/poteto/status/2134680206749352047` | "whenever you find yourself correcting your agent, tell it to 'shift left'" | 收束为 `fde-shift-left`，纠偏直接进项目原生类型/Lint/测试 |
| 2026-12-18 | `https://x.com/poteto/status/2133633906553602101` | 认同 `"agents read your code way more than anything else"` | 把精力从堆 `AGENTS.md` / 长文档转回干净代码与好样板 |
| 2026-12-16 | `https://x.com/poteto/status/2132948132262727718` | 高频重复动作转成可复用脚本（`2x` 提速、省 `30%` Token） | 客户仓落盘轻脚本 `scripts/check.sh` + `smoke-runtime.sh` |
| 2026-12-14 | `https://x.com/poteto/status/2132243920314872156` | 回复 `@trq212`：反对动工前写大份前置 Spec，优先最快做出能提反馈的实物 | `fde-kickoff` 去掉重型前置 Spec，改 3–5 条人话验收单快跑出实物 |
| 2026-12-14 | `https://x.com/poteto/status/2132373899623178489` | 回复 `@dnapway`：工程师常因“知识诅咒”把 Prompt 限死，反而 *stop the model from cooking* | 删掉过度微管理的路由器与繁琐流程脚本 |
| 2026-12-11 | `https://x.com/poteto/status/2131171538686931271` | 回复 `@waterenjoyer42`：超 Demo 级后 Greenfield 反而比老仓难，老仓已有 Lint/测试/范式可抄 | `fde-kickoff` 要求新仓先立 1 个端到端干净样板模块再铺量 |
| 2026-12-08 | `https://x.com/poteto/status/2130046873268334977` | 批评 `software factory` 为空话；强调 `integration & E2E tests (less unit tests)` | 验收重心彻底放到运行态冒烟、E2E、Docker 联调与集成测试 |
| 2026-12-08 | `https://x.com/poteto/status/2130075631274623336` | 回复 `@itamar_mar`：rules 与 skills 本质是模型能力的临时补丁 | 从 10 个技能收束为 4 个精简通用入口，工具无关 |
| 2026-12-08 | `https://x.com/poteto/status/2130185233714573445` | 回复 `@charbs_io`：团队平时根本不统计 PR 数量，只是演讲时让 Bot 临时数过 | 去掉以吞吐量/100x 口号为中心的噱头包装与 `fde-delusional-refactor` |

## 实测复盘对照（驱动本次减法）
- 在两个实际项目里，**真正抓出全部业务/环境 Bug 的都是运行态 E2E、Docker 联调、真实脏样本与后端验收测试**；
- 重型通用 `ast-grep` 模板和造红夹具套件未抓出业务 Bug，反而因 Ubuntu `/usr/bin/sg` 撞名制造了一次 CI 故障；
- 因此 v3.0 采用三层切分：**极轻默认核心（`starter/` + 4 Skills）｜按需扩展包（`extras/`）｜旧版留档（`archive-v2/`）**。
