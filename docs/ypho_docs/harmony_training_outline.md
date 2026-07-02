# ypho 鸿蒙原生知识图谱与培训提纲

本文档用于内部分享、培训、onboarding 或知识梳理场景。它不是展开细节的实现文档，而是一份“讲什么、按什么顺序讲、每部分最重要的结论是什么”的提纲版材料。

适用场景：

- 新人培训
- 团队内部分享
- 需求启动前的技术铺垫
- 文档总览和知识图谱速查

约束范围：

- 只聚焦 `ypho` 鸿蒙原生宿主与原生开发
- 以结构化提纲为主，不展开全部实现细节

---

## 1. 培训目标

一场完整的 `ypho` 鸿蒙原生培训，至少应该帮助听众建立这五个认知：

1. 知道工程按什么层级组织
2. 知道应用从哪里启动、页面怎么打开
3. 知道页面、路由、网络、数据层如何串起来
4. 知道公共组件和基础设施如何复用
5. 知道遇到问题时先按什么顺序排查

---

## 2. 知识图谱总览

可以把 `ypho` 鸿蒙原生知识图谱理解成：

```text
ypho 鸿蒙原生知识图谱
├── 工程结构
│   ├── build-profile.json5
│   ├── products/phone
│   ├── features
│   ├── features_block
│   ├── datas
│   ├── utils
│   └── common/uicomponents
├── 启动链路
│   ├── module.json5
│   ├── EntryStage
│   ├── EntryAbility
│   ├── RootPage
│   └── SplashPage / MainPage
├── 路由体系
│   ├── Navigation
│   ├── NavPathStack
│   ├── SysRouter
│   ├── YPRouter
│   └── InterceptorCollector
├── 页面开发
│   ├── routerEntry
│   ├── Page / Component / Builder
│   ├── @Local / @Param / @Require
│   ├── ViewModel
│   └── onReady / aboutToAppear / aboutToDisappear
├── 网络与数据
│   ├── netcore
│   ├── HttpService
│   ├── HeaderFactory
│   ├── RespResult
│   ├── datas/*
│   ├── Rep / LDS / RDS
│   ├── PreferenceManager
│   └── RDB
├── 公共 UI
│   ├── TitleBar
│   ├── Empty / Failure / Loading
│   ├── Dialog
│   ├── PageList
│   └── Text / Preview / StatusBar
└── 调试排查
    ├── 环境与构建
    ├── 入口与路由
    ├── 页面生命周期
    ├── 网络与数据
    ├── 权限与存储
    └── 日志与测试
```

---

## 3. 培训建议时长与节奏

如果做一次完整分享，建议按这个时长拆：

- 5 分钟：工程全景与目录结构
- 10 分钟：启动链路与入口模块
- 10 分钟：路由体系
- 10 分钟：页面开发套路
- 10 分钟：网络与数据层
- 10 分钟：公共组件与 UI 规范
- 5 分钟：调试排查路径

总时长：

- 50 分钟到 1 小时

如果时间只有 30 分钟，建议压缩成：

1. 工程结构
2. 启动链路
3. 路由与页面
4. 网络与数据
5. 排查路径

---

## 4. 第一部分：工程结构

### 要讲什么

- 为什么 `ypho` 不是一个单模块小工程
- 各顶层目录分别负责什么
- 需求改动应该先判断落在哪一层

### 重点结论

- `products/phone` 是宿主入口
- `features` 是业务页面主战场
- `datas` 是数据层
- `utils` 是基础设施
- `common/uicomponents` 是公共 UI 层

### 推荐搭配代码

- [build-profile.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/build-profile.json5)

### 推荐配套文档

- [harmony_native_basics.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_native_basics.md)

---

## 5. 第二部分：启动链路

### 要讲什么

- 应用怎么从安装包启动到第一个页面
- `EntryStage`、`EntryAbility`、`RootPage` 分别干什么

### 重点结论

- `module.json5` 决定入口模块和 Ability
- `EntryStage` 做应用级初始化
- `EntryAbility` 负责窗口与宿主生命周期
- `RootPage` 持有主路由栈

### 推荐搭配代码

- [module.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/module.json5)
- [EntryAbility.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/entryability/EntryAbility.ets)
- [RootPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/RootPage.ets)

### 推荐配套文档

- [harmony_native_basics.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_native_basics.md)

---

## 6. 第三部分：路由体系

### 要讲什么

- 页面为什么能打开
- 页面栈是谁持有
- `SysRouter` 和 `YPRouter` 的分工
- 拦截器在什么时候生效

### 重点结论

- 真正的主栈是 `NavPathStack`
- `RootPage` 持有主栈
- `SysRouter` 操作栈
- `YPRouter` 负责业务统一跳转入口
- `InterceptorCollector` 负责拦截和重定向

### 推荐搭配代码

- [SysRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/SysRouter.ets)
- [YPRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/YPRouter.ets)
- [LoginRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/LoginRouter.ets)

### 推荐配套文档

- [harmony_router_architecture.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_router_architecture.md)

---

## 7. 第四部分：页面开发

### 要讲什么

- 一个页面通常怎么组织
- `routerEntry`、`ViewModel`、参数接收、结果回传怎么写
- 页面生命周期怎么用

### 重点结论

- 页面先写 builder 入口
- 页面只负责结构和交互组织
- 复杂逻辑尽量放 ViewModel
- 参数优先在 `onReady` 中读取
- 选择器/结果页优先通过 `SysRouter.pop(result)` 回传

### 推荐搭配代码

- [LoginPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_login/src/main/ets/pages/tel_login/LoginPage.ets)
- [RecruitHomePage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_home_page/RecruitHomePage.ets)
- [RecruitFilterPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_filter_page/RecruitFilterPage.ets)

### 推荐配套文档

- [harmony_page_development_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_page_development_guide.md)

---

## 8. 第五部分：网络与数据层

### 要讲什么

- 接口最终在哪里发出
- 返回结果为什么统一是 `RespResult`
- `Rep`、`LDS` 怎么理解
- 本地存储和数据库怎么分工

### 重点结论

- `HttpService` 是网络请求底层
- `HeaderFactory` 统一构造请求头
- `RespResult` 是上层统一结果语义
- `datas/*` 是按业务域拆分的数据层
- `LDS` 主要做本地数据源
- `Rep` 主要做业务仓库和数据聚合

### 推荐搭配代码

- [HttpService.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/service/HttpService.ets)
- [RespResult.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/result/RespResult.ets)
- [LoginLDS.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas/data_login/src/main/ets/LoginLDS.ets)
- [AccountLDS.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas/data_account/src/main/ets/data/login/repo/AccountLDS.ets)
- [CMSRdbStoreManager.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas/data_cms/src/main/ets/dialog/db/CMSRdbStoreManager.ets)

### 推荐配套文档

- [harmony_network_and_data_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_network_and_data_guide.md)

---

## 9. 第六部分：公共组件与 UI 规范

### 要讲什么

- 什么组件适合沉淀到公共层
- 标题栏、空态、失败态、弹窗、列表容器的复用方式
- 公共组件参数应该怎么设计

### 重点结论

- 公共组件只收口“通用能力”，不是收口“所有组件”
- 标题栏、状态组件、列表容器、弹窗组件最值得统一
- 简单输入用 `@Prop`
- 自定义区域用 `@BuilderParam`
- 公共组件应尽量带合理默认行为

### 推荐搭配代码

- [TitleBarView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/TitleBarView.ets)
- [FailureLayout.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/FailureLayout.ets)
- [EmptyLayout.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/EmptyLayout.ets)
- [PureDialog.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/dialog/PureDialog.ets)
- [PageListView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/list/page_list/PageListView.ets)

### 推荐配套文档

- [harmony_ui_components_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_ui_components_guide.md)

---

## 10. 第七部分：调试与排查

### 要讲什么

- 一个问题应该先从哪层缩小范围
- 常见构建、路由、页面、网络、权限、存储问题怎么查

### 重点结论

- 先查环境和构建，再查业务
- 先看入口和路由，再看页面状态
- 先看 `YPLog` 和现有日志，再补充自己的定位日志
- 先查已有缺口记录，再判断是否是新问题

### 推荐搭配代码

- [harmony_local_run.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_local_run.md)
- [YPLog.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/utils/src/main/ets/utils/yplog/YPLog.ets)
- [LoadingManager.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/pages/loading/LoadingManager.ets)
- [verification_gaps.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/verification_gaps.md)

### 推荐配套文档

- [harmony_debugging_playbook.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_debugging_playbook.md)

---

## 11. 新人 onboarding 提纲

如果培训对象是新人，建议按这个顺序带：

1. 先跑应用
2. 讲启动链路
3. 讲工程结构
4. 讲路由体系
5. 讲页面开发
6. 讲网络与数据
7. 讲公共组件
8. 讲调试和 FAQ

如果时间有限，至少要覆盖：

- 入口链路
- 路由体系
- 页面开发
- 数据层调用链

---

## 12. 培训结束后，参与者应能回答什么

如果这场培训有效，参与者结束后至少应该能回答这些问题：

- 应用从哪里启动到首页
- 页面跳转为什么最终会走到 `SysRouter`
- 一个新页面该放在 `features` 还是 `features_block`
- 一个新接口该放在哪个 `data_xxx` 模块
- token 和用户信息大概存在什么地方
- loading / toast / 弹窗统一是谁处理
- 页面打不开时先看哪几层

---

## 13. 推荐搭配阅读顺序

培训前可先发给听众：

1. [README.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/README.md)
2. [harmony_native_basics.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_native_basics.md)
3. [harmony_newcomer_faq.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_newcomer_faq.md)

培训后再补充：

1. [harmony_router_architecture.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_router_architecture.md)
2. [harmony_page_development_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_page_development_guide.md)
3. [harmony_network_and_data_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_network_and_data_guide.md)
4. [harmony_ui_components_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_ui_components_guide.md)
5. [harmony_debugging_playbook.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_debugging_playbook.md)

---

## 14. 一句话总结

这份提纲版文档的核心价值，不是替代实现细节文档，而是把 `ypho` 鸿蒙原生开发的学习路径、讲解路径和排查路径压缩成一张可复用的知识地图，方便团队做 onboarding、分享和技术对齐。
