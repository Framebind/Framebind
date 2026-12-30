import * as UI from 'one/ui'

export function OpenButton({ onPress }: { onPress: () => void }) {
  return <UI.Button onClick={onPress}>Open</UI.Button>
}
