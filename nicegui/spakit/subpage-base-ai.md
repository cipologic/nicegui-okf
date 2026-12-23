---
type: reference
title: "子页面契约 SubPageBase"
description: "常规子页面的三部分构成：生命周期元数据与守卫、主内容构建区、可刷新扩展插槽。"
owner: "lotusroot"
tags: [spakit, subpage, contract]
timestamp: 2026-12-23T00:00:00Z
---

# 子页面契约 SubPageBase

常规子页面是业务视图的基本单元，继承自 `SubPageBase`，由**生命周期元数据与守卫**、**主内容构建区**以及**可选的侧边扩展插槽**三部分组成：

### 标识与生命周期钩子

每个实例拥有唯一 `subpage_id`、可校验的非空 `subpage_title`、构建标记 `_built`（通过 `mark_built()` 维护），以及异步守卫钩子 `on_enter(args)` 与 `on_leave(args)`，用于准入校验与离开拦截。

### 主内容区（`build(args)` / `update(args)`）

`build()` 负责在路由激活时渲染主视图内容，接收 `PageArguments`（含 `args.path`、`args.path_parameters` 等）；`update()` 为按需局部更新预留。

### 可刷新扩展插槽（`@ui.refreshable_method`）

子页面无需直接操作外层抽屉 DOM，而是通过重写以下方法声明当前页面对应的抽屉内容（在路由切换时由 `SubpagesManager` 触发 `.refresh()`）：

- **左侧抽屉三段插槽**：
  - `left_drawer_header_toolbar(args)`（顶部工具条）
  - `left_drawer_content(args)`（主体内容）
  - `left_drawer_footer_toolbar(args)`（底部工具条）
- **右侧抽屉内容插槽**：`right_drawer_content(args)`（详情/辅助信息面板）
- **顶栏导航插槽**：`chrome_header(args)`
- **底栏内容插槽**：`chrome_footer(args)`

### 相关
- [嵌套子页面结构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/nested-subpages-ai.md)
- [二次开发实战：子页面与抽屉联动](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/subpage-development-ai.md)
- [Header/Footer 与子页面联动机制](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/linkage-mechanism-ai.md)