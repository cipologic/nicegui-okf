---
type: reference
title: "页面与路由"
description: "@ui.page 定义每用户私有页面，支持路径参数与响应超时。"
owner: "lotusroot"
tags: [page, routing, navigation]
timestamp: 2026-12-22T00:00:00Z
---

# 页面与路由

```python
# 每用户私有页面（每位访客获得自己的实例）
@ui.page('/dashboard')
def dashboard():
    ui.label('Welcome!')

# 带路径参数（FastAPI 风格）
@ui.page('/item/{item_id}')
def item_page(item_id: int):
    ui.label(f'Item {item_id}')

# 慢页面构建？提高每页超时（默认 3s；见心智模型 #10）。
@ui.page('/heavy', response_timeout=15)
async def heavy():
    data = await slow_query()
    ui.label(str(data))

# 脚本模式：入口脚本顶层的 ui.* 调用（无 @ui.page）
# → NiceGUI 为每个客户端连接重新执行脚本一次。
# 每位访客获得全新执行和各自的 UI 实例。
# *导入*模块中的状态仍是进程级（跨用户共享）。

# 导航
ui.navigate.to('/dashboard')
ui.navigate.to('https://example.com', new_tab=True)
ui.navigate.back()
ui.navigate.forward()
ui.navigate.reload()

# 页面标题
ui.page_title('My App')
```

### 相关
- [页面作用域](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/page-scope-ai.md)
- [响应超时](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/response-timeout-ai.md)
