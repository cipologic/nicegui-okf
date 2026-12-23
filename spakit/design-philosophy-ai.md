---
type: concept
title: "框架定位与核心设计思想"
description: "spakit 的定位与四个核心概念：常驻外壳、客户端隔离状态、契约化子页面、分层路由器。"
owner: "lotusroot"
tags: [spakit, design, philosophy]
timestamp: 2026-12-23T00:00:00Z
---

# 框架定位与核心设计思想

**spakit** 是面向中后台与多模块应用的 NiceGUI 4.x 单页应用（SPA）骨架框架。它要解决的核心问题是：**在不牺牲 Python 开发效率的前提下，建立一套多用户严格隔离、外层布局常驻、支持多层嵌套路由与动态主题切换的工程规范。**

框架围绕四个核心概念运转：

1. **常驻外壳（App Chrome）**：`header`、`left_drawer`、`right_drawer`、`footer` 只在应用根部（`root()`）创建一次，路由切换时绝不销毁重建。
2. **客户端隔离状态（`SPAState`）**：所有业务状态、当前活动子页面、路由实例缓存与 UI 组件句柄都挂在 `app.storage.client` 中，多浏览器标签页/多用户并发互不干扰。
3. **契约化子页面（`SubPageBase`）**：每个业务视图都是一个继承 `SubPageBase` 的类，它不仅描述「主内容区怎么画」，还通过可刷新插槽声明「左右抽屉 / 顶栏 / 底栏此时该显示什么」，并通过 `on_enter` / `on_leave` 参与路由守卫。
4. **分层路由器（`SubpagesManager`）**：基于 `ui.sub_pages` 扩展，支持「根路由器 → 子应用容器 → 嵌套功能模块」的任意层级组合，自动完成路径归一化、异步激活、抽屉与顶底栏联动及 404 渲染。

### 相关
- [架构分层与模块职责](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-architecture-ai.md)
- [NiceGUI 4.x 关键约束](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/nicegui-constraints-ai.md)
- [NiceGUI 架构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/architecture-ai.md)