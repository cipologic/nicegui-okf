---
type: rule
title: "NiceGUI 4.x 关键约束"
description: "基于 spakit 开发前必须牢记的 6 条硬约束，违反任意一条都可能导致运行时报错、串话或性能劣化。"
owner: "lotusroot"
tags: [spakit, constraints, nicegui-4]
timestamp: 2026-12-23T00:00:00Z
---

# NiceGUI 4.x 关键约束

在基于 spakit 开发前，请务必牢记以下 6 条硬约束（违反任意一条都可能导致运行时报错、串话或性能劣化）：

| 约束 | 正确做法 | 常见错误 / 后果 |
| :--- | :--- | :--- |
| **Chrome 绝不嵌套在子页内** | `header`、`left_drawer`、`right_drawer`、`footer` 仅在 `root()` 顶层创建一次 | 在 `SubPageBase.build()` 或子应用容器内创建，会直接抛出 `RuntimeError` |
| **类内可刷新区域用 `@ui.refreshable_method`** | 在 `SubPageBase`、`SPAHeader`、`SPAFooter` 等子类中统一使用 `@ui.refreshable_method` | 误用 `@ui.refreshable` 可能导致多实例/多客户端刷新作用域混乱 |
| **异步任务用 `background_tasks.create()`** | `background_tasks.create(coro(), name='...', context=ui.context.client)` | 裸 `asyncio.create_task()` 可能被 GC 回收且吞掉异常 |
| **绝不使用模块级可变状态** | 所有会话级对象存 `app.storage.client` 或 `SPAState` | 在模块顶层定义 `current_user = {}`，导致所有在线用户串数据 |
| **表单判空区分 4.x 行为** | `ui.input` 判空用 `if not val:`（清空后是 `''`）；`ui.select` / `ui.number` 判空注意 `None` | 写 `if input.value is None:` 导致空输入校验失效 |
| **显式传参启动服务** | `ui.run(root, host='0.0.0.0', port=9000, ...)` | 依赖已忽略的 `NICEGUI_HOST` / `NICEGUI_PORT` 环境变量 |

> **性能与体验提示**：
> * 绑定值变化（如 `spa_state.unread_count`、`spa_state.notification_text`）会自动同步到前端，**不需要**手动调用 `.update()`。
> * `app.storage.client` 存储在服务端内存中，**子路由切换时存活，整页刷新（F5）或进程重启后丢失**。因此主题等初始化逻辑必须在 `root()` 中每次执行一次 `apply_client_theme(get_client_theme())`。

### 相关
- [框架定位与核心设计思想](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/design-philosophy-ai.md)
- [应用装配方法](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/assembly-ai.md)
- [NiceGUI 异步事件循环](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/async-event-loop-ai.md)
- [NiceGUI 存储作用域](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/storage-scopes-ai.md)
- [NiceGUI 反模式](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/anti-patterns-ai.md)