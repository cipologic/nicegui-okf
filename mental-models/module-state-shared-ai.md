---
type: concept
title: "模块级状态在所有用户间共享"
description: "NiceGUI 是单一 Python 进程；模块级变量在所有浏览器标签和用户间共享。"
owner: "lotusroot"
tags: [mental-model, state, multi-user]
timestamp: 2026-12-22T00:00:00Z
---

# 模块级状态在所有用户间共享

NiceGUI 作为单一 Python 进程运行。模块级变量在每个连接的浏览器标签和每个用户之间共享。这是微妙的多用户 bug 最常见来源：

```python
# 错误：所有用户看到相同数据，最后写入者获胜
items = []

@ui.page('/')
def index():
    ui.button('Add', on_click=lambda: items.append('x'))  # 共享！
    ui.label(str(items))

# 正确：每用户状态放在 app.storage 或 @ui.page 内的局部变量
@ui.page('/')
def index():
    items = []  # 本次页面调用的局部变量 = 每用户
    # 或：app.storage.user['items'] 用于跨刷新持久化
```

### 相关
- [存储作用域](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/storage-scopes-ai.md)
- [存储](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/storage-ai.md)

