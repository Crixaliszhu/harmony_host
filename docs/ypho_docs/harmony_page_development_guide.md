# ypho 鸿蒙页面开发实战指南

本文档面向已经看过基础文档、准备开始在 `ypho` 写页面的同学，重点回答：

- 在 `ypho` 里，一个鸿蒙页面通常怎么组织
- 页面文件、组件、ViewModel、数据层之间怎么配合
- 路由参数怎么接、返回结果怎么带回去
- 新增一个页面时，一般应该按什么套路写

约束范围：

- 只讲鸿蒙原生页面开发
- 优先结合 `ypho` 现有页面样例
- 先不展开跨端页面容器

---

## 1. 先记住 ypho 页面的基本套路

在 `ypho` 里，一个比较完整的原生页面，通常会拆成这几层：

```text
Page
├── routerEntry
├── 页面自身状态 @Local / @Param / @Require
├── ViewModel
├── 页面生命周期
├── build()
├── 子组件
└── 数据交互 / 路由回传
```

你可以把它理解成：

- `Page`
  - 负责页面结构与交互编排
- `ViewModel`
  - 负责状态驱动与业务逻辑
- `Component`
  - 负责可复用 UI
- `Data`
  - 负责接口、本地存储、数据加工

---

## 2. 先看三个真实样例

为了建立直觉，先抓三个代表性页面：

- 登录页
  - [LoginPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_login/src/main/ets/pages/tel_login/LoginPage.ets)
- 招工首页
  - [RecruitHomePage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_home_page/RecruitHomePage.ets)
- 筛选页
  - [RecruitFilterPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_filter_page/RecruitFilterPage.ets)

这三个页面分别代表了三类很常见的页面形态：

- 表单交互页
- 复杂首页容器页
- 选择器/结果回传页

---

## 3. 页面文件一般怎么起手

`ypho` 中的页面文件，通常先写一个 builder 入口：

```ts
@Builder
export function routerEntry() {
  XxxPage()
}
```

这个写法在多个页面里都能看到，例如：

- [LoginPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_login/src/main/ets/pages/tel_login/LoginPage.ets)
- [RecruitFilterPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_filter_page/RecruitFilterPage.ets)

然后再声明页面主体：

- `@Component`
- 或 `@ComponentV2`

从 `ypho` 当前项目习惯看：

- 新页面更常见的是 `@ComponentV2`

---

## 4. 页面状态怎么放

### 4.1 页面本地状态

页面自身会把和 UI 强相关的状态放在：

- `@Local`

例如 [LoginPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_login/src/main/ets/pages/tel_login/LoginPage.ets) 中有：

- `@Local canLogin`
- `@Local isProtocolChecked`
- `@Local alertText`
- `@Local formattedPhone`
- `@Local sendButtonTitle`

这类状态适合：

- 是否可点击
- 文案展示
- 输入框回显
- 当前 loading / 透明度 / 展开折叠

### 4.2 从外部传进来的参数

页面对外部依赖，通常会用：

- `@Param`
- `@Require`

例如 [RecruitHomePage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_home_page/RecruitHomePage.ets) 中：

- `@Require @Param recruitHomeBridge?: RecruitHomeBridge`

这表示：

- 页面依赖一个外部传入对象
- 且这个依赖在当前页面语义里比较重要

### 4.3 页面私有字段

不需要响应式刷新的字段，通常直接用普通成员变量，例如：

- ViewModel
- Controller
- Timer
- 常量
- 只读工具类实例

比如登录页里：

- `private viewModel: LoginViewModel = new LoginViewModel()`
- `timer?: number`
- `private readonly loginButtonID = 'loginBtn'`

---

## 5. 页面生命周期怎么用

`ypho` 页面里最常用的是：

- `aboutToAppear()`
- `aboutToDisappear()`

### 5.1 aboutToAppear 适合做什么

适合做：

- 订阅监听
- 初始化桥接引用
- 注册 emitter
- 页面曝光点埋点
- 初始数据加载触发

例如 [RecruitHomePage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_home_page/RecruitHomePage.ets)：

- 订阅 ViewModel listener
- 注入 `recruitHomeBridge`
- 注册 `emitter.on('SearchBarAnimation', ...)`

### 5.2 aboutToDisappear 适合做什么

适合做：

- 取消订阅
- 释放桥接引用
- 注销 emitter
- 停止计时器

同样在 `RecruitHomePage` 里，会对应：

- `this.vm.unSubListener()`
- `this.recruitHomeBridge?.updateViewModule?.(undefined, undefined)`
- `emitter.off('SearchBarAnimation')`

一个很重要的经验是：

- `aboutToAppear` 做了什么，`aboutToDisappear` 最好成对释放

---

## 6. build() 应该怎么组织

### 6.1 先写整体结构，再拆子组件

`ypho` 中较成熟的页面，通常不会把所有 UI 都堆在一个超长 `build()` 里，而是：

1. 先在页面里搭整体骨架
2. 再把大块 UI 拆成独立组件

例如 [RecruitFilterPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_filter_page/RecruitFilterPage.ets)：

- 顶部导航栏
  - `FilterNavBar`
- 左侧分类菜单
  - `FilterCategoryMenu`
- 右侧选项区域
  - `FilterOptionArea`
- 底部按钮栏
  - `FilterBottomBar`

这类页面很适合这样拆，因为：

- 结构清晰
- 组件边界明显
- 单个组件更好测试和重构

### 6.2 容器布局的常见套路

在 `ypho` 中最常见的布局容器有：

- `Column`
- `Row`
- `RelativeContainer`
- `Stack`

可以粗略这样理解：

- `Column`
  - 纵向主结构
- `Row`
  - 横向分栏
- `RelativeContainer`
  - 相对定位布局
- `Stack`
  - 叠层内容

例如：

- `RecruitHomePage` 用 `RelativeContainer` 做首页顶层布局
- `RecruitFilterPage` 用 `Column + Row` 做经典“上下 + 左右分栏”页面

### 6.3 build 里不要塞太多业务判断

一个很有用的经验是：

- `build()` 负责“如何展示”
- 复杂逻辑尽量前移到 ViewModel 或辅助方法

比如 `RecruitFilterPage` 虽然有 loading / failed / success 三态，但它只做：

- 根据 `vm.uiState.loadingState` 分支渲染

而真正的数据准备是：

- `loadData()`
- `vm.restoreSelections(...)`

---

## 7. ViewModel 在 ypho 里怎么配合页面

### 7.1 ViewModel 的角色

`ViewModel` 在 `ypho` 里通常承担：

- 页面数据请求
- 页面状态更新
- 业务事件处理
- 页面逻辑聚合

典型例子：

- [MainViewModel.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry/src/main/ets/vm/MainViewModel.ets)

这个类负责：

- 初始化配置
- 监听用户信息变化
- 判断是否展示角色选择
- 判断是否跳验真页
- 订阅和取消订阅业务监听

它明显不是 UI 组件，而是“页面业务控制器”。

### 7.2 页面与 ViewModel 的边界

推荐边界可以这样记：

- 页面
  - 关心如何展示
  - 关心何时触发事件
- ViewModel
  - 关心事件发生后应该做什么
  - 关心状态如何改变

例如登录页：

- 点击“获取验证码”
  - 页面负责按钮点击和前置校验
- 真正发验证码
  - `viewModel.sendSmsCode(...)`

### 7.3 不要让页面直接拼太多业务流程

如果一个页面开始出现下面这些信号，通常就该考虑下沉到 ViewModel：

- 多个异步请求串联
- 多分支状态流转
- 页面退出前后有复杂副作用
- 逻辑被多个页面共用

---

## 8. 页面参数怎么接

### 8.1 推荐先定义参数类型

在 `ypho` 中，比较推荐的做法是先定义当前页面的参数结构。

例如 [RecruitFilterPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_filter_page/RecruitFilterPage.ets)：

```ts
interface RecruitFilterRouterParams {
  occIds?: (number | string)[]
  scene?: string
  previousFilter?: RecruitFilterEntity
  sortText?: string
  isPartTime?: boolean
  isNearby?: boolean
  nearbyAddress?: string
}
```

这样做的好处是：

- 页面需要什么参数一眼可见
- 调用方也更容易对齐
- 后续改参数时不容易混乱

### 8.2 在 onReady 中读取参数

这类 `NavDestination` 页面，推荐在：

- `.onReady((context) => { ... })`

里读取参数。

同样在筛选页里：

```ts
const params = context.pathInfo.param as RecruitFilterRouterParams | undefined
```

然后保存到页面本地字段里。

这种做法的优点是：

- 参数读取时机固定
- build 过程中不需要反复读上下文
- 页面初始化逻辑更集中

---

## 9. 页面回传结果怎么做

这一点在 `ypho` 里很常见，特别是：

- 选择器页
- 弹窗页
- 编辑页

### 9.1 页面返回值的推荐方式

使用：

- `SysRouter.pop(true, result)`

例如 [RecruitFilterPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_filter_page/RecruitFilterPage.ets) 中：

- 点击确认后 `SysRouter.pop(true, entity)`

这里的 `entity` 就是要回传给上个页面的结果。

### 9.2 什么时候适合用回传

适合以下类型页面：

- 选择地区
- 选择筛选项
- 选择职业
- 选择时间
- 编辑资料并返回结果

不太适合把所有跨页面通信都做成回传，尤其是：

- 全局状态型数据
- 长生命周期共享数据

这种更适合走：

- ViewModel
- 数据层
- 本地缓存

---

## 10. 页面中的异步加载与三态 UI

`ypho` 里的很多页面都会处理三种状态：

- Loading
- Failed
- Success

### 10.1 典型样例

参考：

- [RecruitFilterPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_filter_page/RecruitFilterPage.ets)

它根据：

- `vm.uiState.loadingState`

切三种渲染：

- 加载中显示 `LoadingProgress`
- 失败显示 `FailureLayout`
- 成功显示真实内容

### 10.2 这种写法为什么好

优点是：

- 页面状态清晰
- 错误页可重试
- 用户看不到半初始化页面

### 10.3 推荐做法

如果你新增一个需要拉数据的页面，建议优先具备：

1. loading 态
2. failed 态
3. reload 行为
4. success 态

不要只写成功态，否则弱网和异常时体验会很差。

---

## 11. 事件监听与资源释放

### 11.1 emitter 的使用场景

在 `ypho` 中，页面间或组件间会有一些事件联动，常见实现是：

- `emitter.on(...)`
- `emitter.off(...)`

例如：

- [RecruitHomePage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_home_page/RecruitHomePage.ets)
- [HomeTabBar.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry/src/main/ets/components/HomeTabBar.ets)

### 11.2 使用时的注意点

一定要注意成对释放：

- `aboutToAppear` 里 `on`
- `aboutToDisappear` 里 `off`

否则容易出现：

- 重复监听
- 多次触发
- 页面销毁后仍持有回调

---

## 12. 公共组件应该怎么写

### 12.1 什么适合抽成公共组件

在 `ypho` 里，比较适合抽成公共组件的是：

- 标题栏
- 空态
- 错误态
- loading
- 倒计时按钮
- 图片预览
- 通用对话框

这些都能在：

- [common/uicomponents](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents)

里找到样例。

### 12.2 TitleBarView 是一个很好的模板

文件：

- [TitleBarView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/TitleBarView.ets)

它的优点包括：

- 对外参数明确
- 默认返回行为合理
- 支持中间插槽和右侧插槽
- 页面可直接复用

如果要写新的公共组件，推荐参考它的组织方式：

- `@Prop` 管简单输入
- `@BuilderParam` 管复杂自定义内容
- 组件内部提供合理默认行为

---

## 13. 页面与子组件的拆分建议

一个很实用的标准是：

- 当某块 UI 可以被单独命名时，往往就适合拆组件

例如筛选页里的：

- 分类菜单
- 选项区
- 底部栏

再比如首页里的：

- 标题栏
- Tab 区
- 卡片列表
- 浮动发布按钮

### 13.1 建议不要把这些塞回页面文件

如果一个页面的 `build()` 已经出现下面情况，通常就该拆了：

- 超过 200 行
- 多个区域独立更新
- 不同区域职责明显不同
- 同一块 UI 在其他页面也能复用

---

## 14. 页面里的导航写法建议

### 14.1 普通跳转

页面里业务跳转优先用：

- `YPRouter.navigate(...)`

适合：

- 打开详情页
- 打开列表页
- 打开弹窗页

### 14.2 返回并带结果

优先用：

- `SysRouter.pop(true, result)`

适合：

- 选择器页
- 筛选页
- 提交后返回页

### 14.3 登录流程不要直接硬跳

如果语义是“发起登录流程”，优先用：

- `LoginRouter.start(...)`

而不是直接跳某个具体登录页面。

---

## 15. 页面开发的推荐落地步骤

如果现在要在 `ypho` 新增一个鸿蒙原生页面，建议按下面顺序来。

### 第一步：先判断这个页面该放哪个模块

优先判断：

- 是某个业务域页面
  - 放 `features/feature_xxx`
- 是公共页
  - 放 `common/uicomponents`
- 是弹窗/复用业务块
  - 放 `features_block`

### 第二步：先定义页面职责

先写清楚：

- 页面是展示页、表单页，还是选择器页
- 页面有没有入参
- 页面有没有返回值
- 页面依赖哪些数据

### 第三步：创建页面文件与 builder

建议起手模板：

```ts
@Builder
export function routerEntry() {
  XxxPage()
}

@ComponentV2
export struct XxxPage {
  build() {
    Column() {
    }
    .width('100%')
    .height('100%')
  }
}
```

### 第四步：补参数类型与本地状态

优先先把：

- router params interface
- `@Local` 状态
- ViewModel

搭好。

### 第五步：先把三态和基础交互搭起来

优先完成：

- loading
- error
- success
- back
- 核心按钮点击

### 第六步：再拆子组件

不要一开始就拆过细，先把页面骨架稳定，再抽公共区域。

---

## 16. 登录页给我们的几个具体经验

参考：

- [LoginPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_login/src/main/ets/pages/tel_login/LoginPage.ets)

它体现了几个很好的实战点：

### 16.1 表单状态尽量显式

例如：

- `canLogin`
- `isProtocolChecked`
- `formattedPhone`
- `code`

这些状态命名都很直接，读代码成本低。

### 16.2 交互前先做本地校验

例如发送验证码前先检查手机号合法性。

这能减少：

- 无效请求
- 后端错误提示依赖
- 用户迷惑感

### 16.3 弹窗回调不要散落

它把隐私弹窗逻辑收在：

- `showPrivacyProtocolDialog`

而不是把弹窗流程散在多个点击分支里，这样维护更轻松。

---

## 17. 招工首页给我们的几个具体经验

参考：

- [RecruitHomePage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_home_page/RecruitHomePage.ets)

它适合用来理解复杂容器页。

### 17.1 大页面要组件化

它把首页拆成了：

- 标题栏
- Tab 区
- 卡片区
- 发布按钮

这是复杂页的基本生存法则。

### 17.2 页面自身只保留少量局部 UI 状态

例如：

- 搜索栏动画
- 透明度
- 位移
- 滚动相关状态

而不是把所有业务数据都堆在页面里。

### 17.3 生命周期中成对订阅与释放

它是当前项目里比较标准的样板。

---

## 18. 筛选页给我们的几个具体经验

参考：

- [RecruitFilterPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_filter_page/RecruitFilterPage.ets)

这个页面非常适合做“新增业务页模板”。

### 18.1 路由参数类型清晰

它先定义了 `RecruitFilterRouterParams`。

### 18.2 页面三态完整

它完整处理了：

- loading
- failed
- success

### 18.3 子组件边界明确

它把页面切得比较清楚，不会让 `build()` 失控。

### 18.4 返回结果语义清晰

确认后直接回传 `RecruitFilterEntity`，上一页很好接。

---

## 19. 新人最容易踩的几个坑

### 19.1 只写页面，不做路由注册

症状：

- 文件已经存在，但跳不过去

排查：

- 有没有 `routerEntry`
- 有没有对应路由注册

### 19.2 页面销毁后监听没释放

症状：

- 页面返回后事件还在触发
- 多次进入页面触发次数越来越多

排查：

- `aboutToAppear` 和 `aboutToDisappear` 是否成对

### 19.3 页面里直接写太多业务逻辑

症状：

- `build()` 很长
- 点击事件里套很多异步
- 不敢改

建议：

- 下沉到 ViewModel
- 下沉到数据层

### 19.4 只有成功态，没有失败态

症状：

- 弱网下页面空白
- 错误时无提示

建议：

- 默认补齐 loading / failed / retry

### 19.5 不区分“页面状态”和“业务状态”

例如把：

- 按钮是否高亮
- 当前是否展开
- 输入框提示文案

这类纯 UI 状态和复杂业务对象搅在一起，会让页面越来越难维护。

---

## 20. 推荐页面模板

如果你要新写一个普通业务页，可以参考这套模板：

```ts
@Builder
export function routerEntry() {
  DemoPage()
}

interface DemoPageParams {
  id?: string
}

@ComponentV2
export struct DemoPage {
  private vm: DemoViewModel = new DemoViewModel()
  @Local private routerParams: DemoPageParams = {}
  @Local private loading: boolean = true

  private async loadData() {
    await this.vm.load(this.routerParams.id)
    this.loading = false
  }

  aboutToAppear(): void {
    this.vm.subListener?.()
  }

  aboutToDisappear(): void {
    this.vm.unSubListener?.()
  }

  build() {
    NavDestination() {
      Column() {
      }
      .width('100%')
      .height('100%')
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      const params = context.pathInfo.param as DemoPageParams | undefined
      if (params) {
        this.routerParams = params
      }
      this.loadData()
    })
    .onBackPressed(() => {
      SysRouter.pop()
      return true
    })
  }
}
```

这套模板至少覆盖了：

- builder 入口
- 参数读取
- 生命周期
- 数据加载
- 返回行为

---

## 21. 一句话总结

在 `ypho` 里写鸿蒙原生页面，最稳妥的方式不是“把 UI 先堆出来”，而是按“页面骨架 + 参数类型 + 本地状态 + ViewModel + 三态处理 + 子组件拆分 + 正确路由回传”这条主线来组织，这样页面才容易扩展、联调和维护。
