---
type: concept
title: "槽栈——为什么上下文管理器会自动放置元素"
description: "with element: 将元素的默认槽压入栈；块内创建的元素自动成为其子元素。"
owner: "lotusroot"
tags: [mental-model, layout, context-manager]
timestamp: 2026-12-22T00:00:00Z
---

# 槽栈——为什么上下文管理器会自动放置元素

当你写 `with ui.row(): ui.label('x')` 时，label 自动成为 row 的子元素。这通过任务局部的槽栈工作：

- `with element:` 将元素的默认槽压入栈
- `with` 块内创建的任何元素都注册为该槽的子元素
- `__exit__` 将槽弹出栈

后果：**元素创建顺序很重要**，且创建后不能将元素放到不同的父元素中。如需移动元素，请在 `@ui.refreshable` 内删除并重建。

```python
row = ui.row()
# 此时不进入其上下文就无法添加到 row：
with row:
    ui.label('这样可行')
# ui.label('这会到页面根，而不是 row 内')
```

### 相关
- [布局元素](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/layout-elements-ai.md)
- [可刷新 UI](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/refreshable-ai.md)

