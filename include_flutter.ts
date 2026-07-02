import fs from 'fs'
import path from 'path'

function loadEnvFiles() {
  const cwd = process.cwd()
  for (const name of ['.env.local', '.env']) {
    const file = path.join(cwd, name)
    if (!fs.existsSync(file)) continue
    for (const line of fs.readFileSync(file, 'utf8').split(/\r?\n/)) {
      const trimmed = line.trim()
      if (!trimmed || trimmed.startsWith('#')) continue
      const index = trimmed.indexOf('=')
      if (index < 0) continue
      const key = trimmed.slice(0, index).trim()
      const value = trimmed.slice(index + 1).trim()
      if (key && !(key in process.env)) {
        process.env[key] = value
      }
    }
  }
}

loadEnvFiles()

function resolveFlutterHvigorPluginPath(): string {
  const home = process.env.HOME || process.env.USERPROFILE || ''
  const candidates = [
    process.env.Flutter_Hvigor_Path,
    home && path.join(home, 'fvm/versions/oh_flutter/3.35.8-ohos-1.0.1/packages/flutter_tools/hvigor'),
    home && path.join(home, '.fvm/versions/oh_flutter/3.35.8-ohos-1.0.1/packages/flutter_tools/hvigor'),
  ].filter(Boolean) as string[]

  for (const candidate of candidates) {
    if (fs.existsSync(candidate)) return candidate
  }

  throw new Error('Set Flutter_Hvigor_Path to the OHOS Flutter hvigor plugin path.')
}

// Hvigor runs this file in CommonJS mode.
// eslint-disable-next-line @typescript-eslint/no-var-requires
const hvigorPlugin = require(resolveFlutterHvigorPluginPath())

export const { flutterHvigorPlugin, injectNativeModules } = hvigorPlugin

export function getFlutterProjectPath(): string {
  return path.join(path.dirname(__dirname), 'flutter_module')
}
