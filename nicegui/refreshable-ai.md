---
type: reference
title: "可刷新 UI"
description: "@ui.refreshable 按需重建 UI 区块；ui.state 用于局部状态。"
owner: "lotusroot"
tags: [refreshable, state]
timestamp: 2026-12-22T00:00:00Z
---

# 可刷新 UI

使用 `@ui.refreshable` 按需重建 UI 的一部分：

```python
items = ['Apple', 'Banana']

@ui.refreshable
def item_list():
    for item in items:
        ui.label(item)

item_list()  # 初始渲染

def add_item():
    items.append('Cherry')
    item_list.refresh()  # 清空并重建

ui.button('Add', on_click=add_item)
```

在 refreshable 内使用 `ui.state()` 管理局部状态（React 风格）：

```python
@ui.refreshable
def counter():
    count, set_count = ui.state(0)
    ui.label(f'Count: {count}')
    ui.button('+1', on_click=lambda: set_count(count + 1))
```

对类方法使用 `@ui.refreshable_method`：

```python
class MyView:
    def __init__(self):
        self.data = []

    @ui.refreshable_method
    def render(self):
        for item in self.data:
            ui.label(item)
```

### 相关
- [没有虚拟 DOM](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/no-virtual-dom-ai.md)