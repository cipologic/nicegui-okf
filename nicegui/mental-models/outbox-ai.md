---
type: concept
title: "Outbox——为什么不需要手动批量更新"
description: "单次事件处理内的元素变更自动批量发送；不同异步回调的更新分别发送。"
owner: "lotusroot"
tags: [mental-model, outbox, websocket]
timestamp: 2026-12-22T00:00:00Z
---

# Outbox——为什么不需要手动批量更新

NiceGUI 累积单次事件处理器执行内的所有元素变更，并在一条 WebSocket 消息中发送。你不需要担心单次回调内"发送过多更新"——它们自动批量处理。然而，来自**不同**异步回调或定时器滴答的更新会分别发送。

### 相关
- [架构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/architecture-ai.md)

