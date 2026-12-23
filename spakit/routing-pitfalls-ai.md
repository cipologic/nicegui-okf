---
type: rule
title: "常见路由错误排查"
description: "六种典型路由错误现象、原因与解决方案对照表。"
owner: "lotusroot"
tags: [spakit, routing, pitfalls]
timestamp: 2026-12-23T00:00:00Z
---

# 常见路由错误排查

| 错误现象 | 常见原因 | 解决方案 |
| --- | --- | --- |
| **启动或切换时抛 `RuntimeError`** | 在 `ui.sub_pages` 子页内创建了 `ui.header` / `ui.footer` / `ui.left_drawer` / `ui.right_drawer` | 将顶层布局元素移到 `main.py` 的 `root()` 中创建，子页仅通过 `SPAState` 联动 |
| **访问子应用或嵌套页直接 404** | 1. 嵌套父路由未双注册（缺 `/xxx/{_:path}`）<br>2. 嵌套管理器的 `base_path` 漏拼了 `args.frame._root_path` | 父级同时注册 `/xxx` 和 `/xxx/{_:path}`；嵌套时使用 `base_path = f'{args.frame._root_path}{args.path}'` |
| **点击 `/users/1` 却渲染了首页** | `/` 根路由或通配路由注册在 `/users/{id}` 之前 | 调整 `add_page()` 顺序，将 `/` 和 `{_:path}` 放在最末尾 |
| **抽屉内容在切换路由时闪动/刷新两次** | 同一个 `SubpagesManager` 实例重复注册了 `on_path_changed` 回调 | 确保 `__init__` 中只调用一次 `self._router.on_path_changed(...)` |
| **浏览器点击"后退"后顶栏/抽屉消失** | 登录页等全屏子页隐藏了 Chrome，但回到常规页时未对称恢复 | 在常规子页构建包装器中统一执行 `set_visibility(True)` 恢复外层栏 |
| **动态路径参数获取报错或为 `None`** | 误用 `args.params` 或键名与 `{id}` 不一致 | 统一使用 `args.path_parameters.get('id')`，确保键名与路由占位符完全一致 |

### 相关
- [SPA 路由构成、注册与管理](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/routing-ai.md)
- [NiceGUI 4.x 关键约束](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/nicegui-constraints-ai.md)
- [Header/Footer 与子页面联动机制](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/linkage-mechanism-ai.md)