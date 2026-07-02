import { HybridRouter } from '../router/HybridRouter'
import { FlutterTabPage } from './FlutterTabPage'
import { HybridRouteConstants } from '../router/HybridRouter'
import { flutterContainerEntry } from './FlutterContainerPage'

@Builder
function nativeDetailBuilder() {
  NativeDetailPage()
}

@Entry
@Component
struct RootPage {
  private pathStack: NavPathStack = new NavPathStack()

  aboutToAppear(): void {
    HybridRouter.bindStack(this.pathStack)
    HybridRouter.registerDemoRoutes()
  }

  build() {
    Navigation(this.pathStack) {
      Column({ space: 16 }) {
        Text('Harmony + Flutter Hybrid Demo')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 24 })

        Button('鸿蒙打开 Flutter 职位详情')
          .onClick(() => {
            const params = new DemoParams()
            params.set('jobId', 'J10001')
            params.set('source', 'native_home_card')
            HybridRouter.open('flutter/job/detail', params.values)
          })

        Button('旧路由映射到 Flutter')
          .onClick(() => {
            const params = new DemoParams()
            params.set('jobId', 'J20002')
            params.set('source', 'legacy_route')
            HybridRouter.open('NativeJobDetail', params.values)
          })

        Button('打开鸿蒙原生详情页')
          .onClick(() => {
            const params = new DemoParams()
            params.set('title', '鸿蒙原生详情页')
            params.set('message', '这是宿主原生页面，可由 Flutter 通过 MethodChannel 打开。')
            HybridRouter.open('/native/detail', params.values)
          })

        Text('下方演示原生 Tab 嵌入 Flutter 列表')
          .fontSize(14)
          .fontColor('#666666')

        Column() {
          FlutterTabPage({ route: 'flutter/job/list' })
        }
        .height(360)
        .width('100%')
        .border({ width: 1, color: '#dddddd', radius: 12 })
      }
      .width('100%')
      .height('100%')
      .padding(16)
    }
    .title('Hybrid Demo')
    .navDestination(this.pageMap)
  }

  @Builder
  pageMap(name: string) {
    if (name === HybridRouteConstants.FLUTTER_CONTAINER_PAGE) {
      flutterContainerEntry()
    } else if (name === HybridRouteConstants.NATIVE_DETAIL_PAGE) {
      nativeDetailBuilder()
    }
  }
}

class DemoParams {
  values: Record<string, Object> = {}

  set(key: string, value: Object): void {
    this.values[key] = value
  }
}

@Component
struct NativeDetailPage {
  @State private title: string = '鸿蒙原生详情页'
  @State private message: string = ''

  build() {
    NavDestination() {
      Column({ space: 16 }) {
        Text(this.title)
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
        Text(this.message)
          .fontSize(15)
          .fontColor('#666666')
        Button('返回')
          .onClick(() => HybridRouter.pop())
      }
      .width('100%')
      .height('100%')
      .padding(20)
      .alignItems(HorizontalAlign.Start)
    }
    .title('Native Page')
    .onReady((context: NavDestinationContext) => {
      const params = (context.pathInfo.param ?? {}) as Record<string, Object>
      this.title = (params['title'] as string) ?? this.title
      this.message = (params['message'] as string) ?? ''
    })
  }
}
