---
type: concept
title: "Header/Footer 与子页面联动机制"
description: "SPAHeader/SPAFooter 属外层持久布局，业务视图属动态子页面；联动通过 SPAState 响应式绑定 + @ui.refreshable_method 局部刷新实现。"
owner: "lotusroot"
tags: [spakit, linkage, chrome, subpage]
timestamp: 2026-12-23T00:00:00Z
---

# Header/Footer 与子页面联动机制

在 `spakit` 框架中，`SPAHeader` / `SPAFooter` 属于**外层持久布局（Chrome）**，而业务视图属于 **`ui.sub_pages` 内部的动态子页面**。两者在生命周期和 DOM 层级上严格分离，因此联动必须通过 **`SPAState`（单客户端状态总线）+ 响应式绑定 + `@ui.refreshable_method` 局部刷新** 来实现，而不能在子页面中直接重新创建 `ui.header` 或 `ui.footer`。

## 联动架构模型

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

## 三种核心联动机制

### 机制一：基于 `SPAState` 的响应式绑定（推荐用于值与显隐联动）

适用于**通知条显隐、提示文案、未读数、主题名、用户名、面包屑标题**等轻量级状态变化。绑定属性变化时 NiceGUI 会自动推送到前端，无需手动调用 `.update()`。

- **置顶通知条联动**：`SPAHeader._build_notification_bar` 将通知条的文本与显隐分别绑定到 `spa_state.notification_text` 与 `spa_state.unread_count`。任何子页面只需调用：
  ```python
  spa_state = get_spa_state()
  spa_state.add_notification('数据导出任务已完成')  # Header 通知条自动弹出并更新文字
  ```
- **页面标题 / 副标题联动**：可在 `SPAState` 中扩展 `page_title = BindableProperty()`，在 `SPAHeader` 中使用 `ui.label().bind_text_from(spa_state, 'page_title')`，当 `SubpagesManager` 切换子页面时更新 `spa_state.page_title = instance.subpage_title`。

### 机制二：通过组件句柄局部刷新（用于动态操作区 / 工具栏联动）

`SPAHeader` 与 `SPAFooter` 暴露了使用 `@ui.refreshable_method` 装饰的插槽方法：

- `SPAHeader.nav_zone()`：顶部导航菜单区
- `SPAHeader.right_cta_zone()`：顶部右侧操作区（主题切换、快捷按钮等）
- `SPAFooter.footer_content_zone()`：底部状态栏/操作区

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

### 机制三：整块显隐联动（用于登录页、全屏大屏等特殊子页）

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

## 联动方式选型对照

| 联动场景 | 推荐机制 | 关键 API / 状态字段 |
| :--- | :--- | :--- |
| 通知条显隐、文案、未读数、主题名 | `SPAState` 响应式绑定 | `bind_text_from` / `bind_visibility_from` |
| 不同子页在顶栏/底栏展示不同按钮 | 委托插槽 + `@ui.refreshable_method` | `current_active_subpage.chrome_header()` + `.refresh()` |
| 登录页 / 全屏视图隐藏或显示底栏/顶栏 | 路由包装器对称显隐控制 | `set_visibility(True/False)`（或 `.value = True/False`） |
| 子页点击按钮直接推送消息或触发主题切换 | 调用外层组件公开方法 | `spa_state.current_header.push_notification(...)` |

> **关键约束**：无论采用哪种方式，都应确保状态存放在 `app.storage.client` 对应的 `SPAState` 实例中，避免使用模块级全局变量导致多用户会话相互串扰。

### 相关
- [顶栏结构 SPAHeader](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-header-ai.md)
- [底栏结构 SPAFooter](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-footer-ai.md)
- [子页面契约 SubPageBase](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/subpage-base-ai.md)
- [NiceGUI 绑定系统](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/bindings-ai.md)
- [NiceGUI 存储作用域](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/storage-scopes-ai.md)