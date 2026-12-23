---
type: reference
title: "命名槽"
description: "复杂元素（table、drawer 等）有命名槽用于注入自定义内容。"
owner: "lotusroot"
tags: [slots, table]
timestamp: 2026-12-22T00:00:00Z
---

# 命名槽

大多数元素只有 `default` 槽。复杂元素（table、drawer 等）有命名槽用于向特定区域注入自定义内容：

```python
# 表头槽
table = ui.table(columns=columns, rows=rows)
with table.add_slot('header'):
    with table.add_slot('header-cell-name'):
        ui.label('NAME').classes('font-bold')

# 抽屉切换槽
with ui.header():
    with ui.button(icon='menu').props('flat'):
        pass  # 默认
    ui.label('My App')

# 对话框默认槽就是 'with dialog:'
with ui.dialog() as dialog:
    ui.label('内容进入默认槽')
```

### 相关
- [槽栈](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/slot-stack-ai.md)
- [数据展示](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/data-display-ai.md)