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

  /// How many bytes a download writes between progress reports.
  public let chunkSize: Int

  /// Makes a source of the OPDS catalog whose root feed is at `catalogURL`.
  ///
  /// - Parameters:
  ///   - catalogURL: The catalog's root feed, OPDS 1.2 or 2.0.
  ///   - name: The source's name, the catalog's host unless given.
  ///   - username: The username, for a catalog that needs one. Leave it out for a public catalog.
  ///   - password: The password that goes with `username`.
  ///   - userAgent: Names the app, such as "MyApp/1.0".
  ///   - session: The URL session requests are made with.
  ///   - chunkSize: How many bytes a download writes between progress reports.
  public init(
    catalogURL: URL,
    name: String? = nil,
    username: String? = nil,
    password: String? = nil,
    userAgent: String,
    session: URLSession = .shared,
    chunkSize: Int = 1_048_576
  ) {
    precondition(chunkSize > 0, "A chunk needs room for at least one byte.")

    self.catalogURL = catalogURL
    self.name = name ?? catalogURL.host() ?? catalogURL.absoluteString
    self.username = username
    self.password = password
    self.userAgent = userAgent
    self.session = session
    self.chunkSize = chunkSize
  }

  /// The catalog's root feed.
  public var homeURL: URL { catalogURL }

  /// A username and a password, which a public catalog doesn't need, so both may be left blank.
  public var credentials: ComicBookSource.Credentials { .usernameAndPassword }

  /// The catalog's requests, made as this source's.
  var client: Client {
    Client(catalogURL: catalogURL, username: username, password: password, userAgent: userAgent, session: session)
  }

  /// One page of the feed `group` links to, or of the catalog's root feed when `group` is `nil`.
  ///
  /// A feed's navigation links are its groups, with their absolute URLs as their IDs, and its
  /// publications are its items. A cursor is the URL of a feed's next page, which is fetched instead.
  ///
  /// Throws `ComicBookSourceError.groupNotFound` for a group whose ID isn't a web URL, or whose feed
  /// isn't found, `ComicBookSourceError.invalidCursor` for such a cursor, and
  /// `OPDSSourceError.httpStatus` when the catalog answers with another failure.
  public func browse(_ group: ComicBookSource.Group?, cursor: String?) async throws -> ComicBookSource.Listing {
    if let cursor { return try await page(at: cursor) }
    let url = try feedURL(for: group)

    do {
      return try await listing(at: url)
    } catch OPDSSourceError.httpStatus(404, let url) {
      guard let group else { throw OPDSSourceError.httpStatus(404, url: url) }
      throw ComicBookSourceError.groupNotFound(id: group.id)
    }
  }

  /// One page of the catalog's results for `query`.
  ///
  /// They're found with the root feed's search link: an OPDS 2.0 template, or an OPDS 1.2 OpenSearch
  /// description. A cursor is the URL of the results' next page, which is fetched instead. A blank query, or a catalog without a search link, finds nothing. Throws
  /// `ComicBookSourceError.invalidCursor` for a cursor that isn't a web URL, or whose page isn't
  /// found.
  public func search(for query: String, cursor: String?) async throws -> ComicBookSource.Listing {
    if let cursor { return try await page(at: cursor) }

    let terms = query.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !terms.isEmpty else { return ComicBookSource.Listing() }

    let (feed, feedURL) = try await client.feed(at: catalogURL)
    guard let url = try await CatalogSearch(client: client).url(for: terms, in: feed, at: feedURL) else {
      return ComicBookSource.Listing()
    }

    return try await listing(at: url)
  }

  /// Downloads an item's file into a folder, a chunk at a time, from its ID's URL.
  ///
  /// The file is named for the last part of its URL when that ends in a comic book format's
  /// extension, such as "Saga 1.cbz", or else for the item's title and format, the format read from
  /// the response's media type when the item has none. `progress` is called before the first chunk
  /// and after each one. When the task is cancelled, the download stops, its partial file is removed,
  /// and `CancellationError` is thrown.
  ///
  /// Throws `ComicBookSourceError.itemNotFound` for an item whose ID isn't a web URL, or whose file
  /// isn't found, and `ComicBookSourceError.destinationExists` rather than replace a file.
  public func download(
    _ item: ComicBookSource.Item,
    to folder: URL,
    progress: @escaping @Sendable (ComicBookSource.DownloadProgress) -> Void
  ) async throws -> URL {
    guard let url = Self.webURL(item.id) else { throw ComicBookSourceError.itemNotFound(id: item.id) }

    let (bytes, response) = try await session.bytes(for: client.request(for: url), delegate: client.redirects)
    do {
      try client.check(response, for: url)
    } catch OPDSSourceError.httpStatus(404, _) {
      bytes.task.cancel()
      throw ComicBookSourceError.itemNotFound(id: item.id)
    } catch {
      bytes.task.cancel()
      throw error
    }

    let format = item.format ?? DownloadFormat.format(mediaType: response.mimeType)
    let name = DownloadName(url: response.url ?? url, title: item.title, format: format).name
    let destination = folder.appending(component: name)
    let totalBytes = response.expectedContentLength >= 0 ? response.expectedContentLength : nil

    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    do {
      try await FileDownload(destination: destination, totalBytes: totalBytes, chunkSize: chunkSize)
        .write(bytes, progress: progress)
    } catch {
      bytes.task.cancel()
      throw error
    }

    return destination
  }

  /// The feed at `url` as a listing.
  private func listing(at url: URL) async throws -> ComicBookSource.Listing {
    let (feed, feedURL) = try await client.feed(at: url)

    return FeedListing(feed: feed, url: feedURL).listing
  }

  /// The page at `cursor`: the URL of a feed's next page, as a listing gave it out.
  private func page(at cursor: String) async throws -> ComicBookSource.Listing {
    guard let url = Self.webURL(cursor) else { throw ComicBookSourceError.invalidCursor(cursor) }

    do {
      return try await listing(at: url)
    } catch OPDSSourceError.httpStatus(404, _) {
      throw ComicBookSourceError.invalidCursor(cursor)
    }
  }

  /// The feed `group` links to, or the catalog's root feed when `group` is `nil`.
  private func feedURL(for group: ComicBookSource.Group?) throws -> URL {
    guard let group else { return catalogURL }

    guard let url = Self.webURL(group.id) else { throw ComicBookSourceError.groupNotFound(id: group.id) }
    return url
  }

  /// `id` as an absolute http or https URL, or `nil` when it isn't one.
  static func webURL(_ id: String) -> URL? {
    guard
      let url = URL(string: id),
      let scheme = url.scheme?.lowercased(),
      scheme == "http" || scheme == "https",
      url.host() != nil
    else { return nil }

    return url
  }
}
