# FIXTURE(BAD): 预期必须被 fde-py-no-hardcoded-secrets-or-prod-endpoints 拦截
# 模拟硬编码疑似生产端点与高危 API Key（仅测试用假串）
LEGACY_ERP_ENDPOINT = "https://erp-live.example-client.internal/v2/sync"
FAKE_API_KEY = "sk-fixture0123456789abcdefghij"


def build_headers() -> dict:
    return {"Authorization": f"Bearer {FAKE_API_KEY}", "X-Target": LEGACY_ERP_ENDPOINT}
