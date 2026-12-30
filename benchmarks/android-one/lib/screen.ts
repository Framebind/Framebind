export type Screen = 'feed' | 'transition'

export function parseScreen(name: string | null): Screen {
  return name === 'transition' ? 'transition' : 'feed'
}
