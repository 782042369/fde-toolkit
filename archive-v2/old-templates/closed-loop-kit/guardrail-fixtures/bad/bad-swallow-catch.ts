// FIXTURE(BAD): 预期必须被 fde-ts-no-empty-catch 拦截
// 模拟 AI 用空 catch 静默吞掉上游解析失败
export function parseInvoiceAmount(raw: string): number {
  try {
    const parsed = JSON.parse(raw);
    return Number(parsed.amount);
  } catch (err) {}
  return 0;
}
