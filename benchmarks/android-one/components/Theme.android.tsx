import { Android } from 'one/android'
import type { ReactNode } from 'react'
import { dark, light, type AppColors } from '../lib/theme'

const scheme = ({ primary, surface, onSurface, outline, separator }: AppColors) => ({
  primary,
  surface,
  onSurface,
  outline,
  outlineVariant: outline,
  surfaceVariant: separator,
})
const colorScheme = { light: scheme(light), dark: scheme(dark) }

export function Theme({ children }: { children: ReactNode }) {
  return <Android.MaterialTheme colorScheme={colorScheme}>{children}</Android.MaterialTheme>
}
