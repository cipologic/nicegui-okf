---
type: reference
title: "事件"
description: "构造器回调、.on() 通用事件、节流与客户端事件。"
owner: "lotusroot"
tags: [events, handlers]
timestamp: 2026-12-22T00:00:00Z
---

# 事件

```python
# 构造器回调（最常用）
ui.button('Click', on_click=handler)
ui.input('Name', on_change=handler, on_focus=handler, on_blur=handler)
ui.upload(on_upload=handler, on_rejected=handler)
ui.keyboard(on_key=handler)

# .on() 用于任何 DOM/Vue 事件
ui.label('Hover me').on('mouseover', handler)
ui.image(...).on('click', handler, ['offsetX', 'offsetY'])  # 传递特定参数

# 节流高频事件
ui.input().on('keydown', handler, throttle=0.1)

# 仅客户端（无服务器往返）
ui.button().on('click', js_handler='() => alert("hello")')

# await 一次性事件
btn = ui.button('Click me')
await btn.clicked()
```

事件参数对象有 `.sender`（元素）和 `.client` 属性。输入/值事件有 `.value` 和 `.previous_value`。

### 相关
- [输入元素](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/input-elements-ai.md)
- [通知与反馈](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/notifications-ai.md)