---
type: pattern
title: "常见模式"
description: "动态列表、带验证的响应式表单、异步数据加载、卡片网格、绑定滑块。"
owner: "lotusroot"
tags: [patterns, examples]
timestamp: 2026-12-22T00:00:00Z
---

# 常见模式

### 动态列表

```python
names = ['Alice', 'Bob']

@ui.refreshable
def name_list():
    for name in names:
        with ui.row().classes('items-center'):
            ui.label(name)
            ui.button(icon='delete', on_click=lambda n=name: remove(n)).props('flat dense')

def remove(name):
    names.remove(name)
    name_list.refresh()

name_list()
ui.button('Add', on_click=lambda: (names.append('New'), name_list.refresh()))
```

### 带验证的响应式表单

```python
ui.input('Email', validation={'Must contain @': lambda v: '@' in v})
ui.number('Age', min=0, max=150, validation={'Too young': lambda v: v >= 18})
ui.input('Name', validation={'Name taken': is_available})  # dict 中的异步检查会被 await（自 4.1 起）
```

### 异步数据加载

```python
@ui.page('/')
async def index():
    spinner = ui.spinner()
    async def load():
        data = await fetch_data()
        spinner.delete()
        ui.label(str(data))
    background_tasks.create(load())
```

### 卡片网格布局

```python
with ui.grid(columns=3).classes('w-full gap-4'):
    for item in items:
        with ui.card().classes('cursor-pointer hover:shadow-lg') \
                .on('click', lambda i=item: select(i)):
            ui.image(item.image).classes('w-full')
            ui.label(item.title).classes('font-bold')
            ui.label(item.description).classes('text-sm text-grey')
```

### 将标签绑定到滑块值

```python
slider = ui.slider(min=0, max=100, value=50)
ui.label().bind_text_from(slider, 'value', backward=lambda v: f'Value: {v}')
```

### 相关
- [可刷新 UI](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/refreshable-ai.md)
- [绑定系统](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/bindings-ai.md)