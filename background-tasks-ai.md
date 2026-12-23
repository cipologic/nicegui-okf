---
type: reference
title: "后台任务（异步）"
description: "使用 background_tasks.create() 而非 asyncio.create_task()。"
owner: "lotusroot"
tags: [async, background-tasks]
timestamp: 2026-12-22T00:00:00Z
---

# 后台任务（异步）

```python
from nicegui import background_tasks

# 绝不使用 asyncio.create_task()——GC 可能取消它
# 始终使用 background_tasks.create()
background_tasks.create(my_coroutine(), name='my-task')

# 在页面上下文中运行任务（自 3.18 起）：它创建的元素落入 `container`，
# 异常到达页面的 ui.on_exception 处理器（不仅是全局 app.on_exception）
background_tasks.create(my_coroutine(), context=container)   # 或 context=ui.context.client

# 在 @ui.page 处理器内，页面构建后运行某些东西
async def long_work():
    await asyncio.sleep(5)
    label.set_text('Done')

@ui.page('/')
async def index():
    label = ui.label('Working…')
    background_tasks.create(long_work())
```

### 相关
- [异步事件循环](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/async-event-loop-ai.md)
- [阻塞代码](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/blocking-code-ai.md)