# ComicBookSourceOPDS.swift

Any [OPDS](https://opds.io) catalog as a source of comic book files, such as .cbz: Komga, Kavita, LANraragi, COPS, a friend's Longbox, or a public-domain archive. Add its URL, then browse, search and download from it.

It's a `ComicBookSource.Source` for [ComicBookSource.swift](https://github.com/veganstraightedge/ComicBookSource.swift), reading feeds with [OPDS.swift](https://github.com/veganstraightedge/OPDS.swift), and the Swift counterpart of [comicbook_source-opds](https://github.com/veganstraightedge/comicbook_source-opds).

## Installation

```swift
dependencies: [
  .package(url: "https://github.com/veganstraightedge/ComicBookSourceOPDS.swift.git", from: "0.1.0")
]
```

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
