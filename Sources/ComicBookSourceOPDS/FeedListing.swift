//
// FeedListing.swift
// ComicBookSourceOPDS
//

import ComicBookSource
import Foundation
import OPDS

/// A feed as a page of a listing, each link resolved against the URL the feed came from.
///
/// Its groups are its navigation links, then, for each OPDS 2.0 group, a link to the group's own
/// page when it has one, and the group's navigation links. Its items are its publications, then each
/// group's, each listed once, and only those with a link to download in a comic book format. Its next
/// cursor is the URL of its next page.
struct FeedListing {
  let feed: OPDS.Feed
  /// The URL the feed came from.
  let url: URL

  var listing: ComicBookSource.Listing {
    ComicBookSource.Listing(groups: groups, items: items, nextCursor: feed.nextLink.flatMap { absolute($0.href) })
  }

  private var groups: [ComicBookSource.Group] {
    var links = feed.navigation.compactMap(group)

    for opdsGroup in feed.groups {
      if let selfLink = opdsGroup.links.first(where: { $0.has(rel: "self") }), let id = absolute(selfLink.href) {
        links.append(ComicBookSource.Group(id: id, title: opdsGroup.title))
      }
      links += opdsGroup.navigation.compactMap(group)
    }

    return links
  }

  private var items: [ComicBookSource.Item] {
    let publications = feed.publications + feed.groups.flatMap(\.publications)
    var ids: Set<String> = []

    return publications.compactMap(item).filter { ids.insert($0.id).inserted }
  }

  /// `link` as a group whose ID is its absolute URL, titled with its title, or else its URL, or
  /// `nil` when its href isn't a URL.
  private func group(_ link: OPDS.Link) -> ComicBookSource.Group? {
    guard let id = absolute(link.href) else { return nil }

    return ComicBookSource.Group(id: id, title: link.title ?? id)
  }

  /// `publication` as an item whose ID is the absolute URL of its best acquisition link, or `nil`
  /// when it has none in a comic book format.
  private func item(_ publication: OPDS.Publication) -> ComicBookSource.Item? {
    guard let acquisition = Acquisition(publication: publication, feedURL: url) else { return nil }

    let series = publication.series.first
    let cover = publication.coverLink ?? publication.thumbnailLink

    return ComicBookSource.Item(
      id: acquisition.url.absoluteString,
      title: publication.title,
      series: series?.name,
      number: series?.position.map(Self.number),
      year: publication.published.flatMap(Self.year),
      publisher: publication.publisher,
      coverURL: cover.flatMap { absolute($0.href) }.flatMap(URL.init(string:)),
      format: acquisition.format
    )
  }

  /// `href` resolved against the feed's URL, or `nil` when it isn't a URL.
  private func absolute(_ href: String) -> String? {
    URL(string: href, relativeTo: url)?.absoluteString
  }

  /// A series position as an issue number: 3 as "3", and 0.5 as "0.5".
  static func number(_ position: Double) -> String {
    position == position.rounded() && abs(position) < 1e15 ? String(Int(position)) : String(position)
  }

  /// The year a publication date starts with, such as 1913 for "1913-01-01", or `nil` when it
  /// doesn't start with one.
  static func year(_ published: String) -> Int? {
    let digits = published.prefix { $0.isASCII && $0.isNumber }
    guard digits.count == 4 else { return nil }

    return Int(digits)
  }
}
