//
// RedirectGuard.swift
// ComicBookSourceOPDS
//

import Foundation

/// Follows a request's redirects, dropping its `Authorization` header when one leads away from the
/// catalog's own server, so the username and password aren't sent anywhere else.
final class RedirectGuard: NSObject, URLSessionTaskDelegate, Sendable {
  let server: CatalogServer

  init(server: CatalogServer) {
    self.server = server
  }

  func urlSession(
    _ session: URLSession,
    task: URLSessionTask,
    willPerformHTTPRedirection response: HTTPURLResponse,
    newRequest request: URLRequest
  ) async -> URLRequest? {
    guard let url = request.url, !server.serves(url) else { return request }

    var redirected = request
    redirected.setValue(nil, forHTTPHeaderField: "Authorization")
    return redirected
  }
}
