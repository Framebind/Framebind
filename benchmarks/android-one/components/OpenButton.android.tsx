import { Android } from 'one/android'

export function OpenButton({ onPress }: { onPress: () => void }) {
  return <Android.Button label="Open" variant="outlined" onPress={onPress} />
}
