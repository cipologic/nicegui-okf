---
type: meta
title: "NiceGUI OKF 知识包"
description: "将 https://nicegui.io/llms.txt 汉化并结构化为 OKF 知识包，供 AI agent 确定性检索。"
owner: "lotusroot"
tags: [meta, okf, index]
timestamp: 2026-12-22T00:00:00Z
source: "https://nicegui.io/llms.txt"
source_repo: "https://github.com/zauberzeug/nicegui"
---

# NiceGUI OKF 知识包

本知识包是 [NiceGUI LLM Reference](https://nicegui.io/llms.txt) 的汉化、结构化版本，按 OKF（Open Knowledge Format）规范组织为 Git 中的 Markdown 文件目录。

**本文件用途**：AI 助手使用 NiceGUI 项目。

**完整 API 文档**：https://nicegui.io/documentation/

**来源**：NiceGUI 仓库 — https://github.com/zauberzeug/nicegui

## 关于 llms.txt 的说明

- 该文件随 `nicegui` PyPI 包作为 `nicegui/llms.md` 发布，因此与用户安装版本捆绑的副本与其实际拥有的 API 匹配。当前 `main` 请抓取 https://nicegui.io/llms.txt。
- **抓取文档**：在 https://nicegui.io 上每个页面以 `Accept: text/markdown` 请求时返回 Markdown。常见 AI agent（Claude、ChatGPT、GPTBot、Perplexity、Gemini 等）也通过 User-Agent 检测接收 Markdown，因此多数工具无需解析 HTML 即可读取文档。如需拉取特定函数或实现族的文档，用 `web_fetch` 工具访问语义匹配的页面，例如 `https://nicegui.io/documentation/section_text_elements`、`https://nicegui.io/documentation/label`、`https://nicegui.io/documentation/section_testing`、`https://nicegui.io/documentation/user`，将返回格式化的文档。

## 全部文档索引

### 核心
- [架构](architecture.md)
- [黄金法则：Python 优先](golden-rule.md)
- [编码标准](coding-standards.md)
- [要避免的事项](what-to-avoid.md)
- [AI 助手核心原则](core-principles.md)

### 心智模型
- [没有虚拟 DOM](mental-models/no-virtual-dom.md)
- [模块级状态共享](mental-models/module-state-shared.md)
- [页面作用域](mental-models/page-scope.md)
- [槽栈](mental-models/slot-stack.md)
- [绑定推拉机制](mental-models/binding-push-pull.md)
- [Python 优先](mental-models/python-first.md)
- [异步事件循环](mental-models/async-event-loop.md)
- [存储作用域](mental-models/storage-scopes.md)
- [Outbox 机制](mental-models/outbox.md)
- [response_timeout](mental-models/response-timeout.md)

### 参考
- [样式 API](styling.md)
- [布局元素](layout-elements.md)
- [输入元素](input-elements.md)
- [显示元素](display-elements.md)
- [数据展示](data-display.md)
- [图表与可视化](charts.md)
- [导航与对话框](navigation-dialogs.md)
- [绑定系统](bindings.md)
- [可刷新 UI](refreshable.md)
- [定时器](timer.md)
- [页面与路由](pages-routing.md)
- [存储](storage.md)
- [事件](events.md)
- [通知与反馈](notifications.md)
- [JavaScript 互操作](javascript-interop.md)
- [全局应用与生命周期](lifecycle.md)
- [后台任务](background-tasks.md)
- [阻塞代码](blocking-code.md)
- [命名槽](named-slots.md)
- [元素标记](element-markers.md)
- [常见模式](common-patterns.md)
- [反模式](anti-patterns.md)
- [测试](testing.md)
- [项目结构](project-structure.md)
- [多页面应用模式](multi-page-pattern.md)

### 元素参考
- [文本与媒体](element-reference/text-media.md)
- [输入](element-reference/input.md)
- [布局与结构](element-reference/layout-structure.md)
- [导航](element-reference/navigation.md)
- [覆盖与反馈](element-reference/overlay-feedback.md)
- [数据与图表](element-reference/data-charts.md)
- [高级](element-reference/advanced.md)
- [全局函数](element-reference/global-functions.md)

### spakit 框架（NiceGUI 4.x 应用层扩展）
- [spakit 知识包入口](spakit/index.md)
- [框架定位与核心设计思想](spakit/design-philosophy.md)
- [架构分层与模块职责](spakit/spa-architecture.md)
- [子页面契约 SubPageBase](spakit/subpage-base.md)
- [嵌套子页面结构](spakit/nested-subpages.md)
- [顶栏结构 SPAHeader](spakit/spa-header.md)
- [底栏结构 SPAFooter](spakit/spa-footer.md)
- [NiceGUI 4.x 关键约束](spakit/nicegui-constraints.md)
- [应用装配方法](spakit/assembly.md)
- [装配阶段常见陷阱](spakit/assembly-pitfalls.md)
- [子页面与抽屉联动](spakit/subpage-development.md)
- [异步数据加载](spakit/async-data-loading.md)
- [定制顶栏、底栏与通知条](spakit/chrome-customization.md)
- [Header/Footer 与子页面联动机制](spakit/linkage-mechanism.md)
- [SPA 路由构成、注册与管理](spakit/routing.md)
- [常见路由错误排查](spakit/routing-pitfalls.md)
- [主题系统扩展方法](spakit/theme-system.md)
- [常见问题速查](spakit/faq.md)