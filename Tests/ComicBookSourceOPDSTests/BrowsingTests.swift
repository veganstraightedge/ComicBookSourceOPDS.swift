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
  let lanraragi = OPDSSource(
    catalogURL: URL(string: "https://lanraragi.example/api/opds")!,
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

  @Test func browsesAnAcquisitionFeedsPublicationsAsItems() async throws {
    let listing = try await lanraragi.browse(nil, cursor: nil)

    #expect(listing.groups.isEmpty)
    #expect(
      listing.items.first
        == ComicBookSource.Item(
          id: "https://lanraragi.example/api/archives/fa74bc15e7dd2b6ec0dc2e10cc7cd4942867318a/download",
          title: "Fate GO MEMO 3",
          publisher: "wadamemo",
          coverURL: URL(string: "https://lanraragi.example/api/archives/fa74bc15e7dd2b6ec0dc2e10cc7cd4942867318a/thumbnail"),
          format: "cbz"
        )
    )
    #expect(listing.items.map(\.format) == ["cbz", "cbz", "cbz", "cbr", "pdf"])
  }

  @Test func givesTheNextPagesURLAsItsCursor() async throws {
    let listing = try await lanraragi.browse(nil, cursor: nil)

    #expect(listing.nextCursor == "https://lanraragi.example/api/opds?start=15")
  }

  @Test func browsesTheNextPageAtTheCursor() async throws {
    let listing = try await lanraragi.browse(nil, cursor: "https://lanraragi.example/api/opds?start=15")

    #expect(listing.items.count == 5)
  }

  @Test func refusesACursorThatIsntAWebURL() async throws {
    await #expect(throws: ComicBookSourceError.invalidCursor("15")) {
      try await lanraragi.browse(nil, cursor: "15")
    }
  }

  @Test func refusesACursorWhosePageIsntFound() async throws {
    await #expect(throws: ComicBookSourceError.invalidCursor("https://lanraragi.example/api/opds?start=999")) {
      try await lanraragi.browse(nil, cursor: "https://lanraragi.example/api/opds?start=999")
    }
  }

  @Test func listsAPublicationInItsBestFormat() async throws {
    let recent = ComicBookSource.Group(id: "https://cops.example/feed.php?page=10", title: "Recent additions")

    let listing = try await cops.browse(recent, cursor: nil)

    #expect(
      listing.items.first
        == ComicBookSource.Item(
          id: "https://cops.example/download/19/Alice%27s%20Adventures%20in%20Wonderland%20-%20Lewis%20Carroll.pdf",
          title: "Alice's Adventures in Wonderland",
          year: 1897,
          coverURL: URL(string: "https://cops.example/fetch.php?id=17"),
          format: "pdf"
        )
    )
  }

  @Test func listsAPublicationsSeriesAndNumber() async throws {
    let listing = try await testCatalog.browse(nil, cursor: nil)
    let swann = try #require(listing.items.first { $0.title == "Du côté de chez Swann" })

    #expect(swann.series == "À la recherche du temps perdu")
    #expect(swann.number == "1")
    #expect(swann.year == 1913)
    #expect(swann.publisher == "Feedbooks")
    #expect(swann.coverURL == URL(string: "https://test.opds.io/assets/swann/small.jpg"))
    #expect(swann.format == "epub")
  }

  @Test func listsOPDS2GroupsContentsAndLinksToGroupsWithAPageOfTheirOwn() async throws {
    let listing = try await testCatalog.browse(nil, cursor: nil)

    #expect(
      listing.groups.suffix(3) == [
        ComicBookSource.Group(id: "https://test.opds.io/2.0/publications.json", title: "French Classics"),
        ComicBookSource.Group(id: "https://test.opds.io/2.0/home.json", title: "French Books"),
        ComicBookSource.Group(id: "https://test.opds.io/2.0/home.json", title: "English Books"),
      ]
    )
    #expect(
      listing.items.map(\.title) == [
        "Moby-Dick",
        "Le Mystère de la chambre jaune",
        "Voyage au centre de la Terre",
        "Le Rouge et le Noir",
        "Madame Bovary",
        "Du côté de chez Swann",
        "Romeo and Juliet",
        "Jane Eyre",
      ]
    )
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
