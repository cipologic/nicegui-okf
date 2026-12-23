---
type: concept
title: "NiceGUI 中的异步：事件循环是共享的"
description: "单一 asyncio 事件循环；阻塞会冻结整个应用。使用 run.io_bound / run.cpu_bound。"
owner: "lotusroot"
tags: [mental-model, async, event-loop]
timestamp: 2026-12-22T00:00:00Z
---

# NiceGUI 中的异步：事件循环是共享的

NiceGUI 在单一 asyncio 事件循环中运行。每个页面、每个用户、每个定时器共享它。阻塞循环（用 `time.sleep()`、`requests.get()`、重 CPU 工作）会为所有用户冻结**整个应用**。规则：

- 所有 I/O 必须异步（`httpx2`、`aiofiles`、`asyncio.sleep()`）——或用 `await run.io_bound(fn, *args)` 包装阻塞调用，它在线程中运行
- 重 CPU 工作必须离开事件循环：`await run.cpu_bound(fn, *args)` 在独立进程中运行（参数和返回值必须可 pickle）
- `run.io_bound` / `run.cpu_bound` 来自 `from nicegui import run`——优先于 `asyncio.to_thread()` 或手写 `run_in_executor`，因为 NiceGUI 管理池及其关闭
- `background_tasks.create()` 用于即发即忘的协程——包装 `create_task` 但保留引用（防止 GC 取消），并将异常路由到 NiceGUI 异常处理器。避免裸 `asyncio.create_task()` 或 `asyncio.ensure_future()`
- 传入 `context=`（容器元素或 `ui.context.client`，自 3.18 起）以在该上下文中运行任务：它创建的元素落入容器，异常也会到达页面的 `ui.on_exception` 处理器，而不仅是全局 `app.on_exception`
- 定时器（`ui.timer()`）是安全的：它们调度回调而不阻塞

### 相关
- [阻塞代码](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/blocking-code-ai.md)
- [后台任务](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/background-tasks-ai.md)
