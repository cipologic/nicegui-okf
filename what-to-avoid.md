---
type: rule
title: "要避免的事项（汇总）"
description: "NiceGUI 开发中应避免的做法清单。"
owner: "nicegui-docs"
tags: [anti-patterns, best-practices, summary]
timestamp: 2026-12-22T00:00:00Z
---

# 要避免的事项（汇总）

- **共享模块作用域中的全局可变状态**（改用 `app.storage`）
- **异步处理器或 WebSocket 路径中的阻塞 I/O**
- **`asyncio.create_task()` / `asyncio.ensure_future()`**——改用 `background_tasks.create()`（保留引用防止 GC 取消，并将异常路由到 NiceGUI 的处理器）
- **宽泛的 `except:`** 而不重新抛出或提供适当上下文
- **调试用 `print()`**——使用 Python `logging` 模块
- **存在 NiceGUI Python API 时使用原始 CSS/JS**
- **用 `ui.add_head_html` / `ui.add_body_html`** 处理 `.classes()`、`.style()` 或 `ui.query()` 能处理的事情
- **用 `ui.run_javascript()`** 做样式或可见性（改用 Python API）
- **`NICEGUI_PORT` / `NICEGUI_HOST` 环境变量**——仅内部使用且被忽略；传 `ui.run(host=..., port=...)`
- **编辑现有文件足够时创建新文件**
- **过度工程**：三行相似代码胜过过早抽象

### 相关
- [反模式详解](anti-patterns.md)
- [黄金法则](golden-rule.md)
- [编码标准](coding-standards.md)
