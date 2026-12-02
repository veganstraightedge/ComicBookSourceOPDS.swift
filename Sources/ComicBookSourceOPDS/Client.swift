//
// Client.swift
// ComicBookSourceOPDS
//

import ComicBookSource
import Foundation
import OPDS

/// Requests a catalog's feeds and files, naming the app, and signing in to the catalog's own server.
struct Client: Sendable {
  let catalogURL: URL
  let username: String?
  let password: String?
  let userAgent: String
  let session: URLSession

  /// The feed at `url`, OPDS 1.2 or 2.0, and the URL it came from, to resolve its links against.
  func feed(at url: URL) async throws -> (feed: OPDS.Feed, url: URL) {
    let (data, feedURL) = try await data(at: url)

    return (try OPDS.Feed(data: data), feedURL)
  }

  /// What's at `url`, and the URL it came from, after any redirects.
  func data(at url: URL) async throws -> (data: Data, url: URL) {
    let (data, response) = try await session.data(for: request(for: url), delegate: redirects)
    try check(response, for: url)

    return (data, response.url ?? url)
  }

  /// A GET request for `url`, naming the app, and with the username and password, over HTTP Basic
  /// authentication, when `url` is on the catalog's own server.
  func request(for url: URL) -> URLRequest {
    var request = URLRequest(url: url)
    request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
    if let authorization, CatalogServer(catalogURL).serves(url) {
      request.setValue(authorization, forHTTPHeaderField: "Authorization")
    }
    return request
  }

  /// Drops the username and password from a request redirected away from the catalog's own server.
  var redirects: RedirectGuard {
    RedirectGuard(server: CatalogServer(catalogURL))
  }

  /// Checks that `response` is a success.
  ///
  /// Throws `ComicBookSourceError.unauthorized` when the catalog refuses `response`'s request, and
  /// `OPDSSourceError.httpStatus` when it answers with another failure.
  func check(_ response: URLResponse, for url: URL) throws {
    guard let response = response as? HTTPURLResponse else { return }

    switch response.statusCode {
    case 200..<300:
      return
    case 401, 403:
      throw ComicBookSourceError.unauthorized("The catalog answered with HTTP status \(response.statusCode).")
    default:
      throw OPDSSourceError.httpStatus(response.statusCode, url: url)
    }
  }

  /// The HTTP Basic `Authorization` header for the username and password, or `nil` without a
  /// username.
  private var authorization: String? {
    guard let username else { return nil }

    let credentials = Data("\(username):\(password ?? "")".utf8).base64EncodedString()
    return "Basic \(credentials)"
  }
}
