# spakit 框架使用与二次开发手册（NiceGUI 4.x 实战指南）

> **目标框架**：NiceGUI 4.x（Python / FastAPI + WebSocket + Vue 3 / Quasar）
> **架构范式**：SPA 优先（`ui.run(root)` + `ui.sub_pages` 客户端路由）

---

## 1. 框架定位与核心设计思想

**spakit** 是面向中后台与多模块应用的 NiceGUI 4.x 单页应用（SPA）骨架框架。它要解决的核心问题是：**在不牺牲 Python 开发效率的前提下，建立一套多用户严格隔离、外层布局常驻、支持多层嵌套路由与动态主题切换的工程规范。**

框架围绕四个核心概念运转：

1. **常驻外壳（App Chrome）**：`header`、`left_drawer`、`right_drawer`、`footer` 只在应用根部（`root()`）创建一次，路由切换时绝不销毁重建。
2. **客户端隔离状态（`SPAState`）**：所有业务状态、当前活动子页面、路由实例缓存与 UI 组件句柄都挂在 `app.storage.client` 中，多浏览器标签页/多用户并发互不干扰。
3. **契约化子页面（`SubPageBase`）**：每个业务视图都是一个继承 `SubPageBase` 的类，它不仅描述「主内容区怎么画」，还通过可刷新插槽声明「左右抽屉 / 顶栏 / 底栏此时该显示什么」，并通过 `on_enter` / `on_leave` 参与路由守卫。
4. **分层路由器（`SubpagesManager`）**：基于 `ui.sub_pages` 扩展，支持「根路由器 → 子应用容器 → 嵌套功能模块」的任意层级组合，自动完成路径归一化、异步激活、抽屉与顶底栏联动及 404 渲染。

---

## 2. 架构分层与模块职责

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

### 2.1 子页面结构（`SubPageBase`）

常规子页面是业务视图的基本单元，继承自 `SubPageBase`，由**生命周期元数据与守卫**、**主内容构建区**以及**可选的侧边扩展插槽**三部分组成：

* **标识与生命周期钩子**：每个实例拥有唯一 `subpage_id`、可校验的非空 `subpage_title`、构建标记 `_built`（通过 `mark_built()` 维护），以及异步守卫钩子 `on_enter(args)` 与 `on_leave(args)`，用于准入校验与离开拦截。
* **主内容区（`build(args)` / `update(args)`）**：`build()` 负责在路由激活时渲染主视图内容，接收 `PageArguments`（含 `args.path`、`args.path_parameters` 等）；`update()` 为按需局部更新预留。
* **可刷新扩展插槽（`@ui.refreshable_method`）**：子页面无需直接操作外层抽屉 DOM，而是通过重写以下方法声明当前页面对应的抽屉内容（在路由切换时由 `SubpagesManager` 触发 `.refresh()`）：
  * 左侧抽屉三段插槽：`left_drawer_header_toolbar(args)`（顶部工具条）、`left_drawer_content(args)`（主体内容）、`left_drawer_footer_toolbar(args)`（底部工具条）。
  * 右侧抽屉内容插槽：`right_drawer_content(args)`（详情/辅助信息面板）。
  * 顶栏导航插槽：`chrome_header(args)`
  * 底栏内容插槽：`chrome_footer(args)`

### 2.2 嵌套子页面结构（父级 `SubPageBase` + 局部 `SubpagesManager`）

嵌套子页面用于在某个父级子页面内部维护独立的局部路由树（例如 `/demo/products/*` 下的总览、分类与详情），在不重建父级卡片/布局的前提下切换局部视图：

* **父级容器与基座路径推导**：父级页面继承 `SubPageBase`，在 `build(args)` 中通常结合当前路由上下文拼接出局部 `base_path`（如父路径与当前子路径组合），作为子级 `SubpagesManager(base_path=..., show_404=True)` 的根路径。
* **局部路由表与导航闭环**：在 `with SubpagesManager(...) as nested_manager:` 上下文中注册子页面路由（支持静态路径、动态参数如 `/details/{id}` 与默认根路径 `/`）；页内导航按钮应调用 `nested_manager.navigate_to(...)` 使用相对路径跳转，避免触发外层管理器重建父页面。
* **层级与插槽协同**：嵌套子页面本身也是 `SubPageBase` 子类，同样可定义自身的主内容 `build()` 与抽屉插槽；外层顶栏/抽屉等 Chrome 仍由 `root()` 统一托管，严禁在嵌套页面中重复创建顶层布局元素。

### 2.3 顶栏结构（`SPAHeader`）

`SPAHeader` 继承自 `ui.header`，固定在视口顶部并绑定 `spa_state.header_height` 与客户端主题状态，采用**“置顶通知条 + 三列主栏”**的垂直堆叠结构：

* **置顶通知条（`_build_notification_bar`）**：位于顶栏最上方，文本绑定 `spa_state.notification_text`，显隐绑定 `spa_state.unread_count > 0`，并配备一键标记已读按钮（调用 `spa_state.mark_all_as_read`）；外部可通过 `push_notification(message)` 推送新消息。
* **主栏左侧 — 品牌联动区**：与 `ToggleResizableLeftDrawer` 双向联动。当左抽屉折叠（收起）时显示展开按钮与 Logo（`build_header_brand_zone()`），左抽屉展开时自动隐藏，避免品牌标识重复。
* **主栏中间 — 导航菜单区（`nav_zone`）**：使用 `@ui.refreshable_method` 装饰，默认提供占位空间，可由子类重写以挂载顶部导航链接或面包屑。
* **主栏右侧 — 操作区（`right_cta_zone`）**：使用 `@ui.refreshable_method` 装饰，默认集成视觉风格选择器（`ui.select` 切换 `ThemeName`）与暗色模式开关（`DarkToggleButton` 共享 `ui.dark_mode()`），支持子类扩展通知/用户动作。

### 2.4 底栏结构（`SPAFooter`）

`SPAFooter` 继承自 `ui.footer`，固定在视口底部并绑定 `spa_state.footer_height`，结构精简、聚焦状态与辅助信息展示：

* **默认显隐状态**：构造时默认 `visible_by_default=False`（即 `value=False`，初始隐藏），适合常规中后台保持清爽视口，可在需要时通过显隐控制方法或构造参数开启。
* **内容容器与可刷新插槽（`footer_content_zone`）**：底栏内部通过水平行容器承载 `self.footer_content_zone()`，该方法使用 `@ui.refreshable_method` 装饰，默认以 `ui.space()` 占位；子类或自定义底栏类可重写 `footer_content_zone()` 放置版权声明、系统状态、快捷帮助按钮或上下文工具栏。

---

## 3. NiceGUI 4.x 关键约束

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

---

## 4. 应用装配方法

在 `spakit`中，**应用装配**的核心职责是将静态资源、主题系统、单客户端状态、外层持久布局（Chrome）以及根路由管理器按**严格的先后顺序**组装在一起。顺序一旦颠倒，极易引发样式闪烁、未初始化 `AttributeError` 或跨客户端状态串扰。

### 4.1 装配全景与执行阶段划分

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

---

### 4.2 阶段一：服务端全局装配（进程级，仅一次）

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

---

### 4.3 阶段二：客户端会话装配（`root()` 内，每连接一次）

#### Step 1：同步主题与暗色模式实例

在构建任何可见 UI 之前，先调用 `apply_client_theme(get_client_theme())` 为当前客户端的 `<html>` 写入 `theme` 与 `data-theme` 属性，防止首屏闪烁（FOUC）。同时创建**唯一的** `dark_mode = ui.dark_mode()` 实例，后续传递给 `SPAHeader` 与设置菜单共享，避免多处独立实例化导致状态不同步。

#### Step 2：初始化 `SPAState`（单客户端隔离）

通过 `get_spa_state(default_theme=active_theme)` 获取挂载在 `app.storage.client` 中的状态对象，填入品牌 Logo、用户名、头像等初始业务数据。

> **4.x 行为差异**：`app.storage.client` 是服务端内存存储，仅在当前客户端连接存活，整页刷新或服务重启后会重置。若需跨刷新保留用户偏好（如上次选中的主题），应结合 `app.storage.user`（需在 `ui.run()` 中配置 `storage_secret`）做持久化读写。

#### Step 3：装配外层持久布局（严格注意创建顺序）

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

#### Step 4：创建根路由管理器并挂载子应用

在外层布局装配完毕后，创建根级 `SubpagesManager(base_path='', show_404=True)`，先注册各业务子应用路由（如 `/demo` 与 `/demo/{_:path}`），最后注册根路径 `/`。

---

### 4.4 装配阶段常见陷阱与排查

| 现象 | 原因 | 正确做法 |
| --- | --- | --- |
| 顶栏左侧显示「未初始化抽屉」 | `SPAHeader()` 在 `spa_state.current_left_drawer` 赋值之前就被实例化 | 严格保持「先左抽屉并赋值 → 后 `SPAHeader`」的创建顺序 |
| 启动报 `FileNotFoundError: 静态文件目录不存在` | `project_root` 层级算错或环境变量 `SPAKIT_STATIC_DIR` 指向无效路径 | 核对 `main.py` 到项目根目录的 `.parent` 级数，或显式设置 `SPAKIT_STATIC_DIR` |
| 首次加载页面时样式/颜色未生效或闪烁 | `apply_client_theme()` 在创建 UI 之后才调用，或 `init_theme_system()` 未在启动时执行 | 在 `main.py` 顶层完成 `init_theme_system()`，在 `root()` **第一行**执行 `apply_client_theme()` |
| 多用户访问时状态互相覆盖 | 将 `SPAState`、主题或菜单状态写在了模块级全局变量中 | 所有会话级状态与 UI 组件句柄统一通过 `get_spa_state()` 存取（基于 `app.storage.client`） |
| 点击切换亮/暗色时菜单与顶栏按钮不同步 | `SPAHeader` 和设置菜单各自创建了不同的 `ui.dark_mode()` 实例 | 在 `root()` 中创建唯一 `dark_mode = ui.dark_mode()` 并传入两者共享 |

---

## 5. 二次开发实战方法

### 5.1 编写常规子页面与抽屉联动

每个子页面继承 `SubPageBase`，实现 `build(self, args: PageArguments)`。按需重写 4 个 `@ui.refreshable_method` 插槽即可让左右抽屉随页面自动切换内容：

```python
from typing import Optional
from nicegui import ui
from nicegui.page_arguments import PageArguments

from spakit.spa_state import get_spa_state
from spakit.subpage_base import SubPageBase


class OrderDetailPage(SubPageBase):
    async def on_enter(self, args: Optional[PageArguments] = None) -> bool:
        # 路由进入守卫：例如检查订单 ID 是否合法
        order_id = args.path_parameters.get('id') if args else None
        return bool(order_id)

    def build(self, args: PageArguments) -> None:
        order_id = args.path_parameters.get('id', 'N/A')
        spa_state = get_spa_state()
        with ui.card().classes('w-full p-4 gap-2'):
            ui.label(f'订单详情 #{order_id}').classes('text-h5')
            ui.button(
                '展开右侧操作记录',
                icon='history',
                on_click=lambda: spa_state.current_right_drawer.toggle_drawer(),
            )

    @ui.refreshable_method
    def left_drawer_header_toolbar(self, args: Optional[PageArguments] = None) -> None:
        ui.button(icon='refresh', on_click=lambda: ui.notify('刷新订单列表')).props('flat round dense')

    @ui.refreshable_method
    def right_drawer_content(self, args: Optional[PageArguments] = None) -> None:
        with ui.column().classes('gap-2'):
            ui.label('操作审计日志').classes('text-subtitle1 font-bold')
            ui.label('10:00 创建订单').classes('text-sm text-grey-7')
```

**技巧**：
* `args.path_parameters` 获取动态路径参数（如 `/orders/{id}` 中的 `id`）。
* 切换页面时，`SubpagesManager` 会自动刷新左抽屉 3 个插槽和右抽屉内容插槽，并默认收起右抽屉，无需业务代码手动清理。

### 5.2 异步数据加载（避免阻塞与 3 秒超时）

NiceGUI 页面构建默认有 3 秒超时保护。若子页面需要查询数据库或外部接口，应先渲染骨架，再用 `background_tasks.create()` 异步填充：

```python
import asyncio
from nicegui import background_tasks, ui
from nicegui.page_arguments import PageArguments
from spakit.subpage_base import SubPageBase


class AsyncReportPage(SubPageBase):
    def build(self, args: PageArguments) -> None:
        container = ui.column().classes('w-full gap-2')
        with container:
            ui.spinner(size='lg')
            ui.label('正在加载报表数据...').classes('text-grey-7')

        async def load_data() -> None:
            await asyncio.sleep(1.0)  # 替换为真实 await httpx / run.io_bound
            container.clear()
            with container:
                ui.label('月度营收汇总：¥1,280,000').classes('text-h6')

        background_tasks.create(load_data(), name='load-report', context=ui.context.client)
```

### 5.3 定制顶栏、底栏与通知条

* **推送通知**：在任意业务回调中调用 `get_spa_state().add_notification('有新的审批单待处理')`，顶栏置顶通知条会自动显现并更新文案（绑定自 `unread_count` 与 `notification_text`）。
* **重写导航区**：继承 `SPAHeader`，使用 `@ui.refreshable_method` 重写 `nav_zone()` 或 `right_cta_zone()`；同理继承 `SPAFooter` 重写 `footer_content_zone()`。

---

## 6. Header / Footer 与子页面的联动机制

在 `spakit` 框架中，`SPAHeader` / `SPAFooter` 属于**外层持久布局（Chrome）**，而业务视图属于 **`ui.sub_pages` 内部的动态子页面**。两者在生命周期和 DOM 层级上严格分离，因此联动必须通过 **`SPAState`（单客户端状态总线）+ 响应式绑定 + `@ui.refreshable_method` 局部刷新** 来实现，而不能在子页面中直接重新创建 `ui.header` 或 `ui.footer`。

### 6.1 联动架构模型

```text
root() 顶层构建（仅执行一次）
├── SPAHeader  （监听 SPAState 绑定值 & 托管 nav_zone / right_cta_zone）
├── SPAFooter  （监听 SPAState 绑定值 & 托管 footer_content_zone）
├── ToggleResizableLeftDrawer / RightDrawer
└── SubpagesManager (ui.sub_pages)
    └── 当前激活的子页面 SubPageBase
            │
            ├── 写入状态 / 调用方法 ──▶ SPAState (app.storage.client)
            └── 触发刷新 / 显隐切换 ──▶ SPAHeader / SPAFooter
```

### 6.2 三种核心联动机制

#### 机制一：基于 `SPAState` 的响应式绑定（推荐用于值与显隐联动）

适用于**通知条显隐、提示文案、未读数、主题名、用户名、面包屑标题**等轻量级状态变化。绑定属性变化时 NiceGUI 会自动推送到前端，无需手动调用 `.update()`。

* **置顶通知条联动**：`SPAHeader._build_notification_bar` 将通知条的文本与显隐分别绑定到 `spa_state.notification_text` 与 `spa_state.unread_count`。任何子页面只需调用：
  ```python
  spa_state = get_spa_state()
  spa_state.add_notification('数据导出任务已完成')  # Header 通知条自动弹出并更新文字
  ```
* **页面标题 / 副标题联动**：可在 `SPAState` 中扩展 `page_title = BindableProperty()`，在 `SPAHeader` 中使用 `ui.label().bind_text_from(spa_state, 'page_title')`，当 `SubpagesManager` 切换子页面时更新 `spa_state.page_title = instance.subpage_title`。

#### 机制二：通过组件句柄局部刷新（用于动态操作区 / 工具栏联动）

`SPAHeader` 与 `SPAFooter` 暴露了使用 `@ui.refreshable_method` 装饰的插槽方法：
* `SPAHeader.nav_zone()`：顶部导航菜单区
* `SPAHeader.right_cta_zone()`：顶部右侧操作区（主题切换、快捷按钮等）
* `SPAFooter.footer_content_zone()`：底部状态栏/操作区

当子页面需要**动态改变顶栏/底栏内容**时，通过 `spa_state.current_header` / `spa_state.current_footer` 调用对应的 `.refresh()`，或采用与左右抽屉一致的**委托插槽模式**：

```python
# 1. 在 SubPageBase 中预留可选插槽（与 left_drawer_content 同构）
class SubPageBase:
    @ui.refreshable_method
    def chrome_header(self, args: Optional[PageArguments] = None) -> None:
        pass

    @ui.refreshable_method
    def chrome_footer(self, args: Optional[PageArguments] = None) -> None:
        pass

# 2. 在 SPAHeader / SPAFooter 中委托渲染当前激活子页面的插槽
class SPAHeader(ui.header):
    @ui.refreshable_method
    def nav_zone(self) -> None:
        get_spa_state().current_active_subpage.chrome_header()

class SPAFooter(ui.footer):
    @ui.refreshable_method
    def footer_content_zone(self) -> None:
        get_spa_state().current_active_subpage.chrome_footer()

# 3. 在 SubpagesManager._refresh_drawers() 切换子页面时同步刷新
if spa_state.current_header is not None:
    spa_state.current_header.nav_zone.refresh()
if spa_state.current_footer is not None:
    spa_state.current_footer.footer_content_zone.refresh()
```

这样子页面无需直接持有或修改 `SPAHeader`/`SPAFooter` 内部 DOM，只需像重写 `left_drawer_content()` 一样重写自己的 `header_toolbar()` 或 `footer_toolbar()`，路由切换时顶栏与底栏即会自动更新。

#### 机制三：整块显隐联动（用于登录页、全屏大屏等特殊子页）

`SPAFooter` 默认初始化为隐藏（`value=False`），`SPAHeader` 默认显示（`value=True`）。在子页面需要隐藏或显示外层栏时（例如进入 `/login` 登录页隐藏 Header/Drawer/Footer，回到业务页恢复），应在子页面入口或 `SubpagesManager` 路由包装器中**对称控制**显隐：

```python
spa_state = get_spa_state()

# 进入全屏子页 / 登录页：隐藏外层 chrome
if spa_state.current_header:
    spa_state.current_header.set_visibility(False)
if spa_state.current_footer:
    spa_state.current_footer.set_visibility(False)

# 进入普通业务子页：对称恢复显隐（兼容浏览器前进/后退）
if spa_state.current_header:
    spa_state.current_header.set_visibility(True)
if spa_state.current_footer:
    spa_state.current_footer.set_visibility(True)
```

### 6.3 联动方式选型对照

| 联动场景 | 推荐机制 | 关键 API / 状态字段 |
| :--- | :--- | :--- |
| 通知条显隐、文案、未读数、主题名 | `SPAState` 响应式绑定 | `bind_text_from` / `bind_visibility_from` |
| 不同子页在顶栏/底栏展示不同按钮 | 委托插槽 + `@ui.refreshable_method` | `current_active_subpage.chrome_header()` + `.refresh()` |
| 登录页 / 全屏视图隐藏或显示底栏/顶栏 | 路由包装器对称显隐控制 | `set_visibility(True/False)`（或 `.value = True/False`） |
| 子页点击按钮直接推送消息或触发主题切换 | 调用外层组件公开方法 | `spa_state.current_header.push_notification(...)` |

> **关键约束**：无论采用哪种方式，都应确保状态存放在 `app.storage.client` 对应的 `SPAState` 实例中，避免使用模块级全局变量导致多用户会话相互串扰。

---

## 7. SPA 路由构成、注册与管理机制

在 `spakit`中，路由是连接外层持久布局（Chrome）与内部动态视图的神经中枢，由于涉及到**服务端兜底、客户端多级路由匹配、相对/绝对路径拼接以及实例生命周期复用**，路由配置是开发中最容易出错的环节，本节将完整拆解其底层机制与最佳实践。

---

### 7.1 双层路由协同与三级路由树

NiceGUI 4.x SPA 采用**服务端回退 + 客户端路由**的双层机制：

1. **服务端层**：当启动时使用 `ui.run(root, ...)`，所有未匹配显式 `@ui.page` 或 API 的请求，服务端都会统一回退到 `root()` 入口，**无需**手写 `@ui.page('/{_:path}')` 兜底路由。


2. **客户端层**：`root()` 只执行一次，在顶层创建 `SPAHeader`、`SPAFooter`、左右抽屉，并挂载根级 `SubpagesManager`。此后所有页面跳转均在浏览器端由 `SubpagesManager`（继承自 `ui.sub_pages`）无刷新完成。



在大型中后台应用中，推荐采用 **三级路由树** 组织多个业务子应用：

```text
Level 0: main.py (根路由管理器 SubpagesManager, base_path='')
├── '/'                          ──▶ 应用主控制台首页 (_home_builder)
└── '/demo' & '/demo/{_:path}'   ──▶ 挂载 Demo 子应用 (mount_spa_demo)
    │
    Level 1: demo_main.py (子应用管理器 SubpagesManager, base_path='/demo')
    ├── '/demo/'                 ──▶ MainHomePageContent
    ├── '/demo/users'            ──▶ UserListPageContent
    ├── '/demo/users/{id}'       ──▶ UserDetailPageContent
    └── '/demo/products' & '/demo/products/{_:path}' ──▶ ProductSectionContent
        │
        Level 2: demo_nested_subpages.py (嵌套管理器 SubpagesManager, base_path='/demo/products')
        ├── '/demo/products/'              ──▶ AllProductsContent
        ├── '/demo/products/categoryA'     ──▶ ProductCategoryAContent
        └── '/demo/products/details/{id}'  ──▶ ProductDetailsContent

```

---

### 7.2 路由路径规则与注册铁律

`SubpagesManager` 通过 `add_page(path, subpage_builder, subpage_title='', **kwargs)` 注册子页面。注册时必须遵循以下 **3 条铁律**：

1. **具体路由在前，通配/根路由在后**
* 路由按匹配优先级解析。包含通配符（`/{_:path}`）或根路径（`/`）的泛路由**必须放在同级注册列表的最后**，否则会提前拦截更具体的路径。
* 正确顺序示例：
```python
demo_manager.add_page('/users', UserListPageContent, 'users_list')
demo_manager.add_page('/users/{id}', UserDetailPageContent, 'user_detail')
demo_manager.add_page('/products', ProductSectionContent, 'products_section')
demo_manager.add_page('/products/{_:path}', ProductSectionContent, 'products_section_nested')
demo_manager.add_page('/', MainHomePageContent, 'main_home')  # 放最后

```




2. **包含嵌套子路由的父路由必须“双注册”**
* 当某个子页面（如 `ProductSectionContent`）内部还要挂载一层 `SubpagesManager` 时，其**父级管理器**必须同时注册**精确路径**和**通配路径**：
    ```python
    demo_manager.add_page('/products', ProductSectionContent, 'products_section')
    demo_manager.add_page('/products/{_:path}', ProductSectionContent, 'products_section_nested')
    ```

* 缺一不可：漏掉 `/products` 会导致直接访问 `/demo/products` 报 404；漏掉 `/products/{_:path}` 会导致访问 `/demo/products/details/101` 时父级无法命中。

3. **路径参数与剩余路径获取**
* 在子页面 `build(self, args: PageArguments)` 中：
* `args.path`：当前管理器匹配到的相对路径（如 `'/users/1'`）。
* `args.path_parameters`：字典形式的动态参数（如 `{'id': '1'}`）。
* `args.remaining_path`：通配符 `{_:path}` 捕获的剩余子路径。
* `args.query_params`：URL 查询参数（如 `?tab=info`）。
* `args.frame._root_path`：当前所在 `SubpagesManager` 的 `base_path`。

---

### 7.3 路径拼接与导航 API 选型

`SubpagesManager` 内部通过 `_join_path(path)` 将传入的相对路径与自身的 `base_path` 规范化拼接（自动去除多余斜杠），再调用 `ui.navigate.to()`。

| 导航方式 | 示例 | 适用场景 | 注意事项 |
| --- | --- | --- | --- |
| **`manager.navigate_to(相对路径)`** | `demo_manager.navigate_to('/users')` | **首选**。在子应用或嵌套模块内部跳转 | 自动拼接当前 `base_path`，不会写死前缀，也不易引发父级重建 |
| **`ui.link(文本, 完整路径)`** | `ui.link('查看用户 1', '/demo/users/1')` | 静态文本超链接跳转 | 必须写**从根开始的完整路径**（含 `/demo`） |
| **`ui.navigate.to(完整路径)`** | `ui.navigate.to('/login')` | 跨子应用跳转或回到根路由 | 可传 `new_tab=True` 在新标签页打开 |

**嵌套路由导航黄金法则**：
在 `ProductSectionContent` 内部点击按钮切换「分类 A」或「产品详情」时，**必须调用嵌套管理器** `self.nested_product_manager.navigate_to('/categoryA')`（相对路径），而**严禁**调用外层 `demo_manager` 或硬编码跳错层级。

---

### 7.4 实例缓存与异步生命周期守卫

为了避免每次切换路由都重复 `new` 子页面对象、`SubpagesManager` 在 `SPAState` 中按 `route_key = f'{self.base_path}:{path}'` 缓存子页面实例，并通过 `background_tasks.create(..., context=ui.context.client)` 异步执行激活流程：

```text
路由命中 (generic_builder)
   │
   ▼ (background_tasks.create 绑定当前 client 上下文)
1. 若存在上一页且不是当前页 ──▶ await prev_page.on_leave(args)
   └── 返回 False ──▶ 弹出警告提示并拦截离开
   │
2. await instance.on_enter(args)
   └── 返回 False ──▶ 弹出错误提示并拦截进入（如权限校验失败）
   │
3. 更新 SPAState: current_active_subpage = instance, active_subpage_id = ...
   │
4. 执行 instance.build(args)（支持同步或 async def build）并标记 instance.mark_built()
   │
5. 调用 _refresh_drawers(args) 刷新左/右抽屉插槽并自动收起右抽屉

```

> **提示**：由于 4.x 中 `background_tasks.create()` 替代了裸 `asyncio.create_task()`，所有在 `on_enter` / `on_leave` 或 `async def build()` 中发生的异常都会安全路由到 NiceGUI 的客户端异常处理器，不会静默丢失。

---

### 7.5 自定义 404 页面

NiceGUI 4.x 要求继承 `ui.sub_pages`（即 `SubPages`）后通过重写 **`_render_404(self, args: PageArguments)`** 来定制未匹配路径的界面。`SubpagesManager` 已内置默认实现：

```python
def _render_404(self, args: PageArguments) -> None:
    with ui.card().classes('w-full p-8 items-center text-center gap-3'):
        ui.icon('error_outline', size='4rem').classes('text-negative')
        ui.label('404 - 页面未找到').classes('text-h4')
        ui.label(f'请求路径: {args.path}').classes('text-grey-7')
        ui.button('返回首页', on_click=lambda: self.navigate_to('/'))

```

如需定制业务专属 404，继承 `SubpagesManager` 并重写 `_render_404` 即可。

---

### 7.6 常见路由错误排查表

| 错误现象 | 常见原因 | 解决方案 |
| --- | --- | --- |
| **启动或切换时抛 `RuntimeError`** | 在 `ui.sub_pages` 子页内创建了 `ui.header` / `ui.footer` / `ui.left_drawer` / `ui.right_drawer` | 将顶层布局元素移到 `main.py` 的 `root()` 中创建，子页仅通过 `SPAState` 联动 |
| **访问子应用或嵌套页直接 404** | 1. 嵌套父路由未双注册（缺 `/xxx/{_:path}`）<br><br>2. 嵌套管理器的 `base_path` 漏拼了 `args.frame._root_path` | 父级同时注册 `/xxx` 和 `/xxx/{_:path}`；嵌套时使用 `base_path = f'{args.frame._root_path}{args.path}'` |
| **点击 `/users/1` 却渲染了首页** | `/` 根路由或通配路由注册在 `/users/{id}` 之前 | 调整 `add_page()` 顺序，将 `/` 和 `{_:path}` 放在最末尾 |
| **抽屉内容在切换路由时闪动/刷新两次** | 同一个 `SubpagesManager` 实例重复注册了 `on_path_changed` 回调 | 确保 `__init__` 中只调用一次 `self._router.on_path_changed(...)` |
| **浏览器点击“后退”后顶栏/抽屉消失** | 登录页等全屏子页隐藏了 Chrome，但回到常规页时未对称恢复 | 在常规子页构建包装器中统一执行 `set_visibility(True)` 恢复外层栏 |
| **动态路径参数获取报错或为 `None`** | 误用 `args.params` 或键名与 `{id}` 不一致 | 统一使用 `args.path_parameters.get('id')`，确保键名与路由占位符完全一致 |

---

## 8. 主题系统扩展方法

spakit 将主题拆解为四层，按依赖顺序生效：
1. `static/css/themes.css`：定义亮色（`html[theme="..."]`）与暗色（`body.body--dark`）CSS 变量。
2. `static/css/tailwind_override.css`：通过 `@theme inline` 映射 `sys-*` 工具类。
3. `app.colors()`（在 `theme_manager.py` 中）：将 Quasar JS 组件（Dialog、Loading 等）映射到 CSS 变量。
4. `*.default_props()` 与 `quasar_override.css`：统一密度与边框风格，同时克制使用 `!important`，保留组件级 `.classes()` / `.props()` 的覆写空间。

**新增主题只需 3 步**（以 `ocean` 为例）：
1. 在 `theme_manager.py` 的 `ThemeName = Literal['default', 'materialize', 'ocean']` 中增加名称。
2. 在 `static/css/themes.css` 中添加 `html[theme='ocean'], html[data-theme='ocean'] { --primary: #0ea5e9; ... }` 变量块。
3. 在创建 `SPAHeader` 时传入 `available_themes=['materialize', 'default', 'ocean']` 即可在顶栏下拉框中实时切换。

---

## 9. 常见问题速查

| 现象 | 原因 | 解决方案 |
| :--- | :--- | :--- |
| 刷新页面后主题/状态回到默认值 | `app.storage.client` 是内存态，刷新会重建连接 | 在 `root()` 开头调用 `apply_client_theme(get_client_theme())`；需持久化则写入 `app.storage.user` |
| 自定义 404 不生效 | 重写成了旧方法名 `_show_404` | 改为重写 `_render_404(self, args: PageArguments)` |
| 拖拽抽屉时卡顿或丢焦点 | 在 `mousemove` 中误调了 `.refresh()` 或未节流 | 仅更新 `self._props['width']` 并调 `super().update()`；保持 `throttle=0.016` |
| 嵌套页点按钮导致外层卡片闪烁重建 | 误用了顶层路由管理器导航 | 改为调用嵌套管理器自身的 `navigate_to()` |