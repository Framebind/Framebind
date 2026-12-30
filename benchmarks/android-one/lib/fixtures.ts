export const cardNumbers: readonly number[] = Array.from({ length: 12 }, (_, index) => index + 1)

export const firstLine = 'A first line of fixed fixture text, long enough to wrap once.'
export const secondLine = 'A second line, shorter.'

const passages = [
  'The first paragraph of the fixture page holds plain sentences of ordinary length. They ' +
    'wrap at the edge of the column and break only between words, as body text does.',
  'A second paragraph follows with different words, so the atlas holds more than one set of ' +
    'shapes: numbers such as 1234567890, punctuation, and a few longer words like ' +
    'configuration and measurement.',
  'The third paragraph is short.',
]

export const paragraphs: readonly string[] = Array.from({ length: 6 }, () => passages).flat()
