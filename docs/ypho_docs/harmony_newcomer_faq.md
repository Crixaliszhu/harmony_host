# ypho 鸿蒙开发 FAQ / 新人入门清单

本文档面向第一次进入 `ypho` 鸿蒙工程开发的同学，目标是用 FAQ + 清单的形式，帮助你尽快回答这些问题：

- 我应该先看哪些文件
- 我写页面、写接口、改路由时该落在哪
- 出问题时先查哪
- 第一天、第一周分别应该完成哪些认知

约束范围：

- 只聚焦 `ypho` 鸿蒙原生宿主与原生页面开发
- 结合当前仓库真实结构与现有文档
- 作为上手辅助，不替代详细设计文档

---

## 1. 如果你只读这一页，先记住这三句话

1. `products/phone` 是鸿蒙宿主入口，页面不是从业务模块直接起的。
2. 改页面优先去 `features/*`，改接口和缓存优先去 `datas/*`，改基础能力优先去 `utils/*`。
3. 出问题先查入口、路由、网络、存储这四层，不要一上来就在页面里盲改。

---

## 2. 新人第一天建议做什么

第一天最重要的目标不是开始写需求，而是先建立工程地图。

建议顺序：

1. 通读 [harmony_native_basics.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_native_basics.md)
2. 跑通一次 [harmony_local_run.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_local_run.md)
3. 读入口链路
4. 读一个页面样例
5. 读一条网络链路

### 推荐文件顺序

按这个顺序打开最稳：

1. [build-profile.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/build-profile.json5)
2. [products/phone/src/main/module.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/module.json5)
3. [EntryStage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/abilitystage/EntryStage.ets)
4. [EntryAbility.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/entryability/EntryAbility.ets)
5. [RootPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/RootPage.ets)
6. [MainPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry/src/main/ets/pages/MainPage.ets)

---

## 3. 新人第一周建议完成哪些认知

如果第一周能搞清楚下面这几件事，后面会顺很多。

### 3.1 工程结构认知

要知道这些目录分别干什么：

- `products/phone`
- `features`
- `features_block`
- `datas`
- `utils`
- `common/uicomponents`

### 3.2 入口链路认知

要搞清楚：

- 应用从哪里启动
- 根页面是谁
- 主路由栈是谁持有

### 3.3 页面开发认知

要搞清楚：

- builder 怎么写
- 页面参数怎么接
- `ViewModel` 在哪里接
- 结果页怎么回传

### 3.4 网络与数据认知

要搞清楚：

- 接口最终是怎么走到 `HttpService` 的
- `Rep`、`LDS` 大概怎么分工
- token 和用户信息存在什么地方

### 3.5 调试排查认知

要知道：

- 构建失败看哪
- 路由失败看哪
- 网络失败看哪
- loading 不消失看哪

---

## 4. 我应该先看哪些文档

如果你是按学习顺序看，建议这样读：

1. [harmony_native_basics.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_native_basics.md)
2. [harmony_router_architecture.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_router_architecture.md)
3. [harmony_page_development_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_page_development_guide.md)
4. [harmony_network_and_data_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_network_and_data_guide.md)
5. [harmony_ui_components_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_ui_components_guide.md)
6. [harmony_debugging_playbook.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_debugging_playbook.md)

如果你是带着问题来查：

- 路由问题
  - 先看 `harmony_router_architecture.md`
- 页面开发问题
  - 先看 `harmony_page_development_guide.md`
- 接口与本地缓存问题
  - 先看 `harmony_network_and_data_guide.md`
- 调试问题
  - 先看 `harmony_debugging_playbook.md`

---

## 5. 我做一个需求，应该先判断改哪里

### 5.1 改页面样式或交互

优先看：

- `features/feature_xxx`
- `features_block/xxx`

### 5.2 改通用标题栏、空态、弹窗、列表基础能力

优先看：

- `common/uicomponents`

### 5.3 改页面跳转、返回、登录流程保护

优先看：

- `utils/router`

### 5.4 改接口、缓存、上传、数据拼装

优先看：

- `datas/data_xxx`
- `utils/netcore`

### 5.5 改应用启动、权限、深链、Ability 行为

优先看：

- `products/phone`

---

## 6. 我想新增一个页面，应该怎么做

建议按这个清单走：

1. 确认页面属于哪个业务模块
2. 新建页面文件，先写 `routerEntry`
3. 定义页面参数类型
4. 搭页面骨架和三态
5. 补 ViewModel
6. 按需要拆子组件
7. 接上路由
8. 自测返回与回传

配套说明可看：

- [harmony_page_development_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_page_development_guide.md)

---

## 7. 我想新增一个接口，应该怎么做

建议按这个清单走：

1. 先确认属于哪个 `data_xxx` 模块
2. 定义请求参数和响应模型
3. 补远端调用层
4. 补 `Rep`
5. 必要时补 `LDS`
6. 最后让 ViewModel 调用

配套说明可看：

- [harmony_network_and_data_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_network_and_data_guide.md)

---

## 8. 页面打不开，先查什么

先查这五项：

1. `YPRouter.navigate(...)` 是否真的执行
2. 路由名是否正确
3. 是否被拦截器拦住
4. `RootPage` 是否已挂载 `SysRouter.pageStack`
5. 页面是否已注册 builder / route map

配套说明可看：

- [harmony_router_architecture.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_router_architecture.md)
- [harmony_debugging_playbook.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_debugging_playbook.md)

---

## 9. loading 一直不消失，先查什么

先查：

1. 请求有没有进入 `showLoading`
2. 请求结束时有没有走 `hideLoading`
3. 是否某条异常分支漏关 loading
4. `LoadingManager` 计数是否对不上

关键文件：

- [YPNetInterceptor.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/init/http_init/YPNetInterceptor.ets)
- [LoadingManager.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/pages/loading/LoadingManager.ets)

---

## 10. 我应该优先用哪些公共组件

对大多数页面来说，优先先看这些：

- [TitleBarView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/TitleBarView.ets)
- [FailureLayout.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/FailureLayout.ets)
- [EmptyLayout.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/EmptyLayout.ets)
- [LoadingLayout.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/LoadingLayout.ets)
- [PureDialog.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/dialog/PureDialog.ets)
- [PageListView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/list/page_list/PageListView.ets)

不要一上来就自己重新写一套。

---

## 11. 页面里哪些东西不要直接写

尽量不要在页面里直接做这些事：

- 直接调用 `HttpService`
- 直接操作 `PreferenceManager`
- 直接写复杂 SQL / RDB 查询
- 把大量业务逻辑塞进 `build()`
- 在多个点击事件里复制粘贴同一段流程

更推荐：

- 页面调 ViewModel
- ViewModel 调 `Rep`
- `Rep` 再调 `LDS/RDS`

---

## 12. 为什么有的页面放在 features，有的放在 features_block

简单理解：

- `features`
  - 更像完整业务域
- `features_block`
  - 更像可复用业务块

如果你新增的是：

- 某个完整业务页面、业务流
  - 优先考虑 `features`
- 某个能被多个页面/模块复用的业务弹窗或业务组件
  - 优先考虑 `features_block`

---

## 13. 为什么我的页面参数拿不到

高频原因通常就这几个：

1. 调用方没传
2. 路由名对了，但参数结构不一致
3. 页面没在 `onReady` 里取
4. 强转类型不对

优先参考：

- [RecruitFilterPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_filter_page/RecruitFilterPage.ets)

这是项目里比较标准的参数接收样板。

---

## 14. 为什么我感觉这个项目目录很多，很难找

这是正常的，因为 `ypho` 本身就是一个多模块工程，不是小型 Demo。

降低复杂度的办法不是“把所有目录一次看完”，而是每次先判断问题属于哪一层：

- 启动/权限/Ability
  - `products/phone`
- 页面与交互
  - `features`
- 通用 UI
  - `common/uicomponents`
- 路由
  - `utils/router`
- 网络与数据
  - `utils/netcore` + `datas`

按层找，比按文件名盲搜更稳。

---

## 15. 这个项目有测试吗，我该怎么看

有，而且不少模块都带：

- `src/test`
- `src/ohosTest`

如果你在改的是：

- 纯数据逻辑
- 参数转换逻辑
- 本地存储逻辑
- 工具类逻辑

优先考虑补测试，而不是只做手点验证。

---

## 16. 已知问题我去哪里看

当前已有一份很有参考价值的已知缺口记录：

- [verification_gaps.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/verification_gaps.md)

如果你改的正好是相关功能，建议先看它，避免重复排查团队已经确认的缺口。

---

## 17. 新人第一周的推荐行动清单

可以按这个 checklist 自查：

- 我已经跑起过一次 HAP，并能打开应用
- 我知道 `EntryAbility -> RootPage -> SplashPage` 这条启动链路
- 我知道 `SysRouter` 和 `YPRouter` 分别做什么
- 我看过至少一个完整页面样例
- 我知道 token 和用户信息大概存在哪里
- 我知道 loading 和网络错误是谁统一处理的
- 我知道问题排查先从哪几层看

如果这几项都能答出来，已经算具备独立做普通需求的基础了。

---

## 18. 如果我要带新人，最适合先讲什么

建议不要一上来讲所有目录，而是按这条线带：

1. 先跑起来
2. 再讲入口链路
3. 再讲路由
4. 再讲页面开发套路
5. 再讲网络与数据层
6. 最后讲公共组件和排查手册

这是目前最符合 `ypho` 复杂度的一条上手路径。

---

## 19. 最后给新人的一句建议

在 `ypho` 这种多模块鸿蒙工程里，最重要的不是“记住所有文件在哪”，而是先建立稳定的判断习惯：先分层、再定位、再修改、再验证。只要这个习惯建立起来，目录再大也会越来越顺手。
