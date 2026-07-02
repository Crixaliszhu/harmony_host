import { util } from '@kit.ArkTS'

export class HybridRouteConstants {
  static readonly FLUTTER_CONTAINER_PAGE: string = '/flutter/container'
  static readonly NATIVE_DETAIL_PAGE: string = '/native/detail'
  static readonly FLUTTER_ROUTE_KEY: string = 'flutterRoute'
  static readonly UUID_KEY: string = 'uuid'
  static readonly INSTANCE_ID_KEY: string = 'instanceId'
}

export class FlutterRouteTarget {
  flutterRoute: string = ''
  params: Record<string, Object> = {}
}

export class FlutterRouteRegistry {
  private static routeMap: Map<string, string> = new Map()

  static register(flutterRoute: string, legacyRoute: string): void {
    if (!flutterRoute.startsWith('flutter/')) {
      throw new Error(`Flutter route should start with flutter/: ${flutterRoute}`)
    }
    FlutterRouteRegistry.routeMap.set(legacyRoute, flutterRoute)
  }

  static resolve(route: string, params: Record<string, Object> = {}): FlutterRouteTarget | undefined {
    if (route.startsWith('flutter/')) {
      const target = new FlutterRouteTarget()
      target.flutterRoute = route
      target.params = params
      return target
    }

    const mapped = FlutterRouteRegistry.routeMap.get(route)
    if (!mapped) return undefined

    const target = new FlutterRouteTarget()
    target.flutterRoute = mapped
    target.params = params
    return target
  }
}

export class HybridRouter {
  private static stack?: NavPathStack

  static bindStack(stack: NavPathStack): void {
    HybridRouter.stack = stack
  }

  static registerDemoRoutes(): void {
    FlutterRouteRegistry.register('flutter/job/detail', 'NativeJobDetail')
  }

  static open(route: string, params: Record<string, Object> = {}): void {
    const flutterTarget = FlutterRouteRegistry.resolve(route, params)
    if (flutterTarget) {
      HybridRouter.openFlutter(flutterTarget.flutterRoute, flutterTarget.params)
      return
    }
    HybridRouter.openNative(route, params)
  }

  static openFlutter(flutterRoute: string, params: Record<string, Object> = {}): void {
    const containerParams: Record<string, Object> = {}
    Object.keys(params).forEach((key) => {
      containerParams[key] = params[key]
    })
    containerParams[HybridRouteConstants.FLUTTER_ROUTE_KEY] = flutterRoute
    containerParams[HybridRouteConstants.UUID_KEY] = util.generateRandomUUID(true)
    HybridRouter.stack?.pushPath({
      name: HybridRouteConstants.FLUTTER_CONTAINER_PAGE,
      param: containerParams
    })
  }

  static openNative(route: string, params: Record<string, Object> = {}): void {
    const pageName = route === HybridRouteConstants.NATIVE_DETAIL_PAGE || route === 'native/detail'
      ? HybridRouteConstants.NATIVE_DETAIL_PAGE
      : route
    HybridRouter.stack?.pushPath({
      name: pageName,
      param: params
    })
  }

  static pop(result?: Record<string, Object>): void {
    if (result) {
      console.info(`[HybridRouter] pop result=${JSON.stringify(result)}`)
    }
    HybridRouter.stack?.pop()
  }
}
