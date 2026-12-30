enum FeedModel {
    static let cards = 12
    static let firstLine = "A first line of fixed fixture text, long enough to wrap once."
    static let secondLine = "A second line, shorter."
    static let button = "Open"

    static func title(_ number: Int) -> String { "Card \(number)" }

    private static let passages = [
        "The first paragraph of the fixture page holds plain sentences of ordinary length. They "
            + "wrap at the edge of the column and break only between words, as body text does.",
        "A second paragraph follows with different words, so the atlas holds more than one set of "
            + "shapes: numbers such as 1234567890, punctuation, and a few longer words like "
            + "configuration and measurement.",
        "The third paragraph is short.",
    ]

    static let paragraphs = Array(repeating: passages, count: 6).flatMap { $0 }
}
