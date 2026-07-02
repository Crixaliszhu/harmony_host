# ypho 鸿蒙路由体系详解

本文档聚焦 `ypho` 鸿蒙原生项目里的路由体系，目标是回答下面这些问题：

- 页面栈是谁持有的
- 页面跳转最终是怎么发生的
- `SysRouter` 和 `YPRouter` 分别负责什么
- 路由拦截器是怎么工作的
- 登录页、首页、业务页在路由层各自扮演什么角色

约束范围：

- 只讲鸿蒙原生路由体系
- 优先结合 `ypho` 真实实现说明
- 不展开跨端容器细节

---

## 1. 先给结论

`ypho` 的路由体系本质上是：

```text
RootPage 持有 NavPathStack
-> SysRouter 负责底层栈操作
-> YPRouter 负责统一业务跳转入口
-> InterceptorCollector 负责跳转前拦截
-> route_map.json / builder 负责页面注册
```

也就是说：

- 真正的页面栈是 ArkUI 的 `NavPathStack`
- `SysRouter` 是对 `NavPathStack` 的统一封装
- `YPRouter` 是业务层实际调用的统一入口
- 路由拦截器在跳转前改写或拦截行为

---

## 2. 路由模块在哪里

主模块路径：

- [utils/router](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router)

核心文件：

- [SysRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/SysRouter.ets)
- [YPRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/YPRouter.ets)
- [InterceptorCollector.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/interception/InterceptorCollector.ets)
- [LoginRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/LoginRouter.ets)
- [URIParser.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/URIParser.ets)
- [SingleTaskManager.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/SingleTaskManager.ets)

如果是第一次看，建议阅读顺序：

1. `RootPage`
2. `SysRouter`
3. `YPRouter`
4. `InterceptorCollector`
5. `LoginRouter`

---

## 3. 根路由栈从哪里来

真正的根路由栈在：

- [RootPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/products/phone/src/main/ets/pages/RootPage.ets)

关键代码可以概括成：

- 创建 `NavPathStack`
- 用 `Navigation(this.appPathStack)` 承载页面
- 在 `aboutToAppear()` 中把它挂给 `SysRouter.pageStack`

可以把它理解成：

```text
RootPage = 路由宿主页面
appPathStack = 全局主页面栈
SysRouter.pageStack = 对这个主栈的全局引用
```

这一步非常关键，因为后面所有页面跳转都依赖：

- `SysRouter.pageStack`

如果根页面没正确挂载，后面再多的 `navigate` 都没有真正的栈可操作。

---

## 4. 路由链路总流程

一次典型跳转可以抽象成：

```text
业务代码调用 YPRouter.navigate(...)
-> InterceptorCollector.doInterception(...)
-> YPRouter.doNavigate(...)
-> 根据路由类型分发
-> SysRouter.push(...)
-> NavPathStack.pushPath(...)
-> 页面入栈并渲染
```

如果是返回：

```text
业务代码调用 YPRouter.pop(...)
-> SysRouter.pop(...)
-> NavPathStack.pop(...)
```

---

## 5. SysRouter：底层栈操作器

文件：

- [SysRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/SysRouter.ets)

### 5.1 SysRouter 的定位

`SysRouter` 主要解决的是：

- 不让业务直接操作 `NavPathStack`
- 把压栈、出栈、移除、清空等基础行为统一收口

它更像“路由底座”，而不是业务跳转 API。

### 5.2 它持有的核心对象

最关键的一行是：

- `static pageStack: NavPathStack = new NavPathStack();`

这里的 `pageStack` 会在 `RootPage.aboutToAppear` 中被替换成真正的根栈引用。

### 5.3 它提供的基础能力

`SysRouter` 对外提供了这些常用方法：

- `push`
- `pop`
- `popWithIndex`
- `removeWithIndex`
- `removeByName`
- `clear`
- `removeByNavDestinationId`

它们分别对应：

- 入栈
- 返回
- 返回到指定索引
- 移除指定索引页面
- 按页面名移除
- 清空整个栈
- 按页面实例 id 移除

### 5.4 push 做了什么

`push` 不是简单一行 `pushPath`，它还处理了：

- 默认动画开关
- 回传结果
- 单例页逻辑
- move-to-top 逻辑
- replace 逻辑

其中很关键的是：

- `NavPathInfo(...)` 的回调

这使得 A 页面跳 B 页面后，B 页面 `pop(result)` 时，A 可以收到回传结果。

---

## 6. YPRouter：业务统一跳转入口

文件：

- [YPRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/YPRouter.ets)

### 6.1 为什么还要有 YPRouter

如果只有 `SysRouter`，业务就要自己决定：

- 这是原生页还是别的类型页面
- 该不该拦截
- 参数怎么解析
- 是否需要 replace
- 是否需要 move2Top

`YPRouter` 的作用就是把这些判断集中处理掉，让业务只关心：

- 我要跳到哪
- 我带什么参数

### 6.2 业务最常用的几个方法

常见入口有：

- `navigate`
- `pop`
- `navigate2Main`
- `removeByName`
- `removeByIndex`

其中最核心的是：

- `YPRouter.navigate(uriStr, params, onResult, enableReplace, move2Top)`

### 6.3 navigate 的流程

`navigate` 会先做两步：

1. 打日志
2. 走拦截器

拦截器允许：

- 放行
- 拦截
- 重定向

只有通过拦截器后，才会进入真正的 `doNavigate`。

### 6.4 doNavigate 的职责

`doNavigate` 负责把“一个字符串路由”最终变成底层压栈行为。

它会处理这些情况：

- 绝对 URI
- 非绝对 URI
- 页面路径解析
- 参数提取
- 页面类型分发
- 最终调 `jumpForNative` 或其他分支

从原生视角，你可以先记成：

- `YPRouter` 负责理解业务传入的路由字符串
- `SysRouter` 负责真正改动页面栈

---

## 7. 页面类型与页面名

在 `YPRouter` 里可以看到一些特殊页面名常量，但从纯鸿蒙原生视角，先关注最基础的一类：

- 原生页面路径

例如：

- `/login/tel_login_page`
- `/loading/loading_page`
- `/verification/verification_page`
- `/role/select_role_page`

这类页面最终都会落到：

- `jumpForNative`

然后进入：

- `SysRouter.push({ pageName, params, ... })`

所以从原生页面开发角度，最重要的是：

- 你的页面有没有注册成一个可识别的页面名
- 业务调用时传的页面名是否正确

---

## 8. 路由参数怎么传

路由参数主要通过：

- `params`

跟着 `pageName` 一起传给 `SysRouter.push(...)`，最后挂在 `NavPathInfo` 上。

在页面里读取参数，常见方式是：

- `NavDestination().onReady((context) => { ... })`
- 从 `context.pathInfo.param` 中读取

典型例子见：

- [RecruitFilterPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_filter_page/RecruitFilterPage.ets)

这里的做法是：

1. 页面定义自己的路由参数类型
2. `onReady` 时从 `context.pathInfo.param` 取值
3. 转成页面本地状态

这是一种很推荐的写法，因为：

- 参数边界清晰
- 页面不依赖外部全局单例
- 回看代码时很容易知道页面需要哪些入参

---

## 9. 页面回传结果怎么做

`ypho` 的回传机制建立在：

- `NavPathInfo` 的回调
- `SysRouter.pop(backResult)`

工作方式是：

1. A 页面调用 `YPRouter.navigate(..., onResult)`
2. B 页面处理完后 `SysRouter.pop(true, result)`
3. 路由栈出栈时把 `result` 回传给 A 页面

典型例子：

- [RecruitFilterPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_filter_page/RecruitFilterPage.ets)

在筛选页底部确认时：

- `SysRouter.pop(true, entity)`

这就表示：

- 关闭当前页
- 把筛选结果实体带回上一页

这类模式很适合：

- 筛选页
- 选择器页
- 弹窗页
- 编辑完成回传页

---

## 10. 路由拦截器体系

文件：

- [InterceptorCollector.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/interception/InterceptorCollector.ets)

### 10.1 它解决什么问题

有些跳转不能简单“看到路径就直接进页面”，例如：

- 某些页面需要先登录
- 某些路径要改跳另一个页面
- 某些 deeplink 要被特殊处理
- 某些页面需要按角色分流

这时就需要拦截器。

### 10.2 拦截器怎么注册

拦截器通常在业务主框架页里注册，例如：

- [MainPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry/src/main/ets/pages/MainPage.ets)

`MainPage` 会在初始化阶段注册一批拦截器，例如：

- 投诉路由拦截
- 企业认证路由拦截
- 客服路由拦截
- 通知设置路由拦截
- 消息路由拦截

这说明一个重要设计点：

- 路由拦截器不一定在 router 模块里声明业务规则
- 业务模块可以把自己的路由规则注册进全局路由系统

### 10.3 InterceptorCollector 怎么分发

`InterceptorCollector` 内部主要维护两套容器：

- `interceptorMap`
  - 按 path 匹配
- `interceptorRNSet`
  - 另一类特殊匹配集合

从原生视角先关注 path 匹配即可：

1. 根据 URI 找 path
2. 查拦截器
3. 如果命中，执行 `onProcess`
4. 决定是否继续分发
5. 如有需要，再通过 `onRedirect` 改跳目标

### 10.4 拦截器的返回语义

从 `doInterception` 的实现看，可以简单理解成：

- 返回继续
  - 正常往下跳
- 返回拦截
  - 本次跳转不再继续
- 返回重定向
  - 改跳另一个目标

---

## 11. 登录路由保护机制

文件：

- [LoginRouter.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/utils/router/src/main/ets/utils/LoginRouter.ets)

这是 `ypho` 路由层里一个非常值得学习的实现。

### 11.1 为什么单独有 LoginRouter

登录流程通常和普通页面不一样，它有几个特殊点：

- 不能重复拉起多个登录页
- 登录流程内可能还有隐私弹窗、绑定手机号、冻结弹窗等子页
- 这些子页出现时，仍然要认为“当前还在登录流程中”

所以项目没有简单地直接 everywhere 调：

- `YPRouter.navigate('/login/base_login_page')`

而是通过：

- `LoginRouter.start(...)`

统一收口。

### 11.2 它做了什么保护

`LoginRouter` 在启动前会取当前栈：

- `SysRouter.pageStack.getAllPathName()`

然后调用：

- `shouldSkipLoginStartByStack(...)`

这个判断逻辑的核心是：

- 如果栈顶当前已经处于“一个有效的登录流程段”里，就阻止重复 start

它识别了两类页面：

- 主登录页
- 登录流程中的合法子页面

这比简单判断“栈里有没有登录页”更靠谱，因为：

- 旧历史栈里的登录页不一定代表当前仍在登录流程
- 但主登录页之上的隐私弹窗、绑定页等，需要继续算作登录流程

### 11.3 什么时候应该用 LoginRouter

只要语义是：

- 发起登录流程

就应该优先走：

- `LoginRouter.start()`

而不是直接写死某个登录页面路由。

---

## 12. 页面注册方式

`ypho` 中页面通常不是“只写一个 `@Component` 就自动能跳”，而是需要有明确注册方式。

常见注册方式有两种：

### 12.1 Builder 入口

很多页面文件里会写：

```ts
@Builder
export function routerEntry() {
  XxxPage()
}
```

典型例子：

- [LoginPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_login/src/main/ets/pages/tel_login/LoginPage.ets)
- [RecruitFilterPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_filter_page/RecruitFilterPage.ets)

### 12.2 route_map.json

部分模块会在资源里维护路由表，例如：

- [common/uicomponents/src/main/resources/base/profile/route_map.json](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/resources/base/profile/route_map.json)

这里会绑定：

- 页面名
- 页面源码
- builder 名

所以如果遇到“页面文件已经写了，但跳不过去”，通常要检查：

1. 是否有 builder 导出
2. 是否被路由表登记
3. 跳转的 name 是否与登记名一致

---

## 13. 页面返回与回退策略

在 `ypho` 中，返回通常有三种方式：

- `YPRouter.pop()`
- `SysRouter.pop()`
- 系统返回键时手动接管

### 13.1 公共组件里的默认返回

例如：

- [TitleBarView.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/common/uicomponents/src/main/ets/components/TitleBarView.ets)

默认行为是：

- 如果传了 `onBackClick`，走自定义逻辑
- 否则 `YPRouter.pop()`

这是一种很好的公共组件设计：

- 默认可用
- 特殊页面又能覆盖

### 13.2 页面自己接管返回

例如：

- [RecruitFilterPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_filter_page/RecruitFilterPage.ets)

通过：

- `.onBackPressed(() => { SysRouter.pop(); return true })`

显式接管系统返回。

这类写法适合：

- 需要做回传
- 需要阻止默认行为
- 需要先做状态处理再退出

---

## 14. 单例页与 move2Top

`SysRouter.push` 中有一套很重要的逻辑：

- 判断 `isMove2Top`
- 判断页面是否已存在栈中
- 如果存在但不在栈顶，就 `popToName`
- 然后给该页发送“新 intent”类消息

这意味着 `ypho` 支持这样一种路由语义：

- 如果某个页面已经打开过，就不要重复开新实例
- 而是把它移动到顶部并更新参数

这类页面适合：

- 首页
- 某些主功能页
- 某些要求单例的流程页

这是一个典型的“业务语义驱动路由”的设计，而不是所有页面都一律多开。

---

## 15. MainPage 在路由体系中的角色

文件：

- [MainPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry/src/main/ets/pages/MainPage.ets)

`MainPage` 在路由体系里扮演两个重要角色：

### 15.1 业务主容器

它是首页主框架，负责：

- 管理主 Tab
- 承载业务主视图

### 15.2 路由系统装配点

它还负责：

- 注册业务路由拦截器
- 注册一批路由兼容映射

这说明一个很关键的工程事实：

- 路由模块负责机制
- 主业务页负责把业务规则装配进去

所以查“为什么这个页面会被特殊拦截/重定向”时，不仅要看 router 模块，也要看 `MainPage` 初始化逻辑。

---

## 16. 实战场景 1：打开登录流程

推荐链路：

```text
业务代码
-> LoginRouter.start(params)
-> 检查当前是否已在登录流程
-> 若未处于登录流程，则 YPRouter.navigate('/login/base_login_page', ...)
-> 登录主页面再根据内部逻辑跳转手机号登录页/其他登录页
```

适用原因：

- 防止重复拉起登录栈
- 统一登录流程入口
- 日志与问题排查更集中

---

## 17. 实战场景 2：打开筛选页并回传结果

推荐链路：

```text
A 页面 navigate 到筛选页
-> 筛选页 onReady 读取参数
-> 用户选择筛选条件
-> 点击确认时 SysRouter.pop(true, filterEntity)
-> A 页面 onResult 收到 filterEntity
```

对应样例：

- [RecruitFilterPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_recruit/src/main/ets/recruit/pages/recruit_filter_page/RecruitFilterPage.ets)

这是 `ypho` 路由体系里很标准的一种“结果页”模式。

---

## 18. 实战场景 3：首页主框架页承载多业务 Tab

典型样例：

- [MainPage.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry/src/main/ets/pages/MainPage.ets)
- [HomeTabBar.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry/src/main/ets/components/HomeTabBar.ets)
- [MainViewModel.ets](/Users/ypmma106/AndroidStudioProjects/YuPaoProject/ypho/features/feature_main_entry/src/main/ets/vm/MainViewModel.ets)

这里的经验是：

- 主框架页不应该自己手写所有子页面跳转细节
- 更适合承接“主容器 + 路由装配 + 业务初始化”

这样可以把：

- 页面流转
- 登录态变化
- 主 Tab 切换
- 特殊弹窗拦截

都集中在主框架层管理。

---

## 19. 排查路由问题的推荐顺序

遇到“页面打不开 / 打开错页 / 回退异常 / 重复打开”的问题，建议按这个顺序查。

### 19.1 先看调用点

确认：

- 调的是 `YPRouter.navigate` 还是 `LoginRouter.start`
- 传的路由名是什么
- 参数是否正确

### 19.2 再看有没有被拦截

重点看：

- `InterceptorCollector`
- `MainPage` 注册了哪些拦截器

### 19.3 再看页面是否注册

确认：

- 页面是否导出 `routerEntry`
- 是否进入了路由表
- 页面名是否一致

### 19.4 再看底层路由栈

确认：

- `RootPage` 是否已创建
- `SysRouter.pageStack` 是否已挂载
- `getAllPathName()` 当前栈长什么样

### 19.5 最后看特殊语义

比如：

- 是否设置了 `move2Top`
- 是否命中了单例页逻辑
- 是否是登录流程保护导致被跳过

---

## 20. 一句话总结

`ypho` 的鸿蒙路由体系，可以理解成“`RootPage` 持有全局 `NavPathStack`，`SysRouter` 负责底层栈操作，`YPRouter` 负责业务统一跳转入口，`InterceptorCollector` 负责跳转前规则控制，业务主框架页负责把具体业务路由规则装配进去”的一套分层路由设计。
