---
type: reference
title: "应用装配方法"
description: "spakit 应用装配的两阶段：服务端全局装配（进程级一次）与客户端会话装配（root() 内每连接一次）。"
owner: "lotusroot"
tags: [spakit, assembly, startup]
timestamp: 2026-12-23T00:00:00Z
---

# 应用装配方法

在 `spakit` 中，**应用装配**的核心职责是将静态资源、主题系统、单客户端状态、外层持久布局（Chrome）以及根路由管理器按**严格的先后顺序**组装在一起。顺序一旦颠倒，极易引发样式闪烁、未初始化 `AttributeError` 或跨客户端状态串扰。

## 装配全景与执行阶段划分

整个应用的启动与运行被严格划分为 **「服务端全局装配」** 与 **「客户端会话装配」** 两个阶段：

```text
[阶段一：进程启动时执行一次（服务端全局装配）]
  1. 解析 project_root 并调用 mount_static_files() 挂载静态目录
  2. 调用 set_default_theme() 设定全局默认主题
  3. 调用 init_theme_system(static_path) 注入 CSS、app.colors 与组件 default_props
  4. 调用 ui.run(root, host=..., port=...) 启动服务

[阶段二：每个浏览器连接 / 整页刷新时执行一次（客户端会话装配 root()）]
  1. apply_client_theme(get_client_theme()) 同步当前客户端 HTML theme 属性
  2. 创建当前客户端共享的 ui.dark_mode() 实例
  3. _configure_app_state(active_theme) 初始化/填充 SPAState 业务数据
  4. _configure_app_layout(dark_mode) 装配顶层 Chrome（左/右抽屉 → 顶栏 → 底栏）
  5. _register_app_routes() 创建根 SubpagesManager 并挂载各业务子应用
```

> **4.x 关键约束**：`root()` 在**每次完整页面加载时仅执行一次**，此后所有 SPA 子路由切换均不会重跑 `root()`。因此，外层 `header`、`drawer`、`footer` 必须在此阶段创建在顶层，严禁放入 `ui.sub_pages` 内部。

## 阶段一：服务端全局装配（进程级，仅一次）

服务端装配通常放在 `main.py` 顶层或 `main()` 入口中，在 `ui.run(root, ...)` 之前完成：

1. **挂载静态文件目录**：使用 `mount_static_files(project_root, env_var='SPAKIT_STATIC_DIR')` 将 `static/` 挂载到 `/static`，并将解析后的绝对路径写入 `app.storage.general['spakit_static_dir']`，供主题系统定位 CSS 文件。
2. **初始化主题基础设施**：依次调用 `set_default_theme('materialize')` 与 `init_theme_system(static_path)`，一次性完成 `themes.css`、`tailwind_override.css`、`quasar_override.css` 的共享注入，以及 `app.colors()` 语义色映射和各 Quasar 组件的 `default_props()` 配置。
3. **显式配置 `ui.run()`**：NiceGUI 4.x 已忽略 `NICEGUI_HOST` / `NICEGUI_PORT` 环境变量，必须显式传入 `root`、`host`、`port` 等参数。

```python
from pathlib import Path
from nicegui import ui

from spakit.utils.static_manager import mount_static_files
from spakit.utils.theme_manager import init_theme_system, set_default_theme

project_root = Path(__file__).resolve().parent.parent.parent
static_path = mount_static_files(project_root, env_var='SPAKIT_STATIC_DIR')
set_default_theme('materialize')
init_theme_system(static_path)
```

## 阶段二：客户端会话装配（`root()` 内，每连接一次）

### Step 1：同步主题与暗色模式实例

在构建任何可见 UI 之前，先调用 `apply_client_theme(get_client_theme())` 为当前客户端的 `<html>` 写入 `theme` 与 `data-theme` 属性，防止首屏闪烁（FOUC）。同时创建**唯一的** `dark_mode = ui.dark_mode()` 实例，后续传递给 `SPAHeader` 与设置菜单共享，避免多处独立实例化导致状态不同步。

### Step 2：初始化 `SPAState`（单客户端隔离）

通过 `get_spa_state(default_theme=active_theme)` 获取挂载在 `app.storage.client` 中的状态对象，填入品牌 Logo、用户名、头像等初始业务数据。

> **4.x 行为差异**：`app.storage.client` 是服务端内存存储，仅在当前客户端连接存活，整页刷新或服务重启后会重置。若需跨刷新保留用户偏好（如上次选中的主题），应结合 `app.storage.user`（需在 `ui.run()` 中配置 `storage_secret`）做持久化读写。

### Step 3：装配外层持久布局（严格注意创建顺序）

顶层组件之间存在联动引用关系，**推荐按以下顺序创建并立即挂载到 `spa_state`**：

1. **`ToggleResizableLeftDrawer`（左抽屉）**：必须**先于** `SPAHeader` 创建并赋值给 `spa_state.current_left_drawer`。因为 `SPAHeader.__init__` 会读取 `spa_state.current_left_drawer` 并调用其 `build_header_brand_zone()` 来构建顶栏左侧的品牌联动区。
2. **`ToggleResizableRightDrawer`（右抽屉）**：创建并赋值给 `spa_state.current_right_drawer`。
3. **`SPAHeader`（顶栏）**：传入共享的 `dark_mode` 与可选风格列表 `available_themes`，赋值给 `spa_state.current_header`。
4. **`SPAFooter`（底栏）**：创建并赋值给 `spa_state.current_footer`（默认隐藏，按需通过 `visible_by_default=True` 或子页面显隐联动开启）。
5. **幂等注册菜单项**：调用 `sidebar.add_user_menu_item(...)` 与 `sidebar.add_settings_menu_item(...)` 添加头像菜单与设置菜单项（框架内部通过 `register_menu_key` 自动去重，防止重复追加）。

```python
def _configure_app_layout(dark_mode: ui.dark_mode) -> None:
    spa_state = get_spa_state()

    # 1. 先创建抽屉并挂载句柄（SPAHeader 需要联动左抽屉品牌区）
    sidebar = ToggleResizableLeftDrawer()
    spa_state.current_left_drawer = sidebar
    spa_state.current_right_drawer = ToggleResizableRightDrawer()

    # 2. 再创建顶栏与底栏
    spa_state.current_header = SPAHeader(dark_mode=dark_mode, available_themes=['materialize', 'default'])
    spa_state.current_footer = SPAFooter(visible_by_default=False)

    # 3. 注册菜单项（幂等去重）
    sidebar.add_user_menu_item('个人中心', icon='person', on_click=lambda: ui.notify('打开个人中心'))
    sidebar.add_settings_menu_item('切换主题模式', icon='dark_mode', on_click=dark_mode.toggle)
```

### Step 4：创建根路由管理器并挂载子应用

在外层布局装配完毕后，创建根级 `SubpagesManager(base_path='', show_404=True)`，先注册各业务子应用路由（如 `/demo` 与 `/demo/{_:path}`），最后注册根路径 `/`。

### 相关
- [装配阶段常见陷阱](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/assembly-pitfalls-ai.md)
- [SPA 路由构成、注册与管理](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/routing-ai.md)
- [NiceGUI 4.x 关键约束](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/nicegui-constraints-ai.md)
- [NiceGUI 生命周期](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/lifecycle-ai.md)