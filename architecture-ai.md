---
type: concept
title: "NiceGUI 架构"
description: "NiceGUI 的核心架构：后端优先、单一 worker、WebSocket 与 Outbox 机制。"
owner: "nicegui-docs"
tags: [architecture, overview]
timestamp: 2026-12-22T00:00:00Z
---

# NiceGUI 架构

- **后端优先（Backend-first）**：所有 UI 逻辑都在 Python 中。框架自动处理 Web 细节。
- **技术栈**：Python/FastAPI 后端 → WebSocket（socket.io）→ Vue 3 / Quasar 前端。
- **单一 worker**：一个 uvicorn worker，完整支持异步；无需多进程。`workers > 1` 和 `WEB_CONCURRENCY > 1` 会抛出 `ValueError`。
- **Outbox**：UI 更新会被累积，并通过持久 WebSocket 批量发送给客户端。
- **元素生命周期**：Python `Element` 对象镜像客户端的 Vue 组件。创建元素时立即注册；调用 `.update()` 推送变更。

### 相关
- [黄金法则：Python 优先](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/golden-rule-ai.md)
- [Outbox 机制](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/outbox-ai.md)
- [spakit 框架架构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-architecture-ai.md)
