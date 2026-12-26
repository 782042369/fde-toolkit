# FDE 跨行业通用 UI 审美与组件化工作流 Prompt 库（即拷即用）

> **设计定位**：**不拘泥于任何单一行业、页面类型或固定审美风格**（官网、工具工作台、管理后台、数据大屏、移动端 App、工业/组态看板、内容/电商页均适用）。以**「参考 UI 截图拆解 → 贴合当前项目技术栈的 Design Tokens + 可复用 UI 组件」**为核心引擎，结合 2026 年 X（Twitter）10 条高赞实战帖（`@vasuman`、`@DeRonin_`、`@AIExplorerTim`、`@RealMarvelX`、`@chris_bgp`、`@JaceSpidoodle`、`@poteto`、`@lwssfxhj`、`@realchendahuang`、`@GaoShanZkk`）与 FDE 工程红绿边界、DOM 实测验收纪律。
>
> **配套文件**：
> - 跨宿主自动调用版：[`03-skills/fde-ui-craft/SKILL.md`](../03-skills/fde-ui-craft/SKILL.md)
> - 单页项目规范与拆解模板：[`05-templates/DESIGN.md.template`](../05-templates/DESIGN.md.template)
> - 使用方式：把 `[占位变量]` 替换成你的项目与目标场景，**强烈建议直接附上 1–3 张你喜欢的 UI 参考截图**，粘贴给 Claude Code / Cursor / Codex / Antigravity 即可执行。

---

## 5 大可复用工作流速查表

| 编号 | 工作流名称 | 适用场景（全行业/全形态通用） | 核心产出 | 验收硬门禁 |
| :---: | :--- | :--- | :--- | :--- |
| **W1** | **参考图拆解 → 项目 Token + 可复用组件流（核心推荐）** | 看到任意喜欢的 UI 截图（跨行业也可），想拆成符合当前项目技术栈的组件与设计令牌 | 视觉解剖表 + `DESIGN.md` + Token 文件 + 可复用基础组件 | 零散落硬编码 + 组件与业务解耦 + 原图细节逐项对齐 |
| **W2** | **无图 0 → 1「去 AI 味」体系化建页流** | 暂无参考图，要从零立规范并搭建全新页面/模块 | `DESIGN.md` + 换皮组件 + 新页面 | 单一设计规范不混尺 + 截图「去模板 5 宗罪」清零 |
| **W3** | **存量页面「不动逻辑」视觉翻新流** | 已有任意页面功能跑通，但界面乱/AI 味重/需向新视觉靠拢 | 5 病灶体检单 + 风格重排版面 | `git diff` 零业务逻辑改动 + 多视口逐条销号 |
| **W4** | **核心交互载体与多端适配精修流** | 任意高频交互区（输入区/数据视图/工具栏/画布/卡片流/弹层）缺态、手感差或跨端炸裂 | 完整状态机 + 工艺细节 + 目标断点适配 | 全态可复现 + 目标视口零溢出 + 触控热区达标 |
| **W5** | **交付前「反自欺」UI 与无障碍质检流** | 提 PR / 给客户演示前的最后一道客观把关 | DOM 实测版 WCAG 2.2 AA 与对齐验收表 | 对比度 ≥4.5:1 + 键盘可走通 + 噪声清零 |

---

## 工作流 1（W1 · 核心推荐）：参考 UI 截图拆解 → 项目级 Token + 可复用组件流

- **适用场景**：**任何行业、任何端态**。你随手截了 1–3 张喜欢的参考图（哪怕参考图是金融终端、设计工具、游戏界面、平面海报或跨行业软件），想把它的“高级感骨架”抽出来，**转译成符合你当前项目技术栈、能跨页面复用的 Token 和 UI 组件**，而不是照抄假页面。
- **核心思路**：先读项目真实技术栈 → 逐项解剖参考图视觉基因 → 映射为语义 Token 与组件拆分表（复用底盘换皮 vs 新建基础组件）→ 先做 Token 和通用组件验收 → 再拼装项目业务页并逐项对齐原图。
- **需替换变量**：`[附上 1-3 张参考 UI 截图，说明你最喜欢哪几处]`、`[当前项目前端目录/技术栈]`、`[接下来要落地应用的业务页面或模块]`。

### 即拷即用提示词（截图拆解全链路版）

```text
我附上了 [1-3 张] 我想要的参考 UI 截图（重点喜欢：[说明你最看重的气质/局部，如留白比例、层级、卡片质感、配色、字体等]）。
我的真实项目位置/技术栈是：[当前项目前端目录/技术栈，如未填请先自动读取项目配置]。
后续要把这套风格应用到：[接下来要落地应用的业务页面或模块]。

【硬规则】
1. 借的是视觉基因（比例、色阶、排版、材质、组件结构），严禁把参考图里的无关行业内容或无用重依赖照搬进项目；
2. 禁止上来就写几百行散落样式的“一次性页面”，必须先沉淀成项目级 Design Tokens + 与业务解耦的可复用 UI 组件；
3. 先只做到 Step 2 给出「视觉拆解 + Token 与组件拆分方案」，等我确认后再写代码。

请严格按以下 4 步推进：

【Step 1：先摸清项目底座 + 逐项解剖参考图】
- 先扫描当前项目真实前端栈（框架、CSS 方案、Tailwind/主题配置、现有组件库、目录约定）；
- 对参考截图做 5 维逐项解剖：
  1) 空间与网格（布局骨架、密度、间距基准 4px/8px、留白节奏）；
  2) 色彩与层次（画布底色、表面层、分隔线、文字层级、唯一主强调色与功能色语义映射）；
  3) 表面与几何（圆角与同心圆角、1px 细边框 vs 分层阴影、材质细节）；
  4) 排版与数据（标题/正文/标签/数字字阶与字重对比、行高、等宽数字策略）；
  5) 标志性组件结构（导航、按钮权重、数据容器、筛选/切换、弹层/反馈特征）。

【Step 2：输出项目级 Token + 可复用组件拆分账本（落入 DESIGN.md）】
输出两份可直接落地的方案并停下等我确认：
1. **Design Tokens 映射**：对应到当前项目样式机制（如 CSS Variables / Tailwind theme / 组件库主题覆盖文件）的具体变量表与目标文件路径；
2. **可复用 UI 组件拆分表**：
   | 组件名 | 实现策略（复用现有组件库换皮 / 新建项目基础组件） | 职责与核心 Props / Variants / States | 建议落盘路径 |
   （严禁和具体业务接口写死耦合，确保项目内其他页面可直接复用）

【Step 3：先落 Token 与基础组件，再拼装目标页面】
我确认后，先写入 Token 文件与上述可复用 UI 组件（含完整交互状态），再只用这套组件与 Token 拼装 [目标业务页面]，禁止写散落的魔法色值与一次性内联补丁。

【Step 4：原图逐项对齐 + DOM 实测验收】
在项目目标视口截屏并结合 DOM 计算值（字号、间距、对比度、圆角、overflow）与参考图逐项核对，列出前 5 处与参考图仍有偏差的细节并逐一修正，直到对齐达标。
```

- **防翻车提示**：
  - 遇到高复杂交互控件（如日期选择器、多选检索下拉、树形表格），优先**保留项目既有组件库的交互与无障碍底盘，只用拆出的 Token 给它换皮**，避免重造烂轮子。
  - 如果只想先抽出一套通用 UI 规范和基础组件库给全项目用，直接在提示词里写“先只做到 Step 3 的组件预览页，暂不拼业务页”。

---

## 工作流 2（W2）：无图 0 → 1「去 AI 味」体系化建页流

- **适用场景**：手头暂时没有参考图，但要从零搭建新页面/新模块（任意产品形态），彻底防住默认 AI 模板味（紫蓝渐变、Inter 裸排版、居中 Hero + 三列均等卡片、滥用 Emoji）。
- **需替换变量**：`[产品形态与目标用户，如桌面工具工作台/数据展示屏/移动端页面/品牌官网]`、`[期望气质或 1 套主设计规范，如 Apple HIG / Ant Design / Material 3 / Fluent 2]`、`[项目技术栈与组件库]`。

### 即拷即用提示词

```text
我要从零构建：[产品形态与目标用户]，技术栈：[项目技术栈与组件库]。
当前暂无现成参考图，请先问我 1 句是否需要补充参考图；若直接推进，请以 [期望气质或 1 套主设计规范] 为唯一主尺，按 4 步执行：

1. 【先立 ≤90 行 DESIGN.md】：锁死单一间距基准（4px 或 8px 不混用）、1 套字阶、最多 5 个核心语义色变量（仅 1 个强调色），并列出显式禁令（禁默认紫蓝渐变、禁 Emoji 替图标、禁默认居中 Hero + 三列卡片、容器嵌套 ≤2 层、禁假指标与 Lorem Ipsum）。
2. 【组件底盘换皮】：复用项目既有组件库或抽取基础原语，先用 DESIGN.md 全量覆写默认 Token，禁止散落魔法色值。
3. 【先文后码】：先用 ≤10 行纯文字写出页面信息层级、第一视觉焦点与区块布局规格，确认后再写完整代码。
4. 【截图去模板循环】：在目标视口（桌面/移动或指定屏幕比例）检查渲染效果，强迫列出「画面中 5 个一看就像默认 AI/组件库模板的地方」，逐一修复直至清空。
```

### X 高赞英文原版参考（按需直接取用）
- **`style.md` 换皮 + 截图去模板循环（`@DeRonin_`）**：
  ```text
  fetch button, input, card, nav and dialog from the libraries. read style.md. replace every default token (font, color, radius, shadow, spacing) with the values in it before placing anything. write the layout spec in words first, build second, screenshot third. then list 5 things in the screenshot a default shadcn page also has, fix each, repeat until the list is empty
  ```
- **官方设计系统融合规范（`@RealMarvelX`）**：
  ```text
  Study these six design systems (Apple HIG, Material Design 3, Fluent 2, IBM Carbon, Atlassian, Ant Design) and extract their best practices for professional UI design. Use Apple HIG as the primary reference for usability and accessibility. Compare the spacing, grid, typography and responsive layout rules from the other systems. Create a consistent design specification for my project. Do not mix conflicting spacing scales. Apply the selected rules across every page and component, then review the finished interface for inconsistencies.
  ```

---

## 工作流 3（W3）：存量页面「不动逻辑」视觉翻新流

- **适用场景**：已有任意页面功能能跑通（工具面板、管理页、展示页、大屏、移动端页面等），但界面杂乱、配色无序、AI 味重，需要**零业务风险**整体提质感（支持顺手附一张参考图作为目标方向）。
- **需替换变量**：`[目标页面路径或当前截图]`、`[可选：附一张目标参考图或期望质感描述]`、`[核心用户与最高频操作]`。

### 即拷即用提示词

```text
请对 [目标页面路径或当前截图] 做「零业务逻辑风险」的视觉翻新（核心用户与高频操作：[核心用户与最高频操作]；目标风格参考：[可选：附目标参考图或质感描述]）。

【红线】严禁修改任何 API 接口、字段绑定、路由参数与业务状态逻辑；`git diff` 中只允许样式、Token、组件表现层与文案降噪改动。

按 4 步执行：
1. 【只诊不改】先看当前界面做视觉体检，列出信息层级、密度、配色和对齐上最严重的 5 个病灶（先给清单，暂不改代码）。
2. 【收口 Token 与减法止血】收敛到项目统一的间距基准、字号阶梯与 ≤5 个语义色变量；删掉装饰性 Emoji、不必要渐变、冗余边框与废话解释副标题，统一线宽图标。
3. 【重排留白与秩序】按亲密性原则重构组内/组间留白，拉清唯一主操作与次操作权重，确保既不拥挤也不空旷。
4. 【多视口销号】改完后在项目主要视口截屏（并复核 DOM 边界），逐条对照第 1 步的 5 个病灶汇报修复前后差异。
```

- **风格救场参考（`@vasuman` 极简克制风英文原版，仅作风格示范，不强制套用于所有行业）**：
  ```text
  This frontend looks terrible. Fix in accordance to the following: Instead of emojis, use icons. Fix the padding so every component is spaced perfectly - not too close to other components but not too dispersed to waste space. The goal of the site is to look sleek, premium, and minimalist, like a spa in Switzerland. Avoid using colors unnecessarily, instead pick from a palette that is cohesive and stick to it. Ensure the site is responsive and elegant on both desktop and mobile.
  ```

---

## 工作流 4（W4）：核心交互载体与多端适配精修流

- **适用场景**：项目里任意核心交互模块（输入录入区、数据表格/列表、筛选工作台、画布/面板、卡片流、弹窗抽屉等）用起来别扭、缺少中间状态、或在不同屏幕尺寸下错位溢出。
- **需替换变量**：`[目标组件或页面路径]`、`[目标适配终端与断点，如 390/768/1440 或 1920x1080 大屏]`、`[从附录 A 勾选的 3-5 个工艺词]`。

### 即拷即用提示词

```text
请对 [目标组件或页面路径] 做交互手感、状态完整性与多端适配精修（严禁改动接口契约与业务数据流）：

1. 【交互状态全闭环】
   - 补齐 `default / hover / focus / disabled / loading(骨架屏) / empty(带引导) / error(带修正指引与重试)` 完整状态；
   - 若包含输入录入：标签置顶、失焦时校验（严禁每敲一个字就标红报错）、错误文案用简洁中文写明具体修正动作，不露内部字段名或报错码。

2. 【精准工艺细节落地】
   - 数据/指标数字列启用等宽数字（`tabular-nums`）防刷新跳动；
   - 图标与文字做光学对齐；内外嵌套容器遵循同心圆角（外圆角 = 内圆角 + 内边距）；
   - 补充按压微反馈与悬停意图（hover intent），动效可中断且尊重 `prefers-reduced-motion`；
   - 本次重点落实工艺词：[从附录 A 勾选的 3-5 个工艺词]。

3. 【目标端态硬契约】
   - 按 [目标适配终端与断点] 完整适配；触控可点热区 ≥ 44px；窄屏下宽容器/宽表自动切换折叠或堆叠卡片；
   - 严禁非预期横向滚动（`scrollWidth <= clientWidth`），且不破坏原有主视口布局。

4. 【逐断点验伤】
   在每个目标视口截屏并结合 DOM 数值检查，列出残留截断、遮挡、折行问题并逐一清零。
```

---

## 工作流 5（W5）：交付前「反自欺」UI 与无障碍质检流

- **适用场景**：提 PR、验收或给客户演示前的最后一道客观门禁，用 DOM 实测和原图比对取代主观口头夸奖。
- **需替换变量**：`[待验收页面 URL 或组件范围]`、`[可选：附原始参考截图用于一致性复核]`。

### 即拷即用提示词

```text
请以独立质检视角，对 [待验收页面 URL 或组件范围] 执行上线前 UI 与无障碍门禁审计（禁止口头宣称“已优化”，须附实测数值或诚实标明未测项）：

1. 【WCAG 2.2 AA 硬指标】
   - 排查并修复对比度 < 4.5:1 的正文文本（大字/关键控件边界 < 3:1）；
   - 验证纯键盘 Tab / Shift+Tab / Enter / Esc 可走通主流程且 Focus Ring 清晰可见；
   - 纯图标按钮补全语义化 `aria-label`；验证 `prefers-reduced-motion` 生效。

2. 【降噪与参考对齐复核】
   - 眯眼测试（Squint test）：确认首屏视觉主焦点唯一、按钮权重不打架；
   - 清理冗余解释文案、假指标占位与多余装饰元素；检查异步区块/图片宽高比防 CLS 抖动；
   - 若提供了原始参考截图（[可选：附参考图]），逐项复核间距、色阶、字阶与结构是否真对齐。

3. 【DOM 实测验收表（必交出口）】
   | 问题 | 所在元素 / 断点 | 改前数值或现象 | 改后数值或修复方案 | 复测状态 |
```

---

## 附录 A：中英双语高级 UI/UX 专业点穴词库

> 源自 `@poteto`（「你只能要求你能命名的东西」）启发下的 `@chris_bgp`（英文 12 维）与 `@JaceSpidoodle`（中文 10 维）高赞词表。按当前项目需要挑 **3–5 个词**写进提示词即可精准提质感。

| 维度 | 中文精准词 | 英文精准词 | 解决什么常见痛点 |
| :--- | :--- | :--- | :--- |
| **布局与空间** | 4px/8px 间距阶梯、负空间/留白、亲密性分组、光学对齐、光学居中、视觉节奏、网格系统、信息密度 | `4pt/8pt spacing scale`, `Whitespace`, `Proximity`, `Optical alignment`, `Visual rhythm`, `Grid systems`, `Content max-width` | 元素贴死或散落、图标看着歪 |
| **字体与排版** | 字阶、行高、字偶间距、行长控制、字重对比、等宽数字、光学尺寸、基线对齐、换行平衡 | `Type scale`, `Leading`, `Tracking`, `Measure`, `Tabular numerals`, `Optical sizing`, `text-wrap: balance`, `Line clamp` | 数字刷新乱跳、标题折行难看、长行难读 |
| **色彩与光影** | 语义色令牌、微倾向中性灰、60-30-10 法则、WCAG AA 对比度、感知均匀色域、深浅模式海拔、饱和度纪律 | `Semantic colour tokens`, `Tinted neutrals`, `60-30-10 rule`, `OKLCH`, `Dark mode elevation`, `Overlays / scrims`, `Saturation discipline` | 死黑死灰脏、杂色打架、字看不清 |
| **表面与质感** | 海拔层级、分层软阴影、内高光、细线边框、同心圆角、平滑圆角、微噪点质感、留白替分割线 | `Elevation scale`, `Layered shadows`, `Inset highlights`, `Hairline borders`, `Concentric radii`, `Squircles`, `Noise / grain` | 硬框套硬框、嵌套圆角不贴合 |
| **组件与状态** | 组件变体、悬停/聚焦/激活/禁用态、空状态、骨架屏、溢出态、按钮层级、44px 触摸热区、失焦校验 | `Interaction states`, `Empty states`, `Skeleton screens`, `Overflow states`, `Button hierarchy`, `44pt touch targets`, `Inline validation` | 只有理想正常态，慢网/空数据/长文案直接崩 |
| **手感与动效** | 触摸容差、滞回机制、悬停意图、惯性滚动、滚动吸附、橡皮筋效应、弹簧动画、可中断动画、乐观更新 | `Hover intent`, `Spring physics`, `Interruptible animation`, `Stagger`, `Shared element transitions`, `Press feedback`, `Optimistic UI` | 滑过弹窗乱闪、动效僵硬、操作干等 |
| **体验连续性** | 滚动锚定、滚动位置恢复、焦点管理、渐进式披露、信息气味、图底关系、菲茨定律、撤销优先 | `Scroll anchoring`, `Focus management`, `Progressive disclosure`, `Information scent`, `Fitts's law`, `Undo over confirm`, `Squint test`, `CLS` | 加载回顶、关弹窗丢焦点、满屏弹确认框 |

---

## 附录 B：X 一手信源与找参考图/设计系统资源库

- **实操提示词与词库原帖（已实核）**：
  - `@DeRonin_`（借参考图 `style.md` 换皮 + 截图去模板循环）：https://x.com/DeRonin_/status/2127126970995470772
  - `@AIExplorerTim`（中文 4 大场景烂提示词 vs 好提示词）：https://x.com/AIExplorerTim/status/2121031543229677574
  - `@RealMarvelX`（六大官方设计系统融合规范）：https://x.com/RealMarvelX/status/2135717058427900143
  - `@vasuman`（极简去 AI 味参考示例）：https://x.com/vasuman/status/1965570458280931537
  - `@chris_bgp`（英文 12 维 UI 设计词库）：https://x.com/chris_bgp/status/2129467125962027048
  - `@JaceSpidoodle`（中文 10 维 UI/UX 工艺词库）：https://x.com/JaceSpidoodle/status/2129396769113112592
- **找参考图 / 导出 `DESIGN.md` / 开源设计资源**：
  - Google 官方 11 项设计资源（`gemini-frontend-design` / `DESIGN.md` / `extract-design-md` / `enhance-prompt`，`@lwssfxhj`）：https://x.com/lwssfxhj/status/2131432489029915013
  - Tone UI（AI-Native 渐进式披露防靛紫系统，`@realchendahuang`）：https://x.com/realchendahuang/status/2132669884391927874（https://tonenote.chendahuang.com）
  - 10 个高星开源 UI Skills（Hallmark / UI/UX Pro Max / Taste Skill / Jakub's Skills / Google Stitch Skills，`@GaoShanZkk`）：https://x.com/GaoShanZkk/status/2128040860269076676
  - 找高质量参考图与 `DESIGN.md` 站（Refero Styles `styles.refero.design` / Fonts In Use / Are.na / SiteInspire / Scrolltide，`@GaoShanZkk`）：https://x.com/GaoShanZkk/status/2127793230221807797
