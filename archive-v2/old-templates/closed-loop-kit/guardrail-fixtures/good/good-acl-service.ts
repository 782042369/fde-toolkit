// FIXTURE(GOOD): 必须零违规通过所有 TS 规则
// 绿色探索区仅通过黄色 ACL 强类型契约访问外部数据，并正确记录与传播错误
import { fetchNormalizedOrders } from "../acl/orders-adapter";

interface Logger {
  error: (payload: Record<string, unknown>) => void;
}

export async function runOrderTriageWorkflow(clientId: string, logger: Logger) {
  try {
    const orders = await fetchNormalizedOrders(clientId);
    return { ok: true as const, count: orders.length };
  } catch (err) {
    logger.error({ err, clientId, stage: "order-triage" });
    return { ok: false as const, error: "ACL_FETCH_FAILED" };
  }
}
