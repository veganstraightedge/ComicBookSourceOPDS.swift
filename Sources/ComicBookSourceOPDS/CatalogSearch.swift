//
// CatalogSearch.swift
// ComicBookSourceOPDS
//

import Foundation
import OPDS

/// Finds the URL of a catalog's search results from its root feed's search link.
///
/// An OPDS 2.0 search link is a template with a `query` variable. An OPDS 1.2 search link leads to
/// an OpenSearch description, whose Atom URL template is filled in, unless the link is such a
/// template itself.
struct CatalogSearch {
  let client: Client

  /// The URL of the catalog's results for `terms`, or `nil` when its root feed at `feedURL` has no
  /// search link.
  func url(for terms: String, in feed: OPDS.Feed, at feedURL: URL) async throws -> URL? {
    guard let link = feed.searchLink else { return nil }

    if link.templated {
      return Self.url(link.expand(["query": terms]), relativeTo: feedURL)
    }
    if link.href.contains("{searchTerms}") {
      let template = OPDS.OpenSearchURL(type: link.type ?? "", template: link.href)
      return Self.url(template.searchHref(terms: terms), relativeTo: feedURL)
    }

    guard let descriptionURL = Self.url(link.href, relativeTo: feedURL) else { return nil }
    let (data, url) = try await client.data(at: descriptionURL)
    let description = try OPDS.OpenSearchDescription(xml: data)
    guard let template = description.atomURL ?? description.urls.first else { return nil }

    return Self.url(template.searchHref(terms: terms), relativeTo: url)
  }

  /// `href` resolved against `base`, or `nil` when it isn't a URL.
  private static func url(_ href: String, relativeTo base: URL) -> URL? {
    URL(string: href, relativeTo: base)?.absoluteURL
  }
}
