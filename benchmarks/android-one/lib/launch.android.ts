import { activity } from 'one/android-runtime'
import { parseScreen, type Screen } from './screen'

export function launchScreen(): Screen {
  return parseScreen(activity().getIntent()?.getStringExtra('open') ?? null)
}
