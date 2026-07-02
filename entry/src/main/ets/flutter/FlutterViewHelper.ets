import { FlutterView } from '@ohos/flutter_ohos'
import CustomFlutterEntry from './CustomFlutterEntry'

export class FlutterViewHelper {
  private flutterEntry?: CustomFlutterEntry
  private flutterView?: FlutterView

  init(context: Context, params: Record<string, Object>, route: string): FlutterView | undefined {
    this.flutterEntry = new CustomFlutterEntry(context, params, route)
    this.flutterEntry.aboutToAppear()
    this.flutterView = this.flutterEntry.getFlutterView()
    return this.flutterView
  }

  onPageShow(): void {
    this.flutterEntry?.onPageShow()
  }

  onPageHide(): void {
    this.flutterEntry?.onPageHide()
  }

  destroy(): void {
    this.flutterEntry?.aboutToDisappear()
  }
}
