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
- [架构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/architecture-ai.md)
- [黄金法则：Python 优先](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/golden-rule-ai.md)
- [编码标准](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/coding-standards-ai.md)
- [要避免的事项](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/what-to-avoid-ai.md)
- [AI 助手核心原则](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/core-principles-ai.md)

### 心智模型
- [没有虚拟 DOM](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/no-virtual-dom-ai.md)
- [模块级状态共享](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/module-state-shared-ai.md)
- [页面作用域](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/page-scope-ai.md)
- [槽栈](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/slot-stack-ai.md)
- [绑定推拉机制](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/binding-push-pull-ai.md)
- [Python 优先](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/python-first-ai.md)
- [异步事件循环](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/async-event-loop-ai.md)
- [存储作用域](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/storage-scopes-ai.md)
- [Outbox 机制](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/outbox-ai.md)
- [response_timeout](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/response-timeout-ai.md)

### 参考
- [样式 API](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/styling-ai.md)
- [布局元素](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/layout-elements-ai.md)
- [输入元素](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/input-elements-ai.md)
- [显示元素](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/display-elements-ai.md)
- [数据展示](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/data-display-ai.md)
- [图表与可视化](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/charts-ai.md)
- [导航与对话框](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/navigation-dialogs-ai.md)
- [绑定系统](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/bindings-ai.md)
- [可刷新 UI](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/refreshable-ai.md)
- [定时器](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/timer-ai.md)
- [页面与路由](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/pages-routing-ai.md)
- [存储](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/storage-ai.md)
- [事件](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/events-ai.md)
- [通知与反馈](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/notifications-ai.md)
- [JavaScript 互操作](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/javascript-interop-ai.md)
- [全局应用与生命周期](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/lifecycle-ai.md)
- [后台任务](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/background-tasks-ai.md)
- [阻塞代码](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/blocking-code-ai.md)
- [命名槽](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/named-slots-ai.md)
- [元素标记](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-markers-ai.md)
- [常见模式](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/common-patterns-ai.md)
- [反模式](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/anti-patterns-ai.md)
- [测试](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/testing-ai.md)
- [项目结构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/project-structure-ai.md)
- [多页面应用模式](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/multi-page-pattern-ai.md)

### 元素参考
- [文本与媒体](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/text-media-ai.md)
- [输入](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/input-ai.md)
- [布局与结构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/layout-structure-ai.md)
- [导航](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/navigation-ai.md)
- [覆盖与反馈](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/overlay-feedback-ai.md)
- [数据与图表](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/data-charts-ai.md)
- [高级](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/advanced-ai.md)
- [全局函数](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/global-functions-ai.md)

### spakit 框架（NiceGUI 4.x 应用层扩展）
- [spakit 知识包入口](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/index-ai.md)
- [框架定位与核心设计思想](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/design-philosophy-ai.md)
- [架构分层与模块职责](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-architecture-ai.md)
- [子页面契约 SubPageBase](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/subpage-base-ai.md)
- [嵌套子页面结构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/nested-subpages-ai.md)
- [顶栏结构 SPAHeader](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-header-ai.md)
- [底栏结构 SPAFooter](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-footer-ai.md)
- [NiceGUI 4.x 关键约束](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/nicegui-constraints-ai.md)
- [应用装配方法](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/assembly-ai.md)
- [装配阶段常见陷阱](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/assembly-pitfalls-ai.md)
- [子页面与抽屉联动](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/subpage-development-ai.md)
- [异步数据加载](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/async-data-loading-ai.md)
- [定制顶栏、底栏与通知条](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/chrome-customization-ai.md)
- [Header/Footer 与子页面联动机制](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/linkage-mechanism-ai.md)
- [SPA 路由构成、注册与管理](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/routing-ai.md)
- [常见路由错误排查](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/routing-pitfalls-ai.md)
- [主题系统扩展方法](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/theme-system-ai.md)
- [常见问题速查](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/faq-ai.md)