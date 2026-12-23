---
type: reference
title: "底栏结构 SPAFooter"
description: "SPAFooter 默认隐藏，通过可刷新插槽 footer_content_zone 承载状态与辅助信息。"
owner: "lotusroot"
tags: [spakit, footer, chrome]
timestamp: 2026-12-23T00:00:00Z
---

# 底栏结构 SPAFooter

`SPAFooter` 继承自 `ui.footer`，固定在视口底部并绑定 `spa_state.footer_height`，结构精简、聚焦状态与辅助信息展示：

### 默认显隐状态

构造时默认 `visible_by_default=False`（即 `value=False`，初始隐藏），适合常规中后台保持清爽视口，可在需要时通过显隐控制方法或构造参数开启。

### 内容容器与可刷新插槽（`footer_content_zone`）

底栏内部通过水平行容器承载 `self.footer_content_zone()`，该方法使用 `@ui.refreshable_method` 装饰，默认以 `ui.space()` 占位；子类或自定义底栏类可重写 `footer_content_zone()` 放置版权声明、系统状态、快捷帮助按钮或上下文工具栏。

### 相关
- [顶栏结构 SPAHeader](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-header-ai.md)
- [Header/Footer 与子页面联动机制](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/linkage-mechanism-ai.md)
- [定制顶栏、底栏与通知条](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/chrome-customization-ai.md)