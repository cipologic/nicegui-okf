---
type: concept
title: "为什么 response_timeout 对 @ui.page 很重要"
description: "页面构建函数默认 3 秒超时；重工作必须通过后台任务异步完成。"
owner: "lotusroot"
tags: [mental-model, page, timeout]
timestamp: 2026-12-22T00:00:00Z
---

# 为什么 response_timeout 对 @ui.page 很重要

页面构建函数默认有 3 秒超时。若耗时更长，客户端会收到错误。重工作（数据库查询、API 调用、文件加载）必须通过页面构建函数内启动的后台任务完成——页面立即交付骨架 UI，然后异步填充数据。

```python
@ui.page('/')
async def index():
    spinner = ui.spinner()
    label = ui.label()

    async def load():
        data = await slow_database_query()
        spinner.delete()
        label.set_text(data)

    background_tasks.create(load())
    # 页面立即交付；load() 在后台运行
```

### 相关
- [后台任务](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/background-tasks-ai.md)
- [页面与路由](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/pages-routing-ai.md)
