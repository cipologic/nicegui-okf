---
type: reference
title: "布局元素（上下文管理器）"
description: "row、column、card、grid 等布局元素与页面结构元素。"
owner: "lotusroot"
tags: [layout, context-manager]
timestamp: 2026-12-22T00:00:00Z
---

# 布局元素（上下文管理器）

所有布局元素都用作上下文管理器。子元素自动放入其中。

```python
with ui.row():               # 水平 flex 行（默认换行）
    ui.button('A')
    ui.button('B')

with ui.column():            # 垂直 flex 列
    ui.label('Top')
    ui.label('Bottom')

with ui.card():              # 带阴影的 Quasar QCard
    with ui.card_section():
        ui.label('Title')

with ui.grid(columns=3):    # CSS grid
    for i in range(9):
        ui.label(str(i))

with ui.row().classes('w-full justify-between items-center'):
    ui.label('Left')
    ui.label('Right')

with ui.expansion('Details', icon='info'):
    ui.label('Hidden content')

with ui.scroll_area().classes('h-64'):
    for i in range(50):
        ui.label(f'Row {i}')

with ui.splitter() as splitter:
    with splitter.before:
        ui.label('Left pane')
    with splitter.after:
        ui.label('Right pane')
```

### 页面结构元素

```python
with ui.header():
    ui.label('My App')

with ui.left_drawer():
    ui.label('Sidebar')

with ui.footer():
    ui.label('Footer')

ui.page_sticky('bottom-right', x_offset=20, y_offset=20)  # 浮动内容

main = ui.column()                                   # 稳定的跳转目标容器
ui.skip_link('Skip to main content', target=main)    # 仅键盘链接（WCAG 2.4.1）；Tab 聚焦前隐藏，
                                                     # 自动移到布局顶部。target 必须稳定，不能是 refreshable 内容。
```

### 相关
- [槽栈](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/slot-stack-ai.md)
- [元素参考：布局与结构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/layout-structure-ai.md)
