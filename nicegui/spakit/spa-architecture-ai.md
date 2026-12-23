---
type: concept
title: "架构分层与模块职责"
description: "spakit 的三层架构：应用入口层、框架核心层、业务模块层，以及各模块文件职责。"
owner: "lotusroot"
tags: [spakit, architecture, modules]
timestamp: 2026-12-23T00:00:00Z
---

# 架构分层与模块职责

```text
应用入口层 (main.py)
├── 进程级一次性初始化：mount_static_files() → set_default_theme() → init_theme_system()
└── 每客户端入口 root()：同步主题 → 初始化 SPAState → 构建常驻 Chrome → 挂载根路由

框架核心层 (spakit/)
├── spa_state.py                    # SPAState：单客户端可绑定状态、实例缓存、菜单去重
├── subpage_base.py                 # SubPageBase：页面契约、生命周期钩子、抽屉/顶底栏插槽
├── subpages_manager.py             # SubpagesManager：路径拼接、异步守卫、联动刷新、_render_404
├── spa_header.py                   # SPAHeader：置顶通知条、品牌联动区、导航区、主题/暗色开关
├── spa_footer.py                   # SPAFooter：可重写底栏（默认隐藏）
├── toggle_resizable_left_drawer.py # 三段式可拖拽左抽屉（品牌区 + 内容区 + 用户/设置菜单）
├── toggle_resizable_right_drawer.py# 可拖拽右抽屉（辅助信息/详情面板）
└── utils/
    ├── static_manager.py           # 静态资源挂载与路径登记
    └── theme_manager.py            # CSS 变量、app.colors()、default_props() 与主题切换

业务模块层 (pages/ / 子应用)
├── 子应用容器（如 /demo）         # 仅创建子级 SubpagesManager，不重复创建顶层 Chrome
├── 常规子页面（如 /users/{id}）    # 继承 SubPageBase，按需重写抽屉插槽与守卫
└── 嵌套模块（如 /products/*）      # 在父页面内部再挂载一个 SubpagesManager
```

### 各层职责要点

- **应用入口层**：`main.py` 分两段——进程级一次性初始化（静态资源、主题系统）与每客户端入口 `root()`（主题同步、`SPAState` 初始化、常驻 Chrome 构建、根路由挂载）。
- **框架核心层**：`spakit/` 包提供状态、子页面基类、路由管理器、顶栏、底栏、左右抽屉及工具模块。
- **业务模块层**：子应用容器、常规子页面、嵌套模块三类，均基于 `SubPageBase` 与 `SubpagesManager` 构建。

### 相关
- [框架定位与核心设计思想](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/design-philosophy-ai.md)
- [子页面契约 SubPageBase](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/subpage-base-ai.md)
- [应用装配方法](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/assembly-ai.md)