# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-02

### Added

- The package's scaffolding: scripts, CI, Swift Testing, swift format, and real saved OPDS feeds served to the tests by a `URLProtocol`.
- **`OPDSSource`**: an OPDS catalog as a `ComicBookSource.Source`, made from its root feed's `catalogURL`, a `userAgent`, an optional `username` and `password`, and a `URLSession`. It's named for the catalog's host unless given a name, its home is the catalog, and its `credentials` are `usernameAndPassword`, which a public catalog leaves blank.
- **`OPDSSource.formats`**: the formats a catalog's files are downloaded in, best first: cbz, cbr, cb7, cbt, pdf and epub. Each is known by its media types, such as `application/vnd.comicbook+zip` and `application/x-cbz`, ignoring case and parameters; a plain ZIP, RAR, 7z or TAR archive is taken to be a comic book one.
- **`OPDSSource.browse(_:cursor:)`**: the catalog's root feed, or the feed a group links to, OPDS 1.2 or 2.0, with its navigation links as groups. A group's ID is its link's absolute URL, resolved against the feed's own. A group whose ID isn't a web URL, or whose feed isn't found, throws `groupNotFound`.
- **Publications as items**: a feed's publications, and its OPDS 2.0 groups' publications, each listed once, are its items. An item's ID is the absolute URL of its best link to download it from: a generic or open access acquisition link in the best of `OPDSSource.formats`, or the first of those. Links to buy, borrow, sample or subscribe are left out, and so is a publication without a link in a comic book format. An item has the publication's title, its first series' name and position as its series and number, the year its publication date starts with, its publisher, its cover (or else its thumbnail), and the link's format.
- **Pages**: a listing's `nextCursor` is the absolute URL of its feed's next page, and browsing with it fetches that page. A cursor that isn't a web URL, or whose page isn't found, throws `invalidCursor`.
- **OPDS 2.0 groups**: a group with a page of its own (a "self" link) is listed as a group, titled with the group's title, and a group's navigation links are groups too.
- **`OPDSSource.search(for:cursor:)`**: the catalog's results for a query, found with its root feed's search link: an OPDS 2.0 template, filled in with the query, or an OPDS 1.2 OpenSearch description, whose Atom URL template is filled in (or the link's own href, when it's such a template). Results are listed as browsing lists a feed, a page at a time. A blank query, or a catalog without a search link, finds nothing.
- **`OPDSSource.download(_:to:progress:)`**: downloads an item's file from its ID's URL into a folder, making the folder when it isn't there, a chunk at a time (`OPDSSource(chunkSize:)`, 1 MiB unless given), reporting progress before the first chunk and after each one, with the response's length as the total. The file is named for the last part of its URL when that ends in a comic book format's extension, or else for the item's title and format, the format read from the response's media type when the item has none; slashes and colons become hyphens. It never replaces a file: the file is created only when there's none there, in the same step. When its task is cancelled, or writing fails, the partial file is removed. An item whose ID isn't a web URL, or whose file isn't found, throws `itemNotFound`.
- **Signing in**: with a `username` and `password`, each request to the catalog's own server (its scheme, host and port) signs in with HTTP Basic authentication. They're never sent to another server, even when a request is redirected to one. A 401 or 403 throws `unauthorized`.
- **`OPDSSourceError.httpStatus`**: the catalog answered with a failure, and for which URL.
