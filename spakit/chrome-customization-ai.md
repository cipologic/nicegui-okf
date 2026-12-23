---
type: pattern
title: "二次开发实战：定制顶栏、底栏与通知条"
description: "推送通知、重写导航区与操作区、重写底栏内容区的具体做法。"
owner: "lotusroot"
tags: [spakit, chrome, customization]
timestamp: 2026-12-23T00:00:00Z
---

# 二次开发实战：定制顶栏、底栏与通知条

- **推送通知**：在任意业务回调中调用 `get_spa_state().add_notification('有新的审批单待处理')`，顶栏置顶通知条会自动显现并更新文案（绑定自 `unread_count` 与 `notification_text`）。
- **重写导航区**：继承 `SPAHeader`，使用 `@ui.refreshable_method` 重写 `nav_zone()` 或 `right_cta_zone()`；同理继承 `SPAFooter` 重写 `footer_content_zone()`。

### 相关
- [顶栏结构 SPAHeader](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-header-ai.md)
- [底栏结构 SPAFooter](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-footer-ai.md)
- [Header/Footer 与子页面联动机制](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/linkage-mechanism-ai.md)