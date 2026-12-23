---
type: concept
title: "绑定系统是推拉结合"
description: "Push 通过 BindableProperty 同步传播；Pull 通过刷新循环检查普通对象属性。"
owner: "lotusroot"
tags: [mental-model, binding]
timestamp: 2026-12-22T00:00:00Z
---

# 绑定系统是推拉结合

NiceGUI 绑定使用两种互补机制：

- **Push（推）**：给 `BindableProperty`（用于 `value`、`text`、`visible` 等元素属性的描述符）赋值，会立即同步传播到所有关联绑定。
- **Pull（拉）**：刷新循环每 `binding_refresh_interval`（默认 0.1 秒）运行一次，重新检查 `active_links`——这使绑定能作用于普通 `dict` 键和没有 setter 可挂钩的普通对象属性。

实践中：

- 将 `ui.input` 的 value 绑定到普通 dataclass 属性 → 刷新循环拾取变化（约 100ms）
- 两个 NiceGUI 元素之间的绑定（都使用 `BindableProperty`）→ 传播是同步的
- 绑定赋值后通常不需要调用 `.update()`；描述符或刷新循环会处理
- 绑定可作用于任何 Python 对象——不需要特殊基类

### 相关
- [绑定系统](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/bindings-ai.md)
