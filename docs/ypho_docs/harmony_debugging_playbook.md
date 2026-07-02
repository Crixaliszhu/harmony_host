# ypho 鸿蒙调试与问题排查手册

本文档面向在 `ypho` 上做鸿蒙原生开发的同学，目标是给出一套尽量稳定的排查路径，帮助快速回答这些问题：

- 为什么工程起不来
- 为什么页面没打开或打开不对
- 为什么接口没有返回预期结果
- 为什么 loading、toast、弹窗、权限表现异常
- 出了问题先看哪里，按什么顺序缩小范围

约束范围：

- 只讲鸿蒙原生宿主与原生页面排查
- 基于 `ypho` 当前工程结构与现有日志能力
- 不展开跨端容器内部调试细节

---

## 1. 先给结论：排查顺序不要乱

在 `ypho` 里，问题排查最稳妥的顺序通常是：

```text
先确认环境和构建
-> 再确认入口是否正常
-> 再确认路由是否正确
-> 再确认页面状态与生命周期
-> 再确认网络与数据
-> 最后确认权限、存储、系统能力
```

不要一上来就在业务页面里乱翻，因为很多问题其实是：

- 根本没正常启动
- 根本没命中正确路由
- 根本没拿到环境/登录态/上下文

---

## 2. 本地运行排查的第一入口

本地运行说明已经有现成文档：

- [harmony_local_run.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.docs/harmony_local_run.md)

如果你连应用都没跑起来，先不要看业务代码，先按这份文档确认：

- DevEco SDK 路径
- HarmonyOS SDK 路径
- `oh_flutter` 版本
- `compileSdkVersion`
- 模拟器镜像
- `hdc list targets`

---

## 3. 构建问题先查什么

### 3.1 先看构建入口

主工程 hvigor 配置：

- [hvigorfile.ts](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/hvigorfile.ts)

这里可以看出：

- 主工程使用 `appTasks`
- 还挂了 `flutterHvigorPlugin(...)`

这意味着如果构建异常，不能只把它当成纯单模块 ArkTS 工程看待，但对原生排查来说，第一步仍然是先确认宿主构建链有没有断。

### 3.2 先确认产物有没有出来

按本地运行文档，构建命令是：

```bash
/Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw assembleHap --no-daemon -p buildMode=debug -p product=default
```

成功后产物目录：

- `ypho/products/phone/build/default/outputs/default/`

如果这里没有 HAP，先不要做业务排查。

### 3.3 构建问题高频检查项

优先检查：

1. `build-profile.json5` 的 SDK 版本是否符合当前仓库要求
2. 本机 DevEco / OpenHarmony SDK 路径是否正确
3. `.env.local` 中 hvigor 插件路径是否正确
4. 模拟器镜像和 `hdc target` 是否正常

---

## 4. 启动问题：先看入口链路

入口链路相关文件：

- [module.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/module.json5)
- [EntryStage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/abilitystage/EntryStage.ets)
- [EntryAbility.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/entryability/EntryAbility.ets)
- [RootPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/RootPage.ets)
- [SplashPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/SplashPage.ets)

### 4.1 如果应用根本没起来

优先确认：

- Ability 是否成功启动
- `EntryAbility.onCreate` 是否走到
- `windowStage.loadContent(this.getPagePath(), ...)` 是否执行
- `RootPage` 的 `aboutToAppear` 是否执行

### 4.2 入口相关现成日志点

`EntryAbility` 中本来就有很多日志：

- `Ability onCreate`
- `windowStage loadContent finished`
- `WX_DEBUG onCreate want`
- `WX_DEBUG onNewWant want`

`RootPage` 里也有：

- 页面创建
- 页面显示/隐藏
- 页面销毁

如果这些日志都没出现，说明问题通常不在业务页面，而在更上游。

---

## 5. 崩溃与异常恢复先看哪里

应用级异常恢复配置在：

- [EntryStage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/abilitystage/EntryStage.ets)

这里启用了：

- `appRecovery.enableAppRecovery(...)`
- `appRecovery.setRestartWant(want)`

这意味着某些异常场景下应用会尝试自动恢复。

排查建议：

- 如果你看到应用“闪退后又被拉起”，不要只盯业务逻辑
- 先意识到这里可能是被 `appRecovery` 自动重启了

---

## 6. 页面没打开：先按路由问题查

路由核心文件：

- [RootPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/RootPage.ets)
- [SysRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/SysRouter.ets)
- [YPRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/YPRouter.ets)

### 6.1 页面没打开的排查顺序

按这个顺序看：

1. 调用方是否真的执行了 `YPRouter.navigate(...)`
2. `YPRouter` 日志里打印的路由字符串是否正确
3. 路由是否被拦截器拦截或重定向
4. `SysRouter.pageStack` 是否已经被 `RootPage` 正常挂载
5. 页面是否真的注册了 builder / route map

### 6.2 路由层现成日志点

`YPRouter` 里已有：

- `YPRouter navigate: ...`
- 某些路径的 `RouterDebug`

如果一点跳转日志都没有，优先排查调用链是否根本没触发。

### 6.3 登录流程不要直接盯登录页面

登录相关问题优先看：

- [LoginRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/LoginRouter.ets)

因为 `LoginRouter.start(...)` 有“重复登录流程保护”，有时不是页面坏了，而是：

- 当前已经被判断为处于登录流程中，所以重复 start 被跳过了

---

## 7. 页面打开了但内容不对：先看生命周期和入参

### 7.1 先看页面生命周期有没有跑

优先确认：

- `aboutToAppear`
- `onReady`
- `aboutToDisappear`

特别是 `NavDestination` 页面，很多初始化都在：

- `.onReady((context) => { ... })`

如果页面渲染了但数据没出来，先看 `onReady` 是否真的跑到了。

### 7.2 先看路由参数是否拿对

推荐检查：

- `context.pathInfo.param`
- 页面定义的参数类型
- 调用方传参结构

如果参数是空的、类型不对、字段名不一致，页面大概率只是“样子出来了，数据流程没起来”。

---

## 8. 网络问题怎么查

网络核心文件：

- [HttpService.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/service/HttpService.ets)
- [HeaderFactory.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/header/HeaderFactory.ets)
- [YPNetInterceptor.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/init/http_init/YPNetInterceptor.ets)

### 8.1 接口没打出去

优先检查：

1. `BaseReqParams.url` 是否正确
2. 当前环境是否正确
3. Header 是否构造成功
4. `HttpService.request` 是否真的进入

### 8.2 接口打出去了但失败

先区分是哪种失败：

- 输入参数失败
- 网络失败
- 业务失败
- 返回转换失败

统一返回模型在：

- [RespResult.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/result/RespResult.ets)

### 8.3 网络层已有的可用日志

网络层会打印：

- 请求体日志
- 返回日志
- curl
- 某些 header 构造日志

再配合：

- `YPNetInterceptor`

可以一起判断：

- 请求有没有发
- loading 有没有显示
- 错误有没有被统一接管

---

## 9. Loading / Toast / 弹错问题怎么查

### 9.1 Loading 问题

关键文件：

- [YPNetInterceptor.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/init/http_init/YPNetInterceptor.ets)
- [LoadingManager.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/pages/loading/LoadingManager.ets)

排查顺序：

1. 请求的 `option.showLoading` 是否为 true
2. `YPNetInterceptor.showLoading/hideLoading` 是否被调用
3. `LoadingManager` 的 show/close 次数是否成对

`LoadingManager` 里有现成调试日志：

- `start show loading`
- `start close loading`
- loadingCount
- 当前栈快照

这对于排查“loading 一直不消失”特别有用。

### 9.2 Toast 问题

常用工具：

- [ToastUtil.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/utils/src/main/ets/utils/ToastUtil.ets)

如果 toast 没弹，优先看：

- 当前是否有可用 `UIContext`
- 是否在错误线程/时机触发
- 是否被别的弹层遮挡

### 9.3 弹窗问题

通用弹窗样板：

- [PureDialog.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/dialog/PureDialog.ets)

排查建议：

1. `visible` 是否真的变化
2. `onChange()` 是否触发
3. `controller.open()` 是否执行
4. `onWillDismiss` 是否被误触发关闭

---

## 10. 权限问题怎么查

权限相关通常分三层看：

1. `module.json5` 是否声明
2. 业务代码是否真的申请/校验
3. 系统设置状态是否符合预期

### 10.1 先看清单声明

文件：

- [module.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/module.json5)

### 10.2 再看权限工具层

常见相关工具：

- [PermissionUtil.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/utils/src/main/ets/utils/PermissionUtil.ets)

### 10.3 通知权限异常

通知相关可以顺着看：

- `notificationManager`
- `PermissionUtil.isEnabledNotification()`
- `SystemJumpUtil.startNotificationAbility(...)`

如果是“明明开了通知但状态不对”，优先看这里。

---

## 11. 本地存储问题怎么查

### 11.1 Preferences 相关

关键文件：

- [PreferenceManager.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/datastore/src/main/ets/datasource/PreferenceManager.ets)

排查顺序：

1. key 是否一致
2. 是不是读早了
3. 读的是 sync 还是 async
4. 是否在 `LDS` 中额外做了 key 拼接

### 11.2 关系型数据库相关

典型文件：

- [CMSRdbStoreManager.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas/data_cms/src/main/ets/dialog/db/CMSRdbStoreManager.ets)

排查顺序：

1. 数据库是否已创建
2. 表是否已创建
3. 查询条件是否正确
4. 插入是否成功

---

## 12. 上传问题怎么查

典型文件：

- [UploadRep.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas/data_upload/src/main/ets/upload/rep/UploadRep.ets)

上传问题通常要先分两段：

1. 申请上传凭证/地址是否成功
2. 文件上传到 OSS 是否成功

如果是上传失败，优先看：

- `uploadUrl` 是否为空
- 是走 PUT 还是 multipart/form-data
- header 是否齐全
- 本地文件路径是否可读
- `responseCode` 是否 2xx

---

## 13. 页面交互异常怎么查

### 13.1 点击无响应

先查：

1. 点击事件是否绑定
2. 组件是否被遮挡
3. 是否用了防抖/节流
4. 是否 `enabled(false)`

### 13.2 返回异常

先查：

1. 页面是否自定义了 `onBackPressed`
2. 标题栏是否覆盖了默认返回
3. 当前栈顶页面是否真的在预期栈中

### 13.3 页面重复响应事件

先查：

1. `aboutToAppear` 中有没有 `emitter.on`
2. `aboutToDisappear` 是否对称 `off`
3. 是否多次进入页面未释放监听

---

## 14. 日志应该优先看哪些点

### 14.1 统一日志工具

日志主入口：

- [YPLog.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/utils/src/main/ets/utils/yplog/YPLog.ets)

建议优先使用统一日志，而不是到处 `console.log`，这样更利于团队排查。

### 14.2 当前项目里已有价值的日志前缀

比较值得关注的包括：

- `LoginDebug`
- `RouterDebug`
- `WX_DEBUG`
- `DINGTALK_DEBUG`

如果你排查的是对应流程，先按这些关键词搜日志。

### 14.3 建议补日志的位置

如果你要加排查日志，优先加在这些关键节点：

- 路由进入前
- 网络请求前后
- 页面 `onReady`
- 生命周期订阅/取消订阅
- 关键状态切换点

不要只在最终报错处打印一句“失败了”，那样定位价值很低。

---

## 15. 测试资源怎么找

工程里有比较广泛的测试目录分布：

- `src/test`
- `src/ohosTest`

很多模块都带：

- 单元测试入口
- Ohos 测试模块
- TestAbility
- OpenHarmonyTestRunner

这说明测试基础设施是存在的。排查时如果某问题可收敛为纯函数或纯数据逻辑，优先考虑补测而不是反复手点。

---

## 16. 已知问题与验证缺口先看哪里

项目里已有一个很有价值的记录文件：

- [verification_gaps.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/verification_gaps.md)

如果你遇到的是环境认证相关问题，先看它是不是已经被记录过。

这类文件很重要，因为有些“看起来像 bug”的问题，其实团队已经确认是：

- 需求未完成
- 已知缺口
- 待补逻辑

先查现有记录，能省很多重复沟通成本。

---

## 17. 调试时的推荐动作清单

当你接到一个“鸿蒙页面有问题”的需求，建议按下面动作执行：

1. 先确定是否能稳定复现
2. 先确认环境、构建、安装都正常
3. 先从入口页和路由日志判断是否走到了目标页面
4. 再看页面生命周期和参数
5. 再看 ViewModel 状态和网络请求
6. 最后再看权限、存储、系统能力

这个顺序能大幅减少无效搜索。

---

## 18. 一句话总结

在 `ypho` 做鸿蒙原生排查时，最有效的方法不是“哪里不对就盯哪里”，而是按“环境构建 -> 入口链路 -> 路由 -> 页面生命周期 -> 网络数据 -> 权限存储”的层级逐步缩小范围；同时尽量复用现有的 `YPLog`、`LoadingManager`、`LoginDebug`、`verification_gaps` 和测试目录，而不是每次都从零开始摸问题。
