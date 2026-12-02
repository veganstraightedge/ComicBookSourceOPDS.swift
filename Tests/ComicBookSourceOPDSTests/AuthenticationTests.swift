import ComicBookSource
import Foundation
import Testing

@testable import ComicBookSourceOPDS

@Suite struct AuthenticationTests {
  let catalogURL = URL(string: "https://private.example/api/opds")!

  func source(username: String? = nil, password: String? = nil) -> OPDSSource {
    OPDSSource(
      catalogURL: catalogURL,
      username: username,
      password: password,
      userAgent: FixtureURLProtocol.userAgent,
      session: FixtureURLProtocol.session
    )
  }

  var signedIn: OPDSSource {
    source(username: FixtureURLProtocol.username, password: FixtureURLProtocol.password)
  }

  @Test func signsInWithHTTPBasicAuthentication() async throws {
    let listing = try await signedIn.browse(nil, cursor: nil)

    #expect(listing.items.count == 5)
  }

  @Test func isRefusedWithoutAUsernameAndPassword() async throws {
    await #expect(throws: ComicBookSourceError.unauthorized("The catalog answered with HTTP status 401.")) {
      try await source().browse(nil, cursor: nil)
    }
  }

  @Test func isRefusedWithTheWrongPassword() async throws {
    await #expect(throws: ComicBookSourceError.unauthorized("The catalog answered with HTTP status 401.")) {
      try await source(username: FixtureURLProtocol.username, password: "wrong").browse(nil, cursor: nil)
    }
  }

  @Test func sendsNoCredentialsToAnotherServer() async throws {
    let listing = try await signedIn.browse(nil, cursor: "https://elsewhere.example/api/opds")

    #expect(listing.items.count == 5)
  }

  @Test func sendsNoCredentialsWhenRedirectedToAnotherServer() async throws {
    let elsewhere = ComicBookSource.Group(id: "https://private.example/elsewhere", title: "Elsewhere")

    let listing = try await signedIn.browse(elsewhere, cursor: nil)

    #expect(listing.items.count == 5)
  }
}
