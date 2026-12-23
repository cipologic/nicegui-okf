---
type: meta
title: "NiceGUI OKF 知识包"
description: "将 https://nicegui.io/llms.txt 汉化并结构化为 OKF 知识包，供 AI agent 确定性检索。"
owner: "nicegui-docs"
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

## 知识包结构

```
nicegui-okf/
├── _meta.md                      # 本文件
├── [架构](architecture.md)               # 架构
├── golden-rule.md                # 黄金法则：Python 优先
├── coding-standards.md           # 编码标准
├── what-to-avoid.md              # 要避免的事项
├── core-principles.md            # AI 助手核心原则
├── mental-models/                # 心智模型（10 个文件）
├── styling.md                    # 样式 API
├── layout-elements.md            # 布局元素
├── input-elements.md             # 输入元素
├── display-elements.md           # 显示元素
├── data-display.md               # 数据展示
├── charts.md                     # 图表与可视化
├── navigation-dialogs.md         # 导航与对话框
├── bindings.md                   # 绑定系统
├── refreshable.md                # 可刷新 UI
├── timer.md                      # 定时器
├── pages-routing.md              # 页面与路由
├── storage.md                    # 存储
├── events.md                     # 事件
├── notifications.md              # 通知与反馈
├── javascript-interop.md         # JavaScript 互操作
├── lifecycle.md                  # 全局应用与生命周期
├── background-tasks.md           # 后台任务
├── blocking-code.md              # 阻塞代码
├── named-slots.md                # 命名槽
├── element-markers.md            # 元素标记
├── common-patterns.md            # 常见模式
├── anti-patterns.md              # 反模式
├── testing.md                    # 测试
├── project-structure.md          # 项目结构
├── multi-page-pattern.md         # 多页面应用模式
└── element-reference/            # 元素参考（8 个文件）
```

### 相关
- [架构](architecture.md)
- [黄金法则](golden-rule.md)