---
type: reference
title: "阻塞代码（run.io_bound / run.cpu_bound）"
description: "包装阻塞 I/O 与重 CPU 工作，避免冻结事件循环。"
owner: "lotusroot"
tags: [async, blocking, io-bound, cpu-bound]
timestamp: 2026-12-22T00:00:00Z
---

# 阻塞代码（run.io_bound / run.cpu_bound）

任何阻塞都会冻结整个应用（见心智模型 #7）。NiceGUI 提供两个包装器，无需自己管理执行器：

```python
from nicegui import run

# 阻塞 I/O（requests、文件访问、无异步支持的 DB 驱动）→ 线程池
response = await run.io_bound(requests.get, url, timeout=3)

# 重 CPU 工作 → 进程池（参数和返回值必须可 pickle，
# 所以传模块级函数，而非 lambda 或闭包）
result = await run.cpu_bound(compute, data)

# 可选：为 cpu_bound 池选择多进程启动方法（自 3.15 起）。
# 在 ui.run() 之前设置；默认是 'spawn'（自 4.0 起），None 保持平台默认。
run.process_pool_start_method = 'fork'
```

两者都必须从异步上下文 await，并在调用被取消或应用已关闭时抛出 `asyncio.CancelledError`（自 4.0 起；之前返回 `None`）。它们在 `app.on_shutdown` 处理器中仍可工作。

使用 "spawn" 时，每个 worker 重新导入主模块并随之导入 NiceGUI（每 worker 约 80 MB）。为避免这一点，按进程名保护 NiceGUI 部分（自 4.2 起）；`if __name__ == '__main__':` 不够，因为它在 `reload=True` 时也会跳过服务器进程：

```python
import multiprocessing

def compute(n: int) -> int:  # 在保护外，以便 worker 能 unpickle 它
    return sum(i * i for i in range(n))

if not multiprocessing.current_process().name.startswith('NiceGUIWorker'):
    from nicegui import run, ui
    ...
    ui.run()
```

### 相关
- [异步事件循环](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/async-event-loop-ai.md)
- [后台任务](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/background-tasks-ai.md)
