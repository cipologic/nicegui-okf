---
type: reference
title: "图表与可视化"
description: "ECharts、Plotly、Matplotlib、line_plot、uPlot 与 3D 场景。"
owner: "lotusroot"
tags: [charts, visualization]
timestamp: 2026-12-22T00:00:00Z
---

# 图表与可视化

```python
# ECharts（多功能，多数图表类型的良好默认）
ui.echart({
    'xAxis': {'type': 'category', 'data': ['Mon', 'Tue', 'Wed']},
    'yAxis': {'type': 'value'},
    'series': [{'type': 'bar', 'data': [120, 200, 150]}],
})
# 从 pyecharts Chart 对象：
# ui.echart.from_pyecharts(pyecharts_chart)

# Plotly
import plotly.graph_objects as go
fig = go.Figure(go.Bar(x=['A', 'B'], y=[1, 2]))
plot = ui.plotly(fig)
# 直接驱动 plotly.js 而非重发整个 figure（对流式/实时数据高效）：
plot.run_plot_method('extendTraces', {'x': [[3]], 'y': [[5]]}, [0])  # 向 trace 0 追加一个点

# Matplotlib / pyplot
with ui.pyplot(figsize=(6, 4)) as plot:
    import matplotlib.pyplot as plt
    plt.plot([1, 2, 3], [4, 5, 6])

# 实时折线图（对流式数据高效）
with ui.line_plot(n=50, update_every=5) as plot:
    plot.push(x_value, [y1, y2])

# uPlot（大型或流式时间序列的快速 canvas 图表；data = [x, y1, y2, ...]）
plot = ui.uplot({'series': [{}, {'label': 'y', 'stroke': 'red'}]},
                [[0, 1, 2], [3, 1, 2]])  # 更新时保留用户的 x 缩放（keep_zoom=True）
plot.data = [[0, 1, 2, 3], [3, 1, 2, 4]]

# 3D 场景（Three.js）
with ui.scene() as scene:  # polar_grid=(radius, sectors, rings) 用于圆形地板（自 3.19 起）
    scene.sphere().move(x=1)
    scene.box().material('#ff0000')
    scene.cone().rotate(1.57, 0, 0, order='XYZ')  # order（自 3.19 起）：小写（默认 'xyz'）= 固定世界轴，
                                                  # 大写 = 对象自身旋转轴，类似 THREE.Euler
scene.zoom_enabled = False  # 还有 rotate_enabled / pan_enabled（自 4.2 起）：切换相机控制，可绑定
# 对象：box、sphere、cylinder、ring、plane、cone、torus、capsule、lathe、extrusion、line、polyline、curve、
# quadratic_bezier_tube、point_cloud、text、text3d、texture、gltf、stl、group、spot_light、axes_helper
# （plane、cone、torus、capsule、lathe 和 polyline 自 3.19 起；polyline 支持逐顶点颜色和 dashed=True）
```

### 自定义 Three.js 对象（自 3.16 起）

继承 `Object3D` 并配对同级 JS 模块。`component=` 路径相对于 Python 文件解析——无需手动注册。`super().__init__(...)` 参数按位置转发给 JS 工厂；`self.run_method('<name>', *args)` 分派到组件实例上的同名方法。

```python
# pulsing_sphere.py
from nicegui.elements.scene import Object3D

class PulsingSphere(Object3D, component='pulsing_sphere.js'):
    def __init__(self, radius: float = 1.0) -> None:
        super().__init__(radius)
    def set_scale(self, s: float):
        self.run_method('set_scale', s)
```

```js
// pulsing_sphere.js — 默认导出一个类
import { THREE } from "nicegui-scene";

export default class PulsingSphere {
  mesh;
  // 或：create_geometry(...) 返回普通 BufferGeometry
  create_mesh(radius) {
    this.mesh = new THREE.Mesh(
      new THREE.SphereGeometry(radius, 32, 16),
      new THREE.MeshPhongMaterial({ transparent: true }),
    );
    return this.mesh;
  }
  set_scale(s) { this.mesh.scale.set(s, s, s); }
  // 可选钩子：apply_material({ color, opacity, side })、created()
}
```

使用 `create_geometry(...args)` 只返回 `THREE.BufferGeometry`——框架将其包装在 `MeshPhongMaterial` 中，内置 `material()` / `scale()` / `move()` 控制自动工作；向 `super().__init__()` 传入 `wireframe=True` 则渲染为线段。当需要保留 mesh 句柄用于自己的方法时使用 `create_mesh(...args)`。

在事件处理器和定时器中，在 `with scene:` 内创建自定义对象，否则会抛出 `RuntimeError`（自 4.0 起）；自定义 `Layer` 子类和 `with leaflet:` 同理。因此，写 `on_click=lambda: scene.box()` 而非 `on_click=scene.box`。

可选生命周期钩子（框架仅在定义时调用）：`apply_material({ color, opacity, side })` 覆盖默认材质处理（对含多个子 mesh 的组/GLTF 有用），`created()` 在场景创建 mesh 后运行。

### 相关
- [元素参考：数据与图表](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/data-charts-ai.md)
- [元素参考：高级](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/advanced-ai.md)