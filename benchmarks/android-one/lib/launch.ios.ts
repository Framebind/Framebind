import { ProcessInfo } from 'one/ios/Foundation'
import { parseScreen, type Screen } from './screen'

export function launchScreen(): Screen {
  const words = ProcessInfo.processInfo.arguments
  return parseScreen(words[words.indexOf('--open') + 1] ?? null)
}
