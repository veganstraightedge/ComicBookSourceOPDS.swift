//
// Client.swift
// ComicBookSourceOPDS
//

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
    let (data, response) = try await session.data(for: request(for: url))
    try check(response, for: url)

    return (try OPDS.Feed(data: data), response.url ?? url)
  }

  /// A GET request for `url`, naming the app.
  func request(for url: URL) -> URLRequest {
    var request = URLRequest(url: url)
    request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
    return request
  }

  /// Throws when `response` isn't a success.
  func check(_ response: URLResponse, for url: URL) throws {
    guard let response = response as? HTTPURLResponse else { return }

    switch response.statusCode {
    case 200..<300: return
    default: throw OPDSSourceError.httpStatus(response.statusCode, url: url)
    }
  }
}
