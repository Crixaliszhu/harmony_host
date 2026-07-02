import { MethodCall, MethodChannel, MethodResult, MethodCallHandler } from '@ohos/flutter_ohos'
import JSONMethodCodec from '@ohos/flutter_ohos/src/main/ets/plugin/common/JSONMethodCodec'
import { BinaryMessenger } from '@ohos/flutter_ohos'
import { promptAction } from '@kit.ArkUI'
import { preferences } from '@kit.ArkData'
import { http } from '@kit.NetworkKit'
import { HybridRouter } from '../router/HybridRouter'

const STORE_NAME = 'hybrid_demo_store'

interface UserInfoResult {
  uid: string
  nickname: string
  role: string
}

interface NativeRequestResult {
  code: number
  data: string
}

export class DemoBridgeChannel {
  private channel?: MethodChannel

  setup(messenger: BinaryMessenger, context: Context): void {
    this.channel = new MethodChannel(messenger, 'demo.hybrid/bridge', JSONMethodCodec.INSTANCE)
    this.channel.setMethodCallHandler(new DemoMethodCallHandler(this, context))
  }

  handleMethodCall(call: MethodCall, result: MethodResult, context: Context): void {
    const args = this.asRecord(call.args)
    switch (call.method) {
      case 'showToast':
        promptAction.showToast({ message: (args['message'] as string) ?? '' })
        result.success(true)
        break
      case 'getUserInfo':
        const userInfo: UserInfoResult = {
          uid: '10086',
          nickname: 'Harmony Host User',
          role: 'boss'
        }
        result.success(userInfo)
        break
      case 'saveValue':
        this.saveValue(context, args, result)
        break
      case 'getValue':
        this.getValue(context, args, result)
        break
      case 'nativeRequest':
        this.nativeRequest(args, result)
        break
      case 'openNativePage':
        const nativeParams = new RecordParams()
        nativeParams.set('title', (args['title'] as string) ?? '来自 Flutter 的原生页')
        nativeParams.set('message', (args['message'] as string) ?? 'Flutter 调用鸿蒙原生页面')
        HybridRouter.openNative('/native/detail', nativeParams.values)
        result.success(true)
        break
      case 'openFlutterPage':
        const flutterParams = new RecordParams()
        flutterParams.set('jobId', (args['jobId'] as string) ?? 'J-FROM-FLUTTER')
        flutterParams.set('source', 'flutter_bridge')
        HybridRouter.openFlutter((args['route'] as string) ?? 'flutter/job/detail', flutterParams.values)
        result.success(true)
        break
      case 'closeFlutterPage':
        HybridRouter.pop(this.asRecord(args['result']))
        result.success(true)
        break
      default:
        result.notImplemented()
        break
    }
  }

  private async saveValue(context: Context, args: Record<string, Object>, result: MethodResult): Promise<void> {
    const key = (args['key'] as string) ?? ''
    const value = (args['value'] as string) ?? ''
    const store = await preferences.getPreferences(context, STORE_NAME)
    await store.put(key, value)
    await store.flush()
    result.success(true)
  }

  private async getValue(context: Context, args: Record<string, Object>, result: MethodResult): Promise<void> {
    const key = (args['key'] as string) ?? ''
    const store = await preferences.getPreferences(context, STORE_NAME)
    const value = await store.get(key, '')
    result.success(value)
  }

  private async nativeRequest(args: Record<string, Object>, result: MethodResult): Promise<void> {
    const url = (args['url'] as string) ?? 'https://httpbin.org/get'
    const request = http.createHttp()
    try {
      const response = await request.request(url, {
        method: http.RequestMethod.GET,
        expectDataType: http.HttpDataType.STRING,
        readTimeout: 10000,
        connectTimeout: 10000
      })
      const success: NativeRequestResult = {
        code: response.responseCode,
        data: response.result?.toString() ?? ''
      }
      result.success(success)
    } catch (error) {
      const failure: NativeRequestResult = {
        code: -1,
        data: (error as Error).message ?? 'request failed'
      }
      result.success(failure)
    } finally {
      request.destroy()
    }
  }

  private asRecord(value: Object | undefined): Record<string, Object> {
    if (!value) return {}
    if (value instanceof Map) {
      const record: Record<string, Object> = {}
      value.forEach((mapValue: Object, key: string) => {
        record[key] = mapValue
      })
      return record
    }
    return value as Record<string, Object>
  }
}

class RecordParams {
  values: Record<string, Object> = {}

  set(key: string, value: Object): void {
    this.values[key] = value
  }
}

class DemoMethodCallHandler implements MethodCallHandler {
  private bridge: DemoBridgeChannel
  private context: Context

  constructor(bridge: DemoBridgeChannel, context: Context) {
    this.bridge = bridge
    this.context = context
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    this.bridge.handleMethodCall(call, result, this.context)
  }
}
