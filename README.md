# ComicBookSourceOPDS.swift

Any [OPDS](https://opds.io) catalog as a source of comic book files, such as .cbz: Komga, Kavita, LANraragi, COPS, a friend's Longbox, or a public-domain archive. Add its URL, then browse, search and download from it.

It's a `ComicBookSource.Source` for [ComicBookSource.swift](https://github.com/veganstraightedge/ComicBookSource.swift), reading feeds with [OPDS.swift](https://github.com/veganstraightedge/OPDS.swift), and the Swift counterpart of [comicbook_source-opds](https://github.com/veganstraightedge/comicbook_source-opds).

## Installation

```swift
dependencies: [
  .package(url: "https://github.com/veganstraightedge/ComicBookSourceOPDS.swift.git", from: "0.1.0")
]
```

## Usage

```swift
import ComicBookSource
import ComicBookSourceOPDS

let source = OPDSSource(
  catalogURL: URL(string: "https://comics.example/opds")!,
  username: "reader",        // leave out for a public catalog
  password: "secret",
  userAgent: "MyApp/1.0"
)

let top = try await source.browse()                  // the root feed
let next = try await source.browse(nil, cursor: top.nextCursor)
let series = try await source.browse(top.groups[0])  // a navigation link
let found = try await source.search(for: "saga")
let file = try await source.download(found.items[0], to: inbox) { progress in
  print(progress.fractionCompleted ?? 0)
}
```

- **Groups** are a feed's navigation links, with their absolute URLs as their IDs. An OPDS 2.0 group with a page of its own is a group too, and its navigation links are groups.
- **Items** are a feed's publications (and its OPDS 2.0 groups' publications), each listed once, that have a link to download in a comic book format. An item's ID is that link's absolute URL. It has the publication's title, series and number (from `belongsTo.series` or `schema:Series`), year, publisher, cover and format.
- **Formats** (`OPDSSource.formats`): of a publication's generic and open access acquisition links, the best is taken, in this order: cbz, cbr, cb7, cbt, pdf, epub. Each is known by its media types, such as `application/vnd.comicbook+zip` or `application/x-cbz`, or by its extension when a link has no type. Links to buy, borrow, sample or subscribe are left out.
- **Pages**: a listing's `nextCursor` is the URL of its feed's next page.
- **Search** uses the root feed's search link: an OPDS 2.0 template, or an OPDS 1.2 OpenSearch description. A catalog without one finds nothing.
- **Downloads** are named for the URL's last part when it ends in a comic book extension, or else for the item's title and format. They're written a chunk at a time with progress, and never replace a file.
- **Signing in**: the username and password are sent with HTTP Basic authentication, only to the catalog's own server (its scheme, host and port), even across redirects. `credentials` is `usernameAndPassword`, for an app to draw its form from. A refusal throws `ComicBookSourceError.unauthorized`, and another failure `OPDSSourceError.httpStatus`.

## Requirements

- Swift 6.4+
- macOS 27+ or iOS 27+

## Development

```sh
script/build    # swift build
script/test     # swift test
script/lint     # swift format lint --strict
script/format   # swift format --in-place
```

The tests read real feeds saved in `Tests/ComicBookSourceOPDSTests/Fixtures/`, served by a `URLProtocol`, so they need no network. The feeds are the ones [OPDS.swift](https://github.com/veganstraightedge/OPDS.swift) tests with, saved on 2026-12-02 from:

- the [COPS](https://github.com/seblucas/cops) demo, served here as cops.example
- the [LANraragi](https://github.com/Difegue/LANraragi) demo, served here as lanraragi.example
- the OPDS 2.0 test catalog, test.opds.io
- the Feedbooks / Cantook catalog, catalog.feedbooks.com

`files/simple.cbz` and `files/single_page.pdf` are [comicbook](https://github.com/veganstraightedge/comicbook)'s fixtures.

## License

[MIT](LICENSE.md)
