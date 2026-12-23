---
type: reference
title: "SPA 路由构成、注册与管理"
description: "双层路由协同、三级路由树、路径规则与注册铁律、路径拼接与导航 API 选型、实例缓存与异步生命周期守卫、自定义 404。"
owner: "lotusroot"
tags: [spakit, routing, subpages]
timestamp: 2026-12-23T00:00:00Z
---

# SPA 路由构成、注册与管理机制

在 `spakit` 中，路由是连接外层持久布局（Chrome）与内部动态视图的神经中枢，由于涉及到**服务端兜底、客户端多级路由匹配、相对/绝对路径拼接以及实例生命周期复用**，路由配置是开发中最容易出错的环节。

## 双层路由协同与三级路由树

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

## 路由路径规则与注册铁律

`SubpagesManager` 通过 `add_page(path, subpage_builder, subpage_title='', **kwargs)` 注册子页面。注册时必须遵循以下 **3 条铁律**：

### 铁律 1：具体路由在前，通配/根路由在后

路由按匹配优先级解析。包含通配符（`/{_:path}`）或根路径（`/`）的泛路由**必须放在同级注册列表的最后**，否则会提前拦截更具体的路径。

```python
demo_manager.add_page('/users', UserListPageContent, 'users_list')
demo_manager.add_page('/users/{id}', UserDetailPageContent, 'user_detail')
demo_manager.add_page('/products', ProductSectionContent, 'products_section')
demo_manager.add_page('/products/{_:path}', ProductSectionContent, 'products_section_nested')
demo_manager.add_page('/', MainHomePageContent, 'main_home')  # 放最后
```

### 铁律 2：包含嵌套子路由的父路由必须"双注册"

当某个子页面（如 `ProductSectionContent`）内部还要挂载一层 `SubpagesManager` 时，其**父级管理器**必须同时注册**精确路径**和**通配路径**：

```python
demo_manager.add_page('/products', ProductSectionContent, 'products_section')
demo_manager.add_page('/products/{_:path}', ProductSectionContent, 'products_section_nested')
```

缺一不可：漏掉 `/products` 会导致直接访问 `/demo/products` 报 404；漏掉 `/products/{_:path}` 会导致访问 `/demo/products/details/101` 时父级无法命中。

### 铁律 3：路径参数与剩余路径获取

在子页面 `build(self, args: PageArguments)` 中：

- `args.path`：当前管理器匹配到的相对路径（如 `'/users/1'`）。
- `args.path_parameters`：字典形式的动态参数（如 `{'id': '1'}`）。
- `args.remaining_path`：通配符 `{_:path}` 捕获的剩余子路径。
- `args.query_params`：URL 查询参数（如 `?tab=info`）。
- `args.frame._root_path`：当前所在 `SubpagesManager` 的 `base_path`。

## 路径拼接与导航 API 选型

`SubpagesManager` 内部通过 `_join_path(path)` 将传入的相对路径与自身的 `base_path` 规范化拼接（自动去除多余斜杠），再调用 `ui.navigate.to()`。

| 导航方式 | 示例 | 适用场景 | 注意事项 |
| --- | --- | --- | --- |
| **`manager.navigate_to(相对路径)`** | `demo_manager.navigate_to('/users')` | **首选**。在子应用或嵌套模块内部跳转 | 自动拼接当前 `base_path`，不会写死前缀，也不易引发父级重建 |
| **`ui.link(文本, 完整路径)`** | `ui.link('查看用户 1', '/demo/users/1')` | 静态文本超链接跳转 | 必须写**从根开始的完整路径**（含 `/demo`） |
| **`ui.navigate.to(完整路径)`** | `ui.navigate.to('/login')` | 跨子应用跳转或回到根路由 | 可传 `new_tab=True` 在新标签页打开 |

**嵌套路由导航黄金法则**：在 `ProductSectionContent` 内部点击按钮切换「分类 A」或「产品详情」时，**必须调用嵌套管理器** `self.nested_product_manager.navigate_to('/categoryA')`（相对路径），而**严禁**调用外层 `demo_manager` 或硬编码跳错层级。

## 实例缓存与异步生命周期守卫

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

## 自定义 404 页面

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

### 相关
- [常见路由错误排查](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/routing-pitfalls-ai.md)
- [嵌套子页面结构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/nested-subpages-ai.md)
- [应用装配方法](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/assembly-ai.md)
- [NiceGUI 页面与路由](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/pages-routing-ai.md)