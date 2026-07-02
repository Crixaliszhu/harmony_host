import { BinaryMessenger, FlutterEngine, FlutterEntry } from '@ohos/flutter_ohos'
import { GeneratedPluginRegistrant } from '@ohos/flutter_module'
import { HybridRouteConstants } from '../router/HybridRouter'
import { DemoBridgeChannel } from '../channel/DemoBridgeChannel'

export default class CustomFlutterEntry extends FlutterEntry {
  private route: string
  private params: Record<string, Object>
  private hostContext: Context
  private flutterEngine?: FlutterEngine

  constructor(context: Context, params: Record<string, Object>, route: string) {
    super(context, params)
    this.hostContext = context
    this.route = route
    this.params = params
  }

  configureFlutterEngine(flutterEngine: FlutterEngine): void {
    super.configureFlutterEngine(flutterEngine)
    GeneratedPluginRegistrant.registerWith(flutterEngine)
    this.flutterEngine = flutterEngine

    const messenger: BinaryMessenger = flutterEngine.getDartExecutor().getBinaryMessenger()
    this.setupDemoBridge(messenger)
  }

  getInitialRoute(): string {
    const paramsWithoutReserved: Record<string, Object> = {}
    Object.keys(this.params).forEach((key) => {
      if (key === HybridRouteConstants.FLUTTER_ROUTE_KEY) return
      paramsWithoutReserved[key] = this.params[key]
    })

    if (Object.keys(paramsWithoutReserved).length === 0) {
      return this.route
    }

    const separator = this.route.includes('?') ? '&' : '?'
    const nativeParams = encodeURIComponent(JSON.stringify(paramsWithoutReserved))
    return `${this.route}${separator}nativeParams=${nativeParams}`
  }

  getDartEntrypointArgs(): string[] {
    return [
      JSON.stringify({
        env: 'DEBUG',
        packageName: 'com.demo.hybrid',
        appVersion: '1.0.0',
        buildVersion: '1',
        width: 375,
        height: 812
      })
    ]
  }

  private setupDemoBridge(_messenger: BinaryMessenger): void {
    new DemoBridgeChannel().setup(_messenger, this.hostContext)
  }
}
