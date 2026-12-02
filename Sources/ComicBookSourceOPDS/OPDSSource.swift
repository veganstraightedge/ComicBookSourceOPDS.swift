//
// OPDSSource.swift
// ComicBookSourceOPDS
//

import ComicBookSource
import Foundation
import OPDS

/// An OPDS catalog as a source of comic book files, such as Komga, Kavita, LANraragi, or COPS.
///
/// ```swift
/// let source = OPDSSource(
///   catalogURL: URL(string: "https://comics.example/opds")!,
///   username: "reader",
///   password: "secret",
///   userAgent: "MyApp/1.0"
/// )
/// let top = try await source.browse()
/// ```
public struct OPDSSource: ComicBookSource.Source {
  /// The formats a catalog's files are listed and downloaded in, as lowercase extensions, best first.
  public static let formats = DownloadFormat.preferred

  /// The catalog's root feed, OPDS 1.2 or 2.0.
  public let catalogURL: URL

  /// The source's name: the catalog's host, such as "comics.example", unless another is given.
  public let name: String

  /// Names the app in each request, such as "MyApp/1.0".
  public let userAgent: String

  /// The username sent to the catalog, with `password`, over HTTP Basic authentication.
  public let username: String?

  /// The password sent with `username`.
  let password: String?

  /// The URL session requests are made with.
  public let session: URLSession

  /// Makes a source of the OPDS catalog whose root feed is at `catalogURL`.
  ///
  /// - Parameters:
  ///   - catalogURL: The catalog's root feed, OPDS 1.2 or 2.0.
  ///   - name: The source's name, the catalog's host unless given.
  ///   - username: The username, for a catalog that needs one. Leave it out for a public catalog.
  ///   - password: The password that goes with `username`.
  ///   - userAgent: Names the app, such as "MyApp/1.0".
  ///   - session: The URL session requests are made with.
  public init(
    catalogURL: URL,
    name: String? = nil,
    username: String? = nil,
    password: String? = nil,
    userAgent: String,
    session: URLSession = .shared
  ) {
    self.catalogURL = catalogURL
    self.name = name ?? catalogURL.host() ?? catalogURL.absoluteString
    self.username = username
    self.password = password
    self.userAgent = userAgent
    self.session = session
  }

  /// The catalog's root feed.
  public var homeURL: URL { catalogURL }

  /// A username and a password, which a public catalog doesn't need, so both may be left blank.
  public var credentials: ComicBookSource.Credentials { .usernameAndPassword }

  public func browse(_ group: ComicBookSource.Group?, cursor: String?) async throws -> ComicBookSource.Listing {
    ComicBookSource.Listing()
  }

  public func search(for query: String, cursor: String?) async throws -> ComicBookSource.Listing {
    ComicBookSource.Listing()
  }

  public func download(
    _ item: ComicBookSource.Item,
    to folder: URL,
    progress: @escaping @Sendable (ComicBookSource.DownloadProgress) -> Void
  ) async throws -> URL {
    throw ComicBookSourceError.itemNotFound(id: item.id)
  }
}
