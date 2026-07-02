import { appTasks } from '@ohos/hvigor-ohos-plugin'
import { flutterHvigorPlugin, getFlutterProjectPath } from './include_flutter'

export default {
  system: appTasks,
  plugins: [
    flutterHvigorPlugin(getFlutterProjectPath(), 1)
  ]
}
