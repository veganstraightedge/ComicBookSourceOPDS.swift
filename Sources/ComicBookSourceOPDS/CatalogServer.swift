//
// CatalogServer.swift
// ComicBookSourceOPDS
//

import Foundation

/// The server a catalog is on: its URL's scheme, host and port, the only one its username and
/// password are sent to.
struct CatalogServer: Equatable, Sendable {
  let scheme: String?
  let host: String?
  let port: Int?

  init(_ url: URL) {
    scheme = url.scheme?.lowercased()
    host = url.host()?.lowercased()
    port = url.port ?? Self.defaultPorts[scheme ?? ""]
  }

  /// Whether `url` is on this server.
  func serves(_ url: URL) -> Bool {
    self == CatalogServer(url)
  }

  private static let defaultPorts = ["http": 80, "https": 443]
}
