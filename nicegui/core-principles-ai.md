---
type: guideline
title: "AI 助手核心原则"
description: "AI 助手使用 NiceGUI 时应遵循的六条核心原则。"
owner: "lotusroot"
tags: [core-principles, ai-assistants, guidelines]
timestamp: 2026-12-22T00:00:00Z
---

# AI 助手核心原则

1. **Python 优先**：除非 Python API 不足，否则绝不使用 CSS、Quasar 或 JS
2. **简单优先**：优先简单直接的解决方案；避免过度工程
3. **先搜索再发明**：在创建新模式前，先在代码库中寻找现有模式
4. **API 稳定性**：新参数需要合理的默认值；避免破坏性变更
5. **需求优先**：实现前先确认目标，尤其是测试
6. **从第一性原理思考**：质疑假设；找到问题的真正本质

> 本文件只列原则，不列具体规则。正向写法见[编码标准](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/coding-standards-ai.md)，错误做法清单见[要避免的事项](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/what-to-avoid-ai.md)，代码级错误/正确对照见[反模式详解](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/anti-patterns-ai.md)。

### 相关
- [黄金法则：Python 优先](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/golden-rule-ai.md)
- [编码标准](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/coding-standards-ai.md)
- [要避免的事项](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/what-to-avoid-ai.md)