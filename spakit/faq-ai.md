---
type: reference
title: "常见问题速查"
description: "spakit 使用中最常见的四个问题、原因与解决方案。"
owner: "lotusroot"
tags: [spakit, faq, troubleshooting]
timestamp: 2026-12-23T00:00:00Z
---

# 常见问题速查

| 现象 | 原因 | 解决方案 |
| :--- | :--- | :--- |
| 刷新页面后主题/状态回到默认值 | `app.storage.client` 是内存态，刷新会重建连接 | 在 `root()` 开头调用 `apply_client_theme(get_client_theme())`；需持久化则写入 `app.storage.user` |
| 自定义 404 不生效 | 重写成了旧方法名 `_show_404` | 改为重写 `_render_404(self, args: PageArguments)` |
| 拖拽抽屉时卡顿或丢焦点 | 在 `mousemove` 中误调了 `.refresh()` 或未节流 | 仅更新 `self._props['width']` 并调 `super().update()`；保持 `throttle=0.016` |
| 嵌套页点按钮导致外层卡片闪烁重建 | 误用了顶层路由管理器导航 | 改为调用嵌套管理器自身的 `navigate_to()` |

### 相关
- [应用装配方法](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/assembly-ai.md)
- [装配阶段常见陷阱](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/assembly-pitfalls-ai.md)
- [SPA 路由构成、注册与管理](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/routing-ai.md)
- [常见路由错误排查](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/routing-pitfalls-ai.md)