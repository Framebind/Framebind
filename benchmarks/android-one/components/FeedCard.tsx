import { style } from 'one'
import { memo } from 'react'
import { firstLine, secondLine } from '../lib/fixtures'
import { body, color, headline, space } from '../lib/theme'
import { OpenButton } from './OpenButton'

const card = style({
  display: 'flex',
  flexDirection: 'column',
  alignItems: 'flex-start',
  gap: space.s,
  boxSizing: 'border-box',
  padding: space.l,
  border: `1px solid ${color('separator')}`,
  borderRadius: space.radiusL,
  backgroundColor: color('surface'),
  color: color('onSurface'),
})
const title = style(headline)
const line = style(body)
const muted = style({ color: color('onSurfaceMuted') })

export const FeedCard = memo(function FeedCard({
  number,
  onOpen,
}: {
  number: number
  onOpen: () => void
}) {
  return (
    <div {...style(card)}>
      <span {...style(title)}>{`Card ${number}`}</span>
      <span {...style(line)}>{firstLine}</span>
      <span {...style(line, muted)}>{secondLine}</span>
      <OpenButton onPress={onOpen} />
    </div>
  )
})
