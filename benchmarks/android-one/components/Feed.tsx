import { style, useRouter } from 'one'
import * as UI from 'one/ui'
import { useCallback, useState } from 'react'
import { cardNumbers } from '../lib/fixtures'
import { launchScreen } from '../lib/launch'
import { space } from '../lib/theme'
import { FeedCard } from './FeedCard'
import { Page } from './Page'

const row = style({ paddingBottom: space.m })
const lastRow = style({ paddingBottom: 0 })
const list = { flex: 1, minHeight: 0 } satisfies One.CSSProperties
const content = { padding: space.l } satisfies One.CSSProperties

const cardKey = (number: number) => number
const cardType = () => 'card'

export default function Feed() {
  const router = useRouter()
  const [screen] = useState(launchScreen)
  const open = useCallback(() => {
    if (screen === 'transition') router.push('/text')
  }, [router, screen])
  const renderCard = useCallback(
    (number: number) => (
      <div {...style(row, number === cardNumbers.length && lastRow)}>
        <FeedCard number={number} onOpen={open} />
      </div>
    ),
    [open],
  )
  return (
    <Page>
      <UI.VirtualList
        items={cardNumbers}
        itemKey={cardKey}
        itemType={cardType}
        renderItem={renderCard}
        estimatedRowHeight={208}
        style={list}
        contentStyle={content}
      />
    </Page>
  )
}
