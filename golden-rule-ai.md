---
type: rule
title: "黄金法则——Python 优先"
description: "除非 NiceGUI 的 Python API 不足，否则绝不使用原始 CSS、Quasar props 或 JavaScript。"
owner: "lotusroot"
tags: [rule, python-first]
timestamp: 2026-12-22T00:00:00Z
---

# 黄金法则——Python 优先

**除非 NiceGUI 的 Python API 不足，否则绝不使用原始 CSS、Quasar props 或 JavaScript。**

| 场景 | 错误 | 正确 |
|------|------|------|
| 更改背景色 | `ui.add_head_html('<style>body{background:blue}</style>')` | `ui.query('body').classes('bg-blue')` |
| 隐藏元素 | `element.run_method('hide')` | `element.visible = False` |
| 按钮样式 | `ui.button(...).style('background-color: green')` | `ui.button(..., color='green')` |
| 居中内容 | 原始 flexbox CSS | `with ui.row().classes('justify-center'):` |
| 响应输入 | JS 事件监听器 | `ui.input(on_change=handler)` |
| 重复动作 | `asyncio.create_task(loop())` | `ui.timer(interval, callback)` |
| 导航 | `ui.run_javascript('window.location = ...')` | `ui.navigate.to(url)` |
| 显示消息 | 自定义 HTML 覆盖层 | `ui.notify('message')` |
| 复制到剪贴板 | `ui.run_javascript("navigator.clipboard.writeText(...)")` | `await ui.clipboard.write(text)` |
| 样式化下载链接 | `ui.html('<a href=... style=...>')` | `ui.button('Download').props('href=/download tag=a')` |
| 阻塞 I/O 调用 | 异步处理器中的 `requests.get(url)` | `await run.io_bound(requests.get, url)` |
| 重 CPU 工作 | `asyncio.get_event_loop().run_in_executor(None, fn)` | `await run.cpu_bound(fn)` |

### 相关
- [为什么 Python 优先](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/python-first-ai.md)
- [反模式](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/anti-patterns-ai.md)
- [spakit 框架知识包](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/index-ai.md)