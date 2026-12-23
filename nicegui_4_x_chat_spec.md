# NiceGUI 4.x Web Chat Specification 

> **目标框架版本**：NiceGUI 4.x（Python / FastAPI + WebSocket + Vue 3 / Quasar）。
> **默认架构倾向**：**SPA 优先（Single Page Application）**，默认采用 `ui.run(root)` + `ui.sub_pages` 客户端路由构建中后台与多视图应用。

## 0. 对话平台工作协议（AI 助手必读）

你在当前对话中**无法访问用户的本地项目目录，也无法直接运行代码**。每次协助用户开发 NiceGUI 4.x 应用时，必须严格遵守以下工作方式：

1. **优先基于本规范作答**：直接遵循下文第 1–6 节的硬约束、4.x 行为变更、SPA 优先架构与反模式黑名单，不要凭旧版（2.x / 3.x）记忆猜测 API。
2. **默认提供 SPA 架构方案**：除非用户明确要求传统多页（Multi-Page `@ui.page`）或极简一次性脚本，否则**默认采用 `ui.sub_pages` 的 SPA 方案**（将公共 `header`/`drawer`/`footer` 放在外层，通过 `AppLayout` 或客户端存储维护会话级布局与状态）。
3. **按需在线检索官方文档**：当你不确定某个组件的参数签名、默认值、事件名称或高阶用法时，**请先查阅第 7 节的「在线文档检索目录」**，使用平台的网页检索/浏览能力访问对应的 `https://nicegui.io/documentation/...` 页面（NiceGUI 官网原生支持返回 Markdown）。若平台不支持联网检索，请**明确告知用户**需要核对的文档 URL，避免编造 API。
4. **一次性交付完整可运行代码**：优先提供**最小完整、可直接复制运行**的示例（含 `import`、SPA 根布局与 `ui.run()` 守卫）；多文件方案需明确标出文件路径与依赖关系，并主动提醒关键的 4.x 行为约束。

## 1. 核心铁律与 NiceGUI 4.x 关键变更

### 1.1 第一铁律：Python 优先（Everything is Python）

优先使用 `ui.*` 元素、`.classes()`（Tailwind CSS / Quasar 工具类）、`.props()`（Quasar 组件属性）和 `.style()`。**仅在 Python API 无法覆盖时**，才使用 `ui.run_javascript()`、`ui.add_css()` 或 `ui.add_head_html()`。

### 1.2 NiceGUI 4.x 必查行为变更（替代 3.x 旧假设）

| 维度 | 4.x 正确行为 / 规范 | 易错旧写法 |
| :--- | :--- | :--- |
| **`ui.input` 清空值** | 清空后值为 `''`（空字符串），判空用 `if not value:`（`ui.number` 和 `ui.select` 仍保持 `None`） | `if input.value is None:` |
| **`ui.number` 格式化** | `format='%.2f'` 仅控制显示；`precision=2` 控制数值精度舍入 | 误以为 `format` 会自动四舍五入底层数值 |
| **阻塞任务取消与关停** | `run.io_bound()` / `run.cpu_bound()` 在取消或关停时抛出 `asyncio.CancelledError` | 期望返回 `None` |
| **多进程 `cpu_bound` 守卫** | 默认启动方式为 `'spawn'`；为避免 worker 重复导入 NiceGUI 占用内存，使用 `if not multiprocessing.current_process().name.startswith('NiceGUIWorker'):` 包裹 NiceGUI 代码 | 仅依赖 `if __name__ == '__main__':`（在 `reload=True` 下不足以防护） |
| **元素 DOM ID** | 格式为 `ng-<id>`（如 `ng-12`） | 硬编码依赖旧格式 `c12` |
| **3D / 地图动态创建** | 在事件回调或定时器中创建自定义 `Object3D` 或自定义 `Layer` 时，必须置于 `with scene:` / `with leaflet:` 内，否则抛出 `RuntimeError` | 直接写 `on_click=scene.box` 或在回调外直接实例化 |
| **`ui.run()` 网络配置** | 默认 `host='0.0.0.0'`（`native=True` 时 `'127.0.0.1'`），默认 `port=8080`；必须显式传参 | 依赖已忽略且会告警的 `NICEGUI_HOST` / `NICEGUI_PORT` 环境变量 |
| **`storage_secret` 作用** | 用于 `app.storage.user` 和 `app.storage.browser`；`client` / `tab` 为服务端内存存储 | 误以为 `storage_secret` 控制所有存储持久化 |

## 2. 架构与心智模型（防架构级 Bug）

1. **后端优先 & 单进程单事件循环**
   * 栈结构：`Python / FastAPI` → `WebSocket (Socket.IO)` → `Vue 3 / Quasar`。
   * 单 uvicorn worker 异步运行；设置 `workers > 1` 或 `WEB_CONCURRENCY > 1` 会抛出 `ValueError`。
2. **无虚拟 DOM，重建有成本**
   * 删除重建元素会销毁客户端 Vue 组件，丢失焦点、滚动位置与客户端状态。
   * **简单值变化**：原地修改（`.set_text()`、`.set_value()`、`.visible = False` 或数据绑定）。
   * **局部区域整体刷新**：优先使用 `@ui.refreshable` / `@ui.refreshable_method`（可配合 `ui.state()`）；仅在需要精细控制部分重建时使用 `container.clear()` + `with container:`。
3. **禁止模块级可变状态**
   * 模块级变量在单进程内被**所有用户和标签页共享**。SPA 中每用户/每会话的布局实例与活跃对象应存储在 `app.storage.client` 或 `dataclass` / Pydantic 模型中。
4. **页面构建作用域与 3 秒超时**
   * 根页面函数（`root`）或 `@ui.page` 函数在**每次完整页面加载时仅执行一次**，状态或子路由变化不会重跑根函数。
   * 默认 `response_timeout=3.0` 秒。耗时 DB/API 查询应在页面/子页构建内用 `background_tasks.create()` 异步加载，先渲染骨架/spinner，完成后原地更新或刷新。
5. **槽栈（Slot Stack）与 Outbox 批处理**
   * `with element:` 将默认槽压入任务局部栈，创建顺序决定父子关系。创建后不能靠普通赋值改变父节点（需使用 `.move()` 或重建）。
   * 同一回调内的多次 UI 变更会自动通过 Outbox 合并发送，无需手动批量发送。

## 3. 异步、后台任务与阻塞隔离

* **绝不阻塞事件循环**：异步回调或 WebSocket 路径中禁止 `time.sleep()`、`requests.get()` 或重度 CPU 计算。
  * **异步 I/O**：优先用 `httpx.AsyncClient`、`aiofiles`、`asyncio.sleep()`。
  * **同步阻塞 I/O**：`await run.io_bound(fn, *args, **kwargs)`（线程池）。
  * **CPU 密集计算**：`await run.cpu_bound(fn, *args, **kwargs)`（进程池，参数与返回值须可 picklable，传模块级函数而非 lambda/闭包）。
* **后台协程**：严禁使用裸 `asyncio.create_task()` / `asyncio.ensure_future()`（可能被 GC 取消且吞掉异常）。统一使用：
  ```python
  from nicegui import background_tasks
  background_tasks.create(my_coro(), name='task-name', context=ui.context.client)
  ```
  传入 `context=`（容器或 `ui.context.client`）可让任务内创建的元素落入对应容器，并将异常路由至页面级 `ui.on_exception`。
* **定时器**：周期或延迟任务优先使用 `ui.timer(interval, callback, once=..., active=...)`。在 SPA 中，外层创建的定时器在子路由切换期间会保持存活。

## 4. 状态存储、数据绑定与事件规范

### 4.1 存储选型表（SPA 重点标注）

| 存储对象 | 作用域 | 生命周期 / 持久化 | 典型场景 |
| :--- | :--- | :--- | :--- |
| **`app.storage.client`** | **单客户端连接（SPA 核心）** | 内存；**子路由切换保持存活**，整页刷新丢失 | **`AppLayout.current()`、活跃会话对象、跨子页共享的临时状态** |
| `app.storage.tab` | 单浏览器标签页 | 内存；刷新可保留，关标签丢失 | 标签页步骤/草稿状态 |
| `app.storage.user` | 单用户（需 `storage_secret`） | 持久化（Cookie 关联） | 用户偏好、主题、登录态相关数据 |
| `app.storage.browser` | 单浏览器（需 `storage_secret`） | 签名 Cookie（初始请求外只读） | 浏览器级只读会话标识 |
| `app.storage.general` | 全局所有用户 | 磁盘持久化 | 站点配置、全局计数器 |
| 函数局部变量 | 单次页面/子页构建 | 离开子页或刷新即销毁 | 单个子页的临时视图变量 |

### 4.2 响应式绑定

* 常用方法：`.bind_value*`、`.bind_text*`、`.bind_visibility*`、`.bind_content*`、`.bind_source*`（支持 `forward` / `backward` 转换函数与嵌套键元组路径）。
* 进阶工具：`binding.BindableProperty`、`@binding.bindable_dataclass`、`ObservableList` / `ObservableDict`、自定义 `Event`。
* 自定义 JSON 序列化：通过 `from nicegui import json; json.register_type(BaseModel, BaseModel.model_dump)` 注册（不可覆盖原生已支持类型）。

### 4.3 事件绑定差异（高频易错点）

* **构造函数参数 vs 实例方法名不同**：
  * 值变更：构造函数 `on_change=handler`；实例方法 **`.on_value_change(handler)`**（不是 `.on_change()`）。
  * 按钮点击：构造函数 `on_click=handler`；实例方法 `.on_click(handler)`。
* **静默赋值**：`elem.value = x` 会触发变更回调；`elem.set_value(x)` **不会**触发。
* **通用 DOM / Vue 事件**：`.on('event_name', handler, args, throttle=..., debounce=...)`。

## 5. SPA 优先：工程结构、路由与样式规范

### 5.1 SPA 推荐工程结构（默认）

```text
my_app/
├── main.py              # 仅负责服务端装配：静态/媒体文件注册、页面发现、ui.run(root, ...)
├── layout.py            # AppLayout 类：托管 header/drawer/footer、sub_pages 路由表、鉴权与显隐切换
├── models/
│   ├── __init__.py      # 统一导出模型
│   └── auth.py          # AuthSession / UserData 等 dataclass 或 Pydantic 模型
├── pages/               # 子页面模块（按内容命名，避免泛化为 page.py）
│   ├── home/
│   │   ├── __init__.py  # 仅做导出（from .home import HomePage）
│   │   └── home.py      # 实际页面类/构建函数（支持 async def build()）
│   ├── settings/
│   │   ├── __init__.py
│   │   └── settings.py
│   └── login/
│       └── login.py     # 作为 sub_pages 子路由挂载，而非独立 @ui.page
├── components/          # 跨子页可复用的 @ui.refreshable 或组件函数
├── static/
│   ├── css/
│   │   └── app.css      # 全局变量、暗色模式覆盖、全宽布局修正
│   └── js/
│       └── app.js       # 仅在 Python API 不足时使用的少量脚本
└── tests/               # pytest + nicegui.testing.User
```

* **`__init__.py` 保持极简**：只负责导出模块公共符号（`__all__`），防止循环依赖。
* **避免全局 UI 引用**：通过 `AppLayout.current()` 将布局实例挂在 `app.storage.client` 中，确保多用户严格隔离。

### 5.2 SPA 双层路由机制与约束（`ui.run(root)` + `ui.sub_pages`）

1. **服务端兜底 + 客户端路由协同**：
   * 传递 `root` 函数给 `ui.run(root, ...)` 时，未匹配显式 `@ui.page` 的路径会由服务端回退到 `root`，再由前端 `ui.sub_pages` 匹配对应子页，**无需**编写 `@ui.page('/{_:path}')` 兜底路由。
   * 路由优先级：显式 `@ui.page` / FastAPI API 路由 → 内部 `/_nicegui/*` 路由 → `root` SPA 入口。
2. **顶层布局元素硬约束**：
   * **`ui.header`、`ui.left_drawer`、`ui.right_drawer`、`ui.footer` 严禁嵌套在 `ui.sub_pages` 内部**（会引发 `RuntimeError`），必须创建在 `root` / `AppLayout.build()` 的顶层。
3. **登录页与路由守卫模式**：
   * **登录页作为子路由**：将 `'/login'` 放进 `ui.sub_pages` 路由表，确保登录/登出不触发整页刷新，`app.storage.client` 连续存活。
   * **显隐对称恢复**：在 `build_login_page()` 中调用 `layout.hide()` 隐藏 `header`/`drawer`；在**每一个常规子页的 builder 开头**调用 `layout.show()`，以正确处理浏览器“后退”按钮从登录页返回时的布局恢复。
   * 权限/登录校验优先放在 `AppLayout` 或子页 builder 包装器中统一拦截。
4. **嵌套与动态路由**：
   * 支持路径参数 `'/user/{id}'`、查询参数/片段（通过 `PageArguments` 类型注解获取 `args.path`、`args.parameters`、`args.query_params`、`args.fragment`）。
   * 可在局部区域使用嵌套 `ui.sub_pages`，或通过 `router.add(path, builder)` 动态注册。
   * 需要自定义 404 界面时，继承 `from nicegui.elements.sub_pages import SubPages` 并重写 `_render_404()`。

### 5.3 SPA 标准骨架代码模板

```python
from nicegui import app, ui

class AppLayout:
    def __init__(self) -> None:
        self.header: ui.header | None = None
        self.drawer: ui.left_drawer | None = None

    @classmethod
    def current(cls) -> 'AppLayout':
        if 'layout' not in app.storage.client:
            app.storage.client['layout'] = cls()
        return app.storage.client['layout']

    def show_chrome(self) -> None:
        if self.header:
            self.header.set_visibility(True)
        if self.drawer:
            self.drawer.set_visibility(True)
            self.drawer.show()

    def hide_chrome(self) -> None:
        if self.header:
            self.header.set_visibility(False)
        if self.drawer:
            self.drawer.set_visibility(False)
            self.drawer.hide()

    def _wrap(self, builder):
        async def runner(*args, **kwargs):
            self.show_chrome()
            result = builder(*args, **kwargs)
            if hasattr(result, '__await__'):
                await result
        return runner

    def build(self) -> None:
        self.header = ui.header().classes('items-center justify-between')
        with self.header:
            ui.button(icon='menu', on_click=lambda: self.drawer.toggle()).props('flat round color=white')
            ui.label('NiceGUI SPA').classes('text-lg font-bold')

        self.drawer = ui.left_drawer().classes('bg-grey-1')
        with self.drawer:
            ui.button('首页', on_click=lambda: ui.navigate.to('/')).props('flat align=left').classes('w-full')
            ui.button('登录页', on_click=lambda: ui.navigate.to('/login')).props('flat align=left').classes('w-full')

        ui.sub_pages({
            '/': self._wrap(lambda: ui.label('首页内容').classes('p-4')),
            '/login': self._build_login,
        }).classes('w-full')

    def _build_login(self) -> None:
        self.hide_chrome()
        with ui.column().classes('w-full items-center justify-center p-8'):
            ui.card().classes('w-96 p-6')

def root() -> None:
    AppLayout.current().build()

if __name__ in {'__main__', '__mp_main__'}:
    ui.run(root, title='NiceGUI SPA', port=8080, show=False)
```

### 5.4 SPA 样式、全宽布局与主题规范

* **样式优先级**：`.classes()`（Tailwind / Quasar）优先 → `.props()`（Quasar 属性） → `app.colors(...)` / `ui.colors(...)` 自定义语义色 → `.style()` / 外置 CSS。
* **全宽布局修正（SPA 必备）**：NiceGUI/Quasar 的默认内容容器可能带有宽度上限，仪表盘/中后台 SPA 推荐通过外置 `static/css/app.css` 或 `ui.add_css()` 放开全宽：
  ```css
  .nicegui-content,
  .nicegui-sub-pages,
  .q-page,
  .q-page-container {
      width: 100% !important;
      max-width: 100% !important;
  }
  .nicegui-sub-pages > * {
      width: 100%;
  }
  ```
* **主题变量与暗色模式**：推荐在 `app.css` 中定义 `:root` CSS 变量与 `.body--dark` 覆盖，配合 Tailwind `dark:` 前缀及 `ui.dark_mode()` 切换。
* **静态与流媒体资源**：优先使用 `app.add_static_files` / `app.add_static_file` / `app.add_media_files` / `app.add_media_file`。
* **代码风格约定**：单引号字符串、优先 f-string、避免可变默认参数（用 `None` 替代 `[]`/`{}`）、用 `contextlib.suppress()` 替代空 `except: pass`、用 `logging` 替代调试 `print()`。

## 6. 反模式黑名单（严禁生成）

| 场景 | 严禁写法（反模式） | 正确写法 |
| :--- | :--- | :--- |
| SPA 布局嵌套 | 在 `ui.sub_pages` 子页内创建 `ui.header` / `ui.left_drawer` / `ui.footer` | 将顶层布局元素放在 `root` / `AppLayout` 顶层并管理显隐 |
| SPA 路由兜底 | 手写 `@ui.page('/{_:path}')` 配合 `ui.sub_pages` | 使用 `ui.run(root, ...)` 的原生回退机制 |
| SPA 登录跳转 | 把 `/login` 写成独立 `@ui.page('/login')` 导致客户端内存状态丢失 | 将 `'/login'` 作为 `ui.sub_pages` 子路由并调用 `hide_chrome()` |
| 样式 / 显隐 / 剪贴板 | `ui.run_javascript(...)` 修改样式、显隐或剪贴板 | `.classes()` / `.visible = False` / `await ui.clipboard.write(...)` |
| 样式化下载链接 | `ui.html('<a href=... style=...>')` | `ui.button('Download').props('href=/dl tag=a unelevated color=primary')` |
| 页面背景色 | `ui.add_head_html('<style>body{...}</style>')` | `ui.query('body').classes('bg-grey-2')` |
| 异步后台任务 | `asyncio.create_task(...)` / `asyncio.ensure_future(...)` | `background_tasks.create(...)` |
| 异步中同步阻塞 | `time.sleep(...)` / `requests.get(...)` | `await asyncio.sleep(...)` / `await httpx` / `await run.io_bound(...)` |
| 环境变量配端口 | `NICEGUI_PORT=8113` | `ui.run(port=int(os.environ.get('PORT', 8080)))` |
| `ui.input` 判空 | `if input.value is None:` | `if not input.value:` |
| `ui.aggrid` 传 JS 函数 | `{'valueFormatter': 'params => ...'}`（缺少 `:` 前缀） | `{':valueFormatter': 'params => ...'}` |

## 7. 在线文档检索目录（指引 AI 精准查文档）

> **在线总入口**：
> * 最新 `llms.txt`（随主分支更新）：`https://nicegui.io/llms.txt`
> * 官方文档首页：`https://nicegui.io/documentation`
> * 以下页面均可直接按 URL 检索，返回 Markdown 格式文档。

### 7.1 文本与多媒体（Text & Media）
* 分类总览：`https://nicegui.io/documentation/section_text_elements` | `https://nicegui.io/documentation/section_audiovisual_elements`
* 常用元素：
  * `ui.label`：`https://nicegui.io/documentation/label`
  * `ui.markdown`：`https://nicegui.io/documentation/markdown`
  * `ui.html`：`https://nicegui.io/documentation/html`
  * `ui.code`：`https://nicegui.io/documentation/code`
  * `ui.codemirror`：`https://nicegui.io/documentation/codemirror`
  * `ui.mermaid`：`https://nicegui.io/documentation/mermaid`
  * `ui.chat_message`：`https://nicegui.io/documentation/chat_message`
  * `ui.log`：`https://nicegui.io/documentation/log`
  * `ui.image` / `ui.interactive_image`：`https://nicegui.io/documentation/image` | `https://nicegui.io/documentation/interactive_image`
  * `ui.audio` / `ui.video`：`https://nicegui.io/documentation/audio` | `https://nicegui.io/documentation/video`
  * `ui.icon` / `ui.avatar` / `ui.badge` / `ui.chip`：`https://nicegui.io/documentation/icon` | `https://nicegui.io/documentation/avatar` | `https://nicegui.io/documentation/badge` | `https://nicegui.io/documentation/chip`

### 7.2 输入与交互控件（Controls）
* 分类总览：`https://nicegui.io/documentation/section_controls`
* 常用元素：
  * `ui.button` / `ui.dropdown_button` / `ui.fab`：`https://nicegui.io/documentation/button` | `https://nicegui.io/documentation/dropdown_button` | `https://nicegui.io/documentation/fab`
  * `ui.input` / `ui.textarea` / `ui.number`：`https://nicegui.io/documentation/input` | `https://nicegui.io/documentation/textarea` | `https://nicegui.io/documentation/number`
  * `ui.select` / `ui.radio` / `ui.toggle` / `ui.checkbox` / `ui.switch`：`https://nicegui.io/documentation/select` | `https://nicegui.io/documentation/radio` | `https://nicegui.io/documentation/toggle` | `https://nicegui.io/documentation/checkbox` | `https://nicegui.io/documentation/switch`
  * `ui.slider` / `ui.range` / `ui.knob` / `ui.rating`：`https://nicegui.io/documentation/slider` | `https://nicegui.io/documentation/range` | `https://nicegui.io/documentation/knob` | `https://nicegui.io/documentation/rating`
  * `ui.date` / `ui.date_input` / `ui.time` / `ui.time_input`：`https://nicegui.io/documentation/date` | `https://nicegui.io/documentation/date_input` | `https://nicegui.io/documentation/time` | `https://nicegui.io/documentation/time_input`
  * `ui.upload` / `ui.input_chips` / `ui.editor`：`https://nicegui.io/documentation/upload` | `https://nicegui.io/documentation/input_chips` | `https://nicegui.io/documentation/editor`

### 7.3 布局、导航与浮层（Layout & Navigation）
* 分类总览：`https://nicegui.io/documentation/section_page_layout`
* 常用元素：
  * `ui.sub_pages`（**SPA 核心**）：`https://nicegui.io/documentation/sub_pages`
  * `ui.row` / `ui.column` / `ui.grid` / `ui.card`：`https://nicegui.io/documentation/row` | `https://nicegui.io/documentation/column` | `https://nicegui.io/documentation/grid` | `https://nicegui.io/documentation/card`
  * `ui.expansion` / `ui.scroll_area` / `ui.splitter`：`https://nicegui.io/documentation/expansion` | `https://nicegui.io/documentation/scroll_area` | `https://nicegui.io/documentation/splitter`
  * `ui.header` / `ui.footer` / `ui.left_drawer` / `ui.right_drawer`：`https://nicegui.io/documentation/header` | `https://nicegui.io/documentation/footer` | `https://nicegui.io/documentation/drawer`
  * `ui.tabs` / `ui.stepper` / `ui.carousel` / `ui.pagination`：`https://nicegui.io/documentation/tabs` | `https://nicegui.io/documentation/stepper` | `https://nicegui.io/documentation/carousel` | `https://nicegui.io/documentation/pagination`
  * `ui.dialog` / `ui.menu` / `ui.popup` / `ui.context_menu` / `ui.tooltip`：`https://nicegui.io/documentation/dialog` | `https://nicegui.io/documentation/menu` | `https://nicegui.io/documentation/popup` | `https://nicegui.io/documentation/context_menu` | `https://nicegui.io/documentation/tooltip`
  * `ui.notify` / `ui.notification`：`https://nicegui.io/documentation/notification`

### 7.4 数据展示、图表与 3D/地图（Data & Charts）
* 分类总览：`https://nicegui.io/documentation/section_data_elements`
* 常用元素：
  * `ui.table`：`https://nicegui.io/documentation/table`
  * `ui.aggrid`：`https://nicegui.io/documentation/aggrid`
  * `ui.tree` / `ui.json_editor`：`https://nicegui.io/documentation/tree` | `https://nicegui.io/documentation/json_editor`
  * `ui.echart`：`https://nicegui.io/documentation/echart`
  * `ui.plotly`：`https://nicegui.io/documentation/plotly`
  * `ui.pyplot` / `ui.line_plot` / `ui.uplot`：`https://nicegui.io/documentation/pyplot` | `https://nicegui.io/documentation/line_plot` | `https://nicegui.io/documentation/uplot`
  * `ui.scene`（Three.js）：`https://nicegui.io/documentation/scene`
  * `ui.leaflet`：`https://nicegui.io/documentation/leaflet`

### 7.5 核心机制、样式、事件与测试（Core Mechanics）
* **数据绑定与刷新**：
  * 绑定总览：`https://nicegui.io/documentation/section_binding_properties`
  * `ui.refreshable`：`https://nicegui.io/documentation/refreshable`
  * `app.storage`：`https://nicegui.io/documentation/storage`
* **事件与定时器**：
  * 通用事件 `.on()`：`https://nicegui.io/documentation/generic_events`
  * `ui.keyboard`：`https://nicegui.io/documentation/keyboard`
  * `ui.timer`：`https://nicegui.io/documentation/timer`
* **样式与配置部署**：
  * 样式总览：`https://nicegui.io/documentation/section_styling_appearance`
  * 页面与路由 / 部署总览：`https://nicegui.io/documentation/section_configuration_deployment`
  * `ui.run` / `ui.run_with`：`https://nicegui.io/documentation/run`
* **测试**：
  * 测试总览：`https://nicegui.io/documentation/section_testing`
  * `User` fixture：`https://nicegui.io/documentation/user`
  * `Screen` fixture：`https://nicegui.io/documentation/screen`