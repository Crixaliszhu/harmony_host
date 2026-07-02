# ypho HarmonyOS 本地运行说明

本文档以当前仓库已经验证通过的本地配置为准，用于在 DevEco Studio / 命令行下完成 `ypho` 的 HarmonyOS 模拟器运行。

## 当前已验证版本

- DevEco Studio SDK 根目录：`/Applications/DevEco-Studio.app/Contents/sdk`
- Flutter SDK：`oh_flutter/3.35.8-ohos-1.0.1`
- 模拟器系统：`HarmonyOS 6.1.1(24)`
- `compileSdkVersion`：`6.1.1(24)`
- `compatibleSdkVersion`：`5.0.1(13)`
- `targetSdkVersion`：`5.0.1(13)`

## 重要说明

- 团队飞书文档里提到的 `oh_flutter/3.27.5-ohos-1.0.0` 已经过时，当前仓库实际跑通的是 `oh_flutter/3.35.8-ohos-1.0.1`。
- 不要把本地环境回退到旧版 Flutter SDK，否则会重新触发 `pub get` / `flutter har` / `ohpm install` 相关问题。
- `easy_job_module` 目录下的鸿蒙 Flutter 说明以 `easy_job_module/AGENTS.md` 为准。

## 本地环境变量

Mac 下建议配置如下环境变量：

```bash
export DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk
export HOS_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk
export OHOS_BASE_SDK_HOME=/Users/$USER/Library/OpenHarmony/Sdk/13
export OHOS_SDK_HOME=/Users/$USER/Library/OpenHarmony/Sdk
export PATH="/Applications/DevEco-Studio.app/Contents/tools/ohpm/bin:/Applications/DevEco-Studio.app/Contents/tools/hvigor/bin:/Applications/DevEco-Studio.app/Contents/sdk/default/openharmony/toolchains:$PATH"
```

`ypho/.env.local` 里需要配置 Flutter hvigor 插件路径：

```bash
Flutter_Hvigor_Path=/Users/<your-name>/fvm/versions/oh_flutter/3.35.8-ohos-1.0.1/packages/flutter_tools/hvigor
```

## Flutter 模块准备

先在 `easy_job_module` 下使用鸿蒙 Flutter SDK：

```bash
cd /Users/ypmma106/AndroidStudioProjects/YuPaoProject/easy_job_module
fvm use oh_flutter/3.35.8-ohos-1.0.1
fvm flutter pub get
```

如果 `pub get` 报 Dart SDK 版本不匹配，说明当前 Flutter 版本不对，先检查 `fvm use` 是否已切换到 `oh_flutter/3.35.8-ohos-1.0.1`。

## ypho 构建命令

```bash
cd /Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho
/Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw assembleHap --no-daemon -p buildMode=debug -p product=default
```

成功后产物位于：

```text
ypho/products/phone/build/default/outputs/default/
```

## 模拟器准备

先检查手机镜像是否已下载：

```bash
/Applications/DevEco-Studio.app/Contents/tools/emulator/Emulator -imageList -deviceType Phone
```

如果 `HarmonyOS 6.1.1(24)` 的 `downloaded` 为 `false`，先执行：

```bash
/Applications/DevEco-Studio.app/Contents/tools/emulator/Emulator -install -deviceType Phone -osVersion 'HarmonyOS 6.1.1(24)' -imageRoot "$HOME/Library/Huawei/Sdk" -force
```

创建并启动一个新的手机模拟器：

```bash
/Applications/DevEco-Studio.app/Contents/tools/emulator/Emulator -create 'Pura90Clean' -deviceType Phone -osVersion 'HarmonyOS 6.1.1(24)' -imageRoot "$HOME/Library/Huawei/Sdk" -screenProfile 'Pura 90'
/Applications/DevEco-Studio.app/Contents/tools/emulator/Emulator -start 'Pura90Clean' -imageRoot "$HOME/Library/Huawei/Sdk"
```

检查设备是否在线：

```bash
hdc list targets
```

正常会看到类似：

```text
127.0.0.1:5555
```

## 安装并启动应用

```bash
hdc -t 127.0.0.1:5555 install -r '/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/build/default/outputs/default/<your-hap>.hap'
hdc -t 127.0.0.1:5555 shell aa start -a EntryAbility -b com.yupao.zhho
```

查看前台任务：

```bash
hdc -t 127.0.0.1:5555 shell aa dump --mission-list
```

应用正常起来后，`com.yupao.zhho:phone:EntryAbility` 会进入 `FOREGROUND`。

## 本次已处理的关键问题

### 1. Flutter / Dart 版本不匹配

现象：

```text
The current Dart SDK version is 3.8.1.
Because easy_job_module requires SDK version >=3.9.0 <4.0.0
```

处理方式：

- 使用 `oh_flutter/3.35.8-ohos-1.0.1`
- 重新执行 `fvm flutter pub get`

### 2. Flutter HAR 路径缺失

现象：

```text
flutter_embedding_debug.har does not exist
```

处理方式：

- 确认 `ypho/oh-package.json5` 中 `@ohos/flutter_ohos` 与 `flutter_native_arm64_v8a` 指向当前 `oh_flutter/3.35.8-ohos-1.0.1`
- 确认 `ypho/.env.local` 中 `Flutter_Hvigor_Path` 正确

### 3. ohpm 找不到旧插件 `net_plugin`

现象：

```text
Fetch local folder package error ... oh_modules/net_plugin does not exist
```

处理方式：

- 当前生成出来的 OHOS Flutter 插件名称是 `yp_network`，不是旧的 `net_plugin`
- 宿主工程依赖与引用要同步使用 `yp_network`

### 4. compileSdkVersion 不足

当前仓库需要：

```json
"compileSdkVersion": "6.1.1(24)"
```

如果仍停留在低版本，容易在当前依赖组合下出现编译失败。

### 5. 模拟器存在壳实例但没有可用镜像

现象：

- DevEco Studio 里能看到设备名
- `hdc list targets` 为空
- 模拟器日志里可能有 `can not read uuid file`

处理方式：

- 先下载 `HarmonyOS 6.1.1(24)` 手机镜像
- 再基于该镜像新建实例

## 当前相关文件

- Flutter hvigor 入口：[include_flutter.ts](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/include_flutter.ts)
- 本地 Flutter hvigor 配置：[.env.local](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/.env.local)
- Harmony 编译版本：[build-profile.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/build-profile.json5)
- Flutter / OHOS 依赖覆盖：[oh-package.json5](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/oh-package.json5)
- Flutter 模块说明：[easy_job_module/AGENTS.md](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/easy_job_module/AGENTS.md)
