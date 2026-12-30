import { style } from 'one'
import type { ReactNode } from 'react'
import { color } from '../lib/theme'

const page = style({
  display: 'flex',
  flexDirection: 'column',
  height: '100%',
  boxSizing: 'border-box',
  colorScheme: 'light dark',
  backgroundColor: color('background'),
  fontFamily: 'system-ui',
  paddingTop: 'env(safe-area-inset-top)',
  paddingBottom: 'env(safe-area-inset-bottom)',
})

export function Page({ children }: { children: ReactNode }) {
  return <main {...style(page)}>{children}</main>
}
