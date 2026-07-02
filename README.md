# HarmonyFlutterHybridDemo

这是一个参考 `ypho + easy_job_module` 的鸿蒙 & Flutter 混合项目示例。`harmony_host` 已补齐 DevEco Studio 识别 HarmonyOS 工程所需的项目级配置、`AppScope`、`entry` 模块、`EntryAbility`、资源和路由表；`flutter_module/.ohos/flutter_module` 也已生成，可用于演示实际混合项目搭建和业务链路。

已验证命令：

```sh
cd /Users/ypmma106/AndroidStudioProjects/YuPaoProject/HarmonyFlutterHybridDemo/harmony_host
DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk \
  /Applications/DevEco-Studio.app/Contents/tools/node/bin/node \
  /Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw.js \
  --mode module -p module=entry@default -p product=default -p buildMode=debug \
  assembleHap --analyze=normal --parallel --incremental --no-daemon
```

验证结果：`BUILD SUCCESSFUL`，产物在：

```text
harmony_host/entry/build/default/outputs/default/entry-default-unsigned.hap
```

注意：如果在 DevEco 中同步失败，确认 `DEVECO_SDK_HOME` 指向 `/Applications/DevEco-Studio.app/Contents/sdk`，不是 `/Applications/DevEco-Studio.app/Contents/sdk/default`。

示例业务场景：

- 鸿蒙原生首页打开 Flutter 职位详情页，并传入 `jobId/source`。
- 鸿蒙原生 Tab 嵌入 Flutter 职位列表页。
- Flutter 通过 `MethodChannel` 调用鸿蒙 Toast、用户信息、Preferences 持久化、鸿蒙网络库请求。
- Flutter 跳转鸿蒙原生页面。
- Flutter 再打开一个新的 Flutter 容器页面。
- Flutter 关闭当前容器并向宿主返回结果日志。

目录：

```text
HarmonyFlutterHybridDemo/
├── harmony_host/
│   ├── include_flutter.ts
│   ├── hvigorfile.ts
│   ├── hvigorconfig.ts
│   ├── oh-package.json5
│   ├── build-profile.json5
│   ├── AppScope/app.json5
│   └── entry/
│       ├── build-profile.json5
│       ├── oh-package.json5
│       └── src/main/
│           ├── module.json5
│           ├── ets/
│           │   ├── entryability/EntryAbility.ets
│           │   ├── pages/
│           │   ├── flutter/
│           │   ├── router/
│           │   └── channel/
│           └── resources/
└── flutter_module/
    ├── pubspec.yaml
    ├── .ohos/flutter_module/
    ├── lib/main.dart
    ├── lib/demo_bridge.dart
    └── pigeons/demo_api.dart
```

搭建顺序：

1. Flutter module 先使用 OHOS Flutter SDK 初始化，确保能生成 `.ohos/flutter_module`。
2. 宿主 `include_flutter.ts` 定位 Flutter hvigor 插件和 Flutter module 路径。
3. 宿主 `hvigorfile.ts` 挂载 `flutterHvigorPlugin`。
4. 宿主 `hvigorconfig.ts` 调用 `injectNativeModules`。
5. 宿主 `oh-package.json5` override `@ohos/flutter_module`、`@ohos/flutter_ohos`、`flutter_native_arm64_v8a`。
6. 宿主路由把 `flutter/...` 包装成 `/flutter/container`。
7. `FlutterContainerPage` 创建 FlutterEngine 并传 initialRoute。
8. `CustomFlutterEntry` 注册插件和 bridge。
9. Flutter `main.dart` 解析 `nativeParams` 并渲染页面。

和 ypho 的对应关系：

- `harmony_host/include_flutter.ts` 对应 `ypho/include_flutter.ts`。
- `FlutterContainerPage.ets` 对应 `ypho/features/feature_flutter/src/main/ets/pages/FlutterContainerPage.ets`。
- `FlutterTabPage.ets` 对应 `ypho/features/feature_flutter/src/main/ets/pages/FlutterTabPage.ets`。
- `CustomFlutterEntry.ets` 对应 `ypho/features/feature_flutter/src/main/ets/flutterEntry/CustomFlutterEntry.ets`。
- `HybridRouter.ets` 对应 `ypho/utils/router/src/main/ets/utils/YPRouter.ets` + `FlutterRouteService.ets` 的简化版。
- `DemoBridgeChannel.ets` 对应 `ypho/channel/src/main/ets/*.ets`，demo 使用 `MethodChannel` 演示，生产工程可扩展为 Pigeon。

打开方式：

```text
DevEco Studio -> Open -> HarmonyFlutterHybridDemo/harmony_host
```

如果修改了 Flutter 代码：

```sh
cd /Users/ypmma106/AndroidStudioProjects/YuPaoProject/HarmonyFlutterHybridDemo/flutter_module
/Users/ypmma106/fvm/versions/oh_flutter/3.35.8-ohos-1.0.1/bin/flutter pub get
/Users/ypmma106/fvm/versions/oh_flutter/3.35.8-ohos-1.0.1/bin/flutter build bundle --debug
```

如果打开后依赖同步失败：

- 修改 `harmony_host/oh-package.json5` 中 `@ohos/flutter_ohos` 和 `flutter_native_arm64_v8a` 的本机路径。
- 确认 Flutter SDK 配置：`flutter config --ohos-sdk=/Users/ypmma106/Library/Huawei/SdkCompat --enable-ohos`。
- 执行 DevEco 的 Sync / Build。

迁移到真实项目时，不要直接复制绝对路径；需要按本机 SDK、pub-cache、模块名调整依赖。
