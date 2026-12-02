import Foundation

/// How `FixtureURLProtocol` answers one URL: with a saved file, or a redirect.
struct FixtureRoute: Sendable {
  /// The saved file answered with, by its path in `Fixtures/`, such as "opds1/cops-navigation.xml".
  var file: String?
  /// The `Content-Type` answered with.
  var contentType: String?
  /// Where to redirect to instead, with a 302.
  var redirect: String?
  /// Whether a request without the test username and password is refused with a 401.
  var needsAuthorization = false
  /// Whether a request with any `Authorization` header is refused with a 400, to show credentials
  /// aren't sent to another server.
  var refusesAuthorization = false

  static func file(_ file: String, type contentType: String) -> FixtureRoute {
    FixtureRoute(file: file, contentType: contentType)
  }

  static func redirect(to location: String) -> FixtureRoute {
    FixtureRoute(redirect: location)
  }

  /// This route, refusing a request without the test username and password.
  func needingAuthorization() -> FixtureRoute {
    var route = self
    route.needsAuthorization = true
    return route
  }

  /// This route, refusing a request with credentials.
  func refusingAuthorization() -> FixtureRoute {
    var route = self
    route.refusesAuthorization = true
    return route
  }
}
