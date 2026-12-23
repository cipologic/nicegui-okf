---
type: concept
title: "为什么 Python 优先是硬性规则，而非仅仅风格"
description: "直接操作 DOM 会使 Python 模型与客户端 DOM 不同步，后续更新会覆盖 JS 改动。"
owner: "lotusroot"
tags: [mental-model, python-first, javascript]
timestamp: 2026-12-22T00:00:00Z
---

# 为什么 Python 优先是硬性规则，而非仅仅风格

当你绕过 NiceGUI 的 Python API，直接通过 JavaScript 操作 DOM 时：

- NiceGUI 的 Python 侧模型与客户端 DOM 分叉（不同步）
- 下次 NiceGUI 为该元素发送更新时，会覆盖你的 JS 改动
- 绑定和 refreshable 不知道在 Python 模型之外所做的更改

仅在 Python API 确实无法实现时（例如读取 `window.innerWidth`）才使用 `ui.run_javascript()`。永远不要用它来设置样式、显示/隐藏或更新内容。

### 相关
- [黄金法则：Python 优先](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/golden-rule-ai.md)
- [JavaScript 互操作](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/javascript-interop-ai.md)

