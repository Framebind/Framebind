import { iOS } from 'one/ios'

export function OpenButton({ onPress }: { onPress: () => void }) {
  return (
    <iOS.Button
      label="Open"
      swiftStyle={{ buttonStyle: 'bordered', controlSize: 'large' }}
      onPress={onPress}
    />
  )
}
