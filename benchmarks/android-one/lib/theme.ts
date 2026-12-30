export type AppColors = {
  background: string
  surface: string
  separator: string
  onSurface: string
  onSurfaceMuted: string
  primary: string
  outline: string
}

export const light: AppColors = {
  background: '#fafafa',
  surface: '#ffffff',
  separator: '#e4e4e7',
  onSurface: '#18181b',
  onSurfaceMuted: '#71717a',
  primary: '#4f46e5',
  outline: '#d4d4d8',
}

export const dark: AppColors = {
  background: '#09090b',
  surface: '#18181b',
  separator: '#27272a',
  onSurface: '#fafafa',
  onSurfaceMuted: '#a1a1aa',
  primary: '#818cf8',
  outline: '#3f3f46',
}

/** A color that follows the system's light or dark setting. */
export const color = (role: keyof AppColors) => `light-dark(${light[role]}, ${dark[role]})`

export const space = { s: 8, m: 12, l: 16, radiusL: 16 }

export const headline = { fontSize: 16, lineHeight: '22px', fontWeight: 600 } as const
export const body = { fontSize: 16, lineHeight: '24px', fontWeight: 400 } as const
