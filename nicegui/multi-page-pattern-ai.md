---
type: pattern
title: "多页面应用模式"
description: "main.py 与 pages/ 模块的注册与导航模式。"
owner: "lotusroot"
tags: [patterns, multi-page]
timestamp: 2026-12-22T00:00:00Z
---

# 多页面应用模式

```python
# main.py
from nicegui import app, ui
from pages import dashboard, settings  # import 触发 @ui.page 注册

@ui.page('/')
def index():
    ui.navigate.to('/dashboard')

ui.run(storage_secret='my-secret', title='My App')
```

```python
# pages/dashboard.py
from nicegui import ui

@ui.page('/dashboard')
def dashboard():
    with ui.header():
        ui.label('Dashboard').classes('text-xl font-bold')
    with ui.column().classes('p-4'):
        ui.label('Welcome!')
```

### 相关
- [项目结构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/project-structure-ai.md)
- [页面与路由](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/pages-routing-ai.md)