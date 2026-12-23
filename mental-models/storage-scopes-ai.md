---
type: concept
title: "为什么用 app.storage.user 而不是全局 dict"
description: "不同存储的作用域与持久化对比表。"
owner: "lotusroot"
tags: [mental-model, storage]
timestamp: 2026-12-22T00:00:00Z
---

# 为什么用 app.storage.user 而不是全局 dict

`app.storage.user` 是每用户（会话作用域）且跨页面刷新持久化。模块级 `dict` 是每进程（所有用户共享）且服务器重启丢失。始终问："这应该是每用户、每会话还是全局？"并相应选择：

| 存储 | 作用域 | 持久化 |
|------|--------|--------|
| `@ui.page` 中的局部变量 | 每次页面加载 | 直到页面刷新 |
| `app.storage.client` | 每个浏览器连接 | 页面刷新丢失 |
| `app.storage.tab` | 每个浏览器标签 | 刷新后存活，标签关闭丢失 |
| `app.storage.user` | 每用户（会话 cookie） | 直到 cookie 过期 |
| `app.storage.browser` | 每浏览器（签名 cookie，初始请求外只读） | 直到 cookie 过期 |
| `app.storage.general` | 所有用户 | 磁盘持久化 |
| 模块级变量 | 整个服务器 | 服务器重启丢失 |

### 相关
- [存储](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/storage-ai.md)
- [模块级状态共享](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/module-state-shared-ai.md)
