---
type: reference
title: "存储"
description: "app.storage.user / general / client / tab / browser 的用法。"
owner: "lotusroot"
tags: [storage, persistence]
timestamp: 2026-12-22T00:00:00Z
---

# 存储

`user` 和 `browser` 需要 `ui.run(storage_secret='...')`。

```python
from nicegui import app

# 每用户持久存储（跨页面刷新存活，浏览器会话作用域）
app.storage.user['username'] = 'Alice'
name = app.storage.user.get('username', 'Guest')

# 全局共享存储（所有用户，持久化）
app.storage.general['visit_count'] = app.storage.general.get('visit_count', 0) + 1

# 每连接内存（页面刷新丢失）
app.storage.client['temp'] = 'value'

# 每浏览器标签内存
app.storage.tab['step'] = 2

# 只读浏览器会话数据
session_id = app.storage.browser.get('id')
```

### 相关
- [存储作用域](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/storage-scopes-ai.md)
- [模块级状态共享](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/module-state-shared-ai.md)