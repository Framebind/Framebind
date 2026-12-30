import { expect, open, test } from 'one/test'
import { cardNumbers, firstLine, paragraphs, secondLine } from '../lib/fixtures'
import { parseScreen } from '../lib/screen'

const phone = { path: '/', width: 412, height: 915 }
const headless = { targets: ['headless' as const] }

test('the start option', () => {
  expect(parseScreen('transition')).toBe('transition')
  expect(parseScreen('feed')).toBe('feed')
  expect(parseScreen(null)).toBe('feed')
})

test('12 cards and 18 paragraphs', () => {
  expect(cardNumbers).toEqual([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12])
  expect(paragraphs.length).toBe(18)
  expect(paragraphs[17]).toBe('The third paragraph is short.')
})

test('the feed holds every card', async () => {
  const app = await open({ ...phone, height: 3000 })
  for (const number of cardNumbers) await expect(app.getByText(`Card ${number}`)).toExist()
  await expect(app.getByText(firstLine)).toHaveCount(12)
  await expect(app.getByText(secondLine)).toHaveCount(12)
  await expect(app.getByRole('button', { name: 'Open' })).toHaveCount(12)
}, headless)

test('the text page holds every paragraph', async () => {
  const app = await open({ ...phone, path: '/text' })
  await expect(app.getByText(paragraphs[0]!)).toHaveCount(6)
  await expect(app.getByText('The third paragraph is short.')).toHaveCount(6)
}, headless)
