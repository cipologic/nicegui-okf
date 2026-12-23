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
- [框架定位与核心设计思想](design-philosophy.md)
- [架构分层与模块职责](spa-architecture.md)
- [子页面契约 SubPageBase](subpage-base.md)
- [嵌套子页面结构](nested-subpages.md)
- [顶栏结构 SPAHeader](spa-header.md)
- [底栏结构 SPAFooter](spa-footer.md)

### 约束与装配
- [NiceGUI 4.x 关键约束](nicegui-constraints.md)
- [应用装配方法](assembly.md)
- [装配阶段常见陷阱](assembly-pitfalls.md)

### 二次开发实战
- [子页面与抽屉联动](subpage-development.md)
- [异步数据加载](async-data-loading.md)
- [定制顶栏、底栏与通知条](chrome-customization.md)
- [Header/Footer 与子页面联动机制](linkage-mechanism.md)

### 路由与主题
- [SPA 路由构成、注册与管理](routing.md)
- [常见路由错误排查](routing-pitfalls.md)
- [主题系统扩展方法](theme-system.md)
- [常见问题速查](faq.md)

## 与 NiceGUI 知识包的关系

本知识包是 NiceGUI OKF 知识包的**应用层扩展**。spakit 建立在 NiceGUI 4.x 之上，理解本知识包前建议先掌握 NiceGUI 的核心心智模型：

- [NiceGUI 架构](../architecture.md)
- [没有虚拟 DOM](../mental-models/no-virtual-dom.md)
- [模块级状态在所有用户间共享](../mental-models/module-state-shared.md)
- [槽栈](../mental-models/slot-stack.md)
- [异步事件循环](../mental-models/async-event-loop.md)
- [存储作用域](../mental-models/storage-scopes.md)
- [黄金法则：Python 优先](../golden-rule.md)

### 相关
- [框架定位与核心设计思想](design-philosophy.md)
- [架构分层与模块职责](spa-architecture.md)