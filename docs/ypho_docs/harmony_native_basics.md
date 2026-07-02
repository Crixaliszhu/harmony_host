# ypho 鸿蒙原生项目基础知识

本文档面向第一次接触 `ypho` 鸿蒙工程的同学，目标是用“鸿蒙原生基础知识 + ypho 真实项目结构”的方式，建立一套可落地的知识地图。

约束范围：

- 只介绍鸿蒙原生工程与 ArkTS 基础能力
- 结合 `ypho` 真实目录、真实文件说明
- 先不展开 RN / Flutter / Web 等跨端知识

---

## 1. 什么是 `ypho` 鸿蒙原生项目

仓库中的鸿蒙主工程位于：

- `/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho`

它不是一个只有单一 `entry` 的简单 Demo，而是一个按职责拆分的多模块 HarmonyOS 工程。可以先把它理解成下面这张图：

```text
ypho
├── products/phone      # 应用宿主与真正的入口模块
├── common              # 公共 UI、公共资源
├── utils               # 基础设施能力，如路由、网络、存储、定位
├── model               # 领域模型层
├── datas               # 数据层，按业务域拆分
├── features            # 业务功能模块
├── features_block      # 可复用业务块
├── AppScope            # 应用级资源
├── scripts             # 构建与辅助脚本
├── sign                # 签名文件
└── build-profile.json5 # 整体模块装配与构建配置
```

对原生开发来说，最重要的不是一次把所有目录看完，而是先建立“分层感”：

- `products/phone` 是应用入口和宿主
- `features` 是页面级业务模块
- `datas` 是数据获取与本地数据处理
- `utils` 是基础设施
- `common` 是公共组件和公共资源

---

## 2. 工程结构总览

### 2.1 顶层结构

`ypho` 顶层可以分成几类：

- 应用装配
  - `build-profile.json5`
  - `oh-package.json5`
  - `hvigorfile.ts`
  - `hvigorconfig.ts`
- 入口宿主
  - `products/phone`
- 基础层
  - `common`
  - `utils`
  - `model`
  - `datas`
- 业务层
  - `features`
  - `features_block`
- 构建与发布辅助
  - `scripts`
  - `sign`

### 2.2 build-profile.json5 的作用

主配置文件是：

- [build-profile.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/build-profile.json5)

它负责定义：

- 应用的签名配置
- 产品维度，如 `default`、`release`、`adhoc`
- SDK 版本
- 要参与编译的模块列表

从这个文件可以直接看出，`ypho` 是一个“多模块装配”的鸿蒙工程。例如：

- `phone` 是 entry 模块
- `router`、`netcore`、`datastore` 属于基础能力模块
- `feature_main_entry`、`feature_login`、`feature_recruit` 属于业务模块
- `uicomponents`、`resources_libs` 属于公共模块

理解这一点很重要，因为后面查问题时，往往要先判断改动属于：

- 宿主问题
- 通用基础设施问题
- 数据层问题
- 页面业务问题

---

## 3. 鸿蒙原生项目的核心模块分层

### 3.1 products/phone：应用宿主

路径：

- [products/phone](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone)

这是鸿蒙应用真正打包成 HAP 的入口模块，主要负责：

- 声明 Ability
- 声明页面入口
- 配置权限、schema、deep link
- 应用初始化
- 承载根页面与主路由栈

重点文件：

- [products/phone/src/main/module.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/module.json5)
- [products/phone/src/main/ets/abilitystage/EntryStage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/abilitystage/EntryStage.ets)
- [products/phone/src/main/ets/entryability/EntryAbility.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/entryability/EntryAbility.ets)
- [products/phone/src/main/ets/pages/RootPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/RootPage.ets)

### 3.2 common：公共 UI 与资源

路径：

- [common/uicomponents](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents)
- [common/resources_libs](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/resources_libs)

这层通常放：

- 公共组件
- 公共页面
- 公共 Loading、空态、错误态
- 组件资源与路由表

例如：

- [TitleBarView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/TitleBarView.ets)
- [LoadingPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/pages/loading/LoadingPage.ets)
- [PreviewPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/pages/preview/PreviewPage.ets)

### 3.3 utils：基础设施层

路径：

- [utils/router](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router)
- [utils/netcore](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore)
- [utils/datastore](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/datastore)
- [utils/location](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/location)
- [utils/push](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/push)

这是“大家都能依赖，但不直接承载具体业务页面”的一层。常见职责有：

- 路由封装
- 网络请求封装
- 本地存储封装
- 定位能力封装
- 推送与三方能力封装

### 3.4 datas：数据层

路径示例：

- [datas/data_account](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas/data_account)
- [datas/data_recruit](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas/data_recruit)
- [datas/data_message](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas/data_message)
- [datas/data_cms](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas/data_cms)

这层一般负责：

- 调接口
- 本地缓存
- 数据转换
- repo / lds / service 类封装

可以把它理解为“业务数据的来源和加工层”。

### 3.5 features：业务功能层

路径示例：

- [features/feature_main_entry](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry)
- [features/feature_login](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_login)
- [features/feature_recruit](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit)
- [features/feature_message](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_message)

这层通常对应：

- 一个业务域
- 一组页面
- 一组 ViewModel、UIState、组件、业务逻辑

### 3.6 features_block：可复用业务块

路径示例：

- [features_block/common_dialogs](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features_block/common_dialogs)
- [features_block/recruit_release](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features_block/recruit_release)
- [features_block/role_change](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features_block/role_change)

它和 `features` 的区别是：

- `features` 更像完整业务模块
- `features_block` 更像可以被多个业务复用的业务能力块

---

## 4. 应用入口与启动链路

鸿蒙原生项目最先要搞清楚的，是应用从哪里启动，到哪里进入页面。

### 4.1 module.json5：模块声明与应用清单

主入口清单位于：

- [products/phone/src/main/module.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/module.json5)

这里定义了很多关键内容：

- 模块名 `phone`
- 模块类型 `entry`
- `srcEntry`
- `mainElement`
- `abilities`
- `pages`
- `requestPermissions`
- `querySchemes`

在 `ypho` 中最关键的几项是：

- `type: "entry"`
  - 说明这是应用入口模块
- `mainElement: "EntryAbility"`
  - 说明应用主 Ability 是 `EntryAbility`
- `srcEntry: "./ets/abilitystage/EntryStage.ets"`
  - 说明 AbilityStage 入口代码在这里
- `pages: "$profile:main_pages"`
  - 页面集合通过 profile 声明

### 4.2 EntryStage：应用级初始化入口

文件：

- [EntryStage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/abilitystage/EntryStage.ets)

`EntryStage` 继承自 `AbilityStage`，适合做应用级初始化，比如：

- 恢复能力
- 应用级 SDK 预初始化
- 启动前的全局配置

`ypho` 里当前做了两件典型事情：

- 初始化友盟手机号认证预热
- 配置应用异常恢复 `appRecovery`

这说明 `EntryStage` 更偏“应用生命周期级别”的入口，而不是具体页面入口。

### 4.3 EntryAbility：主 Ability 入口

文件：

- [EntryAbility.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/entryability/EntryAbility.ets)

这是 `ypho` 的主 Ability，主要职责包括：

- Ability 生命周期管理
- 处理 `want`
- 创建窗口
- 加载首屏页面
- 初始化前后台状态
- 处理唤醒、回调、deeplink

在 `ypho` 中，最关键的一段是：

```ts
protected getPagePath(): string {
  return 'pages/RootPage'
}
```

以及窗口创建后：

- `windowStage.loadContent(this.getPagePath(), ...)`

这说明真正加载到屏幕上的第一个 ArkUI 页面是：

- [RootPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/RootPage.ets)

### 4.4 RootPage：应用根页面

文件：

- [RootPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/RootPage.ets)

`RootPage` 在 `ypho` 中不是一个普通业务页，而是：

- 应用根路由容器
- 根导航栈持有者
- 启动页承载页

它有几个重要点：

- 使用 `@Entry`
- 使用 `Navigation(this.appPathStack)`
- 持有 `NavPathStack`
- 首屏内容先渲染 `SplashPage()`
- `aboutToAppear` 中把路由栈赋值给 `SysRouter.pageStack`

所以可以把启动链路记成：

```text
module.json5
-> EntryStage
-> EntryAbility
-> RootPage
-> SplashPage
-> 后续业务分发
```

### 4.5 应用初始化代码

文件：

- [AppInit.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/init/AppInit.ets)

这是很典型的“应用业务初始化入口”，里面做了很多基础能力装配：

- 加载网络环境
- 注入请求头提供者
- 注入网络结果拦截器
- 设置登录代理
- 预热本地账号与角色数据
- 初始化本地存储

这类文件通常是“查全局初始化问题”的第一站。

---

## 5. 页面基础：Page、Component、Builder

鸿蒙 ArkUI 开发里，最重要的 UI 单位有三类：

- 页面
- 组件
- 构建函数

### 5.1 页面是什么

在 `ypho` 中，页面通常表现为：

- 有独立路由名
- 可以被 `Navigation` 压栈
- 文件名通常以 `Page.ets` 结尾

例如：

- [RootPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/RootPage.ets)
- [SplashPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/SplashPage.ets)
- [MainPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry/src/main/ets/pages/MainPage.ets)

### 5.2 组件是什么

组件用于封装可复用 UI 片段。典型例子：

- [TitleBarView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/TitleBarView.ets)
- [EmptyLayout.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/EmptyLayout.ets)
- [LoadingLayout.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/LoadingLayout.ets)

它们通常具备这些特点：

- 用 `@Component` 声明
- 接收 `@Prop`
- 通过 `build()` 组织 UI
- 不直接作为应用入口

### 5.3 Builder 是什么

Builder 常用于：

- 页面路由注册入口
- 组件插槽
- 某段 UI 的构建函数抽离

例如在 [MainPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry/src/main/ets/pages/MainPage.ets) 中有：

```ts
@Builder
export function routerEntry() {
  MainPage()
}
```

这种写法经常用于：

- 路由表中登记页面构建函数
- 解耦页面定义和路由装配

---

## 6. ArkUI 页面生命周期与页面组织方式

### 6.1 常见生命周期

在 `ypho` 的页面中，常能看到：

- `aboutToAppear()`
- `aboutToDisappear()`

比如 [RootPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/RootPage.ets) 中：

- `aboutToAppear`
  - 记录页面创建
  - 初始化路由栈引用
  - 开启调试能力
- `aboutToDisappear`
  - 停止监听器

页面上手时可以优先这样理解：

- `aboutToAppear`
  - 类似“页面即将展示”
- `aboutToDisappear`
  - 类似“页面即将销毁或离开”

### 6.2 Navigation 与 NavPathStack

`ypho` 路由体系基于：

- `Navigation`
- `NavPathStack`

根栈在 [RootPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/RootPage.ets) 中创建：

- `private appPathStack: NavPathStack = new NavPathStack();`

然后通过：

- `Navigation(this.appPathStack) { ... }`

来承载后续所有页面压栈与出栈。

这意味着：

- 页面栈是显式对象
- 路由系统本质上是在操作这个 `NavPathStack`

---

## 7. 常见视图控件怎么理解

ArkUI 的视图是声明式的，`ypho` 里大量使用这些基础控件：

- `Column`
- `Row`
- `Text`
- `Image`
- `Button`
- `RelativeContainer`
- `Navigation`
- `List`
- `Tabs`
- `Stack`

### 7.1 RootPage 里的基础容器

在 [RootPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/RootPage.ets) 中可以看到典型组合：

- `Navigation`
  - 承载整个路由页面栈
- `Column`
  - 做纵向布局
- `SplashPage()`
  - 在 Column 里作为子内容

例如这种链式写法：

- `.width('100%')`
- `.height('100%')`
- `.backgroundColor('#4090F7')`
- `.expandSafeArea([SafeAreaType.KEYBOARD])`

说明 ArkUI 常用模式是：

- 先声明结构
- 再通过链式 API 配置样式和行为

### 7.2 TitleBarView 里的典型组件写法

文件：

- [TitleBarView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/TitleBarView.ets)

这个组件很适合拿来理解 ArkUI 的基础用法，因为它同时用到了：

- `RelativeContainer`
- `Button`
- `Row`
- `Image`
- `Text`
- `@Prop`
- `@BuilderParam`

其中：

- `@Prop title`
  - 表示由外部传入标题
- `@BuilderParam centerBuilderParam`
  - 表示中间区域允许外部自定义 UI
- `onClick`
  - 绑定点击事件

这是一个很标准的“可配置公共组件”写法。

### 7.3 组件设计上的常见约定

在 `ypho` 里，公共组件常见约定有：

- 文件名直接表达职责，如 `TitleBarView`、`LoadingLayout`
- 样式尽量链式声明
- 通过 `@Prop` 传简单值
- 通过 `@BuilderParam` 传复杂插槽 UI
- 通用点击事件优先组件内兜底，例如标题栏默认返回

---

## 8. 页面、组件、ViewModel 的关系

`ypho` 里的页面不是把所有逻辑都塞在 UI 文件里，而是开始有“页面 + ViewModel”的拆分。

例如入口模块下有：

- [SplashViewModel.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/vm/SplashViewModel.ets)
- [StartupInitViewModel.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/vm/StartupInitViewModel.ets)

主业务模块下有：

- [MainViewModel.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry/src/main/ets/vm/MainViewModel.ets)

可以先用下面的心智模型理解：

- Page
  - 负责页面结构与交互组织
- Component
  - 负责复用 UI 片段
- ViewModel
  - 负责状态与业务流程编排
- Data 层
  - 负责接口、本地数据、缓存

这种分工虽然不一定每个模块都完全统一，但已经是 `ypho` 的明显趋势。

---

## 9. 路由基础知识

路由是鸿蒙原生项目非常关键的一部分，`ypho` 对它做了较完整封装。

### 9.1 路由模块在哪里

路径：

- [utils/router](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router)

关键文件：

- [SysRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/SysRouter.ets)
- [YPRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/YPRouter.ets)

### 9.2 SysRouter：底层页面栈操作器

`SysRouter` 更接近底层路由栈操作，核心能力包括：

- `push`
- `pop`
- `popWithIndex`
- `removeWithIndex`
- `removeByName`
- `clear`

底层本质上是在操作：

- `static pageStack: NavPathStack`

也就是说，`SysRouter` 是对 ArkUI 原生 `NavPathStack` 的统一封装。

### 9.3 YPRouter：业务统一路由入口

`YPRouter` 是业务更常用的路由类。常见入口：

- `YPRouter.navigate(...)`
- `YPRouter.pop(...)`
- `YPRouter.navigate2Main(...)`

它在 `ypho` 中承担了这些职责：

- 统一接受业务跳转字符串
- 对跳转做分发
- 识别页面类型
- 调用 `SysRouter` 落地压栈
- 支持路由拦截器

如果先只看“纯原生”这一层，可以把它理解成：

- 业务层只管调用 `YPRouter`
- 具体怎么压栈、替换、回退，由路由框架兜底

### 9.4 route_map.json：路由登记

`ypho` 里部分模块使用路由表资源登记页面。比如：

- [common/uicomponents/src/main/resources/base/profile/route_map.json](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/resources/base/profile/route_map.json)

这里会描述：

- 页面名
- 页面源码文件
- 构建函数

例如：

- `/loading/loading_page`
- `/uicomponents/preview_page`

这类配置可以理解为：

- 页面资源注册表
- 把“路由名”和“实际构建函数”绑定起来

### 9.5 ypho 中的路由实践

`ypho` 的典型做法是：

1. 根页面持有统一 `NavPathStack`
2. `SysRouter` 统一管理栈操作
3. `YPRouter` 暴露业务友好的跳转 API
4. 某些模块通过 `route_map.json` 声明页面入口
5. 业务模块只依赖统一路由模块，不直接操作 `NavPathStack`

如果以后要排查“页面跳转不对”，优先按这个顺序看：

1. 调用点是不是 `YPRouter.navigate`
2. 目标路由名是否存在
3. 路由映射是否注册
4. `SysRouter.pageStack` 是否已挂载
5. 根页面 `RootPage` 是否正常创建

---

## 10. 页面主入口 MainPage

对于业务开发，真正高频接触的不是 `RootPage`，而是应用主业务页，比如：

- [feature_main_entry/src/main/ets/pages/MainPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry/src/main/ets/pages/MainPage.ets)

这个文件很有代表性，体现了业务主页面通常会做的事情：

- 管理主页 Tab
- 注册业务路由拦截器
- 注册业务路由映射
- 管理消息监听
- 管理页面级状态与返回逻辑

这说明在 `ypho` 里：

- `RootPage` 更像全局容器
- `MainPage` 更像业务主框架页

---

## 11. 网络基础知识

### 11.1 网络层在哪里

路径：

- [utils/netcore](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore)

这是 `ypho` 的原生网络基础设施模块。

关键文件：

- [HttpService.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/service/HttpService.ets)
- [HttpHeaderInject.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/inject/HttpHeaderInject.ets)
- [HttpResultInject.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/inject/HttpResultInject.ets)
- [NetEnvConfig.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/header/NetEnvConfig.ets)
- [BaseReqURL.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/header/BaseReqURL.ets)

### 11.2 底层使用的鸿蒙网络能力

在 [HttpService.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/service/HttpService.ets) 中可以看到：

- `import http from '@ohos.net.http'`

说明底层是基于鸿蒙原生 HTTP 能力做的封装。

### 11.3 HttpService 的职责

`HttpService` 主要提供：

- 普通请求 `request`
- 原始请求 `rawRequest`
- 文件上传 `uploadFile`

典型流程是：

1. 校验请求参数
2. 拼接 URL
3. 构造 Header
4. 发起请求
5. 解析服务端返回
6. 统一处理业务成功/业务失败/网络失败

### 11.4 Header 注入

`ypho` 没有把所有请求头硬编码在每个接口里，而是通过注入方式处理：

- `HttpHeaderInject.headerSupplier`

在 [AppInit.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/init/AppInit.ets) 中会设置：

- `HttpHeaderInject.headerSupplier = new AppHeaderSupplier()`

这说明项目网络层的思路是：

- 网络框架负责请求
- 业务宿主负责告诉它“当前请求头该怎么取”

### 11.5 网络错误处理

网络错误处理通过：

- `HttpResultInject.interceptor`

在 [AppInit.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/init/AppInit.ets) 中注入：

- `HttpResultInject.interceptor = new YPNetInterceptor()`

这通常用于：

- 统一 Loading
- 统一错误提示
- 某些错误码的统一处理

### 11.6 环境切换

环境相关能力在：

- [NetEnvConfig.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/header/NetEnvConfig.ets)
- [BaseReqURL.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/header/BaseReqURL.ets)

说明网络层已经内置了：

- 开发环境
- 测试环境
- 预发环境
- 生产环境

应用启动时会调用：

- `NetEnvConfig.loadEnv()`

所以查“接口打到哪套环境”时，优先看这里。

---

## 12. 数据层基础：接口、仓库、本地数据源

在 `ypho` 中，业务数据不是直接在页面里发请求，而是经常经过 `datas` 层。

### 12.1 datas 层的常见职责

`datas` 层通常做这些事：

- 封装接口请求
- 持有本地缓存
- 对网络结果做转换
- 向上提供 repo / service 能力

### 12.2 本地数据源 LDS

项目中大量存在 `LDS` 命名，比如：

- `AccountLDS`
- `LoginLDS`
- `RoleInfoLDS`
- `RecruitmentInfoLDS`

从使用方式看，可以先把它理解成：

- Local Data Source
- 本地数据源封装

例如在 [AppInit.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/init/AppInit.ets) 中就会预热：

- `LoginLDS.getInstance().getToken()`
- `AccountLDS.getInstance().getUserInfo()`
- `RoleInfoLDS.getInstance().getRole()`

这体现出页面层依赖的不是原始存储 API，而是更贴近业务的数据源对象。

---

## 13. 本地存储基础：Preferences

### 13.1 存储模块在哪里

路径：

- [utils/datastore](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/datastore)

关键文件：

- [PreferenceManager.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/datastore/src/main/ets/datasource/PreferenceManager.ets)

### 13.2 底层能力

在 `PreferenceManager` 中可以看到：

- `import { preferences } from '@kit.ArkData';`

说明底层使用的是鸿蒙原生 Preferences 能力，适合做：

- token 存储
- 用户信息缓存
- 开关类配置
- 小体量本地状态

### 13.3 PreferenceManager 的职责

`PreferenceManager` 已经对原生 Preferences 做了一层统一封装，提供：

- `setValue`
- `setValueSync`
- `getValue`
- `getValueSync`
- `deleteValue`
- `hasValue`
- `on`
- `off`

其中很值得注意的是：

- 内部有懒初始化
- 有异步锁，避免重复初始化
- 支持数据变化订阅

这说明在 `ypho` 里，Preferences 不只是简单 KV，还承担一部分状态监听职责。

### 13.4 PreferenceManager 在业务中的使用

项目里大量业务都依赖它，比如：

- 登录 token
- 用户信息
- 角色信息
- 搜索历史
- 引导弹窗状态
- 展示次数统计

这类数据如果只是：

- 结构不复杂
- 数据量不大
- 更适合按 key 获取

优先会放到 `PreferenceManager`。

### 13.5 什么时候适合用 Preferences

在 `ypho` 里可以先按以下原则理解：

- 适合用 Preferences
  - token
  - 账号信息
  - role
  - 搜索历史
  - 开关标记
  - 次数统计
- 不适合用 Preferences
  - 结构化复杂列表
  - 关系型查询
  - 需要批量筛选的数据

---

## 14. 数据库基础：RDB

### 14.1 项目里的关系型数据库样例

`ypho` 并不是所有本地数据都用 Preferences，也有使用关系型数据库的场景。

典型例子：

- [CMSRdbStoreManager.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas/data_cms/src/main/ets/dialog/db/CMSRdbStoreManager.ets)

### 14.2 底层能力

这里用到的是：

- `import { relationalStore, ValuesBucket } from '@kit.ArkData';`

说明项目使用了鸿蒙原生 RDB 能力。

### 14.3 这个类做了什么

`CMSRdbStoreManager` 做了比较标准的数据库管理工作：

- 定义数据库配置
- 获取 `RdbStore`
- 创建表
- 分批插入
- 按条件查询
- 删除数据

例如它创建了这些表：

- `dialog_config`
- `dialog_business`
- `dialog_business_button`
- `dialog_activity`
- `dialog_activity_button`

### 14.4 什么时候适合用 RDB

从 `ypho` 的实践看，RDB 更适合：

- 本地结构化缓存
- 多字段查询
- 表结构较明确的数据
- 需要批量写入与条件查询的数据

和 Preferences 的分工可以简单记成：

- Preferences：轻量 KV
- RDB：结构化本地库

---

## 15. 资源文件基础

### 15.1 资源放在哪里

入口模块资源一般在：

- [products/phone/src/main/resources](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/resources)

公共组件资源一般在：

- [common/uicomponents/src/main/resources](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/resources)

常见子目录有：

- `base/element`
- `base/media`
- `base/profile`
- `zh_CN/element`
- `en_US/element`

### 15.2 常见资源类型

在 `ypho` 里常见资源大致分为：

- 字符串
  - `string.json`
- 图片/动图/svg
  - `media`
- 配置
  - `profile`
- 多语言
  - `zh_CN`
  - `en_US`

### 15.3 资源使用方式

在代码里常见用法是：

- `$r('app.media.xxx')`
- `$r('app.color.xxx')`
- `$string:xxx`

例如 [TitleBarView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/TitleBarView.ets) 中就有：

- `Image($r('app.media.icon_back'))`

---

## 16. 权限、Schema、Deep Link

这些配置主要看：

- [products/phone/src/main/module.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/module.json5)

### 16.1 权限

`ypho` 中声明了多类权限，例如：

- 网络权限
- 定位权限
- 粘贴板权限
- 日历权限
- 网络状态权限

鸿蒙里权限不是只在代码里申请，首先要在 `module.json5` 声明。

### 16.2 querySchemes 与 skills

`module.json5` 里还能看到：

- `querySchemes`
- `skills`
- `uris`

这说明应用支持：

- deeplink 唤起
- 外部协议回调
- 某些第三方应用回调

从原生角度只需要先知道：

- 这类能力先在 `module.json5` 注册
- 具体回调通常在 `EntryAbility` 的 `want` 处理中接收

---

## 17. 初始化、全局状态与宿主职责

对鸿蒙原生开发来说，很多“项目味儿”其实都藏在初始化里。

在 `ypho` 中，宿主侧主要承担这些全局职责：

- 设置 UIAbility Context
- 维护前后台状态
- 处理应用唤醒
- 初始化网络与登录
- 初始化页面根路由栈

相关文件包括：

- [EntryAbility.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/entryability/EntryAbility.ets)
- [AppInit.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/init/AppInit.ets)
- [AppForeBackHandler.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/entryability/AppForeBackHandler.ets)

当你遇到下面这些问题时，通常从宿主初始化查起：

- 为什么应用没进首页
- 为什么全局状态不对
- 为什么 token 取不到
- 为什么路由栈为空
- 为什么前后台切换后行为异常

---

## 18. ypho 的鸿蒙原生知识图谱

下面这张知识图谱适合用来建立整体心智模型：

```text
鸿蒙原生项目知识图谱
├── 工程结构
│   ├── build-profile.json5
│   ├── entry 模块 products/phone
│   ├── common 公共层
│   ├── utils 基础设施层
│   ├── datas 数据层
│   └── features 业务层
├── 应用启动
│   ├── module.json5
│   ├── EntryStage
│   ├── EntryAbility
│   ├── RootPage
│   └── Splash -> MainPage
├── UI 基础
│   ├── @Entry 页面
│   ├── @Component 组件
│   ├── @Builder 构建函数
│   ├── Column / Row / Text / Image / Button
│   ├── RelativeContainer / Navigation
│   └── aboutToAppear / aboutToDisappear
├── 路由
│   ├── Navigation
│   ├── NavPathStack
│   ├── SysRouter
│   ├── YPRouter
│   └── route_map.json
├── 网络
│   ├── @ohos.net.http
│   ├── HttpService
│   ├── HeaderFactory
│   ├── HttpHeaderInject
│   ├── HttpResultInject
│   └── NetEnvConfig
├── 本地存储
│   ├── Preferences
│   ├── PreferenceManager
│   ├── get/set/delete/on/off
│   └── 业务 LDS
├── 数据库
│   ├── relationalStore
│   ├── RdbStore
│   ├── 建表
│   ├── 插入
│   └── 查询
├── 资源
│   ├── element
│   ├── media
│   ├── profile
│   └── 多语言
└── 宿主职责
    ├── Context
    ├── 前后台
    ├── want / deeplink
    ├── 初始化
    └── 全局路由栈
```

---

## 19. 新同学推荐阅读顺序

如果你是第一次接触 `ypho` 鸿蒙原生项目，建议按下面顺序读代码。

### 第一步：先看入口

按顺序阅读：

1. [build-profile.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/build-profile.json5)
2. [products/phone/src/main/module.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/module.json5)
3. [EntryStage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/abilitystage/EntryStage.ets)
4. [EntryAbility.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/entryability/EntryAbility.ets)
5. [RootPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/RootPage.ets)

目标：

- 搞清楚应用怎么启动
- 搞清楚首屏页面是谁
- 搞清楚根路由栈在哪里

### 第二步：再看主业务框架页

重点看：

1. [MainPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry/src/main/ets/pages/MainPage.ets)
2. [MainViewModel.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry/src/main/ets/vm/MainViewModel.ets)

目标：

- 搞清楚主业务页面如何组织
- 搞清楚页面和 ViewModel 如何配合

### 第三步：再看路由

重点看：

1. [SysRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/SysRouter.ets)
2. [YPRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/YPRouter.ets)
3. [route_map.json](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/resources/base/profile/route_map.json)

目标：

- 搞清楚页面为什么能跳
- 搞清楚栈是怎么维护的

### 第四步：再看网络与存储

重点看：

1. [AppInit.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/init/AppInit.ets)
2. [HttpService.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/service/HttpService.ets)
3. [PreferenceManager.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/datastore/src/main/ets/datasource/PreferenceManager.ets)
4. [CMSRdbStoreManager.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas/data_cms/src/main/ets/dialog/db/CMSRdbStoreManager.ets)

目标：

- 搞清楚接口怎么发
- 搞清楚数据怎么存
- 搞清楚轻量存储和数据库各用在哪里

### 第五步：按业务域深入

比如你做招工首页相关功能，可以继续看：

- `features/feature_recruit`
- `datas/data_recruit`

比如你做登录相关功能，可以继续看：

- `features/feature_login`
- `datas/data_account`
- `datas/data_login`

---

## 20. 一句话总结

如果只记住一句话，可以记成：

`ypho` 的鸿蒙原生工程，是一个以 `products/phone` 为宿主入口、以 `utils` 为基础设施、以 `datas` 为数据层、以 `features` 为业务层、以 `Navigation + NavPathStack + YPRouter` 组织页面流转的多模块 ArkTS 项目。

后续如果要继续补充，建议下一篇文档可以写：

- `ypho` 鸿蒙页面开发实战指南
- `ypho` 鸿蒙路由体系详解
- `ypho` 鸿蒙网络与数据层详解
