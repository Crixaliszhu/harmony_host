# ypho 鸿蒙原生文档导航

这份目录用于把 `ypho/.docs` 下面的鸿蒙原生文档串成一套可阅读、可培训、可交接的资料。

适用对象：

- 第一次接手 `ypho` 鸿蒙工程的新人
- 需要快速查某个主题的开发同学
- 需要组织内部分享或培训的同学

约束范围：

- 只覆盖 `ypho` 鸿蒙原生宿主、原生页面、原生基础设施
- 基础文档仍以鸿蒙原生为主；混合容器单独见 Flutter 混合专题

---

## 1. 文档总览

当前文档包括：

- [harmony_local_run.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_local_run.md)
- [harmony_native_basics.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_native_basics.md)
- [harmony_router_architecture.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_router_architecture.md)
- [harmony_page_development_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_page_development_guide.md)
- [harmony_network_and_data_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_network_and_data_guide.md)
- [harmony_ui_components_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_ui_components_guide.md)
- [harmony_debugging_playbook.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_debugging_playbook.md)
- [harmony_newcomer_faq.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_newcomer_faq.md)
- [harmony_flutter_hybrid_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_flutter_hybrid_guide.md)

---

## 2. 如果你是第一次接手，按这个顺序读

推荐阅读顺序：

1. [harmony_local_run.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_local_run.md)
2. [harmony_native_basics.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_native_basics.md)
3. [harmony_router_architecture.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_router_architecture.md)
4. [harmony_page_development_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_page_development_guide.md)
5. [harmony_network_and_data_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_network_and_data_guide.md)
6. [harmony_ui_components_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_ui_components_guide.md)
7. [harmony_debugging_playbook.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_debugging_playbook.md)
8. [harmony_newcomer_faq.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_newcomer_faq.md)

这条路径背后的思路是：

- 先跑起来
- 再建立工程地图
- 再理解路由和页面
- 再理解数据与 UI
- 最后补齐排查与 FAQ

---

## 3. 如果你只想查一个主题

### 3.1 本地运行与环境配置

直接看：

- [harmony_local_run.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_local_run.md)

适合问题：

- 模拟器起不来
- HAP 打不出来
- `hdc list targets` 为空
- SDK / hvigor / Flutter 路径不对

### 3.2 工程结构与基础概念

直接看：

- [harmony_native_basics.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_native_basics.md)

适合问题：

- `products/phone`、`features`、`datas`、`utils` 各自干什么
- 入口链路怎么走
- Preferences 和 RDB 是什么

### 3.3 路由体系

直接看：

- [harmony_router_architecture.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_router_architecture.md)

适合问题：

- 页面为什么能跳
- 为什么跳错页
- 为什么返回不对
- `SysRouter` 和 `YPRouter` 区别是什么

### 3.4 页面开发

直接看：

- [harmony_page_development_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_page_development_guide.md)

适合问题：

- 新增一个页面怎么写
- 参数怎么接
- 结果怎么回传
- `ViewModel` 怎么配合页面

### 3.5 网络与数据层

直接看：

- [harmony_network_and_data_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_network_and_data_guide.md)

适合问题：

- 接口从哪里发出去
- `Rep`、`LDS` 分工是什么
- token 和用户信息存哪里
- 新增接口怎么接

### 3.6 公共组件与 UI 规范

直接看：

- [harmony_ui_components_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_ui_components_guide.md)

适合问题：

- 标题栏、空态、失败态、列表、弹窗怎么复用
- 什么组件该放 common
- UI 层应该遵守哪些约定

### 3.7 调试与排查

直接看：

- [harmony_debugging_playbook.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_debugging_playbook.md)

适合问题：

- 工程起不来
- 页面打不开
- 接口异常
- loading 不消失
- 权限、存储、上传异常

### 3.8 新人 FAQ / 入门清单

直接看：

- [harmony_newcomer_faq.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_newcomer_faq.md)

适合问题：

- 第一周先做什么
- 我这个需求应该改哪里
- 先看哪些文件最有效

### 3.9 鸿蒙 & Flutter 混合接入

直接看：

- [harmony_flutter_hybrid_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_flutter_hybrid_guide.md)
- [HarmonyFlutterHybridDemo](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/HarmonyFlutterHybridDemo/README.md)

适合问题：

- 鸿蒙宿主怎么接 Flutter module
- `/flutter/container` 和 `FlutterTabPage` 是什么
- Flutter 路由、参数、Pigeon、channel 怎么串起来
- 怎么从零搭一个最小混合 demo

---

## 4. 如果你准备做内部分享，建议用这条讲解顺序

适合做 30 分钟到 1 小时培训的顺序：

1. 先讲工程结构
2. 再讲应用入口
3. 再讲路由体系
4. 再讲页面开发套路
5. 再讲网络与数据层
6. 再讲公共组件层
7. 最后讲调试与排查

对应文档：

1. [harmony_native_basics.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_native_basics.md)
2. [harmony_router_architecture.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_router_architecture.md)
3. [harmony_page_development_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_page_development_guide.md)
4. [harmony_network_and_data_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_network_and_data_guide.md)
5. [harmony_ui_components_guide.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_ui_components_guide.md)
6. [harmony_debugging_playbook.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_debugging_playbook.md)

---

## 5. 推荐搭配阅读的代码入口

读文档时，最推荐同步打开这些文件：

- [build-profile.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/build-profile.json5)
- [products/phone/src/main/module.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/module.json5)
- [EntryAbility.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/entryability/EntryAbility.ets)
- [RootPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/RootPage.ets)
- [MainPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry/src/main/ets/pages/MainPage.ets)
- [SysRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/SysRouter.ets)
- [YPRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/YPRouter.ets)
- [FlutterRouteService.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/FlutterRouteService.ets)
- [FlutterContainerPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_flutter/src/main/ets/pages/FlutterContainerPage.ets)
- [CustomFlutterEntry.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_flutter/src/main/ets/flutterEntry/CustomFlutterEntry.ets)
- [HttpService.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/service/HttpService.ets)
- [PreferenceManager.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/datastore/src/main/ets/datasource/PreferenceManager.ets)
- [TitleBarView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/TitleBarView.ets)

---

## 6. 一套最小上手闭环

如果你想最快建立手感，建议完成这套最小闭环：

1. 按 `harmony_local_run.md` 跑起应用
2. 看懂 `EntryAbility -> RootPage -> SplashPage`
3. 找一个页面样例读懂它的参数、状态和 ViewModel
4. 找一条接口样例，顺着走到 `HttpService`
5. 找一个公共组件样例复用到页面里
6. 用调试手册排一次你自己制造的小问题

完成这一套后，再做普通需求会轻松很多。

---

## 7. 维护建议

后续如果继续往 `.docs` 里加文档，建议遵守：

- 文件名统一用 `harmony_*.md`
- 优先围绕“一个明确主题”写
- 文档里尽量绑定真实代码路径
- 新文档补到本 README 导航里

这样文档才不会慢慢散掉。

---

## 8. 一句话总结

这套文档的目标不是把所有实现细节一次讲完，而是给 `ypho` 鸿蒙原生工程建立一条稳定的学习与排查路径：先跑起来，再看结构，再看路由与页面，再看数据与 UI，最后看排查与 FAQ。
