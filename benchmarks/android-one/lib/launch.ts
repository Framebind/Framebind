import type { Screen } from './screen'

// Off Android (the headless tests) no intent starts the app, and the cards open their page.
export function launchScreen(): Screen {
  return 'transition'
}
