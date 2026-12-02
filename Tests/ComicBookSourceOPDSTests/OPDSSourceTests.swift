import ComicBookSource
import Foundation
import Testing

@testable import ComicBookSourceOPDS

@Suite struct OPDSSourceTests {
  let catalogURL = URL(string: "https://cops.example/feed.php")!

  @Test func isNamedForItsCatalogsHost() {
    let source = OPDSSource(catalogURL: catalogURL, userAgent: FixtureURLProtocol.userAgent)

    #expect(source.name == "cops.example")
  }

  @Test func canBeNamed() {
    let source = OPDSSource(catalogURL: catalogURL, name: "COPS demo", userAgent: FixtureURLProtocol.userAgent)

    #expect(source.name == "COPS demo")
  }

  @Test func homeIsItsCatalog() {
    let source = OPDSSource(catalogURL: catalogURL, userAgent: FixtureURLProtocol.userAgent)

    #expect(source.homeURL == catalogURL)
  }

  @Test func takesAUsernameAndPassword() {
    let source = OPDSSource(catalogURL: catalogURL, userAgent: FixtureURLProtocol.userAgent)

    #expect(source.credentials == .usernameAndPassword)
  }

  @Test func isASource() {
    let source: any ComicBookSource.Source = OPDSSource(catalogURL: catalogURL, userAgent: FixtureURLProtocol.userAgent)

    #expect(source.homeURL == catalogURL)
  }
}
