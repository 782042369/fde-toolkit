# FIXTURE(BAD): 预期必须被 fde-py-requests-requires-timeout 拦截
# 模拟调用客户老系统 HTTP 接口时遗漏 timeout 参数
import requests


def fetch_legacy_ticket(base_url: str, ticket_id: str) -> dict:
    resp = requests.get(f"{base_url}/api/tickets/{ticket_id}")
    resp.raise_for_status()
    return resp.json()
