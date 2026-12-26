# FIXTURE(GOOD): 必须零违规通过所有 Python 规则
# 通过环境变量配置端点与凭据，显式传入连接/读取超时，并记录结构化错误
import logging
import os
import requests

logger = logging.getLogger(__name__)


def fetch_legacy_ticket_safe(ticket_id: str) -> dict:
    base_url = os.environ["CLIENT_API_BASE_URL"]
    token = os.environ["CLIENT_API_TOKEN"]
    try:
        resp = requests.get(
            f"{base_url}/api/tickets/{ticket_id}",
            headers={"Authorization": f"Bearer {token}"},
            timeout=(3.0, 15.0),
        )
        resp.raise_for_status()
        return resp.json()
    except requests.RequestException as exc:
        logger.exception("ACL ticket fetch failed", extra={"ticket_id": ticket_id})
        raise RuntimeError("ACL_UPSTREAM_ERROR") from exc
