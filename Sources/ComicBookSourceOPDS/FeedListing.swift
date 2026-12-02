//
// FeedListing.swift
// ComicBookSourceOPDS
//

import ComicBookSource
import Foundation
import OPDS

/// A feed as a page of a listing: its navigation links as groups, and its publications as items, each
/// with its links resolved against the URL the feed came from.
struct FeedListing {
  let feed: OPDS.Feed
  /// The URL the feed came from.
  let url: URL

  var listing: ComicBookSource.Listing {
    ComicBookSource.Listing(groups: groups)
  }

  /// The feed's navigation links, as groups whose IDs are their absolute URLs.
  private var groups: [ComicBookSource.Group] {
    feed.navigation.compactMap(group)
  }

  /// `link` as a group, titled with its title, or else its URL, or `nil` when its href isn't a URL.
  private func group(_ link: OPDS.Link) -> ComicBookSource.Group? {
    guard let id = absolute(link.href) else { return nil }

    return ComicBookSource.Group(id: id, title: link.title ?? id)
  }

  /// `href` resolved against the feed's URL, or `nil` when it isn't a URL.
  private func absolute(_ href: String) -> String? {
    URL(string: href, relativeTo: url)?.absoluteString
  }
}
