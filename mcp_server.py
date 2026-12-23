import subprocess
import time
import sys
from pathlib import Path
from fastmcp import FastMCP
from fastmcp.server import create_proxy

# 你的 OKF bundle 目录（相对于仓库根目录）
BUNDLE_DIR = Path(__file__).parent / "nicegui"

# 启动 okf serve-mcp 子进程
okf_process = subprocess.Popen(
    [
        "okf", "serve-mcp", str(BUNDLE_DIR),
        "--host", "127.0.0.1",
        "--port", "8000",
    ],
    stdout=subprocess.PIPE,
    stderr=subprocess.PIPE,
)

# 等待 okf 服务就绪（最多等 10 秒）
for _ in range(20):
    time.sleep(0.5)
    try:
        import urllib.request
        urllib.request.urlopen("http://127.0.0.1:8000/mcp", timeout=1)
        break
    except Exception:
        continue

# 创建 FastMCP 实例，挂载 okf 的 MCP 端点
mcp = FastMCP("okf-retrieve")
mcp.mount(create_proxy("http://127.0.0.1:8000/mcp"), namespace="okf")