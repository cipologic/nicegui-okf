---
type: reference
title: "通知与反馈"
description: "ui.notify 与持久通知对象。"
owner: "lotusroot"
tags: [notification, feedback]
timestamp: 2026-12-22T00:00:00Z
---

# 通知与反馈

```python
ui.notify('Saved!', type='positive')
ui.notify('Error!', type='negative', position='top')
ui.notify('Warning', type='warning', close_button='Dismiss')
ui.notify('Loading…', type='ongoing')
ui.notify('Saved!', group='save')   # `group` 通过 **kwargs 转发给 Quasar 的 Notify；相同组合并并带计数器

# 持久通知对象
n = ui.notification('Processing…', spinner=True)
# 之后：
n.message = 'Done!'
n.spinner = False
n.type = 'positive'
n.dismiss()
```

### 相关
- [元素参考：覆盖与反馈](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/overlay-feedback-ai.md)