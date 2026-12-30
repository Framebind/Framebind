import XCTest

@testable import TwinModel

final class FeedModelTests: XCTestCase {
    func testTwelveCardsAndEighteenParagraphs() {
        XCTAssertEqual(FeedModel.cards, 12)
        XCTAssertEqual(FeedModel.title(1), "Card 1")
        XCTAssertEqual(FeedModel.paragraphs.count, 18)
        XCTAssertEqual(FeedModel.paragraphs[2], FeedModel.paragraphs[17])
    }
}
