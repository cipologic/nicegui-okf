---
type: guideline
title: "编码标准"
description: "遵循 NiceGUI 项目约定的 Python 风格、异步规则与链式调用格式。"
owner: "lotusroot"
tags: [coding-standards, conventions, python-style]
timestamp: 2026-12-22T00:00:00Z
---

# 编码标准

本文件只讲**怎么写才对**（正向规则）。错误做法清单见[要避免的事项](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/what-to-avoid-ai.md)，代码级错误/正确对照见[反模式详解](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/anti-patterns-ai.md)。

### Python 风格

- **单引号**用于字符串：`'hello'` 而非 `"hello"`（在 Python 代码中）
- **优先使用 f-string**，而非 `.format()` 或 `%`
- **`# NOTE:`** 仅用于引起特别注意（例如需要镜像到其他地方的变更）；其他情况用普通注释
- **不使用可变默认值**：用 `None` 而非 `[]` 或 `{}`
- **`contextlib.suppress()`** 而非 `try: ... except: pass`
- **`background_tasks.create()`** 而非 `asyncio.create_task()`
- 捕获可选依赖错误时用 **`ImportError`**（而非 `ModuleNotFoundError`）

### 异步写法

```python
# 不要在异步上下文中阻塞事件循环——改用下方替代
# time.sleep(5)              → await asyncio.sleep(5)
# requests.get(url)          → 用 httpx2，或 await run.io_bound(requests.get, url)

# 即发即忘的协程始终使用 background_tasks
from nicegui import background_tasks
background_tasks.create(my_coroutine(), name='descriptive-name')

# 传入 context= 以便页面的 ui.on_exception 处理器也能看到后台异常（自 3.18 起）
background_tasks.create(do_work(), context=ui.context.client)
```

> 阻塞调用的完整替代方案（`run.io_bound` / `run.cpu_bound`）见[阻塞代码](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/blocking-code-ai.md)；后台任务细节见[后台任务](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/background-tasks-ai.md)。

### 链式接口格式

链式调用方法时，使用反斜杠续行：

```python
ui.button('Click me') \
    .classes('bg-green text-white') \
    .props('rounded') \
    .on('click', handler)
```

### 相关
- [要避免的事项](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/what-to-avoid-ai.md)
- [AI 助手核心原则](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/core-principles-ai.md)
- [项目结构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/project-structure-ai.md)