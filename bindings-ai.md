---
type: reference
title: "绑定系统"
description: "将元素属性响应式绑定到 Python 对象；变更自动传播。"
owner: "lotusroot"
tags: [binding, reactivity]
timestamp: 2026-12-22T00:00:00Z
---

# 绑定系统

将元素属性响应式绑定到 Python 对象。变更自动传播——无需手动 `.update()`。

```python
class State:
    name = 'Alice'
    visible = True

state = State()

# 双向绑定（元素 ↔ 对象）
ui.input('Name').bind_value(state, 'name')

# 单向：对象 → 元素（只读显示）
ui.label().bind_text_from(state, 'name')

# 单向：元素 → 对象
ui.input().bind_value_to(state, 'name')

# 可见性绑定
ui.label('Hello').bind_visibility_from(state, 'visible')

# 带值转换
ui.label().bind_text_from(state, 'name', backward=lambda v: f'Hello, {v}!')

# 绑定到 dict 键
data = {'count': 0}
ui.label().bind_text_from(data, 'count', backward=str)

# 绑定到嵌套键（元组路径，自 v3.10 起）
ui.label().bind_text_from(state, ('nested', 'key'))
```

可用绑定方法（都支持 `forward`/`backward` 转换函数）：

- `bind_value` / `bind_value_from` / `bind_value_to`
- `bind_text` / `bind_text_from` / `bind_text_to`
- `bind_visibility` / `bind_visibility_from` / `bind_visibility_to`
- `bind_content` / `bind_content_from` / `bind_content_to`（用于 `ui.html`、`ui.markdown`）
- `bind_source` / `bind_source_from` / `bind_source_to`（用于 `ui.image`、`ui.audio` 等）

### 相关
- [绑定推拉机制](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/binding-push-pull-ai.md)