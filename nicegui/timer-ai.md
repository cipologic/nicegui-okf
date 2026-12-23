---
type: reference
title: "定时器"
description: "ui.timer 重复或一次性回调，支持激活控制与异步回调。"
owner: "lotusroot"
tags: [timer, async]
timestamp: 2026-12-22T00:00:00Z
---

# 定时器

```python
# 重复定时器
ui.timer(1.0, lambda: label.set_text(str(datetime.now())))

# 延迟后运行一次
ui.timer(5.0, callback, once=True)

# 带激活控制的定时器
t = ui.timer(0.1, callback, active=False)
t.activate()
t.deactivate()
t.cancel()

# 异步回调
async def update():
    data = await fetch_data()
    label.set_text(data)

ui.timer(5.0, update)
```

### 相关
- [异步事件循环](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/async-event-loop-ai.md)