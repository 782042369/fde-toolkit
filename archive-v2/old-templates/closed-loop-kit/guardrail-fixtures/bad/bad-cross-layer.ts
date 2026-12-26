// FIXTURE(BAD): 预期必须被 fde-ts-no-cross-layer-db-in-green 拦截
// 模拟绿色探索区绕过黄色 ACL 直连底层 PostgreSQL 驱动
import { Pool } from "pg";

export async function fetchRawOrdersDirectly(clientId: string) {
  const pool = new Pool();
  const res = await pool.query("SELECT * FROM orders WHERE client_id = $1", [clientId]);
  return res.rows;
}
