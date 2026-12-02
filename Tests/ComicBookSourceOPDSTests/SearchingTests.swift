import ComicBookSource
import Foundation
import OPDS
import Testing

@testable import ComicBookSourceOPDS

@Suite struct SearchingTests {
  func source(_ catalog: String) -> OPDSSource {
    OPDSSource(
      catalogURL: URL(string: catalog)!,
      userAgent: FixtureURLProtocol.userAgent,
      session: FixtureURLProtocol.session
    )
  }

  @Test func searchesWithTheCatalogsOpenSearchDescription() async throws {
    let listing = try await source("https://cops.example/feed.php").search(for: "alice", cursor: nil)

    #expect(listing.items.first?.title == "Alice's Adventures in Wonderland")
    #expect(listing.items.count == 14)
  }

  @Test func searchesWithTheCatalogsTemplatedSearchLink() async throws {
    let listing = try await source("https://catalog.feedbooks.com/catalog.json").search(for: "verne", cursor: nil)

    #expect(listing.nextCursor == "https://catalog.feedbooks.com/search.json?page=2&query=verne")
  }

  @Test func fillsInASearchLinkThatIsAnOpenSearchTemplateItself() async throws {
    let cops = source("https://cops.example/feed.php")
    let feed = OPDS.Feed(
      title: "Comics",
      links: [OPDS.Link(href: "search?q={searchTerms}", rels: ["search"], type: "application/atom+xml")]
    )

    let url = try await CatalogSearch(client: cops.client)
      .url(for: "saga", in: feed, at: URL(string: "https://comics.example/opds/")!)

    #expect(url?.absoluteString == "https://comics.example/opds/search?q=saga")
  }

  @Test func searchesTheNextPageAtTheCursor() async throws {
    let cops = source("https://cops.example/feed.php")

    let listing = try await cops.search(for: "alice", cursor: "https://cops.example/feed.php?query=alice")

    #expect(listing.items.first?.title == "Alice's Adventures in Wonderland")
  }

  @Test func findsNothingForABlankQuery() async throws {
    let listing = try await source("https://cops.example/feed.php").search(for: "  ", cursor: nil)

    #expect(listing == ComicBookSource.Listing())
  }

  @Test func findsNothingInACatalogThatCantBeSearched() async throws {
    let listing = try await source("https://lanraragi.example/api/opds").search(for: "fate", cursor: nil)

    #expect(listing == ComicBookSource.Listing())
  }

  @Test func refusesACursorThatIsntAWebURL() async throws {
    await #expect(throws: ComicBookSourceError.invalidCursor("2")) {
      try await source("https://cops.example/feed.php").search(for: "alice", cursor: "2")
    }
  }
}
