---
type: concept
title: "嵌套子页面结构"
description: "父级 SubPageBase + 局部 SubpagesManager 构成嵌套路由树，在不重建父级布局的前提下切换局部视图。"
owner: "lotusroot"
tags: [spakit, nested, subpages]
timestamp: 2026-12-23T00:00:00Z
---

# 嵌套子页面结构（父级 SubPageBase + 局部 SubpagesManager）

嵌套子页面用于在某个父级子页面内部维护独立的局部路由树（例如 `/demo/products/*` 下的总览、分类与详情），在不重建父级卡片/布局的前提下切换局部视图：

### 父级容器与基座路径推导

父级页面继承 `SubPageBase`，在 `build(args)` 中通常结合当前路由上下文拼接出局部 `base_path`（如父路径与当前子路径组合），作为子级 `SubpagesManager(base_path=..., show_404=True)` 的根路径。

### 局部路由表与导航闭环

在 `with SubpagesManager(...) as nested_manager:` 上下文中注册子页面路由（支持静态路径、动态参数如 `/details/{id}` 与默认根路径 `/`）；页内导航按钮应调用 `nested_manager.navigate_to(...)` 使用相对路径跳转，避免触发外层管理器重建父页面。

### 层级与插槽协同

嵌套子页面本身也是 `SubPageBase` 子类，同样可定义自身的主内容 `build()` 与抽屉插槽；外层顶栏/抽屉等 Chrome 仍由 `root()` 统一托管，严禁在嵌套页面中重复创建顶层布局元素。

### 相关
- [子页面契约 SubPageBase](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/subpage-base-ai.md)
- [SPA 路由构成、注册与管理](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/routing-ai.md)
- [NiceGUI 4.x 关键约束](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/nicegui-constraints-ai.md)