---
type: meta
title: "spakit 框架知识包"
description: "spakit 是面向中后台与多模块应用的 NiceGUI 4.x 单页应用（SPA）骨架框架，本知识包是其使用与二次开发手册的 OKF 改编。"
owner: "lotusroot"
tags: [meta, spakit, okf, index]
timestamp: 2026-12-23T00:00:00Z
source: "spakit 框架使用与二次开发手册（NiceGUI 4.x 实战指南）"
---

# spakit 框架知识包

**spakit** 是面向中后台与多模块应用的 NiceGUI 4.x 单页应用（SPA）骨架框架。它要解决的核心问题是：**在不牺牲 Python 开发效率的前提下，建立一套多用户严格隔离、外层布局常驻、支持多层嵌套路由与动态主题切换的工程规范。**

> **目标框架**：NiceGUI 4.x（Python / FastAPI + WebSocket + Vue 3 / Quasar）
> **架构范式**：SPA 优先（`ui.run(root)` + `ui.sub_pages` 客户端路由）

## 全部文档索引

### 核心概念
- [框架定位与核心设计思想](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/design-philosophy-ai.md)
- [架构分层与模块职责](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-architecture-ai.md)
- [子页面契约 SubPageBase](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/subpage-base-ai.md)
- [嵌套子页面结构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/nested-subpages-ai.md)
- [顶栏结构 SPAHeader](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-header-ai.md)
- [底栏结构 SPAFooter](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-footer-ai.md)

### 约束与装配
- [NiceGUI 4.x 关键约束](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/nicegui-constraints-ai.md)
- [应用装配方法](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/assembly-ai.md)
- [装配阶段常见陷阱](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/assembly-pitfalls-ai.md)

### 二次开发实战
- [子页面与抽屉联动](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/subpage-development-ai.md)
- [异步数据加载](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/async-data-loading-ai.md)
- [定制顶栏、底栏与通知条](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/chrome-customization-ai.md)
- [Header/Footer 与子页面联动机制](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/linkage-mechanism-ai.md)

### 路由与主题
- [SPA 路由构成、注册与管理](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/routing-ai.md)
- [常见路由错误排查](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/routing-pitfalls-ai.md)
- [主题系统扩展方法](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/theme-system-ai.md)
- [常见问题速查](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/faq-ai.md)

## 与 NiceGUI 知识包的关系

本知识包是 NiceGUI OKF 知识包的**应用层扩展**。spakit 建立在 NiceGUI 4.x 之上，理解本知识包前建议先掌握 NiceGUI 的核心心智模型：

- [NiceGUI 架构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/architecture-ai.md)
- [没有虚拟 DOM](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/no-virtual-dom-ai.md)
- [模块级状态在所有用户间共享](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/module-state-shared-ai.md)
- [槽栈](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/slot-stack-ai.md)
- [异步事件循环](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/async-event-loop-ai.md)
- [存储作用域](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/storage-scopes-ai.md)
- [黄金法则：Python 优先](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/golden-rule-ai.md)

### 相关
- [框架定位与核心设计思想](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/design-philosophy-ai.md)
- [架构分层与模块职责](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-architecture-ai.md)