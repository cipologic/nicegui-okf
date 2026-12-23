---
type: rule
title: "要避免的事项（汇总）"
description: "NiceGUI 开发中应避免的做法清单。"
owner: "lotusroot"
tags: [anti-patterns, best-practices, summary]
timestamp: 2026-12-22T00:00:00Z
---

# 要避免的事项（汇总）

本文件是**错误做法的唯一汇总清单**。正向规则见[编码标准](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/coding-standards-ai.md)，代码级"错误/正确"完整示例见[反模式详解](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/anti-patterns-ai.md)。

- **共享模块作用域中的全局可变状态** → 改用 `app.storage`（见[存储](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/storage-ai.md)）
- **异步处理器或 WebSocket 路径中的阻塞 I/O** → 用异步客户端或 `await run.io_bound(...)`（见[阻塞代码](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/blocking-code-ai.md)）
- **`asyncio.create_task()` / `asyncio.ensure_future()`** → 改用 `background_tasks.create()`（保留引用防止 GC 取消，并将异常路由到 NiceGUI 处理器；见[后台任务](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/background-tasks-ai.md)）
- **宽泛的 `except:`** 而不重新抛出或提供适当上下文 → 用 `contextlib.suppress()` 或具体异常
- **调试用 `print()`** → 使用 Python `logging` 模块
- **存在 NiceGUI Python API 时使用原始 CSS/JS** → 用 `.classes()` / `.style()` / `ui.query()` / `ui.run_javascript()` 之外的 Python API（见[黄金法则](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/golden-rule-ai.md)）
- **用 `ui.add_head_html` / `ui.add_body_html`** 处理 `.classes()`、`.style()` 或 `ui.query()` 能处理的事情 → 改用它们（见[样式 API](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/styling-ai.md)）
- **用 `ui.run_javascript()`** 做样式或可见性 → 改用 Python API（见[为什么 Python 优先](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/python-first-ai.md)）
- **`NICEGUI_PORT` / `NICEGUI_HOST` 环境变量** → 仅内部使用且被忽略；传 `ui.run(host=..., port=...)`（见[全局应用与生命周期](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/lifecycle-ai.md)）
- **编辑现有文件足够时创建新文件** → 优先编辑（见[项目结构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/project-structure-ai.md)）
- **过度工程** → 三行相似代码胜过过早抽象（见[AI 助手核心原则](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/core-principles-ai.md)）

### 相关
- [反模式详解](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/anti-patterns-ai.md)
- [黄金法则](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/golden-rule-ai.md)
- [编码标准](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/coding-standards-ai.md)