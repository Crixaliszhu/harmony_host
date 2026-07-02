# ypho 鸿蒙网络与数据层详解

本文档聚焦 `ypho` 鸿蒙原生项目中的网络层与数据层，目标是回答这些问题：

- 接口请求从页面发起后，最终是怎么走到底层 HTTP 的
- `utils/netcore` 和 `datas/*` 的职责边界是什么
- `RespResult`、`LDS`、`Rep` 在项目里各自扮演什么角色
- 什么时候用 Preferences，什么时候用 RDB
- 新增一个接口或一个数据仓库时，推荐怎么落地

约束范围：

- 只讲鸿蒙原生网络与数据层
- 结合 `ypho` 当前真实实现说明
- 不展开跨端通道的数据协作

---

## 1. 先给结论

`ypho` 的网络与数据链路可以先理解成：

```text
Page / ViewModel
-> Data Rep
-> RDS / LDS
-> utils/netcore
-> HttpService
-> @ohos.net.http
```

其中：

- `utils/netcore`
  - 负责通用 HTTP 基础设施
- `datas/*`
  - 负责业务数据域封装
- `LDS`
  - 偏本地数据源
- `Rep`
  - 偏业务仓库、数据聚合与流程组织

---

## 2. 网络基础设施在哪里

路径：

- [utils/netcore](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore)

关键文件：

- [HttpService.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/service/HttpService.ets)
- [HeaderFactory.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/header/HeaderFactory.ets)
- [BaseReqParams.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/request/BaseReqParams.ets)
- [RespResult.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/result/RespResult.ets)
- [HttpHeaderInject.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/inject/HttpHeaderInject.ets)
- [HttpResultInject.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/inject/HttpResultInject.ets)
- [NetEnvConfig.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/header/NetEnvConfig.ets)
- [BaseReqURL.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/header/BaseReqURL.ets)

---

## 3. 请求从哪里真正发出去

真正发请求的底层类是：

- [HttpService.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/service/HttpService.ets)

底层使用的鸿蒙能力是：

- `@ohos.net.http`

在文件中可以看到：

- `const httpRequestCore = http.createHttp()`

这说明项目没有直接在每个业务里调用原生 HTTP，而是统一走 `HttpService`。

---

## 4. HttpService 的职责

`HttpService` 主要做三类事情：

- 普通接口请求
  - `request`
- 原始请求
  - `rawRequest`
- 文件上传
  - `uploadFile`

### 4.1 request 的标准流程

`request` 里大致会做这些步骤：

1. 校验 `BaseReqParams`
2. 根据相对路径拼完整 URL
3. 处理 body
4. 构造 header
5. 输出 curl / 请求日志
6. 触发 loading 拦截器
7. 发起原生 HTTP 请求
8. 统一解析结果
9. 关闭 loading
10. 返回 `RespResult<T>`

也就是说，业务层不会直接面对：

- 原始 `HttpResponse`
- 生硬的错误码判断
- 手动拼环境 URL

这些都被网络基础设施收口了。

### 4.2 handleResult 是响应分流核心

`HttpService` 内部的 `handleResult` 做了最关键的一步：

- 区分网络失败
- 区分业务失败
- 区分业务成功

约定是：

- `BaseBizEntity.code == 0`
  - 视为业务成功
- 否则
  - 视为业务失败

这使得上层代码可以稳定依赖：

- `RespResult.success`
- `RespResult.fail`

而不是每个页面重复写一遍 if/else。

---

## 5. 请求参数对象怎么组织

请求参数统一使用：

- [BaseReqParams.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/request/BaseReqParams.ets)

主要字段包括：

- `url`
- `content`
- `httpMethod`
- `option`
- `header`
- `multiFormDataList`

这个对象的意义是：

- 让所有请求使用同一种入参结构
- 方便统一扩展 option、header、上传数据

如果以后新增网络能力，比如：

- 特殊超时
- 特殊 header
- 上传场景

通常也是在 `BaseReqParams` 或 `Option` 这层扩展。

---

## 6. Header 是怎么构造的

Header 构造统一在：

- [HeaderFactory.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/header/HeaderFactory.ets)

### 6.1 HeaderFactory 负责什么

它主要负责：

- 构造 HTTP 方法
- 拼接完整 URL
- 生成请求头
- 生成签名
- 填充设备与应用信息

从实现可以看到，header 里会带很多统一字段，例如：

- `timestamp`
- `nonce`
- `sign`
- `packagename`
- `channel`
- `packageversion`
- `brand`
- `model`
- `token`
- `uid`
- `userrole`

这说明：

- 业务接口的通用头信息并不是在业务模块里散落维护
- 而是统一在 Header 工厂里生成

### 6.2 Header 注入机制

HeaderFactory 并不直接知道当前用户 token 是什么，它是通过：

- `HttpHeaderInject.headerSupplier`

拿到动态信息的。

也就是说：

- 网络层定义“需要哪些信息”
- 宿主层负责“当前信息从哪里来”

这让网络层保持了基础设施属性，不直接依赖具体账号模块实现。

---

## 7. 请求头与结果拦截是怎么接到宿主里的

应用初始化文件：

- [AppInit.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/init/AppInit.ets)

这里做了两件关键注入：

- `HttpHeaderInject.headerSupplier = new AppHeaderSupplier()`
- `HttpResultInject.interceptor = new YPNetInterceptor()`

分别对应：

- 请求头数据提供者
- 网络结果统一拦截器

### 7.1 HeaderSupplier 负责什么

主要负责给网络层提供：

- token
- userId
- role

### 7.2 NetInterceptor 负责什么

主要负责处理：

- showLoading
- hideLoading
- notifyErrorResult

这意味着通用网络弹错、loading、某些全局错误处理，都可以在这一层集中控制。

---

## 8. 环境切换怎么做

环境相关核心文件：

- [NetEnvConfig.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/header/NetEnvConfig.ets)
- [BaseReqURL.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/header/BaseReqURL.ets)

### 8.1 NetEnvConfig 的职责

负责：

- 读取当前环境配置
- 设置当前环境
- 判断是否测试环境

### 8.2 BaseReqURL 的职责

负责：

- 根据环境返回不同的 base URL

所以一个请求的完整地址生成逻辑是：

```text
业务给相对路径
-> HeaderFactory.buildURL(relativePath)
-> BaseReqURL.getBaseUrl()
-> 拼出最终请求地址
```

---

## 9. RespResult：上层业务最该熟悉的返回模型

文件：

- [RespResult.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/netcore/src/main/ets/http/result/RespResult.ets)

### 9.1 为什么它重要

因为在 `ypho` 里，大多数业务层拿到的网络结果不是原始 HTTP 响应，而是：

- `RespResult<T>`

它是页面、ViewModel、数据层真正打交道的主返回对象。

### 9.2 它的结构

核心结构是：

- `success?: RespSuc<T>`
- `fail?: RespFail`

也就是：

- 成功和失败只会有一个有效

### 9.3 它提供的常用能力

常用方法包括：

- `isOK()`
- `getSucData()`
- `onEachSuccess(...)`
- `onEachFail(...)`
- `onEachResult(...)`
- `mapSuccess(...)`

这让上层代码可以写成更清晰的链式处理，而不是反复手拆 `success` / `fail`。

### 9.4 失败类型有哪些

`RespFail` 按语义分了几类：

- 输入参数异常
- 网络异常
- 业务请求错误
- 返回参数转换异常
- 未登录

这很有价值，因为它把“失败”分成了不同层次，而不是一个笼统的“请求失败”。

---

## 10. datas 层的定位

路径：

- [datas](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas)

按业务域拆成很多模块，例如：

- `data_account`
- `data_login`
- `data_recruit`
- `data_message`
- `data_upload`
- `data_cms`

### 10.1 为什么要有 datas 层

如果页面直接依赖 `HttpService`，会出现几个问题：

- 页面要自己拼请求
- 页面要自己管缓存
- 页面要自己管本地存储
- 业务规则散落在 UI 层

`datas` 层就是为了解决这个问题，让页面只关心：

- 我要什么数据
- 成功后怎么展示

而不是关心：

- 接口地址怎么拼
- token 怎么带
- 数据该缓存到哪里

### 10.2 datas 层的常见子角色

在 `ypho` 里，`datas` 层常见几类对象：

- `Rep`
- `LDS`
- `RDS`
- `Entity / Model`

可以先粗略这样理解：

- `Rep`
  - Repository，业务仓库，组织流程和多个数据源
- `LDS`
  - Local Data Source，本地数据源
- `RDS`
  - Remote Data Source，远程数据源
- `Entity / Model`
  - 请求体、响应体、业务模型

---

## 11. LDS：本地数据源

### 11.1 LoginLDS

文件：

- [LoginLDS.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas/data_login/src/main/ets/LoginLDS.ets)

这个类很典型，负责：

- 保存 token
- 获取 token
- 清空 token

底层依赖：

- `PreferenceManager`

说明它的定位非常纯粹：

- 登录 token 的本地存取

### 11.2 AccountLDS

文件：

- [AccountLDS.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas/data_account/src/main/ets/data/login/repo/AccountLDS.ets)

它负责：

- 保存用户信息
- 获取用户信息
- 判断是否已登录
- 获取当前用户 id
- 监听用户信息变化

这个类展示了 `LDS` 的一个典型特征：

- 不仅仅是 get/set
- 还会围绕某类本地数据提供“轻业务语义”的访问方法

例如：

- `isLogin()`
- `isBossRole()`
- `onUser(...)`

这比让页面自己直接读 key/value 更合理。

---

## 12. Rep：仓库层

`Rep` 一般是页面和数据层之间更常见的桥梁。

### 12.1 UploadRep

文件：

- [UploadRep.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas/data_upload/src/main/ets/upload/rep/UploadRep.ets)

这个类很好地展示了 `Rep` 的价值：

- 对外暴露“上传”这个业务动作
- 内部组织申请上传地址、上传文件、带进度上传等逻辑

它不是单纯的 HTTP 包装，而是更贴近业务场景：

- `upload`
- `uploadFile`
- `uploadFilePut`
- `uploadFileWithProgress`

也就是说，上层不需要知道：

- 是先申请 OSS 信息还是直接上传
- 是 PUT 还是 multipart/form-data
- 进度回调底层怎么接

这些都被 `Rep` 收口了。

### 12.2 Rep 的推荐职责

在 `ypho` 里，比较适合交给 `Rep` 的内容有：

- 组织多个远端/本地数据源
- 做业务数据聚合
- 处理数据缓存策略
- 提供更贴业务语义的 API

不太建议把纯 UI 状态或页面临时逻辑塞到 `Rep` 里。

---

## 13. RDB：结构化本地数据库

典型文件：

- [CMSRdbStoreManager.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/datas/data_cms/src/main/ets/dialog/db/CMSRdbStoreManager.ets)

### 13.1 它展示了什么

它是一个很标准的本地数据库管理类，负责：

- 建库
- 建表
- 插入
- 查询
- 删除

### 13.2 它为什么重要

它说明 `ypho` 的本地数据不只有轻量 KV，还有结构化关系型存储。

适合这类场景：

- 本地配置项结构复杂
- 需要批量更新
- 需要按条件筛选查询
- 数据量明显大于普通开关和小对象

### 13.3 RDB 和 Preferences 的边界

可以这样记：

- Preferences
  - token、用户、开关、次数统计、小对象
- RDB
  - 结构化、本地缓存表、批量查询数据

---

## 14. PreferenceManager：全项目最常用的本地存储入口

文件：

- [PreferenceManager.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/datastore/src/main/ets/datasource/PreferenceManager.ets)

### 14.1 它在数据层里的地位

很多 `LDS` 最终都依赖它，所以它相当于：

- 原生轻量存储的统一门面

### 14.2 它提供了什么能力

- `setValue`
- `setValueSync`
- `getValue`
- `getValueSync`
- `deleteValue`
- `hasValue`
- `on`
- `off`

其中 `on/off` 很值得注意，因为这意味着：

- 本地存储还承担了一部分可观察状态源的作用

这也是为什么像 `AccountLDS` 会直接基于它做用户信息监听。

---

## 15. 页面、ViewModel、Data 层的推荐调用方向

推荐的数据流向是：

```text
Page
-> ViewModel
-> Rep
-> LDS / RDS
-> HttpService / PreferenceManager / RDB
```

### 15.1 为什么建议这样走

因为这样可以把职责压平：

- 页面不碰底层 HTTP
- 页面不直接拼 key
- ViewModel 不直接写数据库 SQL
- Rep 不写页面展示逻辑

### 15.2 什么不建议做

不建议：

- 页面直接调 `HttpService`
- 页面直接操作 `PreferenceManager`
- 页面直接写 RDB 查询

除非是非常局部、非常轻量且团队已有明确例外约定。

---

## 16. 新增一个接口的推荐落地步骤

如果你要在 `ypho` 里接一个新接口，建议按这个顺序做。

### 第一步：先判断落在哪个 data 模块

例如：

- 登录相关
  - `data_login`
- 招工相关
  - `data_recruit`
- 账号相关
  - `data_account`

### 第二步：定义请求/响应模型

建议先补：

- Req Params
- Resp Entity / Model

### 第三步：补远端调用层

如果已有现成 `RDS` / service 风格，优先沿用模块原有模式，不要随便起新套路。

### 第四步：补 Rep

在 `Rep` 中做：

- 请求调用
- 数据转换
- 本地缓存联动
- 对外暴露业务语义 API

### 第五步：必要时补 LDS

如果这个接口结果要本地缓存，再加：

- `LDS`

### 第六步：上层再由 ViewModel 调用

最终页面拿到的应该是：

- 业务可用数据
- 或 `RespResult<T>`

而不是最底层 HTTP 细节。

---

## 17. 新增一个本地存储能力的推荐步骤

### 17.1 如果是轻量 KV

优先：

- 基于 `PreferenceManager`
- 新建对应 `LDS`

例如：

- 某个页面引导是否展示过
- 某个用户的某项轻量配置

### 17.2 如果是结构化数据

优先：

- 评估是否需要 RDB
- 像 `CMSRdbStoreManager` 这样单独封装数据库管理类

不要把复杂结构硬塞进一个大 JSON 再丢给 Preferences。

---

## 18. 数据层常见命名习惯

从 `ypho` 当前工程看，比较常见的命名语义有：

- `Rep`
  - 仓库、聚合层
- `LDS`
  - 本地数据源
- `RDS`
  - 远端数据源
- `Entity`
  - 业务实体
- `ReqParams`
  - 请求参数
- `NetModel`
  - 网络返回模型

如果新增代码，建议尽量沿用这些命名习惯，而不是混入完全不同的一套名词。

---

## 19. 常见问题排查顺序

### 19.1 接口没打出去

优先看：

1. `BaseReqParams.url` 是否正确
2. `HeaderFactory.buildURL` 拼接后是否正确
3. 当前环境是否正确
4. `HttpService.request` 是否被调用

### 19.2 请求成功但页面没数据

优先看：

1. `RespResult.isOK()` 是否为 true
2. `BaseBizEntity.code` 是否真的是 0
3. `Rep` 是否做了额外过滤/转换
4. ViewModel 是否正确接收和更新状态

### 19.3 本地缓存读不到

优先看：

1. `PreferenceManager` key 是否一致
2. 是否先写后读
3. 是否用错 sync / async 读取方式
4. `LDS` 是否做了额外 key 拼装

### 19.4 结构化缓存异常

优先看：

1. RDB 表是否已创建
2. version 是否正确
3. 插入时分片/字段映射是否正确
4. 查询条件是否匹配

---

## 20. 一句话总结

`ypho` 的鸿蒙网络与数据层，是一套“`utils/netcore` 负责通用 HTTP 基础设施，`datas/*` 负责按业务域组织 `Rep/LDS/RDS`，`RespResult` 负责统一返回语义，`PreferenceManager` 与 RDB 分别承接轻量和结构化本地数据”的分层体系；页面和 ViewModel 应尽量站在这套体系之上使用数据，而不是直接下沉到底层实现。
