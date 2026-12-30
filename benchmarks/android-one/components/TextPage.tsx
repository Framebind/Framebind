import { style } from 'one'
import * as UI from 'one/ui'
import { paragraphs } from '../lib/fixtures'
import { body, color, space } from '../lib/theme'
import { Page } from './Page'

const scroll = { flex: 1, minHeight: 0 } satisfies One.CSSProperties
const column = style({
  display: 'flex',
  flexDirection: 'column',
  gap: space.m,
  padding: space.l,
  color: color('onSurface'),
})
const paragraph = style({ ...body, margin: 0 })

export default function TextPage() {
  return (
    <Page>
      <UI.Scroll style={scroll}>
        <div {...style(column)}>
          {paragraphs.map((text, index) => (
            <p key={index} {...style(paragraph)}>
              {text}
            </p>
          ))}
        </div>
      </UI.Scroll>
    </Page>
  )
}
