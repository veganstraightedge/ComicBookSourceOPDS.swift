//
// Acquisition.swift
// ComicBookSourceOPDS
//

import Foundation
import OPDS

/// The best of a publication's links to download it from: the one in the best of
/// `DownloadFormat.preferred`, or the first of those.
///
/// Only links that give the file itself are taken: OPDS's generic and open access acquisition links.
/// Links to buy, borrow, sample or subscribe to it are left out.
struct Acquisition: Equatable, Sendable {
  /// The acquisition relations taken, in OPDS 1.2's and OPDS 2.0's names.
  private static let relations: Set<String> = [
    OPDS.Relation.acquisition,
    OPDS.Relation.openAccess,
    OPDS.Relation.opds2(OPDS.Relation.acquisition),
    OPDS.Relation.opds2(OPDS.Relation.openAccess),
  ]

  /// The file's absolute URL.
  let url: URL
  /// The file's format, such as "cbz".
  let format: String

  init(url: URL, format: String) {
    self.url = url
    self.format = format
  }

  /// The best link to download `publication` from, resolved against the URL of the feed it's in, or
  /// `nil` when it has none in a comic book format.
  init?(publication: OPDS.Publication, feedURL: URL) {
    let candidates = publication.links.compactMap { Self.candidate($0, feedURL: feedURL) }
    let best = candidates.min { first, second in
      Self.rank(first.format) < Self.rank(second.format)
    }
    guard let best else { return nil }

    self = best
  }

  /// `link` as an acquisition, when it gives the file itself in a comic book format.
  private static func candidate(_ link: OPDS.Link, feedURL: URL) -> Acquisition? {
    guard link.rels.contains(where: relations.contains) else { return nil }
    guard let url = URL(string: link.href, relativeTo: feedURL)?.absoluteURL else { return nil }

    let format =
      link.type == nil
      ? DownloadFormat.format(pathExtension: url.pathExtension)
      : DownloadFormat.format(mediaType: link.type)
    guard let format else { return nil }

    return Acquisition(url: url, format: format)
  }

  /// Where `format` falls in `DownloadFormat.preferred`, best first.
  private static func rank(_ format: String) -> Int {
    DownloadFormat.preferred.firstIndex(of: format) ?? DownloadFormat.preferred.count
  }
}
