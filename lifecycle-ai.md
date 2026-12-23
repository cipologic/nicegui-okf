---
type: reference
title: "全局应用与生命周期"
description: "启动/关闭钩子、自定义 FastAPI 路由、中间件与 ui.run 标志。"
owner: "lotusroot"
tags: [lifecycle, app, ui.run]
timestamp: 2026-12-22T00:00:00Z
---

# 全局应用与生命周期

```python
from nicegui import app, ui

# 启动 / 关闭钩子
app.on_startup(async_function)
app.on_shutdown(async_function)
app.on_connect(handler)         # 新客户端连接
app.on_disconnect(handler)      # 客户端断开
app.on_exception(handler)       # 未处理异常（任何上下文）；每页对应：ui.on_exception
app.on_page_exception(handler)  # @ui.page 构建器内抛出的未处理异常
app.on_delete(handler)          # @ui.page 客户端实例正在删除（每页拆卸）

# 与 NiceGUI 并存的自定义 FastAPI 路由
@app.get('/api/data')
async def get_data():
    return {'value': 42}

# 通过 NiceGUI 一等辅助函数提供静态 / 媒体文件
# （优先于 app.mount(StaticFiles(...))——它们尊重 URL 前缀和每请求头）
app.add_static_files('/static', 'path/to/static_dir')   # 整个目录
app.add_static_file(local_file='path/to/file.png', url_path='/icon.png')
app.add_media_files('/media', 'path/to/videos')         # 可流式（Range 请求支持）
app.add_media_file(local_file='path/to/clip.mp4', url_path='/clip.mp4')

# 中间件（FastAPI 透传）——认证、CORS、请求日志的标准模式
from starlette.middleware.base import BaseHTTPMiddleware
app.add_middleware(BaseHTTPMiddleware, dispatch=auth_dispatch)

# 运行——最相关标志（所示值为示例；默认值在注释中）
ui.run(
    host='0.0.0.0',                  # 默认：'0.0.0.0'，或 native 模式下 '127.0.0.1'
    port=8080,                       # 默认：8080，或 native 模式下随机端口；在此设置——
                                     # NICEGUI_HOST/NICEGUI_PORT 环境变量是内部的，被忽略并警告（自 3.17 起）
    title='My App',                  # 默认：'NiceGUI'；可按页覆盖
    favicon='🚀',                    # 默认：None（NiceGUI 图标）；emoji、本地图像路径、http(s) URL、data URL 或内联 SVG
    dark=None,                       # 默认：False；None = 跟随系统
    language='en-US',                # 默认：None（Quasar 元素语言）
    storage_secret='my-secret',      # 默认：None；app.storage.user 和 app.storage.browser 需要
    root=None,                       # 默认：None；根页面函数（自 3.0 起）
    viewport='width=device-width, initial-scale=1',   # 这也是默认值
    reload=True,                     # 默认：True；文件变化自动重载（仅开发）
    show=False,                      # 默认：True，即自动打开浏览器
    reconnect_timeout=3.0,           # 默认：3.0；客户端重连宽限期
    binding_refresh_interval=0.1,    # 默认：0.1；绑定拉循环间隔，提高以降低 CPU
    tailwind=True,                   # 默认：True；禁用以丢弃 Tailwind 运行时
    unocss=None,                     # 默认：None；'mini'/'wind3'/'wind4' 使用 UnoCSS 而非 Tailwind（自 3.7 起）
    prod_js=True,                    # 默认：True；生产压缩的 Vue/Quasar 包
    fastapi_docs=False,              # 默认：False；True 暴露 /docs、/redoc、/openapi.json
    endpoint_documentation='none',   # 默认：'none'；这些文档列出哪些路由（'internal'/'page'/'all'）
    markdown=False,                  # 默认：False；实验性：向 agent 提供你自己的页面为 Markdown
                                     # （Accept: text/markdown，或识别的 agent UA）；按页覆盖 via @ui.page(markdown=...)
    # 原生桌面窗口（pywebview）——旗舰离线模式：
    native=False,                    # 默认：False；True 打开原生窗口而非浏览器
    window_size=(1024, 768),         # 默认：None；隐含 native=True
    fullscreen=False,                # 默认：False；隐含 native=True
    frameless=False,                 # 默认：False；隐含 native=True
    # 技术预览：无需端口转发的临时公共 URL
    on_air=None,                     # 默认：None；True 为匿名隧道，或设备令牌字符串
)

# 将 NiceGUI 挂载到现有 FastAPI 应用内，而非使用 ui.run()
# （例如 NiceGUI 是更大 API 服务的一部分时）
from fastapi import FastAPI
fastapi_app = FastAPI()

@ui.page('/admin')
def admin():
    ui.label('Admin UI')

ui.run_with(fastapi_app, mount_path='/gui', storage_secret='…')
# `uvicorn module:fastapi_app`——NiceGUI 挂载在 /gui，FastAPI 路由共存。
```

### 相关
- [架构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/architecture-ai.md)
- [项目结构](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/project-structure-ai.md)