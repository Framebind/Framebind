import { Stack } from 'one'
import { Theme } from '../components/Theme'

export default function Layout() {
  return (
    <Theme>
      <Stack screenOptions={{ headerShown: false }} />
    </Theme>
  )
}
