import { FlutterPage, FlutterView } from '@ohos/flutter_ohos'
import { HybridRouteConstants } from '../router/HybridRouter'
import { FlutterViewHelper } from '../flutter/FlutterViewHelper'

@Builder
export function flutterContainerEntry() {
  FlutterContainerPage()
}

@Component
struct FlutterContainerPage {
  private helper: FlutterViewHelper = new FlutterViewHelper()
  private flutterView?: FlutterView
  @State private viewId: string = ''

  build() {
    NavDestination() {
      if (this.viewId) {
        FlutterPage({ viewId: this.viewId })
          .width('100%')
          .height('100%')
      } else {
        Column() {
          Text('Flutter 页面初始化中...')
            .fontSize(14)
            .fontColor('#666666')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.initFlutter(context)
    })
    .onShown(() => this.helper.onPageShow())
    .onHidden(() => this.helper.onPageHide())
    .onDisAppear(() => {
      this.helper.destroy()
      this.viewId = ''
    })
  }

  private initFlutter(context: NavDestinationContext): void {
    const params = (context.pathInfo.param ?? {}) as Record<string, Object>
    const route = (params[HybridRouteConstants.FLUTTER_ROUTE_KEY] as string) ?? ''
    if (!route) {
      context.pathStack?.pop()
      return
    }

    params[HybridRouteConstants.INSTANCE_ID_KEY] = context.navDestinationId ?? ''
    const hostContext = this.getUIContext().getHostContext()
    if (!hostContext) {
      context.pathStack?.pop()
      return
    }

    this.flutterView = this.helper.init(hostContext, params, route)
    this.viewId = this.flutterView?.getId() ?? ''
  }
}
