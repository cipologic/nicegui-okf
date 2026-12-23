---
type: concept
title: "@ui.page 为每位访客创建新 Python 作用域——但每次页面加载仅一次"
description: "页面构建函数在导航时运行一次，不会因状态变化而重新调用。"
owner: "lotusroot"
tags: [mental-model, page, routing]
timestamp: 2026-12-22T00:00:00Z
---

# @ui.page 为每位访客创建新 Python 作用域——但每次页面加载仅一次

每当用户导航到 `@ui.page` 路由时，被装饰的函数恰好运行一次，构建页面。它在状态变化时**不会**再次调用。所有后续 UI 更新通过以下方式发生：

- 绑定（自动）
- `@ui.refreshable`（显式重建子树）
- 直接元素变更（`.set_text()`、`.visible = False` 等）
- 定时器

理解这一点可避免试图"重新运行页面函数"来更新 UI 的错误。

### 相关
- [页面与路由](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/pages-routing-ai.md)
- [绑定系统](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/bindings-ai.md)