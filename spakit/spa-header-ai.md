---
type: reference
title: "顶栏结构 SPAHeader"
description: "SPAHeader 的垂直堆叠结构：置顶通知条 + 三列主栏（品牌联动区、导航菜单区、操作区）。"
owner: "lotusroot"
tags: [spakit, header, chrome]
timestamp: 2026-12-23T00:00:00Z
---

# 顶栏结构 SPAHeader

`SPAHeader` 继承自 `ui.header`，固定在视口顶部并绑定 `spa_state.header_height` 与客户端主题状态，采用**"置顶通知条 + 三列主栏"**的垂直堆叠结构：

### 置顶通知条（`_build_notification_bar`）

位于顶栏最上方，文本绑定 `spa_state.notification_text`，显隐绑定 `spa_state.unread_count > 0`，并配备一键标记已读按钮（调用 `spa_state.mark_all_as_read`）；外部可通过 `push_notification(message)` 推送新消息。

### 主栏左侧 — 品牌联动区

与 `ToggleResizableLeftDrawer` 双向联动。当左抽屉折叠（收起）时显示展开按钮与 Logo（`build_header_brand_zone()`），左抽屉展开时自动隐藏，避免品牌标识重复。

### 主栏中间 — 导航菜单区（`nav_zone`）

使用 `@ui.refreshable_method` 装饰，默认提供占位空间，可由子类重写以挂载顶部导航链接或面包屑。

### 主栏右侧 — 操作区（`right_cta_zone`）

使用 `@ui.refreshable_method` 装饰，默认集成视觉风格选择器（`ui.select` 切换 `ThemeName`）与暗色模式开关（`DarkToggleButton` 共享 `ui.dark_mode()`），支持子类扩展通知/用户动作。

### 相关
- [底栏结构 SPAFooter](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-footer-ai.md)
- [Header/Footer 与子页面联动机制](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/linkage-mechanism-ai.md)
- [定制顶栏、底栏与通知条](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/chrome-customization-ai.md)