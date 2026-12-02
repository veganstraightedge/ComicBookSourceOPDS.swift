import Testing

@testable import ComicBookSourceOPDS

@Suite struct FeedListingTests {
  @Test func writesAWholeSeriesPositionWithoutAFraction() {
    #expect(FeedListing.number(3) == "3")
    #expect(FeedListing.number(0) == "0")
  }

  @Test func writesAFractionalSeriesPositionAsItIs() {
    #expect(FeedListing.number(0.5) == "0.5")
    #expect(FeedListing.number(1.25) == "1.25")
  }

  @Test func readsTheYearAPublicationDateStartsWith() {
    #expect(FeedListing.year("1913-01-01") == 1913)
    #expect(FeedListing.year("1917") == 1917)
    #expect(FeedListing.year("2022-09-13T14:46:55Z") == 2022)
  }

  @Test func readsNoYearFromADateThatDoesntStartWithOne() {
    #expect(FeedListing.year("C95") == nil)
    #expect(FeedListing.year("95-01-01") == nil)
    #expect(FeedListing.year("") == nil)
  }
}
