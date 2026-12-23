---
type: reference
title: "导航与对话框"
description: "tabs、dialog、popup、menu、stepper、carousel、pagination。"
owner: "lotusroot"
tags: [navigation, dialog, overlay]
timestamp: 2026-12-22T00:00:00Z
---

# 导航与对话框

```python
# 标签页
with ui.tabs() as tabs:
    ui.tab('home', label='Home', icon='home')
    ui.tab('settings', label='Settings', icon='settings')
with ui.tab_panels(tabs, value='home'):
    with ui.tab_panel('home'):
        ui.label('Home content')
    with ui.tab_panel('settings'):
        ui.label('Settings content')

# 对话框
with ui.dialog() as dialog:
    with ui.card():
        ui.label('Are you sure?')
        with ui.row():
            ui.button('Yes', on_click=dialog.close)
            ui.button('No', on_click=dialog.close)
ui.button('Open', on_click=dialog.open)
# dialog、menu 和 popup 共享 open() / close() / toggle()

# Popup（自 3.15 起）：放在应打开它的元素*内部*；
# 作为菜单显示，或在"断点" prop 以下作为对话框（默认 450px）
with ui.label('Click me'):
    with ui.popup() as popup:
        ui.input('Name').props('autofocus').on('keydown.enter', popup.close)

# 菜单
with ui.button('Menu'):
    with ui.menu():
        ui.menu_item('Option 1', on_click=handler)
        ui.menu_item('Option 2', on_click=handler)

# 上下文菜单
with ui.label('Right-click me'):
    with ui.context_menu():
        ui.menu_item('Action', on_click=handler)

# 步骤条
with ui.stepper() as stepper:
    with ui.step('Step 1'):
        ui.label('First step')
        with ui.stepper_navigation():
            ui.button('Next', on_click=stepper.next)
    with ui.step('Step 2'):
        ui.label('Second step')
        with ui.stepper_navigation():
            ui.button('Back', on_click=stepper.previous)
            ui.button('Finish')

# 轮播
with ui.carousel(animated=True) as carousel:
    with ui.carousel_slide():
        ui.label('Slide 1')
    with ui.carousel_slide():
        ui.label('Slide 2')

# 分页
ui.pagination(min=1, max=10, direction_links=True)
```

### 相关
- [元素参考：导航](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/navigation-ai.md)
- [元素参考：覆盖与反馈](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/overlay-feedback-ai.md)
