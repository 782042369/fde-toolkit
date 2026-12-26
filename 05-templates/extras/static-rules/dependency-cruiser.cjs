/**
 * 按需参考素材：使用前必须把目录正则改为项目真实路径，或优先转为项目原生 ESLint 规则，切勿未改路径盲目挂载。
 *
 * FDE 红 / 黄 / 绿三区 + ACL 架构边界 dependency-cruiser 配置模板
 *
 * 目录约定（按客户项目实际情况微调正则即可）：
 * - 红色核心区 (src/core/)      ：RBAC 权限、幂等写状态机、数据脱敏、熔断器、核心领域类型
 * - 黄色防腐层 (src/acl/)       ：对接客户老系统/脏数据源/外部 HTTP & DB，出口强 Schema 校验
 * - 绿色探索区 (src/workflows/, src/prompts/, src/ui/)：Agent 编排、Prompt 模板、UI 展示（可抛弃快迭代）
 * - 公共纯工具 (src/shared/)    ：无业务副作用的纯类型与工具函数
 *
 * 使用方式：
 *   1. 复制到客户项目根目录并重命名为 `.dependency-cruiser.cjs`
 *   2. 安装：`pnpm add -D dependency-cruiser`
 *   3. 运行：`npx depcruise --config .dependency-cruiser.cjs src`
 */

/** @type {import('dependency-cruiser').IConfiguration} */
module.exports = {
  forbidden: [
    // =========================================================================
    // 1. 红色核心区保护：红区必须保持高确定性与独立性，绝不反向依赖绿区或黄区实现
    // =========================================================================
    {
      name: "fde-red-core-no-depend-on-green-or-ui",
      severity: "error",
      comment:
        "[红区保护] src/core/（确定性核心逻辑）禁止反向导入 src/workflows/、src/prompts/ 或 src/ui/。" +
        "正确替代写法：通过依赖倒置在 src/core/contracts/ 定义接口，由外层注入实现。",
      from: {
        path: "^(backend/)?src/core/",
      },
      to: {
        path: "^((backend/)?src/(workflows|prompts|ui|features)/|frontend/)",
      },
    },
    {
      name: "fde-red-core-no-depend-on-yellow-acl",
      severity: "error",
      comment:
        "[红区保护] src/core/ 禁止直接依赖 src/acl/ 中的客户老系统适配器，防止脏数据结构反噬核心领域。" +
        "正确替代写法：在 src/core/ 定义干净领域类型与端口接口，让 src/acl/ 依赖 src/core/ 实现适配器。",
      from: {
        path: "^(backend/)?src/core/",
      },
      to: {
        path: "^(backend/)?src/acl/",
      },
    },

    // =========================================================================
    // 2. 绿色探索区隔离：绿区严禁绕过黄色 ACL 直连客户底层 DB/SDK 或穿透红区内部文件
    // =========================================================================
    {
      name: "fde-green-must-use-yellow-acl-for-external-io",
      severity: "error",
      comment:
        "[ACL 防腐边界] 绿色探索区（workflows/prompts/ui）禁止直接导入底层 DB/ORM/原始 HTTP 客户端或 legacy 模块。" +
        "正确替代写法：所有外部系统读写必须经由 src/acl/ 暴露的强类型 Adapter，确保脏数据在边界被清洗校验。",
      from: {
        path: "^((backend/)?src/(workflows|prompts|ui|features)/|frontend/src/)",
      },
      to: {
        path: "(^(backend/)?src/legacy/|node_modules/(@prisma/client|prisma|pg|mysql2|ioredis|mongodb|typeorm|knex)/)",
      },
    },
    {
      name: "fde-green-only-imports-core-public-index",
      severity: "error",
      comment:
        "[红区封装] 绿色探索区禁止深层导入 src/core/internal/ 内部实现文件，只允许导入 src/core/ 的显式公共入口或 contracts。" +
        "正确替代写法：改为从 `src/core/index` 或 `src/core/contracts/*` 导入受控契约。",
      from: {
        path: "^((backend/)?src/(workflows|prompts|ui|features)/|frontend/src/)",
      },
      to: {
        path: "^(backend/)?src/core/internal/",
      },
    },
    {
      name: "fde-ui-no-direct-acl-bypass",
      severity: "error",
      comment:
        "[分层纪律] 前端/展示层 src/ui/ 禁止直接导入 src/acl/ 适配器。" +
        "正确替代写法：经由 src/workflows/ 或应用服务入口调用，保持 UI 与客户老系统解耦。",
      from: {
        path: "^((backend/)?src/ui/|frontend/src/)",
      },
      to: {
        path: "^(backend/)?src/acl/",
      },
    },

    // =========================================================================
    // 3. 黄色防腐层纪律：黄区只可依赖红区契约与公共纯工具，不得反向依赖绿区
    // =========================================================================
    {
      name: "fde-yellow-acl-no-depend-on-green",
      severity: "error",
      comment:
        "[黄区边界] 黄色防腐层 src/acl/ 禁止反向导入 src/workflows/、src/prompts/ 或 src/ui/。" +
        "正确替代写法：把共享 Schema 与领域类型下沉至 src/core/contracts/ 或 src/shared/。",
      from: {
        path: "^(backend/)?src/acl/",
      },
      to: {
        path: "^((backend/)?src/(workflows|prompts|ui|features)/|frontend/)",
      },
    },

    // =========================================================================
    // 4. 通用代码库健康护栏：禁止循环依赖、孤儿死代码、生产代码引用开发依赖
    // =========================================================================
    {
      name: "fde-no-circular-dependencies",
      severity: "error",
      comment:
        "[架构健康] 禁止模块间循环依赖（AI 极易在互相修补时制造隐式环路）。" +
        "正确替代写法：提取公共类型到 src/core/contracts/ 或 src/shared/ 打破环路。",
      from: {},
      to: {
        circular: true,
      },
    },
    {
      name: "fde-no-orphans",
      severity: "warn",
      comment:
        "[除草防 Slop] 检测到未被任何入口引用的孤儿模块（可能是废弃原型残留）。" +
        "正确替代写法：若不再使用请遵循 Subtract Before You Add 直接删除，避免误导后续 Agent 模仿旧范式。",
      from: {
        orphan: true,
        pathNot: [
          "(^|/)\\.[^/]+\\.(js|cjs|mjs|ts|json)$",
          "\\.d\\.ts$",
          "(^|/)tsconfig\\.json$",
          "(^|/)index\\.(ts|tsx|js|mjs|cjs)$",
          "(^|/)main\\.(ts|tsx|js|mjs|cjs)$",
          "\\.(test|spec)\\.(ts|tsx|js)$",
        ],
      },
      to: {},
    },
    {
      name: "fde-no-prod-import-dev-deps",
      severity: "error",
      comment:
        "[部署安全] 生产源码 src/ 禁止导入 devDependencies 中的包（测试工具/Mock 库不得进入客户生产包）。" +
        "正确替代写法：仅在 tests/ 或 *.test.ts 中使用开发依赖，或将确需运行的包移至 dependencies。",
      from: {
        path: "^((backend/|frontend/)?src/)",
        pathNot: "\\.(test|spec)\\.(ts|tsx|js)$",
      },
      to: {
        dependencyTypes: ["npm-dev"],
      },
    },
  ],

  options: {
    doNotFollow: {
      path: ["node_modules", "dist", "build", "coverage"],
    },
    tsPreCompilationDeps: true,
    tsConfig: {
      fileName: "tsconfig.json",
    },
    enhancedResolveOptions: {
      exportsFields: ["exports"],
      conditionNames: ["import", "require", "node", "default", "types"],
      mainFields: ["module", "main", "types", "typings"],
    },
    reporterOptions: {
      text: {
        highlightFocused: true,
      },
    },
  },
};
