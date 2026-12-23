---
type: rule
title: "装配阶段常见陷阱"
description: "spakit 装配阶段的五种典型现象、原因与正确做法对照表。"
owner: "lotusroot"
tags: [spakit, pitfalls, assembly]
timestamp: 2026-12-23T00:00:00Z
---

# 装配阶段常见陷阱

| 现象 | 原因 | 正确做法 |
| --- | --- | --- |
| 顶栏左侧显示「未初始化抽屉」 | `SPAHeader()` 在 `spa_state.current_left_drawer` 赋值之前就被实例化 | 严格保持「先左抽屉并赋值 → 后 `SPAHeader`」的创建顺序 |
| 启动报 `FileNotFoundError: 静态文件目录不存在` | `project_root` 层级算错或环境变量 `SPAKIT_STATIC_DIR` 指向无效路径 | 核对 `main.py` 到项目根目录的 `.parent` 级数，或显式设置 `SPAKIT_STATIC_DIR` |
| 首次加载页面时样式/颜色未生效或闪烁 | `apply_client_theme()` 在创建 UI 之后才调用，或 `init_theme_system()` 未在启动时执行 | 在 `main.py` 顶层完成 `init_theme_system()`，在 `root()` **第一行**执行 `apply_client_theme()` |
| 多用户访问时状态互相覆盖 | 将 `SPAState`、主题或菜单状态写在了模块级全局变量中 | 所有会话级状态与 UI 组件句柄统一通过 `get_spa_state()` 存取（基于 `app.storage.client`） |
| 点击切换亮/暗色时菜单与顶栏按钮不同步 | `SPAHeader` 和设置菜单各自创建了不同的 `ui.dark_mode()` 实例 | 在 `root()` 中创建唯一 `dark_mode = ui.dark_mode()` 并传入两者共享 |

### 相关
- [应用装配方法](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/assembly-ai.md)
- [NiceGUI 4.x 关键约束](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/nicegui-constraints-ai.md)
- [NiceGUI 常见反模式](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/anti-patterns-ai.md)