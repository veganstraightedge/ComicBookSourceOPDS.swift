import ComicBookSource
import Foundation
import Testing

@testable import ComicBookSourceOPDS

@Suite struct BrowsingTests {
  let cops = OPDSSource(
    catalogURL: URL(string: "https://cops.example/feed.php")!,
    userAgent: FixtureURLProtocol.userAgent,
    session: FixtureURLProtocol.session
  )
  let testCatalog = OPDSSource(
    catalogURL: URL(string: "https://test.opds.io/2.0/home.json")!,
    userAgent: FixtureURLProtocol.userAgent,
    session: FixtureURLProtocol.session
  )

  @Test func browsesANavigationFeedsLinksAsGroups() async throws {
    let listing = try await cops.browse(nil, cursor: nil)

    #expect(
      listing.groups == [
        ComicBookSource.Group(id: "https://cops.example/feed.php?page=1", title: "Authors"),
        ComicBookSource.Group(id: "https://cops.example/feed.php?page=6", title: "Series"),
        ComicBookSource.Group(id: "https://cops.example/feed.php?page=20", title: "Publishers"),
        ComicBookSource.Group(id: "https://cops.example/feed.php?page=11", title: "Tags"),
        ComicBookSource.Group(id: "https://cops.example/feed.php?page=22", title: "Ratings"),
        ComicBookSource.Group(id: "https://cops.example/feed.php?page=17", title: "Languages"),
        ComicBookSource.Group(id: "https://cops.example/feed.php?page=4", title: "All books"),
        ComicBookSource.Group(id: "https://cops.example/feed.php?page=10", title: "Recent additions"),
      ]
    )
    #expect(listing.items.isEmpty)
    #expect(listing.nextCursor == nil)
  }

  @Test func browsesIntoAGroupResolvingItsLinks() async throws {
    let explore = ComicBookSource.Group(id: "https://test.opds.io/2.0/navigation.json", title: "Explore")

    let listing = try await testCatalog.browse(explore, cursor: nil)

    #expect(
      listing.groups == [
        ComicBookSource.Group(id: "https://test.opds.io/2.0/home.json", title: "Best Selling (Absolute URI)"),
        ComicBookSource.Group(id: "https://test.opds.io/2.0/home.json", title: "New Releases (Relative URI)"),
        ComicBookSource.Group(id: "https://test.opds.io/2.0/home.json", title: "Staff Picks (Also Relative)"),
        ComicBookSource.Group(id: "https://test.opds.io/2.0/404.json", title: "Categories (404)"),
        ComicBookSource.Group(id: "https://test.opds.io/2.0/navigation.json", title: "Explore (Navigation Feed)"),
      ]
    )
  }

  @Test func refusesAGroupTheCatalogDoesntHave() async throws {
    let categories = ComicBookSource.Group(id: "https://test.opds.io/2.0/404.json", title: "Categories (404)")

    await #expect(throws: ComicBookSourceError.groupNotFound(id: "https://test.opds.io/2.0/404.json")) {
      try await testCatalog.browse(categories, cursor: nil)
    }
  }

  @Test func refusesAGroupWhoseIDIsntAWebURL() async throws {
    let saga = ComicBookSource.Group(id: "Image/Saga", title: "Saga")

    await #expect(throws: ComicBookSourceError.groupNotFound(id: "Image/Saga")) {
      try await testCatalog.browse(saga, cursor: nil)
    }
  }

  @Test func throwsTheStatusOfAFailedRequestForTheCatalog() async throws {
    let missing = OPDSSource(
      catalogURL: URL(string: "https://cops.example/missing.php")!,
      userAgent: FixtureURLProtocol.userAgent,
      session: FixtureURLProtocol.session
    )

    await #expect(throws: OPDSSourceError.httpStatus(404, url: URL(string: "https://cops.example/missing.php")!)) {
      try await missing.browse(nil, cursor: nil)
    }
  }
}
