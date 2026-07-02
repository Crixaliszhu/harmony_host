import { FlutterPage, FlutterView } from '@ohos/flutter_ohos'
import { FlutterViewHelper } from '../flutter/FlutterViewHelper'

@Component
export struct FlutterTabPage {
  route: string = ''
  private helper: FlutterViewHelper = new FlutterViewHelper()
  private flutterView?: FlutterView
  private initialized: boolean = false
  @State private viewId: string = ''

  aboutToAppear(): void {
    this.initWhenAttached()
  }

  aboutToDisappear(): void {
    this.helper.destroy()
    this.initialized = false
    this.viewId = ''
  }

  build() {
    Column() {
      if (this.viewId) {
        FlutterPage({ viewId: this.viewId })
          .width('100%')
          .height('100%')
      } else {
        Column() {
          Text('Flutter Tab 初始化中...')
            .fontSize(14)
            .fontColor('#666666')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .onVisibleAreaChange([0.01], (visible: boolean) => {
      if (visible) {
        this.initWhenAttached()
        this.helper.onPageShow()
      } else {
        this.helper.onPageHide()
      }
    })
  }

  private initWhenAttached(): void {
    if (this.initialized) return
    this.initialized = true
    setTimeout(() => {
      const context = this.getUIContext().getHostContext()
      if (!context) {
        this.initialized = false
        return
      }
      this.flutterView = this.helper.init(context, {}, this.route)
      this.viewId = this.flutterView?.getId() ?? ''
      if (!this.viewId) {
        this.initialized = false
      }
    }, 100)
  }
}
