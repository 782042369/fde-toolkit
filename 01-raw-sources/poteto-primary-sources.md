# 「土豆姐」Lauren Tan（@poteto）一手工作流、演讲、推文与方法论深度拆解

> **档案定位**：本文档系统采集并深度拆解软件工程师 **Lauren Tan（X/GitHub: `@poteto`，中文开发者社区称「土豆姐」）** 在 2025–2026 年间公开发表的核心演讲、X 原创长文、高赞提示词原帖、深度播客访谈以及开源工程体系（`cursor/plugins/pstack`、`poteto/noodle`、`poteto/brainmaxxing`、`poteto/how`、`poteto/verification-skill-example`）。
>
> **来源核查口径声明（Source Rigor）**：
> 1. **直接核验的一手开源仓库与个人站点**：直接拉取并逐行核对了 [`cursor/plugins/tree/main/pstack`](https://github.com/cursor/plugins/tree/main/pstack)（含 `README.md`、`docs/guide/02–10`、`skills/no-prose/SKILL.md`、`skills/no-comments/SKILL.md`、`skills/correct/SKILL.md`、`skills/sharpen/SKILL.md`、`skills/in-your-own-words/SKILL.md`、`skills/interrogate/SKILL.md`、`skills/unslop/SKILL.md`、`skills/poteto-mode/playbooks/eval.md`）、[`github.com/poteto`](https://github.com/poteto) 公开仓库元数据与 README，以及个人旧站 [`no.lol`](https://no.lol/)。
> 2. **X 原帖与 YouTube 演讲/访谈的交叉印证说明**：由于 X（Twitter）存在登录墙限制、无法直接无登录抓包抓取原帖正文，本文引用的 X 原文长文、39 条提示词/教学帖原文与点赞/浏览快照，以及 9+1 场 YouTube/X 演讲访谈时间戳与逐字引语，均通过社区公开的非官方一手存档基准站 [`poteto.fyi`](https://poteto.fyi/)（抓取基准日期 2026-12-06，明确标注与 Lauren Tan/SpaceX SI/Cursor/xAI 无隶属关系，所有引文均附原帖 `x.com/poteto/status/...` 与 YouTube 秒级出处）交叉核验，并与 `cursor/plugins/pstack` 官方源码、公开搜索结果及媒体报道多源比对确认。凡不同场次口径存在差异的数据（如单月 PR 数为 2,500 / 3,000 / 4,000），均并列保留原口径与出处，不做抹平或臆测。

---

## 一、身份背景、职业脉络与 2025–2026 爆火硬数据台账

### 1.1 个人履历与工程背景脉络

Lauren Tan（`@poteto`）是自学入行的资深软件工程师与工程管理者，其职业与开源轨迹高度连贯地指向同一个命题——**大规模代码库的确定性工程治理**：

| 阶段 | 组织 / 项目 | 核心身份与代表成果 | 与当下 AI Agent 方法论的渊源 |
| :--- | :--- | :--- | :--- |
| **早年开源与前端架构** | 开源社区 / Ember.js | 自学编程入行；创建并维护超 **54,300+ Stars** 的知名仓库 [`poteto/hiring-without-whiteboards`](https://github.com/poteto/hiring-without-whiteboards)；长期输出 Ember/Elixir/TypeScript 架构文章（见个人博客 [`no.lol`](https://no.lol/)）。 | 早期即提出 *Experience First*（2015 博文）与类型窄化（2019 博文），奠定 `pstack` 原则底座。 |
| **Netflix** | Netflix | 资深工程师 / 工程经理（Engineering Manager）。 | 深度吸收 Netflix 的 **“Context, not Control”** 文化，后来直接迁移到多 Agent / Coordinator Agent 的授权模式中。 |
| **Meta** | Meta / React 核心团队 | **React Core Team** 成员，参与开发与维护 **React Compiler**（以及 Relay 生态）。在 Meta 期间曾重度使用 Claude Code（甚至自费 $200/月 个人订阅）。 | 编译器与静态分析出身，使其天然倾向用 **AST、类型系统、编译器诊断和 Lint** 而非口头规则约束 AI。 |
| **休整与早期实验（2026 初）** | 个人开源项目 | 离开 Meta 后因 burnout 休整约一个月；做 side project 时因厌倦每天微观管理单个 Agent，创建早期编排与记忆项目 [`poteto/noodle`](https://github.com/poteto/noodle)（999★）与 [`poteto/brainmaxxing`](https://github.com/poteto/brainmaxxing)（530★），并将经验写进 `deepcoding`（2026-01-22）与 `Coding is Dead, Long Live Engineering`（2026-01-23）。 | `noodle` 中的 `skills` + `brain` 思路成为后来 `pstack` 的雏形。 |
| **Cursor（2026 春夏）** | Cursor | 面试前从未用过 Cursor，经两天 onsite 改观后加入 Cursor 担任核心工程师；主导开源 Agent 工程技能包 **`pstack`**（托管于 [`cursor/plugins/tree/main/pstack`](https://github.com/cursor/plugins/tree/main/pstack)），内部周调用量高达 **~9,000 次**。 | 解决 VS Code 命令式架构与 React 声明式架构冲突中的 Agent 补丁问题（`setTimeout`/`rAF` 引发 major GC），并发明 `/control-glass` 运行时验证闭环。 |
| **SpaceX SI / xAI（2026 下半年至今）** | SpaceX SI（SpaceX Super Intelligence）/ **Grok Bot** 核心团队 | 随着 SpaceX 收购 Cursor（Latent Space 2026-12-04 主持人开场提及 600 亿美元收购背景），成为 **SpaceX SI / Grok Bot 核心团队 Principal Engineer（首席工程师）**。团队从第一行代码到发布 Grok Bot 仅用 **7 周**；自研类 Electron 版 Next.js 内部框架 **Dune**。*(注：公开资料与官方演讲标注其职衔为 Principal Engineer / Grok Bot 核心工程师，并非“CEO/行政一号位”，她在 `pstack/README.md` 中也自称 “i'm not a president or ceo”。)* | 将单机 Agent 推演至 **Cloud Agents + Grok Bot（AI 同事）** 的内外双循环架构，创下单月千级/万级 PR 且回滚率 ~0.5% 的行业标杆。 |

### 1.2 为什么她在 2025–2026 年引发 AI 工程界震动？

当整个行业陷入两极分化——一端是「Vibecoding」带来的代码库熵增与屎山焦虑（AI Slop），另一端是盲目吹捧无人值守「中心化软件工厂（Software Factory）」却交付不了真实产品的「生产力剧场（Productivity Theater）」——Lauren Tan 用**生产级、大规模、可验证的真实工程数据**证明了第三条道路：**质量和数量可以兼得（"you can have your cake and eat it too"）**，但前提不是换更强的模型或堆更长的 Prompt，而是把软件工程基本功重新锚定到**确定性的代码库环境与实证验证闭环**上。

### 1.3 公开硬数据核查台账（按原始出处与秒级时间戳并列）

> 以下数字均为 Lauren Tan 本人在公开演讲/访谈中的自述，或同场主持人/同事的现场转述。不同月份与场次口径存在自然演进，保留原始口径不作平均。

| 指标 | 公开数值 | 具体口径与语境 | 一手出处与时间戳 |
| :--- | :--- | :--- | :--- |
| **个人单月生产 PR 数（演进轨迹）** | **2,500**（9 月自述）<br>**3,000**（11 月演讲自述）<br>**4,000+**（11 月访谈同事口径） | ① 2026-09-21 X 原生视频《here's how i shipped 2,500 PRs last month to production》（3M+ 浏览）；<br>② 2026-11-14 AI Engineer 演讲自述上月个人向生产推了 3,000 个 PR；<br>③ 2026-11-14 YC Lightcone 访谈中同事 Roman Ugarte 称 *"Lauren is putting up 4,000 PRs a month"*，Jared 追问从 2,000+ 涨到 4,000+。 | ① [`x.com/poteto/status/2102050467505430555`](https://x.com/poteto/status/2102050467505430555)<br>② [AI Engineer (`O_zcc6Xl12g`)](https://www.youtube.com/watch?v=O_zcc6Xl12g) `00:42`<br>③ [YC Lightcone (`y1-9yeYLJUo`)](https://www.youtube.com/watch?v=y1-9yeYLJUo) `22:35` / `52:20` |
| **Grok Bot 团队单月生产 PR 数** | **11,000 个 / 月** | 团队单月推送到生产环境的 PR 总数。 | [AI Engineer (`O_zcc6Xl12g`)](https://www.youtube.com/watch?v=O_zcc6Xl12g) `13:39`；[Latent Space (`wyM8cSv85hk`)](https://www.youtube.com/watch?v=wyM8cSv85hk) `15:30` |
| **新功能 PR 占比** | **不到 20%** | 强调 *"11,000 PRs does not mean 11,000 new features"*，其余 >80% 均为打磨、修 Bug、可靠性、性能优化与持续删减（unshipping）。 | [Latent Space (`wyM8cSv85hk`)](https://www.youtube.com/watch?v=wyM8cSv85hk) `15:41` |
| **PR 回滚率（Revert Rate）** | **稳定在约 0.5%** | *"steady at about half a percent"*，且随吞吐量加速，相对回滚比例不升反降；客户端启动与切会话性能比发布初期更快。 | [AI Engineer (`O_zcc6Xl12g`)](https://www.youtube.com/watch?v=O_zcc6Xl12g) `14:21`–`14:30` |
| **稳定版发版频率与月度贡献者** | **约每天 1 个 Stable** / **227 位贡献者** | 每天切一个稳定版；2026 年 10 月有 227 人至少贡献了 1 个 PR（含大量非核心成员的 drive-by 贡献者）。 | [AI Engineer (`O_zcc6Xl12g`)](https://www.youtube.com/watch?v=O_zcc6Xl12g) `13:48` / `14:01` |
| **日均 PR 审查规模跃迁** | **3 → 300 个 / 天** | 2024 年每天 review 同事约 3 个 PR，2026 年面对约 300 个/天，传统逐行 Code Review 物理上失效。 | [AI Engineer (`O_zcc6Xl12g`)](https://www.youtube.com/watch?v=O_zcc6Xl12g) `03:34` |
| **Grok Bot 从立项到发布周期** | **7 周** | 从写下第一行代码到正式对外发布仅 7 周；早期原型曾有约 8 个上万行的 god files，后通过 Dune 架构彻底治理。 | [YC Lightcone (`y1-9yeYLJUo`)](https://www.youtube.com/watch?v=y1-9yeYLJUo) `00:28`；[Matt Pocock (`MN9dGgmLyso`)](https://www.youtube.com/watch?v=MN9dGgmLyso) `26:14` |
| **验证消耗的 Token 占比** | **约 70%** | 引用同事 Cindy 的实践并表示与自己体感完全一致：日常 70% 的 Token 花在验证而非生成代码。 | [AI Engineer (`O_zcc6Xl12g`)](https://www.youtube.com/watch?v=O_zcc6Xl12g) `12:05` |
| **禁用代码注释比例** | **99%** | 在 Grok Bot 仓库中直接通过 Lint 禁用 99% 的代码注释，配合 `/no-comments` 除草。 | [AI Engineer (`O_zcc6Xl12g`)](https://www.youtube.com/watch?v=O_zcc6Xl12g) `08:20` |
| **达到千级 PR 的前期基建周期** | **约 6 个月** | 作者本人迭代环境与护栏投入的时间（并称后来者站在已有经验上会更快）。 | [AI Engineer (`O_zcc6Xl12g`)](https://www.youtube.com/watch?v=O_zcc6Xl12g) `01:42` |
| **个人日常维护的 Bot 数量** | **10–15 个**（另场口径 ~12 个） | 强调「少量高质量专家 Bot 远胜泛滥的 Bot 堆叠」；Matt Palmer 指出单仓库实用 Skill 上限约 **100 个**。 | [Latent Space (`wyM8cSv85hk`)](https://www.youtube.com/watch?v=wyM8cSv85hk) `22:44` / `32:50`；[Matt Palmer Q&A (`doLKqG8TefU`)](https://www.youtube.com/watch?v=doLKqG8TefU) `09:31` |
| **个人业余项目实证（`tibo.dog`）** | **4 天 ~1,150 个 PR** | 个人业余 3D 浏览器游戏项目：60fps@500 敌人、首包 ≤124KB gzipped 超预算直接构建失败、`.hot.ts` 路径级零分配 Lint、全系统 TLA+ 验证、零注释。 | [`x.com/poteto/status/2117043478140276847`](https://x.com/poteto/status/2117043478140276847)（2026-11-01） |

---

## 二、核心演讲与理论体系深度拆解

### 2.1 里程碑演讲：《All Code Is Slop (Except Mine)》全景解析

- **演讲信息**：*All Code Is Slop (Except Mine) — Lauren Tan, SpaceXSI*
- **时间与平台**：2026-11-14，AI Engineer（CODE）主题演讲，时长 `17:31`
- **原始视频**：[`https://www.youtube.com/watch?v=O_zcc6Xl12g`](https://www.youtube.com/watch?v=O_zcc6Xl12g)

#### 核心论证主线（6 幕逻辑）

1. **工程师的新「版本答案（Meta）」**（`01:11`）
   > *"the job of a software engineer, the meta of being a software engineer is figuring out how to maintain or even improve the quality of your code while massively increasing your productivity."*
   
   AI 编程不是比谁更能吐代码（throughput without quality 毫无意义），而是如何在生产力暴涨 10–100 倍的同时，维持甚至提升系统的性能、稳定性与可维护性。

2. **代码库是活的花园，也是病毒放大器**（`03:34`）
   Agent 的天性是**就近模仿（copy what already exists）并走能编译通过的最短路径**。2024 年人类一天看 3 个 PR，坏写法靠人工拦得住；2026 年一天进 300 个 PR，仓库里残留的任何一个 workaround、废弃 API 或坏模式，都会被后续 Agent 当成「本项目官方范式」像病毒一样成倍扩散。

3. **案例解剖 1：Dune 框架与「消灭需要分寸感的 API」**（`05:00`–`06:10`）
   > *"one such lesson is that anything that requires nuance to use well often leads to slop."*
   - Grok Bot 自研桌面客户端框架 **Dune**（类似 Electron 版 Next.js），价值不在于发明新轮子，而在于把桌面开发踩过的坑全部编码成**硬约束**。
   - **直接禁用 `useEffect`**：凡是依赖微妙直觉才能写对的 API（典型如 React `useEffect`），交给 Agent 几乎必出 Slop。Dune 在产品业务代码层直接通过 Lint 禁用 `useEffect`，仅允许出现在框架底层封装内部——从根源上**整类消灭（categorically eliminate）**了一大类 Bug，它们再也不会进入 Code Review。
   - **用目录结构传递上下文**：强行划出 `electron/renderer` 与 `electron/main` 两个顶层目录，用依赖图分析器和 Lint 严禁跨边界互引。这是从 Cursor 踩坑学来的：一旦主进程重逻辑被 import 进渲染进程，就会触发 long task 与 UI 掉帧。

4. **案例解剖 2：Cursor 时期的定时器补丁与「禁掉 99% 注释」**（`06:56`–`09:01`）
   > *"we decided to just ban 99% of comments."*
   - 在 Cursor 期间，Agent 经常用 `setTimeout` / `requestAnimationFrame` / `requestIdleCallback` 打补丁，本质是在硬糊 VS Code 命令式架构与 React 声明式架构的冲突。大量定时器反复创建销毁引发浏览器 major GC 与卡顿，而 Agent 还会写下一段冠冕堂皇的代码注释为这些 hack 辩护。
   - **注释是 Agent 的逃逸舱（Escape Hatch）**：注释容易过期、没人读、不可机器强制，还给 Agent 提供了“因为很难所以我先凑合写个 workaround 并注释解释一下”的合法借口。
   - **带根因指引的 Lint 报错**：每条 Lint 报错信息必须直接告诉 Agent **正确的根因替代方案是什么（name the fix / replacement）**，绝不让它绕路或加 `eslint-disable`。

5. **测试与验证的黄金时代：人类只看验证产物**（`09:27`–`12:30`）
   > *"at some point you realize there's nothing left to review and you can just let agents merge most of their own pull requests."*
   - 当纠正不断沉淀为确定性检查后，Code Review 收缩为审查**验证产物（Verification Artifacts）**：录屏视频、UI 截图、性能图表、形式化验证输出。
   - **运行时验证**：赋予 Agent 像人类开发者一样启动 App 并使用 Chrome DevTools Protocol（CDP）调试的能力，配合用户视角的 **Feature Map**（共享功能词汇表）和**确定性 CLI**（避免每个 Agent 重复造一次性脚本）。
   - **形式化验证与属性测试**：用 **TLA+ / TLC** 对多设备多平台通知等核心用户流做 Model Checking；用 **Lean** 验证自研虚拟化列表库不出闪烁/抖动；用 **Bombadil** 对 UI 做 Property-Based Testing（已抓出多个真实 UI Bug）。这些都不是新技术，只是过去人力维护太贵，而 Agent 把构建成本打穿了地板。

6. **对「过早搭建软件工厂」的严厉警示**（`15:40`–`16:56`）
   > *"And if your inner coding loop produces slop, then automating that loop just produces more slop."*
   > *"when you have solid foundations and good organic architecture, you can turn slop into gold."*
   - 团队之所以能在发版后启动一个 Cursor Project 自动对整个 App 做 Fuzzing、自动开修复 PR 并自动合并，是因为**内层编码与验证循环已经足够干净、确定**。地基没打牢就上自动化工厂，只是在以更高速度、烧更多 Token 批量制造垃圾。

---

### 2.2 「Poteto 信任倒金字塔（The Inverse Pyramid of Trusting Agents）」逐层深挖

Lauren Tan 的信任倒金字塔有两个互补的一手版本：**2026-10-16 X 原帖的四层经典版**（[`x.com/poteto/status/2111133080526495985`](https://x.com/poteto/status/2111133080526495985)，7K 赞 / 784.9K 浏览）与 **2026-11-14 AI Engineer 演讲的五层展开版**（将静态分析与运行时/形式化验证拆开细化，[`O_zcc6Xl12g`](https://www.youtube.com/watch?v=O_zcc6Xl12g) `02:03`）。

**核心几何含义**：倒金字塔从上到下越来越窄，代表**工程师的时间、精力与工程基建投入应严格按“上大下小”分配**——越靠近顶层，**确定性越高、Token 效率越高、复利越强、越能让你晚上睡得着觉**；越靠近底层，**边际成本越高、越不可规模化**。

```
========================================================================
  [L1 最宽 · 最高确定性]  Codebase Architecture & API Design
       (代码库架构、目录边界、强封装原语、消除坏写法的可能性)
   ------------------------------------------------------------------
    [L2 确定性防线]  Static Analysis, Types, Linters, Compilers & CI
         (非法状态不可表示、带修复指引的 Lint、依赖图门禁、路径约定)
     --------------------------------------------------------------
      [L3 实证+数学闭环]  Runtime & Formal Verification
           (CLI 驱动 App、Feature Map、CDP 录屏/Trace、TLA+/Lean/PBT)
       ----------------------------------------------------------
        [L4 极简散文层]  Prose, Rules, AGENTS.md & Skills
             (仅存不可约判断；按需加载；必须经盲法消融证明价值)
         ------------------------------------------------------
          [L5 最窄 · 最贵]  Human Review
               (退出逐行读 Diff，收缩为看验证产物 + 日常抽样质检)
========================================================================
```

#### 逐层拆解：原理、反模式、具体工程落地与原文佐证

##### 第一层（顶层 / 最宽）：Codebase Architecture & API Design（代码库架构与 API 设计）
- **核心原理**：*"agents love to copy what exists and take the shortest path, so make the easy thing the right thing. categorically eliminate problems through code and you won't need to think about it again."* 代码库本身就是 Agent 最大的输入和终极记忆（*Your Codebase Is Memory*）。如果「最短编译路径」天然就是架构正确的路径，哪怕上下文很少的弱模型也能一击产出高质量 PR。
- **典型反模式**：
  - 保留需要细腻判断力（nuance）才能写对的底层 API（如业务代码满屏 `useEffect`）；
  - 存在多个并行的历史实现/旧适配器/死代码（Agent 会随机抄旧范式）；
  - 上万行的 God Files（如 Grok Bot 最早期曾出现 8 个万行 God File）和缺乏边界的混合目录；
  - 用几百个 Agent 暴力硬改重构，而不是先改框架原语或写 Codemod。
- **工程落地手段**：
  1. **封装高安全原语 / 内部微框架**：如 Grok Bot 自研 **Dune**，每个 feature 一个规范目录、通过 registry 自动发现，让系统“只有一种正确写法”，消除 Agent 的架构搜索空间。
  2. **目录即上下文**：如 `electron/main` 与 `electron/renderer` 物理隔离；`tibo.dog` 中用 `.hot.ts` 后缀标识每帧执行的热路径代码。
  3. **单波迁移即删旧（Migrate Callers Then Delete Legacy APIs）**：绝不留兼容壳或旧路径给 Agent 抄袭。
  4. **Build the Lever（造杠杆）**：大迁移时先手工完成第 1 个单元摸清配方，再让 Agent 写 **AST Codemod** 处理机械替换 + 写 **Checker** 校验结果。
- **对应 `pstack` 技能**：`/architect`、`/correct`、`principle-redesign-from-first-principles`、`principle-subtract-before-you-add`、`principle-migrate-callers-then-delete-legacy-apis`、`principle-build-the-lever`。

##### 第二层（次宽 / 确定性拦截）：Static Analysis, Types, Linters & Tests（静态分析、强类型、Lint 与自动化测试）
- **核心原理**：*"very token efficient ways to catch issues ahead of time."* 任何重复出现两次以上的错误（A class counts once it has happened twice），都必须停止口头纠偏，将其固化为确定性的机器检查。机器报错不消耗推理 Token、没有遗忘率、不可被模型用修辞糊弄过去。
- **典型反模式**：
  - 把“不要做 X”写进 `AGENTS.md` 或聊天框里骂三遍，下次新开会话 Agent 照犯；
  - 写出只报“此处违规”却不告诉 Agent 正确替代方案的模糊 Lint 报错；
  - 写“测实现细节（重度 Mock）”的脆弱测试，代码重构就全红、真实行为挂了却全绿（`vacuously true`）；
  - 允许 `eslint-disable` / `@ts-ignore` 成为 Agent 逃逸通道。
- **工程落地手段**：
  1. **让非法状态不可表示（Make illegal states unrepresentable）**：利用强类型系统、判别联合类型、Schema 单一真相源锁死边界（`Boundary Discipline` + `Type System Discipline`）。
  2. **带修复指引的自定义 Lint 规则**：错误文案直接点名应该使用的文件、类型或函数，指导 Agent 修根因（例如 `tibo.dog` 禁止 `.hot.ts` 内出现对象字面量、闭包、`new` 分配，根除游戏循环 GC 卡顿）。
  3. **依赖图边界禁令**：通过依赖图分析器与 Lint 阻断跨层 import（如 `main` ↔ `renderer`）。
  4. **首包预算与性能硬门禁**：如 `tibo.dog` 首包体积超过预算（~124KB gzipped）直接构建失败；禁用 99% 代码注释。
  5. **测试行为而非实现（Test Behavior, Not Implementation）** + 历史 Bug 转属性测试（Property-Based Testing）。
  6. **例外治理机制**（出自 `correct/SKILL.md`）：如确有历史存量模式，规则先采用“只禁新增（ratchet）”；任何例外必须写在违规行上，并强制附带**原因、过期日期与人类批准**。
- **对应 `pstack` 技能**：`/correct`、`/no-comments`、`/tdd`、`principle-encode-lessons-in-structure`、`principle-type-system-discipline`、`principle-boundary-discipline`、`principle-test-behavior-not-implementation`。

##### 第三层（实证与数学闭环）：Runtime & Formal Verification（运行时验证与形式化验证）
- **核心原理**：*"Verification has become the limiting step, or long pole of software development... Artifacts, like screenshots or videos, beat a plausible sounding explanation which may be wrong."*（出自 *Loops You Can Trust*）。在 AI 时代，验证是整个研发流水线的限速步骤（安迪·格鲁夫的“三分钟煎蛋”）。只有让 Agent 自己把软件跑起来、看见和人类一样的真实信号，循环才能真正闭合，人才能退出「人肉代理（meat proxy）」。
- **典型反模式**：
  - 相信 Agent 口头声称的“已修复 / build passed”，却没有运行真实产物；
  - 每个 Agent 每次任务都临时现写一次性 Playwright/测试脚本，用完即丢、极度浪费 Token；
  - 迷信「对抗式代码评审（Adversarial Code Review）」——Agent 很容易陷入抽象层面的吹毛求疵和 YAGNI 口水战；
  - 过度神话形式化验证，误以为上了 TLA+/Lean 就一定没 Bug（忽略了 Spec 来源于人类意图且可能与真实代码漂移）。
- **工程落地手段**：
  1. **验证技能作为一级基础设施**：使用 `/create-verification-skill` 为项目构建本地验证技能（参考开源范例 [`poteto/verification-skill-example`](https://github.com/poteto/verification-skill-example)），包含两大核心组件：
     - **确定性驱动 CLI**（如 `control-atlas.mjs` / `control-glass`）：遵循 John Ousterhout 的 *Deep Modules* 设计，支持 `doctor`、`new-session`、`snapshot`（无障碍树）、`screenshot`、录屏、CPU/网络限流、CPU Profile 与堆快照（CDP），支持 `--dry-run`、JSON 机器可读输出与引导式报错；
     - **Feature Map（物化记忆）**：从用户视角描述每个功能是什么、怎么进入、CLI 怎么操作、有哪些已知坑，建立人机共享词汇表。
  2. **日常维护验证基建**：至少每天运行一次 `/maintain-verification-skill` 防止漂移。
  3. **分层叠加形式化方法与属性测试**（[`x.com/poteto/status/2118416074601545968`](https://x.com/poteto/status/2118416074601545968)）：
     - `/statechart`：把隐式状态机可视化，供人类在高抽象层级核对「是否符合意图」；
     - **模型检测（TLA+ / TLC）**：验证多端通知、游戏剧情状态机等端到端不变量，且**必须与实机运行验证配对**以防 Spec 漂移；
     - **定理证明（Lean / Dafny）与有界模型检测（Kani / CBMC）**：仅用于最核心的算法/虚拟化库等极高价值模块；
     - **UI 属性测试（Bombadil）** + **云端 `/swarm` 模糊测试**（如每次发版自动起 swarm 像真实用户一样点按找 Bug）。
  4. **实证基准检验**：用 `/benchmark-checklist`（基于 Brendan Gregg 清单）用 7 个问题核查任何宣称的“提速 X%”，杜绝虚假性能数字。
- **对应 `pstack` 技能**：`/create-verification-skill`、`/maintain-verification-skill`、`/create-formal-verification-skill`、`/statechart`、`/benchmark-checklist`、`/show-me-your-work`、`/swarm`、`principle-prove-it-works`、`principle-explain-the-number`。

##### 第四层（极简收缩层）：Prose & Rules（散文文档：`AGENTS.md` / `CLAUDE.md` / Cursor Rules / Skills）
- **核心原理**：*"increasingly feel like most if not all of the unstructured text you have in your codebase is a liability... all the system prompt stuff is just bug fixes, and all the skill stuff is just bug fixes because the model doesn't do it yet."*
  散文无法被强制执行，会占用宝贵的上下文窗口，还会引发技能间的「幽灵作用（spooky interaction）」或被模型当成写“不照做的借口”的地方，甚至在严格评估下**拉低模型表现**。
- **典型反模式**：
  - 每次 Agent 犯错就往 `AGENTS.md` / `CLAUDE.md` 追加一段话，养出几千行的“规则屎山”；
  - 在文档里复述 `package.json`、`tsconfig.json` 或代码本身已经写明的内容；
  - 堆砌上百个自动注入上下文的 Skills（Matt Palmer 实测 ~100 个已是上下文溢出绝对上限）；
  - 把“某次遇到的具体 Bug 流水账”写进 Skill 导致过拟合，而不是提炼为高层原则；
  - 在已有 Lint/测试保护的同时，还在文档里留着重复的自然语言规则。
- **工程落地手段**：
  1. **只保留不可约的判断（Irreducible Judgment Calls）**，并且能用 `/create-verification-skill` 驱动的绝不写散文。
  2. **按需加载而非全局常驻**：`pstack` 0.15.51 版本中 60 个技能目录里有 **59 个显式配置了 `disable-model-invocation: true`**（仅 `setup-pstack` 例外），强制通过 `/skill` 显式按需调用，防止描述文本污染常驻上下文；正文极致简短，细节下沉到 `references/` 和 `assets/`。
  3. **定期运行 `/no-prose` 四步审计 + 盲法消融实验**：所有留存的文档必须通过预注册的盲法消融门槛，证明确实提升了任务中位数得分，否则直接删除。
  4. **规则生命周期表**（出自 `correct/SKILL.md`）：在指令文件维护一张「规则 ↔ 强制手段」映射表；一旦某错误在结构上不可能再发生，立刻把对应文字规则从文档中删除。
- **对应 `pstack` 技能**：`/no-prose`、`/unslop`、`principle-guard-the-context-window`、`principle-minimize-reader-load`。

##### 第五层（底层 / 最窄 / 最贵）：Human Review（人工评审）
- **核心原理**：*"the hardest to scale. at the rate agents land code, it's pretty much impossible to thoroughly review every PR, so spend that effort on the highest leverage point, designing an environment where agents do the right thing by default."*
  *"you cannot be tasting every single dish that comes out of your kitchen."*
- **典型反模式**：
  - 每天对着 300 个 AI PR 逐行看 Diff，沦为疲劳且失效的橡皮图章；
  - 充当 Agent 与浏览器/终端之间的「人肉二道贩子（meat proxy）」，帮 Agent 复制报错日志和截图；
  - 遇到 Bug 只在 PR 评论里骂当前这个 Agent，不改造环境；
  - 把决定产品核心体验的像素级改动交给全自动流水线（忽略了软件是为人做的，需要人类品味与内部 Dogfooding）。
- **工程落地手段**：
  1. **审查对象降维**：从读代码 Diff 收缩为审查**验证产物**（录屏、前后对比截图、性能 Trace、状态机图、`/show-me-your-work` 决策日志），甚至整个功能在一个 200 条消息的 Slack Thread 内完成，全程不打开 IDE、不读 PR。
  2. **工厂质检式抽样（Sampling Review）**：每天抽样精读若干 Agent PR；偶发失误忽略，一旦发现多个 Agent 重复犯同一类错，立刻去改环境（架构/类型/Lint/Skill），而不是微观管理单个 Agent。
  3. **分级放权与「内部 PMF 门禁」**：维护型工厂（性能、小 Bug、回归修复，如 Sandy 流水线每天吞下数千条用户反馈、凌晨三点自动修复合并）全自动跑；但**用户每天看到的核心交互与新功能绝不盲目自动发**，而是藏在 Feature Flag 后长期内部 Dogfooding，没有足够高的内部 PMF 宁可 unship 也不发布。

---

### 2.3 四大补充理论支柱

1. **Deepcoding（深度编码：上下文前置）vs Vibecoding 的 `Agony Pyramid™`**（[`x.com/poteto/status/2014257661035094246`](https://x.com/poteto/status/2014257661035094246)，2026-01-22）
   - Vibecoding 开头兴高采烈甩一句短 Prompt、省略实现与约束，最后陷进无尽返工的「痛苦金字塔（Agony Pyramid™）」；
   - **Deepcoding** 反转流程：在 Agent 写第一行代码前，像在文件顶部 `import` 知识一样，先用自定义 Subagent 隔离搜索上下文（避免 Agent 乱 `grep` 把仓库里的技术债坏模式吸进主上下文窗口），将高信噪比上下文前置进 Spec 或 Plan Mode。
2. **《High Output Management》（安迪·格鲁夫早餐工厂）管理 Agent 队列**（[`x.com/poteto/status/2069824386283319343`](https://x.com/poteto/status/2069824386283319343) `Loops You Can Trust`，2026-06-24；[`x.com/poteto/status/2127525487660683349`](https://x.com/poteto/status/2127525487660683349)，2026-11-30）
   - **限速步骤（Limiting Step）**：决定三分钟煎蛋早餐出餐速度的是煎蛋，决定 Agent 流水线吞吐的是**复现与验证**；
   - **在最便宜的阶段抓缺陷**：StyleX 迁移时 400K 行巨型 PR 查错极贵，改成每天一个叶子组件的小 PR + 视觉回归截图；
   - **每段皆可停线（Every Stage Can Stop the Line）**：Triage 可判“预期行为”，Repro 可判“无法复现”，Fixer 可判“风险过高”——在便宜阶段拦下坏工作本身就是高价值结果；
   - **管理杠杆（Managerial Leverage）**：人写一次可复用 Skill/CLI/Lint，放大整个 Agent 队列的产出。
3. **「用代码做计划」（Planning Through Code）与原型拍板**（[`x.com/poteto/status/2097732320606507506`](https://x.com/poteto/status/2097732320606507506) *The Complete Guide to pstack Pt. 2*，2026-09-09）
   - *"The truth is that I do plan, but I do so through code. Abstract plans only give you the illusion of progress."*
   - 开放性架构或 UI 问题不靠写抽象 Markdown 扯皮，而是让 Agent 并行造 2–3 个可运行原型挂在切换器（switcher）后，用验证 CLI 截屏测时序，人类对着真实可运行产物拍板；且**绝不对抽象计划做对抗式 Review**（模型会幻觉出永远不会发生的理论风险）。
4. **词汇即能力（Vocabulary Is Capability）与 24 条可点名原则**（[`x.com/poteto/status/2128224903812006072`](https://x.com/poteto/status/2128224903812006072)，13.9K 赞 / 1.22M 浏览；[`pstack/docs/guide/08-principles.md`](https://github.com/cursor/plugins/blob/main/pstack/docs/guide/08-principles.md)）
   - *"learn new words. you can only ask for what you can imagine."* 专业术语是意图的极致压缩包。她在爆款帖中点名了 12 个高杠杆跨界词汇：`coyote time`、`hitstop`、`impact frame`、`perceived latency`、`optimistic UI`、`graceful degradation`、`progressive disclosure`、`information scent`、`liveness`、`deadlock freedom`、`linearizability`、`vacuously true`，并打造 `/reframe` 技能帮用户把模糊手感翻译成专家词汇。
   - 在 `pstack` 中将 24 条工程原则拆为独立技能，**不靠死记硬背，而是在纠偏时直接点名原则名**（如 `use subtract before you add`、`apply prove it works`），并要求 Agent 在回复中说明该原则具体改变了哪一项决策（光报原则名不对应决策即视为假执行）。

---

## 三、爆火工作流、原始英文 Prompt 与操作细节全集

### 3.1 工作流一：「把目标而非工序交给 AI」+「反向采访（Reverse Interview）」+「复述对齐」

#### 核心原理
- **瓶颈迁移论**（Latent Space 2026-12-04 `17:24`）：*"the bottleneck has really become intent."* 当模型默认就能写出不错的代码时，90% 的失败源于人类没说清**目标（Goal）**、把**工序（Process）**误当成目标，或脑中大量**暗默知识（Tacit Knowledge）**从未说出口。
- **反转角色（Reverse Interview）**：不要由人类苦思冥想写一份完美长 Prompt，而是先语音口述脑内倾倒（Voice Dictation Brain Dump），再**反转主客位让 Agent 采访你**，一次问一个最影响结果的问题，并走几个真实例子挖出隐性判断规则；开工前强制用简单英文复述目标与流程，用 10 秒钟抓出误解。

#### 一手原版英文 Prompt 汇总

**Prompt 1：高频第一提示词——复述目标与问题（13.6K 赞 / 870.1K 浏览）**
- 出处：[`x.com/poteto/status/2104744961904394699`](https://x.com/poteto/status/2104744961904394699) & 续帖 [`2104745542828122358`](https://x.com/poteto/status/2104745542828122358)（2026-09-29）；固化为 [`pstack/skills/in-your-own-words/SKILL.md`](https://github.com/cursor/plugins/blob/main/pstack/skills/in-your-own-words/SKILL.md)
```text
restate in your own words what you think my goals are and what the problem i'm trying to solve is
```
- 搭配语音口述技巧（续帖原话）：
```text
just yap for 10 minutes over voice and then ask it to restate the problem and your goals
```
- 嘈杂 Slack/工单线程场景变体（出自 *The Complete Guide to pstack Pt. 2* & `10-recipes-and-pitfalls.md`）：
```text
/poteto-mode read this slack thread. restate in your own words and in plain english what you think the underlying issue is. don't change any code yet.
```
> **操作细节**：在 Agent 给出自己的复述前，**先藏住你自己的根因猜想**，防止你的假设把它带偏（Indirect Prompt）。

**Prompt 2：把目标交给 Agent 锚定职责（出自 *Automate Anything with Grok Bot*，19.1K 赞 / 3.32M 浏览）**
- 出处：[`x.com/poteto/status/2123159537016533493`](https://x.com/poteto/status/2123159537016533493)（2026-11-18）
```text
Hi Potato, this is the goal I want you to be responsible for: <goal>. Pick out a name and picture for yourself based on it.
```

**Prompt 3：反向采访（Reverse Interview）——让 Bot 采访你以定清模糊目标**
- 出处：[`x.com/poteto/status/2123159537016533493`](https://x.com/poteto/status/2123159537016533493)（2026-11-18）
```text
Hi Potato, I'd like you to be responsible for a goal, but I'm not sure how to best describe it. Can you ask me some questions and interview me until we have a goal that I'm happy with?
```

**Prompt 4：流程移交 + 禁止立即执行，先复述对齐计划**
- 出处：[`x.com/poteto/status/2123159537016533493`](https://x.com/poteto/status/2123159537016533493)（2026-11-18）
```text
Potato, this is how I usually do this goal myself: <process>

I want you to think about how you can take this over completely from me. Before you begin, restate what you think my goal and process is in simple English so I can give you feedback and confirm it. I don't want you to start executing on this yet, let's focus on getting the process planned first.
```

**Prompt 5：允许 Bot 对照原始目标反审并优化你的既有流程**
- 出处：[`x.com/poteto/status/2123159537016533493`](https://x.com/poteto/status/2123159537016533493)（2026-11-18）
```text
Review our process against my original goal, and if you see a way to make it better or more efficient, let me know.
```

**Prompt 6：暗默知识挖掘（一次一问 + 实例演练）**
- 出处：[`x.com/poteto/status/2123159537016533493`](https://x.com/poteto/status/2123159537016533493)（2026-11-18）
```text
Potato, help me figure out what I haven't told you about this process yet. Ask me questions about how I make decisions, where I get my information, how I check the work, and when you should ask me for help. Ask one question at a time, then walk me through a few examples so I can give you feedback before we automate this.
```

**Prompt 7：任务深化重写提示词（`/sharpen`）**
- 出处：[`cursor/plugins/blob/main/pstack/skills/sharpen/SKILL.md`](https://github.com/cursor/plugins/blob/main/pstack/skills/sharpen/SKILL.md)
```text
I want a deeper version of this task, not a bigger one. Before rewriting it, do four things:

1. Say what a top professional in this field would do here that I'm not asking for.
2. Name the rawest material they would start from instead of what has already been digested for me.
3. Name the specific methods and tools they would use.
4. Say what, other than you or me, would show the result is right.

Then rewrite my prompt to ask for exactly that.

Have the rewritten prompt ask the agent to prototype any choice an experiment can settle and recommend an option based on what it observed. Leave product or preference choices that no experiment can settle for me to make.
```

---

### 3.2 工作流二：「妄想式提示词（Delusional Prompting）」与实证压迫

#### 核心原理
- **为什么温和目标只能换来敷衍补丁？** 当你让 Agent「优化一下性能」或「重构一下代码」，它会沿梯度最小的路径改两三行、加个缓存交差。
- **搜索方向放大器**：给出近乎夸张的极限目标（10x–100x 提速、删一半代码）**不是死板的字面验收线，而是逼迫模型跳出局部最优（local optima）的搜索放大器**——它迫使 Agent 从第一性原理重新审视数据流、算法、死代码和架构边界。
- **硬前提（安全底线）**：妄想式目标**必须**与**不可破坏的硬不变量（without breaking anything）**以及**实证验证（empirical / benchmark-checklist / property tests）**成对使用，否则只会酿成失控破坏。

#### 一手原版英文 Prompt 汇总

**Prompt 8：「妄想式提示词」四联原帖（38.2K 赞 / 4.56M 浏览，全场最高赞）**
- 出处：[`x.com/poteto/status/2126754224843473374`](https://x.com/poteto/status/2126754224843473374)（2026-11-28）
```text
your prompts should feel a little delusional

• make this 100x faster
• delete half the codebase without breaking anything
• turn every bug we've ever fixed into a property test
• find all implicit invariants, formally prove them or find counterexamples
```

**Prompt 9：实证作弊码——在提示词里撒 `empirical(ly)`（9.3K 赞 / 461.4K 浏览）**
- 出处：[`x.com/poteto/status/2127183911050690606`](https://x.com/poteto/status/2127183911050690606)（2026-11-29）
```text
it's kind of a cheat code to sprinkle in "empirical(ly)" into your prompts

• be empirical
• prove empirically
```
- 搭配官方防幻觉追击指令（出自 [`pstack/docs/guide/10-recipes-and-pitfalls.md`](https://github.com/cursor/plugins/blob/main/pstack/docs/guide/10-recipes-and-pitfalls.md)）：
```text
apply prove it works. show me the real output, not the build log.
```
```text
/benchmark-checklist vet this 40% speedup before it goes in the pr description
```

**Prompt 10：完整迁移与性能实证闭环指令**
- 出处：[`x.com/poteto/status/2094457600259842065`](https://x.com/poteto/status/2094457600259842065)（pstack Pt. 1）& [`2097732320606507506`](https://x.com/poteto/status/2097732320606507506)（pstack Pt. 2）
```text
spawn a cloud agent to use /poteto-mode to improve the initial loading time of our app. first use /control-app to take a trace of the status quo, and identify opportunities for improvement. then do a targeted fix and use /control-app + a /swarm to confirm the win
```
```text
/poteto-mode create a plan to migrate our entire UI library to StyleX. break the migration into small, verifiable PRs. each PR must have its visual regression tests and live verification steps. i want the final result to be 100% identical compared to the original - bugs included
```

---

### 3.3 工作流三：「上下文卫生 / 屎山文档清理（Context Hygiene）」与「盲法消融评估（Blinded Ablation Eval）」

#### 核心原理
- **非结构化文本是负债**（[`x.com/poteto/status/2128593148456898836`](https://x.com/poteto/status/2128593148456898836)，2026-12-03，8.6K 赞）：
  > *"increasingly feel like most if not all of the unstructured text you have in your codebase is a liability. if you're being disciplined about it you should run evals. you may be surprised to see that it can hurt model performance. much better to make it obvious in code so no text is needed."*
- **文本只有两条合法去路**：① 转化为**可执行约束**（架构/类型/Lint/测试）后彻底删除对应散文（绝不在检查旁边留重复散文）；② 经**盲法消融实验**证明确实带来显著正向收益的极简不可约判断。两头都不沾的文档必须毫不留情地删除。
- **从零开始原则**（[`x.com/poteto/status/2065261102888575028`](https://x.com/poteto/status/2065261102888575028)，2026-06-12）：
  > *"start with nothing. don't download any plugins or skills. no AGENTS.md either. just prompt and observe the failure modes. codify them into skills when they repeat. even better, write lint rules or structure your codebase so certain mistakes are impossible."*

#### 一手原版英文 Prompt 汇总

**Prompt 11：仓库级四步非结构化文档审计 + 盲法消融原版 Prompt（18.2K 赞 / 2.01M 浏览，第二高赞）**
- 出处：[`x.com/poteto/status/2128595523787431957`](https://x.com/poteto/status/2128595523787431957)（2026-12-03）；已正式固化为 [`cursor/plugins/blob/main/pstack/skills/no-prose/SKILL.md`](https://github.com/cursor/plugins/blob/main/pstack/skills/no-prose/SKILL.md)
```text
Audit all unstructured agent-facing text in this repo (AGENTS.md, skills, cursor rules, architecture/spec markdown docs) and replace as much of it as possible with executable code, types, lints, and tests. Then prove empirically what text actually earns its context window.

1. Inventory: list every doc, rule, and skill file, its byte size, and classify each claim into:
   - Restates code or types (delete)
   - Mechanically enforceable (convert into a linter, compiler check, typed API, or test, then delete the prose)
   - Irreducible judgment call (candidate to keep, only if concise)

2. Prune and enforce: move enforceable rules into CI/lints/tests first, delete the dead prose, and shrink root instructions to only what automated checks cannot catch.

3. Run a blinded ablation eval before keeping any remaining instructions/skills:
   - Pick 1 to 2 representative real tasks from this repo with an objective rubric and stress tests.
   - Pre-register a prune rule before running (for example: drop the larger text set unless its median beats the smaller set by at least 2 points).
   - Run 3 fresh isolated replicates per condition on clean commits that differ ONLY in the text under test:
     - A: full current instructions/skills
     - B: domain-only instructions
     - C: minimal root instructions only (0 skills/extra docs)
   - Audit transcripts for leaks (verify which files were actually opened vs just sitting in the system prompt).
   - Grade blinded diffs + built artifacts only (strip branch names, SHAs, and notes) using a separate judge model + automated probe tests.

4. Report the scorecard, which docs/skills were never opened, where extra text hurt or helped, and delete everything that fails the pre-registered prune rule. Turn any recurring failure modes into tests or lints, not new prose.
```

#### 官方 `no-prose/SKILL.md` 与 `eval.md` 补充防误删与防污染红线（直接核验自 GitHub 源码）
1. **防误删安全阀**（`no-prose/SKILL.md` 第 2.3 条）：*"Never delete an operational, runtime, or security rule based on a speculative sketch for code you did not inspect or edit. Keep operational, risk, and policy guardrails until real enforcing code exists and passes verification."*（未真正写出并通过验证的强制代码之前，严禁凭想象删掉运维、运行时或安全护栏规则！）
2. **盲法实验防污染红线**（[`pstack/skills/poteto-mode/playbooks/eval.md`](https://github.com/cursor/plugins/blob/main/pstack/skills/poteto-mode/playbooks/eval.md)）：
   - **候选者路径/Prompt 禁词表**：不得出现 `eval`、`test`、`judge`、`experiment`、`rubric`、`score`、`compare`、`benchmark`、`candidate`、`arena` 等任何暴露实验意图的词；
   - **禁止自报诱因**：不要让候选 Agent 自报“你用了哪些 skill/原则”，必须直接从代码形态与本地 `agent-transcripts/` 的真实文件打开记录审计依从性（区分“真打开读过”vs“只是躺在 system prompt 里”），严查跨分支/git 历史偷看；
   - **消除裁判偏置**：先跑确定性探针测试，再派**不同厂商模型家族**的独立裁判单盲打分（剥离分支名、Commit SHA、模型名与 Agent 笔记）；成对比较时**交换 A/B 顺序跑两轮**（顺逆结果翻转记为平局）消除位置偏置，并核查胜出者是否只是写得更长（verbosity bias）；
   - **遵循意向治疗统计（Intention-to-Treat）**：若有中途失败或未遵循实验条件的样本，必须先报告全量分配样本结果，再做切片分析。

**Prompt 12：仓库级环境重构与规则下沉（`/correct` + `/architect` + `/recall`）**
- 出处：[`x.com/poteto/status/2106542593656111276`](https://x.com/poteto/status/2106542593656111276)（2026-10-04，4.4K 赞）& [`2111133080526495985`](https://x.com/poteto/status/2111133080526495985)（2026-10-16，7K 赞）
```text
install https://github.com/cursor/plugins/tree/main/pstack and create a new Project:
1. look through my slack/chat messages and code review comments where i've given feedback on PRs, code, architecture
2. use /recall on my past transcripts to learn how i steer agents
3. /poteto-mode use /correct and /architect on past commits to find the most common pitfalls agents fall into, then propose a plan to rearchitect the code i own so it's more agent friendly. answer open questions with prototyping rather than defer to me, and back the plan with real data.
4. before you begin, use /sharpen + /in-your-own-words and confirm this prompt with me
```

**Prompt 13：批量清理代码注释与根治背后 Workaround（`/no-comments`）**
- 出处：[`x.com/poteto/status/2110149626133438732`](https://x.com/poteto/status/2110149626133438732)（2026-10-13，5.1K 赞）；配套 [`pstack/skills/no-comments/SKILL.md`](https://github.com/cursor/plugins/blob/main/pstack/skills/no-comments/SKILL.md)
```text
create a project agent that uses /poteto-mode to spawn a /swarm to use /no-comments and identify useless code comments we can prune in my repo. come back with a high level plan of which of these workarounds would be best solved by refactoring and which we can straight up delete
```
> **操作细节（`no-comments/SKILL.md`）**：派生独立只读视角子代理 `comment-sicko` 审查 diff，仅保留“无法修改的外部怪癖（如浏览器 quirk）”等极少数有证据的注释；若注释声称约束（如 `do not remove` / `talk to X before changing`），则先用最便宜的类型/测试/CI Lint 编码约束后再删除注释；对隐藏在注释下的 hack 直接做最小根因修复。

---

### 3.4 工作流四：多 Agent、工具链协同（Claude Code / Cursor / Grok Bot）、子代理与测试闭环

#### 1. 工具链架构演进：内外双循环（Outer Loop × Inner Loop）
- **从 Claude Code → Cursor → Grok Bot 的真实经验**：
  - 在 Meta 期间重度使用 Claude Code 并写了自定义 spec 插件（用自定义 subagent 隔离搜索、`AskUserQuestion` + `TodoWrite`）；
  - 加入 Cursor 后因**多模型切换、跨模型子代理、极速 compaction 以及 GUI 对人类感知的价值**转向 Cursor，打造了支持多模型协作的 `pstack`（同时也提供官方 Claude Code 适配器 `cursor/plugins/tree/main/harness/pstack`，命令前缀 `/pstack:`）；
  - 在 SpaceX SI 打造 **Grok Bot** 后，形成标准的**内外双循环架构**（Matt Pocock 2026-10-03 `34:52`；YC Lightcone 2026-11-14 `05:08`）：
    - **外循环（Grok Bot — AI 同事）**：常驻于工作真正发生的地方（Slack、X、Linear、邮件、会议聊天），拥有**自己的独立电脑、凭证与工具**（而不只是受限的 MCP），通过事件驱动或定时 Routine 主动捕获外部信号，消灭人类“在 Slack 聊完再手动复制粘贴给 Coding Agent”的最后一公里；
    - **内循环（Cursor Projects / Cloud Agents + `pstack`）**：Grok Bot 充当协调者保持自身上下文干净，把一批 issue（例如涌入的 30 个反馈）打包派给拥有独立 VM 电脑的 **Cloud Agent**，由 Coordinator Agent 识别共同根因、分派子代理、跑验证、录屏取证并自动开 PR。

#### 2. 先深后广（Depth-First）与「Worktree 已死，云端 Agent 是未来」
- **反天真并行**（*How I Use Cursor*, [`x.com/poteto/status/2058975157503570132`](https://x.com/poteto/status/2058975157503570132)）：
  > *"Agents are like new hires in a constant state of amnesia and idiocy... Naive parallelization just makes them write slop faster."*
  
  如果单个 Agent 都做不深、不可信，同时开十几个只会让你产生十倍要 review 和丢弃的垃圾。先通过 `pstack` 把单个 Agent 调教到高信任、可自证，才能实现 **Fearless Parallelism（无畏并行）**。
- **Worktree 的天花板 vs Cloud Agents**（[`x.com/poteto/status/2087977008253071816`](https://x.com/poteto/status/2087977008253071816)，2026-08-13；*pstack Pt. 1*）：
  > *"worktrees are dead. cloud agents are the future."*
  
  本地 git worktree 极吃存储和本机资源，通常到 ~10 个就见顶；**Cloud Agents** 每个都带独立 VM 电脑、完整依赖快照，能真正启动应用、点击 UI、录视频截图。配合验证集群（`/swarm`）即可夜间无人值守：
  ```text
  spawn a verification /swarm of Grok 4.6 agents to "fuzz" every stack of PRs and you'll be able to let your agents merge their own work while you sleep!
  ```
- **高并行度下的「追赶（Catch-up）」痛点与解法**（[`x.com/poteto/status/2109024196760305861`](https://x.com/poteto/status/2109024196760305861)，2026-10-10，4.3K 赞）：当同时跑 16 个并行 Project 时，瓶颈从“写”变成“读与决策”，她最高频的指令变成：
  ```text
  /bro catch me up on everything since my last message, and if there are any action items for me give me enough context (exec summary) to make a call
  ```

#### 3. 跨模型子代理策略与「减少对抗式评审」的自我修正
- **多模型分工**（出自 `pstack/README.md` 与 `eval.md`）：
  - 主力编码与推理用最强前沿模型；搜索/探索（`/how`、`/why`）扇出并行 fast subagents 保护主上下文窗口（`Guard the Context Window`）；调度/打包/轮询用快速中档模型；
  - 评估裁判（Judge）与工作流复核（`/show-me-your-work`）刻意选用**不同厂商模型家族**，消除模型偏袒自家输出的同源偏置；
  - `/arena` 用于高返工成本架构决策的多候选并行原型与跨模型交叉评判。
- **对 `/interrogate` 对抗式 Review 的公开修正**（[`x.com/poteto/status/2117437607940681849`](https://x.com/poteto/status/2117437607940681849)，2026-11-03，11.2K 赞 / 1.46M 浏览）：
  > *"maybe a hot take but i now consider adversarial reviews mostly a waste of tokens. far better to use those tokens on empirical combined with formal verification. i have updated pstack to use the interrogate skill less, and eventually i think i may remove it altogether. i have found very little value with code review in the abstract, agents tend to just get lost in the nitpicks and yagnis."*
  
  *(实证验证中即便保留 `/interrogate`，其最新 `SKILL.md` 也已收紧为：只保留“真跑出复现命令和错误输出”的实证发现，一切靠口头脑补的风格/命名/未来风险全部丢弃。)*

#### 4. 管理多 Bot 团队的实战法则与边界清醒认知
出自 [`x.com/poteto/status/2116576229319233596`](https://x.com/poteto/status/2116576229319233596)（10.8K 赞）、YC Lightcone（2026-11-14）、Latent Space（2026-12-04）与 [`x.com/poteto/status/2129382835240710394`](https://x.com/poteto/status/2129382835240710394)（2026-12-06）：
1. **三步信任阶梯（Trust Ladder）**：① 只读、无写权限（如 DataBot 只读库答疑、Tibot 只读监控提及）→ ② 端到端完成单一任务 → ③ 拥有整个职能岗位并持续盯着一个业务 Outcome（如码农园丁 `samwise`、客户反馈自动修复流水线 `Sandy`）。
2. **少而精的专家 Bot**：不需要几十个平庸 Bot，Lauren 自己只管 10–15 个；用 Bot 设计师（`Dr Eggbot`）创建新 Bot；在教 Bot 做事时要求它**为自己写 Skill 并存进私有 GitHub 仓库**。
3. **代码化省 Token + 事件驱动降成本**：反复运行的步骤不要每次靠模型推理执行，让 Bot **写成确定性脚本**；Routine 优先用**先过滤的事件订阅**而非高频轮询，定时任务最高频率不建议超过每小时一次（警惕 6 个 Bot 跑 15–20 个 Routine 烧爆配额）。
4. **Multiplayer（多人协作）是目前尚未解决的硬骨头**：模型缺乏情商（EQ）与身份感知，在群聊里分不清谁是产品负责人、谁是路过实习生；现阶段工程解法是套用人类员工体系——给独立电脑、独立邮箱与凭证、按角色和资历分级授权。
5. **警惕「生产力剧场」与「中心化软件工厂」**：
   - *"you have spent a hundred billion tokens this week. What did you ship?"*（Latent Space `55:15`）
   - *"centralized software factories are planned economies. bet on individual excellence instead."*（2026-12-06）
   - *"all the system prompt stuff is just bug fixes, and all the skill stuff is just bug fixes because the model doesn't do it yet."*（Latent Space `30:40`）——随着基础模型变强，Harness 与 `pstack` 会越缩越小，最终沉淀下来的只有**清晰的意图、品味、工程原则与可验证的确定性代码库**。

---

## 四、一手信源完整台账（Verifiable Bibliography）

### 4.1 直接拉取并源码核验的一手开源仓库与站点
1. **pstack 官方插件仓库（Cursor 官方维护，Lauren Tan 主导）**：[`https://github.com/cursor/plugins/tree/main/pstack`](https://github.com/cursor/plugins/tree/main/pstack)
   - 核心指南：`docs/guide/01-setup.md` ~ `10-recipes-and-pitfalls.md`（重点核验 `02-poteto-mode.md`、`08-principles.md`、`10-recipes-and-pitfalls.md`）
   - 核心技能源码：`skills/no-prose/SKILL.md`、`skills/no-comments/SKILL.md`、`skills/correct/SKILL.md`、`skills/sharpen/SKILL.md`、`skills/in-your-own-words/SKILL.md`、`skills/interrogate/SKILL.md`、`skills/unslop/SKILL.md`、`skills/poteto-mode/playbooks/eval.md`
2. **Lauren Tan 个人 GitHub 主页及核心公开仓库**：[`https://github.com/poteto`](https://github.com/poteto)
   - [`poteto/noodle`](https://github.com/poteto/noodle)（999★，用 Skills 编排 Agent）
   - [`poteto/how`](https://github.com/poteto/how)（1,184★，解释代码架构的 Skill）
   - [`poteto/brainmaxxing`](https://github.com/poteto/brainmaxxing)（530★，极简持久化记忆与技能自改进）
   - [`poteto/verification-skill-example`](https://github.com/poteto/verification-skill-example)（319★，项目本地验证 Skill + 大型应用 Feature Map 范例）
   - [`poteto/hiring-without-whiteboards`](https://github.com/poteto/hiring-without-whiteboards)（54,342★）
3. **个人旧技术博客**：[`https://no.lol/`](https://no.lol/)

### 4.2 演讲与深度访谈一手视频列表（9 场 YouTube + 1 场 X 原生视频）
*(逐字时间戳与原话经由 YouTube 官方源信息及 [`poteto.fyi/interviews/`](https://poteto.fyi/interviews/) 2026-12-06 快照交叉印证)*

| 日期 | 平台 / 节目 | 标题与时长 | 原始链接 |
| :--- | :--- | :--- | :--- |
| 2026-12-04 | Latent Space | *Why AI Agents Are Turning Into Bots — Lauren Tan & Matt Palmer* (1:02:38) | [`youtube.com/watch?v=wyM8cSv85hk`](https://www.youtube.com/watch?v=wyM8cSv85hk) |
| 2026-11-20 | Matt Palmer Live | *Grok Bot Q&A with Lauren Tan* (1:26:32) | [`youtube.com/watch?v=doLKqG8TefU`](https://www.youtube.com/watch?v=doLKqG8TefU) |
| 2026-11-14 | AI Engineer | ***All Code Is Slop (Except Mine) — Lauren Tan, SpaceXSI*** (17:31) | [`youtube.com/watch?v=O_zcc6Xl12g`](https://www.youtube.com/watch?v=O_zcc6Xl12g) |
| 2026-11-14 | Y Combinator (The Lightcone) | *The Rise Of AI Coworkers* (Lauren Tan & Roman Ugarte, 1:00:06) | [`youtube.com/watch?v=y1-9yeYLJUo`](https://www.youtube.com/watch?v=y1-9yeYLJUo) |
| 2026-10-03 | Matt Pocock | *LIVE: Poteto (creator of pstack) on shipping 1,000's of PR's a month at SpaceX* (1:05:36) | [`youtube.com/watch?v=MN9dGgmLyso`](https://www.youtube.com/watch?v=MN9dGgmLyso) |
| 2026-09-27 | Peter Yang | *We Built Grok Bot. Here Are Our 14 Best Bots \| Peng Zheng & Lauren Tan* (45:04) | [`youtube.com/watch?v=xZ5TEaleUdg`](https://www.youtube.com/watch?v=xZ5TEaleUdg) |
| 2026-09-26 | Perfology | *How a SpaceX AI Engineer Builds a Team of AI Agents* (55:04) | [`youtube.com/watch?v=7jeWwLvx0F0`](https://www.youtube.com/watch?v=7jeWwLvx0F0) |
| 2026-09-21 | X 原生视频 | *here's how i shipped 2,500 PRs last month to production* (38:02) | [`x.com/poteto/status/2102050467505430555`](https://x.com/poteto/status/2102050467505430555) |
| 2026-08-25 | YouTube 完整演讲 | *Lauren Tan XAi Grokbot* (59:41) | [`youtube.com/watch?v=Cmoh-yR-usA`](https://www.youtube.com/watch?v=Cmoh-yR-usA) |
| 2026-08-13 | MTS | *Are Agents About to Replace Software Engineering? \| Lauren Tan & Roshan Sadanani* (28:41) | [`youtube.com/watch?v=A63sedG-p5Q`](https://www.youtube.com/watch?v=A63sedG-p5Q) |

### 4.3 X 原创长文全集（8 篇，经 `poteto.fyi/articles/` 存档交叉核验）

| 日期 | 原题 | 中文主题 | X 原帖链接 |
| :--- | :--- | :--- | :--- |
| 2026-11-18 | *Automate Anything with Grok Bot* | 目标与流程二分、反向采访、隐性规则挖掘、Routines | [`x.com/poteto/status/2123159537016533493`](https://x.com/poteto/status/2123159537016533493) |
| 2026-09-25 | *Coding is dead, long live Coding* | 编程手艺消逝与意图表达新时代 | [`x.com/poteto/status/2103571281014861957`](https://x.com/poteto/status/2103571281014861957) |
| 2026-09-09 | *The Complete Guide to pstack Pt. 2* | 研究、用代码做计划、原型对比与架构 | [`x.com/poteto/status/2097732320606507506`](https://x.com/poteto/status/2097732320606507506) |
| 2026-08-31 | *The Complete Guide to pstack Pt. 1* | 验证技能、确定性 CLI、Feature Map 与云端 Agent | [`x.com/poteto/status/2094457600259842065`](https://x.com/poteto/status/2094457600259842065) |
| 2026-06-24 | *Loops You Can Trust* | 安迪·格鲁夫早餐工厂、限速步骤、停线原则与造杠杆 | [`x.com/poteto/status/2069824386283319343`](https://x.com/poteto/status/2069824386283319343) |
| 2026-05-25 | *How I Use Cursor* | 先深后广、多模型编排、`pstack` 起源与 Benny 自动化 | [`x.com/poteto/status/2058975157503570132`](https://x.com/poteto/status/2058975157503570132) |
| 2026-01-23 | *Coding is Dead, Long Live Engineering* | Factorio 工厂隐喻与 Context Engineering | [`x.com/poteto/status/2014823103239749881`](https://x.com/poteto/status/2014823103239749881) |
| 2026-01-22 | *deepcoding* | 上下文前置、对抗 `Agony Pyramid™` | [`x.com/poteto/status/2014257661035094246`](https://x.com/poteto/status/2014257661035094246) |

### 4.4 核心高赞 X 提示词与方法论原帖索引（精选 21 条，经 `poteto.fyi/prompts/` 存档交叉核验）

| 日期 | 主题 | 热度快照 | X 原帖链接 |
| :--- | :--- | :--- | :--- |
| 2026-11-28 | *Prompts should feel a little delusional*（妄想式提示词 4 条） | ♥ 38.2K / 👁 4.56M | [`x.com/poteto/status/2126754224843473374`](https://x.com/poteto/status/2126754224843473374) |
| 2026-12-03 | *Audit all unstructured agent-facing text*（四步文档审计 + 盲法消融） | ♥ 18.2K / 👁 2.01M | [`x.com/poteto/status/2128595523787431957`](https://x.com/poteto/status/2128595523787431957) |
| 2026-12-02 | *Vocabulary is capability*（12 个高杠杆工程词 + `/reframe`） | ♥ 13.9K / 👁 1.22M | [`x.com/poteto/status/2128224903812006072`](https://x.com/poteto/status/2128224903812006072) |
| 2026-09-29 | *Have the agent restate your goal in its own words*（`/in-your-own-words`） | ♥ 13.6K / 👁 870.1K | [`x.com/poteto/status/2104744961904394699`](https://x.com/poteto/status/2104744961904394699) |
| 2026-11-03 | *Adversarial reviews mostly waste tokens*（减少 `/interrogate` 转投实证+形式验证） | ♥ 11.2K / 👁 1.46M | [`x.com/poteto/status/2117437607940681849`](https://x.com/poteto/status/2117437607940681849) |
| 2026-10-31 | *A guide to high quality bots and managing a bot team*（Bot 团队指南） | ♥ 10.8K / 👁 1.40M | [`x.com/poteto/status/2116576229319233596`](https://x.com/poteto/status/2116576229319233596) |
| 2026-11-29 | *Sprinkle empirical into your prompts*（`be empirical` / `prove empirically`） | ♥ 9.3K / 👁 461.4K | [`x.com/poteto/status/2127183911050690606`](https://x.com/poteto/status/2127183911050690606) |
| 2026-12-03 | *Unstructured text in your codebase is a liability*（非结构化文本是负债） | ♥ 8.6K / 👁 962.2K | [`x.com/poteto/status/2128593148456898836`](https://x.com/poteto/status/2128593148456898836) |
| 2026-11-06 | *You don't need a software factory*（扎实的软件工程与确定性投资） | ♥ 8.2K / 👁 532.6K | [`x.com/poteto/status/2118613050462728659`](https://x.com/poteto/status/2118613050462728659) |
| 2026-11-30 | *High Output Management*（管理 Agent 必读书） | ♥ 7.6K / 👁 363.2K | [`x.com/poteto/status/2127525487660683349`](https://x.com/poteto/status/2127525487660683349) |
| 2026-10-16 | *The inverse pyramid of trusting agents*（信任反金字塔原文 + 改造 Prompt） | ♥ 7.0K / 👁 784.9K | [`x.com/poteto/status/2111133080526495985`](https://x.com/poteto/status/2111133080526495985) |
| 2026-12-05 | *samwise: the gardener bot for your codebase*（周期性代码除草 Routine） | ♥ 5.3K / 👁 293.4K | [`x.com/poteto/status/2129302748898484386`](https://x.com/poteto/status/2129302748898484386) |
| 2026-10-13 | *Ban comments and weed them out with `/no-comments`*（禁注释除草） | ♥ 5.1K / 👁 510.4K | [`x.com/poteto/status/2110149626133438732`](https://x.com/poteto/status/2110149626133438732) |
| 2026-10-12 | *Your codebase is memory*（代码库即记忆） | ♥ 4.6K / 👁 338.3K | [`x.com/poteto/status/2109699980248408574`](https://x.com/poteto/status/2109699980248408574) |
| 2026-10-04 | `/correct: stop micromanaging, fix the environment`（盆景修剪隐喻与 `/correct`） | ♥ 4.4K / 👁 314.4K | [`x.com/poteto/status/2106542593656111276`](https://x.com/poteto/status/2106542593656111276) |
| 2026-10-10 | *The catch-up prompt after running 16 Projects*（`/bro` 高并行追赶） | ♥ 4.3K / 👁 231.5K | [`x.com/poteto/status/2109024196760305861`](https://x.com/poteto/status/2109024196760305861) |
| 2026-11-01 | *tibo.dog: encoding constraints into file paths and lint*（`.hot.ts` 路径级约束） | ♥ 4.0K / 👁 562.6K | [`x.com/poteto/status/2117043478140276847`](https://x.com/poteto/status/2117043478140276847) |
| 2026-11-05 | *The limits of formal methods, and how to layer them*（形式化方法分层） | ♥ 3.0K / 👁 255.2K | [`x.com/poteto/status/2118416074601545968`](https://x.com/poteto/status/2118416074601545968) |
| 2026-12-06 | *Centralized software factories are planned economies*（押注个体卓越） | ♥ 2.8K / 👁 141.5K | [`x.com/poteto/status/2129382835240710394`](https://x.com/poteto/status/2129382835240710394) |
| 2026-08-13 | *Cloud agents plus a verification swarm*（Worktree 已死 + 云端验证集群） | ♥ 1.5K / 👁 198.0K | [`x.com/poteto/status/2087977008253071816`](https://x.com/poteto/status/2087977008253071816) |
| 2026-06-12 | *Start with nothing and let rules grow out of failures*（从零开始长规则） | ♥ 238 / 👁 6.9K | [`x.com/poteto/status/2065261102888575028`](https://x.com/poteto/status/2065261102888575028) |

> **社区二手基准存档声明**：[`poteto.fyi`](https://poteto.fyi/)（由独立整理者 `marovole` 维护的非官方双语索引站，2026-12-06 数据快照）用于交叉核对受 X 登录墙限制的原帖原文、时间、互动快照与 YouTube 演讲秒级索引；所有关键技能实现、盲法消融规则与操作协议均已直接通过官方 GitHub 仓库 [`cursor/plugins/tree/main/pstack`](https://github.com/cursor/plugins/tree/main/pstack) 一手源码核验。
