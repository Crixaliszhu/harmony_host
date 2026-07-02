# ypho 鸿蒙常用组件与 UI 规范指南

本文档聚焦 `ypho` 鸿蒙原生项目中的公共组件与 UI 规范，目标是回答：

- `common/uicomponents` 这层到底承担什么职责
- 哪些 UI 适合抽公共组件，哪些不适合
- 页面里常见的标题栏、空态、失败态、Loading、弹窗、列表组件应该怎么用
- 新增页面时，UI 层有哪些推荐约定

约束范围：

- 只讲鸿蒙原生公共组件与 UI 组织
- 结合 `ypho` 真实组件实现说明
- 不展开跨端容器中的 UI 细节

---

## 1. 先给结论

`ypho` 的公共 UI 体系大致可以理解成：

```text
Page
-> Feature 业务组件
-> common/uicomponents 公共组件
-> resources 公共资源
```

其中：

- 页面负责业务布局与交互编排
- 业务组件负责场景化 UI
- 公共组件负责可复用的基础 UI 能力

一个简单判断标准是：

- 只在一个业务页里使用，且强业务语义
  - 放 feature 内
- 多个页面可复用，且语义较通用
  - 放 `common/uicomponents`

---

## 2. 公共组件层在哪里

路径：

- [common/uicomponents](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents)

关键目录：

- `components`
- `pages`
- `constants`
- `resources`

典型文件：

- [TitleBarView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/TitleBarView.ets)
- [FailureLayout.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/FailureLayout.ets)
- [EmptyLayout.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/EmptyLayout.ets)
- [LoadingLayout.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/LoadingLayout.ets)
- [PureDialog.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/dialog/PureDialog.ets)
- [PageListView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/list/page_list/PageListView.ets)
- [ExpandText.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/text/ExpandText.ets)

---

## 3. common/uicomponents 的职责边界

这一层更适合承载以下内容：

- 标题栏
- 空态
- 失败态
- loading
- 列表基础容器
- 通用对话框
- 通用文本处理组件
- 图片/视频预览
- 状态栏占位

不太适合放：

- 某个业务独有的复杂卡片
- 依赖多个业务数据域的组件
- 需要理解大量业务上下文才能复用的 UI

一句话概括：

- `common/uicomponents` 更偏“基础 UI 能力层”，不是“所有组件都往里堆”的公共杂物层

---

## 4. 标题栏组件怎么设计

典型文件：

- [TitleBarView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/TitleBarView.ets)

### 4.1 它为什么是一个好样板

这个组件具备几个很好的特征：

- 参数边界清晰
- 默认行为合理
- 支持自定义插槽
- 不强耦合某个业务模块

它支持：

- 左侧默认返回
- 标题文案
- 中间自定义内容
- 右侧自定义内容

### 4.2 它体现出的设计原则

#### 原则 1：默认可用

即便页面只传一个标题，它也能直接用。

#### 原则 2：特殊页面可扩展

通过：

- `@BuilderParam centerBuilderParam`
- `@BuilderParam rightBuilderParam`

允许页面按需扩展。

#### 原则 3：组件内置兜底逻辑

如果页面不传 `onBackClick`，就默认：

- `YPRouter.pop()`

这能减少页面重复代码。

---

## 5. 状态组件：空态、失败态、Loading

这类组件是公共组件层里最值得统一的部分。

### 5.1 FailureLayout

文件：

- [FailureLayout.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/FailureLayout.ets)

它负责的语义很纯粹：

- 告诉用户加载失败
- 提供重试动作

优点是：

- 视觉表达统一
- 重试交互统一
- 页面里不需要重复写失败布局

适用场景：

- 网络加载失败页
- 列表首屏失败
- 配置加载失败

### 5.2 EmptyLayout

文件：

- [EmptyLayout.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/EmptyLayout.ets)

它支持：

- 自定义图片
- 自定义文案
- 可选按钮
- 可选按钮事件

这是一种比较实用的通用空态组件写法，因为空态的可变量往往只有：

- 图
- 文案
- 按钮文案
- 按钮动作

### 5.3 LoadingLayout

文件：

- [LoadingLayout.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/LoadingLayout.ets)

它使用了：

- `Canvas`
- Lottie 动画

说明项目对 Loading 不是简单静态图，而是统一了更完整的加载体验。

这个组件也体现了一个重要点：

- 带资源或动画的公共组件，要在 `aboutToDisappear` 做释放

它在销毁时会：

- `this.animationItem?.destroy(...)`

这对动画类组件非常重要。

---

## 6. 列表组件怎么设计

典型文件：

- [PageListView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/list/page_list/PageListView.ets)

### 6.1 它解决了什么问题

很多页面都需要：

- 下拉刷新
- 上拉加载更多
- 首屏加载
- 空态/失败态衔接
- 列表滚动监听

如果每个页面都自己写，会非常容易分叉。

`PageListView` 就是在做这件事情：

- 把分页列表行为做成可复用基础容器

### 6.2 它的设计特点

它没有直接把数据源写死，而是通过：

- `@BuilderParam listContent`

让外部传内容。

也支持：

- 自定义头部
- 自定义尾部
- 外部共享加载状态
- 外部控制 scroller

这是很典型的“基础列表容器”设计：

- 控制交互框架
- 不控制具体业务 item

### 6.3 什么时候应该用 PageListView

适合：

- 具备分页加载语义的列表页
- 有统一下拉/上拉行为的业务列表

不适合：

- 一次性静态小列表
- 完全自定义滚动交互、和通用分页模型差异特别大的页面

---

## 7. 文本类组件怎么设计

典型文件：

- [ExpandText.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/text/ExpandText.ets)

### 7.1 它解决了什么问题

多行文本在业务里经常会出现：

- 收起时限制行数
- 点击展开全文
- 再点击收起

`ExpandText` 把这一整套逻辑封装起来了。

### 7.2 它值得学习的点

#### 点 1：参数设计完整

支持：

- 原始文本
- 最大行数
- 字体大小
- 字体颜色
- 展开按钮颜色
- 是否允许收起

#### 点 2：性能有考虑

它根据场景决定是否倒序遍历文本计算，说明组件不是只追求功能，还兼顾了计算性能。

#### 点 3：行为封装完整

页面使用时不需要自己再管理：

- 截断文本
- 展开文案
- 收起文案
- 测量换行

这类组件非常适合沉淀到公共层。

---

## 8. 对话框组件怎么设计

典型文件：

- [PureDialog.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/dialog/PureDialog.ets)

### 8.1 它的设计方式

`PureDialog` 通过：

- `@Link visible`

让弹窗显示状态和外部页面联动。

并通过：

- `CustomDialogController`

来控制实际打开和关闭。

### 8.2 这种设计的优点

- 页面只关心 `visible`
- 组件内部处理弹窗控制器细节
- 支持确定/取消回调
- 支持点空白关闭、返回键关闭等行为配置

### 8.3 什么时候适合做成这种公共弹窗

适合：

- 标准确认弹窗
- 统一样式的提醒弹窗
- 不依赖复杂业务内容的对话框

如果弹窗完全强业务化，且内容结构差异很大，更适合仍然留在业务模块。

---

## 9. 状态栏与安全区处理

典型文件：

- [StatusBarView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/StatusBarView.ets)

### 9.1 它解决的问题

鸿蒙页面里经常需要处理：

- 状态栏高度占位
- 顶部内容避让

`StatusBarView` 的做法很直接：

- 画一条高度等于状态栏高度的占位线

虽然简单，但非常实用。

### 9.2 推荐做法

凡是顶部布局容易受状态栏影响的页面，建议：

- 用统一工具或公共组件处理
- 不要每个页面自己硬编码顶部高度

---

## 10. 点击防抖怎么做

典型文件：

- [DebounceClick.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/DebounceClick.ets)

### 10.1 它解决什么问题

防止：

- 用户连续快速点击
- 重复提交
- 重复打开页面
- 重复弹窗

### 10.2 使用建议

在这些场景里特别适合用：

- 提交按钮
- 支付按钮
- 跳转按钮
- 只允许触发一次的重要操作

对于需要非常灵敏的交互，比如列表普通点按，不一定要默认上防抖。

---

## 11. 资源文件怎么配合公共组件

公共资源路径主要在：

- [common/uicomponents/src/main/resources](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/resources)

常见结构：

- `base/element`
- `base/media`
- `base/profile`
- `zh_CN/element`
- `en_US/element`

### 11.1 公共组件资源命名建议

从现有资源看，建议继续沿用这种风格：

- 带模块前缀
  - `ui_components_...`
- 或明确语义
  - `ic_failure`
  - `recruitment_ic_empty_search`

命名最好做到：

- 一眼看出用途
- 不和业务资源冲突

### 11.2 文案与多语言

如果组件文案会在多个页面复用，且后续可能国际化，优先考虑抽资源，而不是硬编码在每个业务组件里。

不过当前项目里也存在部分组件直接写中文文案的情况，后续如果做统一治理，可以逐步收敛。

---

## 12. 页面里什么时候该抽公共组件

一个很实用的判断标准：

### 应该抽公共组件

当一个 UI 满足下面多数条件时：

- 多个页面都可能用
- 业务语义弱
- 参数边界清晰
- 视觉和交互能统一

例如：

- 标题栏
- 空态
- 失败态
- loading
- 通用对话框
- 折叠文本

### 不一定该抽公共组件

当一个 UI：

- 强绑定某业务模型
- 强依赖某业务数据结构
- 离开当前页面就几乎不可复用

更适合先留在业务模块。

---

## 13. 页面里什么时候只抽业务组件

比如某个页面里有：

- 招工卡片
- 某行业筛选条
- 某角色特有的工具条

这类通常更适合：

- 抽到 `feature_xxx/components`

而不是直接放进 `common/uicomponents`。

原因是：

- 这类组件虽然“也能复用”
- 但复用语境仍然局限在某个业务域

过早放到 common，反而会把公共层变重。

---

## 14. UI 规范建议：组件参数设计

从现有组件看，比较推荐的参数设计方式是：

### 14.1 简单值用 `@Prop`

适合：

- 标题
- 图片
- 文案
- 颜色
- margin

### 14.2 必填依赖显式标注

适合：

- 当前组件必须由外部传入的对象
- 外部共享的状态对象

### 14.3 复杂自定义区域用 `@BuilderParam`

例如标题栏的中间区域、右侧区域。

### 14.4 事件统一后缀命名

建议继续沿用：

- `onClick`
- `onConfirm`
- `onCancel`
- `handleReload`

这种容易直观理解的命名。

---

## 15. UI 规范建议：组件内部行为

### 15.1 默认行为要合理

例如标题栏默认返回，失败页默认只有重试入口。

### 15.2 生命周期内资源要释放

尤其是：

- 动画
- 监听
- 定时器
- dialog controller 关联内容

### 15.3 不要让公共组件依赖重业务对象

公共组件尽量依赖：

- 基础数据类型
- 小型配置对象
- callback

而不是依赖整个业务仓库或复杂领域模型。

---

## 16. UI 规范建议：样式统一

从现有实现看，可以总结出几个继续遵守的方向：

### 16.1 通用状态组件尽量统一尺寸和语义

例如：

- 空态图尺寸
- 失败页按钮样式
- Loading 容器尺寸

### 16.2 颜色优先走资源

能使用：

- `$r('app.color.xxx')`

的地方，优先不要硬编码颜色。

### 16.3 顶部/底部安全区统一处理

优先走：

- `WindowUtil`
- `StatusBarView`

不要在各页面里各写一套 magic number。

---

## 17. 列表页的推荐 UI 结构

对普通列表页，建议尽量形成统一套路：

```text
Page
├── TitleBar / NavBar
├── 筛选或搜索区（可选）
├── PageListView 或列表容器
├── Empty / Failure / Loading 状态
└── 底部操作区（可选）
```

如果已经具备分页语义，优先评估是否能复用：

- `PageListView`

这样后面：

- 下拉刷新
- 上拉加载
- 滚动监听

都会更一致。

---

## 18. 弹窗页和普通页面的 UI 差异

弹窗类 UI 更建议关注：

- 显示/关闭状态单一可控
- 遮罩行为明确
- 返回键行为明确
- 点击外部区域是否关闭明确

`PureDialog` 的实现就是一个很好的基础模板。

普通页面更关注：

- 布局结构
- 状态切换
- 生命周期
- 列表与内容组织

不要把“弹窗控制方式”和“普通页面组织方式”混在一起。

---

## 19. 新增公共组件的推荐步骤

如果你准备往 `common/uicomponents` 新增一个组件，建议按这个顺序来：

### 第一步：先判断它是否真的足够通用

问自己三个问题：

1. 是否至少两个页面会复用
2. 是否不强依赖某业务对象
3. 是否能抽成稳定参数接口

### 第二步：先定义最小参数集

不要一开始把十几个参数全暴露出去。

优先只保留：

- 必要展示参数
- 必要交互回调

### 第三步：给它合理默认值

让组件能“少传也能用”。

### 第四步：把资源放到公共资源目录

包括：

- 图片
- 文案
- profile

### 第五步：补一个简单预览或示例用法

像 `EmptyLayout`、`FailureLayout` 这种就很适合做预览示例。

---

## 20. 一句话总结

`ypho` 的鸿蒙公共 UI 层，核心不是“把所有组件都塞进 common”，而是沉淀那些跨页面复用、参数边界清晰、视觉与交互都值得统一的基础组件能力；页面开发时应优先复用标题栏、状态组件、列表容器、通用对话框和文本组件，再把强业务部分留在各自 feature 模块中。
