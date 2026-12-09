## Unreleased

- 将 UI Kit 划分为 Workbench 管理后台体验与 App 用户端体验；两者共享语义色，
  但使用独立的页面结构和 ThemeData。
- 新增 `yeknom_foundation.dart`、`yeknom_workbench.dart` 和
  `yeknom_app.dart` 三个明确入口；`yeknom_ui_kit.dart` 继续保留原有导出与
  `YeknomTheme` 兼容行为。
- 新增 `YeknomWorkbenchTheme` 委托入口，以及独立构建的
  `YeknomAppTheme`、`YeknomAppThemeTokens`。
- 新增 `YeknomAppPage`、`YeknomAppHero`、`YeknomAppCard`、
  `YeknomAppSection`、`YeknomAppActionTile` 和 `YeknomAppSheet`，并在
  UI Kit 中保留 App 用户端体验 API；Catalog 仅预览 Workbench。
- 新增工作台和石墨两套 `YeknomColorPreset` 颜色组合。
- 增加黑曜和午夜两套近黑背景颜色组合。
- 增加一套避免纯白、纯黑表面的 `sage` 护眼颜色组合。
- 新增米灰、雾蓝和豆沙紫构成的 `morandi` 莫兰迪颜色组合，状态色同样低饱和。
- 新增 `pine` 松林、`frost` 雪境、`ink` 纸墨、`sunset` 晚霞、`matcha` 抹茶、
  `burgundy` 酒红、`volt` 电光和 `seaSalt` 海盐八套颜色组合。对 `YeknomColorPreset`
  做穷举 `switch` 的项目需要补上这些分支。
- **移除** `cobalt` 钴蓝、`orchid` 兰紫、`blackberry` 紫黑和 `deepGraphite` 深石墨。
  直接引用未发布版本的项目需要改用其他组合；按名称保存配色的应用应为找不到的名称
  提供默认值。
- `YeknomTheme` 支持独立组合颜色预设与浅色、深色模式。
- 重新设计全部颜色组合的深浅配色：表面更干净，强调色不再使用棕色，状态色更
  鲜明，且彼此可区分、可作文字阅读。**默认工作台配色的色值也随之改变**；需要
  旧配色的项目可传入自定义 `YeknomPalette`。
- Tooltip 改为跟随当前配色。
- 新增 `YeknomField`（可见标签、必填标记和帮助文字）、`YeknomButton.danger` 和
  跨平台等宽字体样式 `YeknomTypography.mono`。
- 优化控件的可读性与状态：复选框不再像单选框，开关开启时填充主色，选项说明文字
  弱于标题，骨架在近黑背景上可见，分段 Tab 的每个选项都有圆角，按钮有清晰的键盘
  焦点边框。
- **控件尺寸有调整**：按钮统一为 36 高，输入框、按钮和说明文字的字号增大，状态徽标
  改为胶囊形，`YeknomRadii.compact` 由 8 改为 6，对话框移除顶部色条。
- 重做 Catalog 的基础页和控件页：颜色按用途分组并可点击复制，控件按类别筛选并展示
  加载、错误和禁用状态；修复鼠标经过页面滚动条时的异常。
- 重做 Catalog 的总览页和状态页：总览改为可操作的示例应用和页面入口，状态页覆盖空、
  加载、错误和成功，并说明使用时机与文案写法；切换页面时标题不再上下跳动。
- Catalog 增加颜色组合切换和即时预览。
- 重新设计 Logo 与 Catalog 应用图标：三块组件拼成立方体，接缝构成字母 Y；旧版归档在
  `brand/archive/v4`。
- Toast 未显式配置颜色时跟随当前语义色，并保留静态颜色覆盖能力。
- 改善低强调文字对比度及短窗口下的 Catalog 侧栏滚动。
- 新增统一风格的 `YeknomListCard`、`YeknomDropdown`、`YeknomDialog` 和
  `YeknomDialogAction`，覆盖交互状态、表单校验、响应式布局和危险操作。
- 新增 `YeknomCheckbox`、`YeknomCheckboxTile`、`YeknomRadioGroup`、
  `YeknomRadio` 和 `YeknomRadioTile`，补齐复选与单选表单控件。
- 重绘 `YeknomSegmentedTabs` 为紧凑轨道式 Tab，以单一选中填充强化层级，
  并补齐悬停、焦点、禁用和横向滚动状态。
- 重绘 `YeknomSwitch` 为紧凑状态灯式开关，并让 `YeknomSwitchTile` 复用同一
  控件，统一轨道、滑块、焦点和禁用状态。
- 补齐交互组件的样式透传、禁用态、拖动、键盘与读屏语义、窄窗口溢出回归
  覆盖，并保持 Flutter 3.32.1 兼容。
- Catalog 总览页交互示例改用 `YeknomTextField`、`YeknomSegmentedTabs` 和
  `YeknomButton`，与组件页保持一致。

## 0.3.0

- 将 `toast` 1.0.1 的 Overlay 通知能力迁入 UI Kit，新增 `YeknomToast`。
- 保留 `Toast` 兼容 API，现有调用方迁移依赖后无需改写调用代码。
- Catalog 增加普通、成功、警告和错误 Toast 的交互示例。

## 0.2.4

- `YeknomSearchField` 透传输入文本样式，便于紧凑工具栏保持现有字号。

## 0.2.3

- `YeknomButton` 同时支持 `label` 和 Material 风格的 `child` 参数，便于等价迁移现有按钮。

## 0.2.2

- `YeknomIconButton` 透传尺寸、密度、颜色和布局参数，并允许无 tooltip 的装饰性按钮。

## 0.2.1

- `YeknomSwitch` 透传 `materialTapTargetSize`，便于保持紧凑工具栏布局。

## 0.2.0

- 增加可在 macOS 与 Web 独立运行的组件 Catalog example。
- 增加输入框、搜索框、按钮、图标按钮、Switch、分段 Tab、Skeleton 和 loading 组件。
- 增加统一的 Switch 主题。

## 0.1.0

- 提供浅色与深色 `YeknomPalette`、完整 Material 3 `YeknomTheme`。
- 提供 surface、section header、status badge、state view、info row 和 icon frame。
- 增加主题映射、交互、语义和窄布局测试。
