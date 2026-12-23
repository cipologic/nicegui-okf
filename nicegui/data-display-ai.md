---
type: reference
title: "数据展示"
description: "table、aggrid、tree、json_editor 的用法。"
owner: "lotusroot"
tags: [data, table, aggrid]
timestamp: 2026-12-22T00:00:00Z
---

# 数据展示

```python
# 表格（Quasar QTable）
columns = [
    {'name': 'name', 'label': 'Name', 'field': 'name', 'sortable': True},
    {'name': 'age', 'label': 'Age', 'field': 'age'},
]
rows = [{'name': 'Alice', 'age': 30}, {'name': 'Bob', 'age': 25}]
ui.table(columns=columns, rows=rows, row_key='name')  # pagination=10 表示每页 10 行；pagination_controls=False 隐藏栏（自 4.0 起）

# AG Grid（高级网格）
grid = ui.aggrid({
    'columnDefs': [
        {'field': 'name'},
        {'field': 'age', ':valueFormatter': 'params => `${params.value} years`'},
    ],
    'rowData': rows,
    ':getRowId': 'params => params.data.name',  # 稳定行 ID；run_row_method 和行更新需要
})
# 选项以 JSON 发送，所以字符串保持为字符串。给键加 ':' 前缀以将其值作为 JavaScript 表达式求值
# （函数、正则、对象）——没有冒号，AG Grid 会得到普通字符串而它期望函数，不显示行且仅在浏览器
# 日志中记录 TypeError。
# AG Grid 自己的表达式字符串（如 cellClassRules 中的 'x < 21'）不需要冒号。
# 从 pandas DataFrame 构建（自动列定义）：
# grid = ui.aggrid.from_pandas(df)

# 在异步处理器内从 Python 驱动客户端 AG Grid API：
async def select_all():
    await grid.run_grid_method('selectAll')
    await grid.run_row_method('Alice', 'setSelected', True)  # 来自 getRowId 的行 ID（或行索引作为字符串）

# 树
ui.tree([
    {'id': 'root', 'label': 'Root', 'children': [
        {'id': 'child1', 'label': 'Child 1'},
    ]}
], label_key='label', node_key='id')

# JSON 编辑器
ui.json_editor({'content': {'json': {'key': 'value'}}})
```

### 相关
- [元素参考：数据与图表](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/data-charts-ai.md)
