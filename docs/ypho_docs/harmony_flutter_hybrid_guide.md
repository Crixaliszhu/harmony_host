# ypho 鸿蒙 & Flutter 混合项目接入指南

本文面向 `ypho` 鸿蒙宿主接入 `easy_job_module` Flutter module 的研发同学，目标是把“项目结构、构建接入、容器入口、路由、参数、Bridge/Pigeon、常见业务场景、排查清单”串成一条可执行路径。

范围说明：

- 覆盖鸿蒙原生宿主 + Flutter module 混合接入。
- 以真实工程 `ypho` + `easy_job_module` 为主线。
- 不展开 Android/iOS/RN/Flutter 多端同步细节，只在必要处说明鸿蒙当前依赖。

---

## 1. 混合工程全景

当前仓库里与鸿蒙 Flutter 混合相关的核心目录：

```text
YuPaoProject/
├── ypho/                         # 鸿蒙宿主工程
│   ├── include_flutter.ts         # 宿主加载 Flutter hvigor 插件
│   ├── hvigorfile.ts              # 挂载 flutterHvigorPlugin
│   ├── hvigorconfig.ts            # injectNativeModules 注入 Flutter 原生模块
│   ├── oh-package.json5           # Flutter OHOS 依赖 override
│   ├── features/feature_flutter/  # Flutter 容器特性模块
│   ├── channel/                   # 鸿蒙侧 Bridge/Pigeon 实现
│   ├── pigeon/                    # Pigeon 生成的 ArkTS API
│   └── utils/router/              # 宿主统一路由，含 Flutter 路由识别
└── easy_job_module/               # Flutter module，当前目录使用鸿蒙定制 Flutter SDK
    ├── .ohos/flutter_module/      # Flutter OHOS module 产物，被 ypho 引用
    ├── lib/main.dart              # Flutter 入口
    ├── lib/routing/               # Flutter 路由体系与生成产物
    ├── lib/utils/channel/         # Pigeon 源定义与 Dart 侧生成代码
    └── lib/utils/platform_bridge/ # Dart 侧原生能力封装
```

一条典型调用链：

```mermaid
flowchart LR
  A["ArkTS 业务页面"] --> B["YPRouter / SysRouter"]
  B --> C["FlutterRouteService 路由识别"]
  C --> D["/flutter/container"]
  D --> E["FlutterContainerPage"]
  E --> F["CustomFlutterEntry"]
  F --> G["FlutterEngine + GeneratedPluginRegistrant"]
  F --> H["注册 channel / Pigeon HostApi"]
  F --> I["getInitialRoute 拼接 nativeParams"]
  I --> J["easy_job_module main.dart"]
  J --> K["Flutter YPRouter / route table"]
```

---

## 2. 构建接入步骤

### 2.1 准备 Flutter module

`easy_job_module/AGENTS.md` 明确说明：当前目录使用鸿蒙定制版 Flutter SDK `oh_flutter/3.35.8-ohos-1.0.1`，宿主工程是 `../ypho`。

关键点：

- Flutter 业务代码在 `easy_job_module/lib/`。
- 鸿蒙工程产物在 `easy_job_module/.ohos/flutter_module/`。
- Pigeon 定义在 `easy_job_module/lib/utils/channel/*.dart`。
- Flutter 侧生成产物在 `easy_job_module/lib/utils/channel/generated/*.g.dart`。
- 修改 Pigeon 后需要 `make gen-pigeon`，再同步鸿蒙侧实现。

常用命令：

```sh
cd /Users/ypmma106/AndroidStudioProjects/YuPaoProject/easy_job_module
fvm flutter pub get
make gen-pigeon
make gen-routes
fvm flutter analyze .
```

### 2.2 宿主加载 Flutter hvigor 插件

`ypho/include_flutter.ts` 负责定位 Flutter SDK 里的 hvigor 插件：

- 优先读取 `.env.local` / `.env` 的 `Flutter_Hvigor_Path`。
- 找不到时尝试本机 FVM 路径 `oh_flutter/3.35.8-ohos-1.0.1/packages/flutter_tools/hvigor`。
- `getFlutterProjectPath()` 固定返回 `../easy_job_module`。

`ypho/hvigorfile.ts` 挂载插件：

```ts
plugins: [
  flutterHvigorPlugin(getFlutterProjectPath(), 1)
]
```

`ypho/hvigorconfig.ts` 注入 Flutter 原生模块：

```ts
injectNativeModules(__dirname, getFlutterProjectPath(), 1)
```

这两步对应“编译期认识 Flutter module”和“把 Flutter module 纳入鸿蒙 native module 构建图”。

### 2.3 宿主声明 Flutter 依赖

`ypho/oh-package.json5` 通过 `overrides` 绑定 Flutter OHOS 依赖：

```json5
"@ohos/flutter_module": "file:../easy_job_module/.ohos/flutter_module",
"@ohos/flutter_ohos": "file:/Users/.../oh_flutter/.../flutter_embedding_debug.har",
"flutter_native_arm64_v8a": "file:/Users/.../oh_flutter/.../arm64_v8a_debug.har",
"platform_bridge": "file:/Users/.../.pub-cache/git/platform_bridge-.../ohos",
"yp_network": "file:/Users/.../.pub-cache/git/melos_repo-.../packages/yp_network/ohos"
```

这里有两个容易踩坑的点：

- 本机绝对路径需要和开发机 Flutter SDK / pub-cache 对齐。
- Debug/Profile/Release 引擎 HAR 要和当前构建模式匹配，否则会出现运行期加载或符号问题。

### 2.4 feature_flutter 模块接入

`ypho/features/feature_flutter/oh-package.json5` 依赖：

- `@ohos/flutter_module`
- `@ohos/flutter_ohos`
- `flutter_native_arm64_v8a`
- `channel`
- `platform_bridge`
- `yp_network`
- `pigeon`
- `@yp/router`

`route_map.json` 注册宿主容器页：

```json
{
  "name": "/flutter/container",
  "pageSourceFile": "src/main/ets/pages/FlutterContainerPage.ets",
  "buildFunction": "routerEntry"
}
```

因此宿主最终不是直接跳 Flutter Dart 页面，而是先跳鸿蒙容器页，再由容器页启动 FlutterEngine。

---

## 3. Flutter 容器入口

### 3.1 Push 容器：FlutterContainerPage

真实代码：`ypho/features/feature_flutter/src/main/ets/pages/FlutterContainerPage.ets`

职责：

- 从 `NavDestinationContext.pathInfo.param` 读取参数。
- 取出 `RouterConstants.FLUTTER_ROUTE_KEY` 作为 Flutter 初始路由。
- 删除保留字段，注入 `INSTANCE_ID_KEY`。
- 调用 `FlutterViewHelper.init(context, params, route, ...)`。
- 监听页面 show/hide/destroy 并转发给 Flutter。
- 处理返回键、侧滑、键盘关闭。

参数结构示例：

```ts
{
  "flutterRoute": "flutter/resume/detail/other",
  "uuid": "xxxx",
  "resumeId": "123"
}
```

容器不会把 `flutterRoute` 直接传给 Dart 参数，而是作为 `getInitialRoute()` 的路由路径；业务参数会被序列化成 `nativeParams`。

### 3.2 Tab 容器：FlutterTabPage

真实代码：`ypho/features/feature_flutter/src/main/ets/pages/FlutterTabPage.ets`

首页 Tab 中直接嵌入 Flutter：

```ts
FlutterTabPage({ route: 'flutter/im/conversation' })
```

Tab 容器和 Push 容器的差异：

- Tab 不注入 UUID，避免被全局容器栈误命中。
- Tab 生命周期依赖 `onVisibleAreaChange`。
- Tab 通常是常驻 FlutterEngine，适合消息、会员中心、简历列表等主功能。

`MainPage.ets` 中已经使用：

- `flutter/resume/list/mainPage`
- `flutter/im/conversation`
- `flutter/usercenter/member/center/mainPage`

### 3.3 FlutterViewHelper

真实代码：`ypho/features/feature_flutter/src/main/ets/helper/FlutterViewHelper.ets`

职责：

- 创建 `CustomFlutterEntry`。
- 调用 `aboutToAppear()` 启动 Flutter。
- 获取 `FlutterView` 给 `FlutterPage` 渲染。
- 页面显示/隐藏时发送生命周期事件。
- 通过 `flutter/textinput` 收起键盘。

这层的价值是让 Push 容器、Tab 容器、Modal 容器复用同一套 FlutterEngine 创建和生命周期管理逻辑。

### 3.4 CustomFlutterEntry

真实代码：`ypho/features/feature_flutter/src/main/ets/flutterEntry/CustomFlutterEntry.ets`

核心职责：

- 继承 `FlutterEntry`。
- `configureFlutterEngine()` 内注册 Flutter 插件和所有 Bridge/Pigeon。
- 保存 `FlutterEngine` 引用，支持多引擎广播。
- 根据 UUID 注册到 `FlutterEntryManager`。
- `getInitialRoute()` 拼接 `nativeParams`。
- `getDartEntrypointArgs()` 给 Dart main 传环境、包名、版本、屏幕宽高。

初始路由拼接方式：

```ts
const nativeParams = JSON.stringify(this.params)
return `${this.route}?nativeParams=${encodeURIComponent(nativeParams)}`
```

Dart 入口参数示例：

```json
{
  "env": "DEBUG",
  "packageName": "com.yupao...",
  "appVersion": "1.0.0",
  "buildVersion": "100",
  "width": 375,
  "height": 812
}
```

---

## 4. 路由体系

### 4.1 宿主识别 Flutter 路由

真实代码：`ypho/utils/router/src/main/ets/utils/FlutterRouteService.ets`

支持三类路由：

- 直接 Flutter 路由：`flutter/...`
- 带斜杠 Flutter 路由：`/flutter/...`
- 旧路由映射到 Flutter：如 RN viewName 或历史原生 route

注册方式：

```ts
FlutterRouteService.register('flutter/setting/main', 'AppSysSet')
FlutterRouteService.registerDynamic('/usercenter/collection', () => {
  return 'flutter/collection/bossList'
})
```

动态映射可返回 `FlutterRouteTarget`，用于同时转换参数。

### 4.2 宿主跳转 Flutter

真实代码：`ypho/utils/router/src/main/ets/utils/YPRouter.ets`

关键逻辑：

1. 解析 URI / routePath / params。
2. 如果是 RN 路由，先取 `viewName` 作为 legacyRoute。
3. 调用 `FlutterRouteService.getFlutterRouteTarget()`。
4. 命中后调用 `jumpForFlutter()`。
5. `jumpForFlutter()` 注入 `FLUTTER_ROUTE_KEY` 和 `UUID_KEY`。
6. `SysRouter.push({ pageName: '/flutter/container', params })`。

保留字段：

- `RouterConstants.FLUTTER_ROUTE_KEY`
- `RouterConstants.UUID_KEY`
- `RouterConstants.INSTANCE_ID_KEY`

业务参数不要使用这些 key，否则会和容器协议冲突。

### 4.3 Flutter 侧路由

真实代码：

- `easy_job_module/lib/main.dart`
- `easy_job_module/lib/routing/router.dart`
- `easy_job_module/lib/routing/route_paths_generated.dart`
- `easy_job_module/lib/ui/**` 的 `@RouteWrapper`

Flutter 启动后：

1. `main(List<String> args)` 解析 `CustomFlutterEntry.getDartEntrypointArgs()`。
2. `route_manager.initializeAllRoutes()` 初始化 Flutter 路由表。
3. `MaterialApp.onGenerateRoute` 解析 `settings.name`。
4. 从 query 中取 `nativeParams` 并合并到 `arguments`。
5. 根据生成路由表构建页面。

页面声明示例：

```dart
@RouteWrapper(
  pageName: 'MyResumePage',
  path: 'flutter/resume/detail/mine',
)
```

路由生成后会进入 `route_paths_generated.dart` 等生成文件。业务开发时不要手写生成文件，应修改注解后运行生成命令。

---

## 5. 参数与返回值

### 5.1 原生传 Flutter

ArkTS：

```ts
YPRouter.push('flutter/resume/detail/other', {
  resumeId: '123',
  source: 'home'
})
```

容器处理：

```text
flutter/resume/detail/other?nativeParams=%7B%22resumeId%22%3A%22123%22%7D
```

Dart：

```dart
final nativeParamsJson = queryParameters['nativeParams'];
final nativeParams = _handleNativeParams(nativeParamsJson);
arguments.addAll(nativeParams);
```

### 5.2 Flutter 打开原生或新 Flutter 容器

Flutter 侧通过 `NativeRoute` / route bridge 调宿主：

```dart
YPRouter.open('SomeNativeRoute', arguments: {'id': '123'});
YPRouter.open('flutter/another/page', arguments: {'id': '123'});
```

鸿蒙侧 `PlatformRouteChannelImpl` 或 `RouteChannelImpl` 最终回到 `YPRouter` / `SysRouter`。

### 5.3 返回值

宿主 `SysRouter.push` 支持 `onResult`；Flutter 侧打开原生页后通过 completer 等待返回。需要关注：

- 同一路由多次打开时要用唯一 key 防止覆盖。
- 原生侧滑或返回键如果没有回调，需要清理 pending result，避免内存泄漏。
- `ypho` Flutter 侧 `YPRouter` 已对 pending result 做了复合 key 设计。

---

## 6. Bridge 与 Pigeon

### 6.1 两套桥接来源

当前工程同时有：

- `platform_bridge` 插件：通用能力，如 route、event、storage、toast、network。
- 项目自定义 Pigeon：业务能力，如 role、account、media、im、resume、interview、job、setting。

鸿蒙侧注册集中在 `CustomFlutterEntry.configureFlutterEngine()`。

典型注册：

```ts
RouteAPI.setup(messenger, new PlatformRouteChannelImpl(...))
EventHostAPI.setup(messenger, new EventChannelImpl())
StorageApi.setup(messenger, new StorageChannelImpl())
NetworkHostApi.setup(messenger, new NetworkChannelImpl())
BusinessRouteHostAPI.setup(messenger, new RouteChannelImpl())
BaseFlutterHostAPI.setup(messenger, new BaseFlutterChannelImpl(...))
```

### 6.2 Pigeon 开发流程

推荐流程：

1. 在 `easy_job_module/lib/utils/channel/*.dart` 修改 Pigeon 源定义。
2. 执行 `make gen-pigeon`。
3. 检查 Dart 生成文件 `lib/utils/channel/generated/*.g.dart`。
4. 同步或生成鸿蒙侧 `ypho/pigeon/src/main/ets/*.g.ets`。
5. 在 `ypho/channel/src/main/ets/*.ets` 实现 HostApi。
6. 在 `CustomFlutterEntry.configureFlutterEngine()` 注册。
7. 在 Flutter 业务层封装成 `utils/platform_bridge/**/bridge.dart`，避免页面直接依赖底层 channel。

### 6.3 典型通道

`BaseFlutterChannelImpl`：

- 处理 Flutter 控制原生侧滑开关。

`RouteChannelImpl`：

- 支持 Flutter present modal。
- 支持 Flutter 切换首页 Tab。
- 参数从 Pigeon `Map` 递归转为 ArkTS `Record`，保证 JSON 序列化稳定。

`NetworkChannelImpl`：

- Flutter 网络请求复用鸿蒙 `HttpService`。
- 注入 Flutter 请求忽略码。
- 统一转换为 `ChannelResponse`。

`EventChannelImpl`：

- 支持多 FlutterEngine 广播全局事件。

`StorageChannelImpl` / `StorageV2ChannelImpl`：

- Flutter 访问宿主本地缓存能力。

`ToastChannelImpl`：

- Flutter 调宿主 Toast / Loading。

---

## 7. 常用技术栈与知识点

### 7.1 鸿蒙宿主侧

- ArkTS / ArkUI：页面、组件、生命周期。
- Navigation / NavDestination：宿主路由容器。
- Hvigor：构建系统和 Flutter 插件挂载。
- HAR / HSP / oh-package：模块依赖与 Flutter 引擎依赖。
- `@ohos/flutter_ohos`：FlutterEngine、FlutterEntry、FlutterPage、FlutterView。
- Pigeon ArkTS 生成代码：类型安全的 Dart <-> ArkTS 调用。
- `SysRouter` / `YPRouter`：统一路由、拦截器、Flutter/RN/Web/Native 分发。
- `HttpService`：宿主网络能力复用。
- Preferences / KV / Storage：宿主本地数据能力。

### 7.2 Flutter module 侧

- Flutter 3.35 OHOS 定制 SDK。
- `MaterialApp.onGenerateRoute` + 生成路由表。
- `@RouteWrapper` 注解 + build_runner 生成。
- `platform_bridge`：通用跨端能力封装。
- Pigeon：业务桥接契约。
- Provider / Get / 自研 ViewModel：页面状态管理。
- `yp_network` / `yp_media` / `yp_storage` / `yp_toast` 等内部插件。
- Sentry / RangersApplog / 自研 tracker：异常和埋点。

### 7.3 混合项目必懂知识图谱

```mermaid
mindmap
  root((Harmony Flutter Hybrid))
    Build
      oh_flutter SDK
      hvigor plugin
      oh-package overrides
      flutter_module HAR
    Runtime
      FlutterEntry
      FlutterEngine
      FlutterView
      lifecycle bridge
    Navigation
      SysRouter
      YPRouter
      FlutterRouteService
      nativeParams
      modal/tab/container
    Bridge
      platform_bridge
      Pigeon HostApi
      FlutterApi callback
      MethodChannel fallback
    Business
      IM
      resume
      user center
      setting
      media
      network
    Quality
      route generation
      null safety
      engine lifecycle
      multi-engine event
      memory cleanup
```

---

## 8. 新增一个 Flutter 页面接入宿主

以新增 `flutter/demo/detail` 为例：

### 8.1 Flutter 侧创建页面

```dart
@RouteWrapper(pageName: 'DemoDetailPage', path: 'flutter/demo/detail')
class DemoDetailPage extends StatelessWidget {
  const DemoDetailPage({super.key});
}
```

### 8.2 生成路由

```sh
cd /Users/ypmma106/AndroidStudioProjects/YuPaoProject/easy_job_module
make gen-routes
```

### 8.3 原生直接打开

```ts
YPRouter.push('flutter/demo/detail', {
  'id': '1001',
  'source': 'native_home'
})
```

如果是替换旧 RN / 原生路由：

```ts
FlutterRouteService.register('flutter/demo/detail', 'OldDemoPage')
```

### 8.4 Flutter 需要原生能力

若已有 bridge，优先复用：

- Toast：`platform_bridge` / `ToastAPI`
- 网络：`yp_network` 或 `NetworkHostApi`
- 路由：`NativeRoute` / `BusinessRouteHostAPI`
- 存储：`StorageApi` / `StorageApiV2`

若没有：

1. 新增 Pigeon 定义。
2. 生成 Dart / ArkTS。
3. 实现鸿蒙 channel。
4. 注册到 `CustomFlutterEntry`。
5. Flutter 侧封装业务 bridge。

---

## 9. 示例业务场景

### 9.1 原生首页打开 Flutter 简历详情

```ts
YPRouter.push('flutter/resume/detail/other', {
  resumeId: '88001',
  source: 'recommend_card'
})
```

适合：

- 逐步将原生/RN 页面迁移到 Flutter。
- 参数简单、页面独立、需要独立导航栈。

### 9.2 首页 Tab 嵌入 Flutter 会话列表

```ts
FlutterTabPage({ route: 'flutter/im/conversation' })
```

适合：

- 主 Tab 页面。
- 需要常驻、频繁可见/隐藏。
- 需要接收全局事件，如 IM、角色变化。

### 9.3 Flutter 弹原生 Modal 或切 Tab

Flutter 侧调用业务 route bridge，鸿蒙 `RouteChannelImpl`：

- `present(routeName, args, animated, result)` 打开 `/flutter/modal`。
- `popToTabbartViewController(index, animated, result)` 切换首页 Tab。

适合：

- Flutter 页面内部需要复用宿主导航语义。
- 弹窗、半屏页、首页 Tab 切换。

### 9.4 Flutter 网络复用宿主链路

Flutter 发起请求后，鸿蒙 `NetworkChannelImpl` 复用 `HttpService`：

- 统一 headers。
- 统一登录态。
- 统一 loading / timeout。
- 统一错误码与 `ChannelResponse`。

适合：

- 需要和原生完全一致的登录、风控、请求拦截策略。

---

## 10. 常见问题排查

### 10.1 编译找不到 flutter-hvigor-plugin

检查：

- `.env.local` 是否配置 `Flutter_Hvigor_Path`。
- 本机 FVM 是否存在 `oh_flutter/3.35.8-ohos-1.0.1`。
- `include_flutter.ts` 里兜底路径是否匹配当前机器。

### 10.2 找不到 `@ohos/flutter_module`

检查：

- `easy_job_module/.ohos/flutter_module` 是否存在。
- `easy_job_module` 是否执行过 pub get / OHOS module 生成。
- `ypho/oh-package.json5` override 路径是否正确。

### 10.3 Flutter 页面空白

检查：

- `FlutterContainerPage` 是否拿到有效 `flutterRoute`。
- `FlutterViewHelper.init()` 是否返回 `FlutterView`。
- `CustomFlutterEntry.getInitialRoute()` 拼接后的路由是否在 Dart 路由表中。
- Flutter `@RouteWrapper` 是否执行过路由生成。

### 10.4 参数收不到

检查：

- 原生参数是否包含保留 key。
- `nativeParams` 是否被 URL encode。
- Dart `_handleNativeParams()` 是否过滤了 null。
- 参数类型是否是 Pigeon / JSON 可传输类型。

### 10.5 Flutter 调原生无响应

检查：

- 对应 HostApi 是否在 `CustomFlutterEntry.configureFlutterEngine()` 注册。
- Dart 侧使用的 generated API 名称是否和 ArkTS 侧一致。
- 多引擎场景是否注册到了当前 engine 的 messenger。
- 异步 result 是否所有分支都 `success` 或返回错误。

### 10.6 返回键/侧滑异常

检查：

- Flutter 容器 route stack count 是否正确回调。
- `BaseFlutterChannelImpl.setSwipeBack()` 是否被调用。
- 键盘可见时 `onBackPressed` 是否优先关闭键盘。
- Tab 容器是否错误注入 UUID。

---

## 11. 推荐落地规范

- Flutter 路由统一使用 `flutter/...`，不要以 `/` 开头。
- 宿主容器保留 key 不允许作为业务参数。
- 新 bridge 优先 Pigeon，少用裸 MethodChannel。
- 页面不要直接调用 generated channel，统一包一层 platform bridge。
- 多引擎通道注册必须使用当前 engine 的 `BinaryMessenger`。
- Tab Flutter 容器不要注册全局 UUID。
- 修改 Pigeon / 路由注解后必须运行生成命令，不要手写生成文件。
- 所有接口字段按可空处理，前端使用前做空检测。
- 新增混合业务时先判断是 Push 容器、Tab 容器还是 Modal 容器。

---

## 12. 最小接入清单

新项目从零接入 Flutter，可按这个清单走：

1. Flutter module 使用 OHOS Flutter SDK，能独立 `pub get`。
2. Flutter module 生成 `.ohos/flutter_module`。
3. 宿主 `include_flutter.ts` 能找到 Flutter hvigor 插件。
4. 宿主 `hvigorfile.ts` 挂载 `flutterHvigorPlugin`。
5. 宿主 `hvigorconfig.ts` 执行 `injectNativeModules`。
6. 宿主 `oh-package.json5` override Flutter engine、flutter_module 和插件 OHOS 依赖。
7. 新增 `feature_flutter` 或等价模块，依赖 Flutter 与 channel。
8. 注册 `/flutter/container` 路由。
9. 实现 `FlutterContainerPage`、`FlutterViewHelper`、`CustomFlutterEntry`。
10. 在 `CustomFlutterEntry` 注册插件、Pigeon、platform_bridge。
11. 宿主路由层识别 `flutter/...` 并跳 `/flutter/container`。
12. Flutter `main.dart` 解析 entry args、initialRoute、nativeParams。
13. Flutter 业务页面声明路由并生成路由表。
14. 通过一个页面验证 Native -> Flutter -> Native bridge 闭环。

配套示例可看仓库根目录的 `HarmonyFlutterHybridDemo/`。其中 `harmony_host` 已按 DevEco 可识别的 HarmonyOS 工程结构补齐项目级配置、`AppScope`、`entry` 模块、`EntryAbility` 和路由表；`flutter_module/.ohos/flutter_module` 已生成，并已通过 `assembleHap` 验证。demo 覆盖鸿蒙打开 Flutter、Flutter Tab 嵌入、Flutter 调鸿蒙 Toast/用户信息/Preferences/网络库、Flutter 跳鸿蒙原生页、Flutter 再开 Flutter 容器等场景。
