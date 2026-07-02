import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { window } from '@kit.ArkUI'
import { FlutterManager } from '@ohos/flutter_ohos'

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(0x0000, 'HybridDemo', 'EntryAbility onCreate')
    FlutterManager.getInstance().pushUIAbility(this)
  }

  onDestroy(): void {
    hilog.info(0x0000, 'HybridDemo', 'EntryAbility onDestroy')
    FlutterManager.getInstance().popUIAbility(this)
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    FlutterManager.getInstance().pushWindowStage(this, windowStage)
    windowStage.loadContent('pages/RootPage', (err) => {
      if (err.code) {
        hilog.error(0x0000, 'HybridDemo', `Failed to load RootPage: ${err.message}`)
      }
    })
  }

  onWindowStageDestroy(): void {
    FlutterManager.getInstance().popWindowStage(this)
  }
}
