---
type: reference
title: "JavaScript 互操作"
description: "仅在没有 Python API 时使用；run_javascript、run_method、JSON 序列化。"
owner: "lotusroot"
tags: [javascript, interop]
timestamp: 2026-12-22T00:00:00Z
---

# JavaScript 互操作

仅在没有 Python API 时使用：

```python
# 运行 JS 并忽略结果（即发即忘）
ui.run_javascript('document.title = "New Title"')

# 运行 JS 并 await 结果
result = await ui.run_javascript('return window.innerWidth')

# 寻址特定元素；其 DOM ID 是 element.html_id（自 4.0 起为 `ng-12`，之前是 `c12`）
ui.run_javascript(f'getHtmlElement({label.id}).innerText += " Hello!"')

# 调用特定元素 Vue 组件上的方法
await element.run_method('methodName', arg1, arg2)

# 获取计算后的 Vue prop
value = await element.get_computed_prop('propName')

# 添加全局 CSS
ui.add_css('body { font-family: monospace; }')

# 添加原始 HTML 到 <head> 或 <body>（最后手段）
ui.add_head_html('<link rel="preconnect" href="...">')
ui.add_body_html('<script src="..."></script>')
```

### 自定义 JSON 序列化（自 3.19 起）

发送到浏览器的所有内容（元素 props、事件参数、`ui.run_javascript` 参数）和 `app.storage` 都序列化为 JSON。基本类型、dataclass、enum、日期和 NumPy 数组开箱即用。对其他类型，注册转换器而非在每个调用点手动转换：

```python
from pydantic import BaseModel
from nicegui import json

class Person(BaseModel):
    name: str

json.register_type(BaseModel, BaseModel.model_dump)  # 也覆盖子类；第一个匹配的注册获胜
ui.aggrid({'columnDefs': [{'field': 'name'}], 'rowData': [Person(name='Alice')]})
```

原生支持的类型（dataclass、datetime 等）不能被覆盖，且转换是单向的：`app.storage` 返回转换后的 JSON 结构，而非原对象。

### 相关
- [为什么 Python 优先](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/python-first-ai.md)