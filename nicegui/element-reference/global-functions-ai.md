---
type: reference
title: "元素参考：全局函数"
description: "ui.notify、ui.navigate、ui.run_javascript、ui.refreshable 等。"
owner: "lotusroot"
tags: [element, global-functions]
timestamp: 2026-12-22T00:00:00Z
---

# 元素参考：全局函数

| 函数 | 描述 |
|------|------|
| `ui.notify(msg)` | Toast 通知 |
| `ui.navigate.to(url)` | 导航到 URL |
| `ui.navigate.back/forward/reload()` | 浏览器历史导航 |
| `ui.run_javascript(code)` | 执行 JS（await 获取结果） |
| `ui.download(src)` | 触发文件下载 |
| `ui.clipboard.write(text)` | 写入剪贴板 |
| `ui.clipboard.read()` | 读取剪贴板（await） |
| `ui.update(element)` | 强制推送元素更新 |
| `ui.refreshable` | 重建 UI 区段的装饰器 |
| `ui.refreshable_method` | 同上，用于类方法 |
| `ui.state(value)` | `@ui.refreshable` 内的局部状态 |
| `ui.page_title(title)` | 设置浏览器标签标题 |
| `ui.add_css(code)` | 全局样式 |
| `ui.add_head_html(html)` | 注入 `<head>` |
| `ui.add_body_html(html)` | 注入 `<body>` |
| `ui.on(event, handler)` | 全局应用事件监听器 |
| `ui.on_exception(handler)` | 每页异常处理器（`app.on_exception` 是全局的） |
| `ui.status_code(code)` | 设置 HTTP 响应状态 |
| `ui.context.client` / `ui.context.slot` | 从工具代码访问当前客户端 / 槽 |
| `ui.run_with(fastapi_app, ...)` | 将 NiceGUI 挂载到现有 FastAPI 应用内 |

### 相关
- [生命周期](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/lifecycle-ai.md)
- [JavaScript 互操作](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/javascript-interop-ai.md)