# TODO

## TODO

- Fill in an item's file size from an OPDS 1.2 link's `length` attribute, once OPDS.swift reads it.
- Use OPDS Page Streaming links to read a comic without downloading it, once ComicBookSource.swift has a way to.
- Facets, such as LANraragi's categories, as groups, if they're wanted.
- OPDS Authentication 1.0 documents, for catalogs that sign in some other way than HTTP Basic.
- Cache the root feed and OpenSearch description between searches, if fetching them each time is slow.

## Decisions to review

- Names: the type is top-level `OPDSSource`, as ComicInfoMetron's is `Metron`, rather than an extension of the `ComicBookSource` namespace, which is the protocol package's own. Its other errors are `OPDSSourceError` (just `httpStatus`).
- `credentials` is always `.usernameAndPassword`, so an app always offers the fields; a public catalog leaves them blank. It could instead be `.notRequired` when no username is given, but then an app couldn't tell an OPDS source takes them.
- `userAgent` is required, as ComicInfoMetron's is. `name` defaults to the catalog URL's host, since the feed's own title would need a request.
- IDs: a group's ID is its feed's absolute URL, and an item's is the absolute URL of the link it downloads from, so either can be kept and rebuilt from its ID alone. A cursor is the absolute URL of the next page. Any http or https URL is accepted as a group ID or cursor, not only the catalog's own, but credentials go only to the catalog's server.
- Credentials are sent up front in an `Authorization` header (not after a 401 challenge), only to URLs with the catalog's scheme, host and port, and dropped on a redirect elsewhere. 401 and 403 both throw `unauthorized("The catalog answered with HTTP status 401.")`.
- 404 maps to `groupNotFound` for a group, `invalidCursor` for a cursor, and `itemNotFound` for a download; for the root feed it's `OPDSSourceError.httpStatus(404, url:)`.
- Formats: best first cbz, cbr, cb7, cbt, pdf, epub (cbt added between cb7 and pdf; cba left out). `application/zip`, `application/x-rar-compressed`/`application/vnd.rar`, `application/x-7z-compressed` and `application/x-tar` are taken as cbz, cbr, cb7 and cbt, since catalogs such as Komga send them for comic book archives. A link without a type is known by its extension. Other types, such as MOBI, and indirect acquisitions (such as an HTML page that leads to a file) are left out.
- Only generic (`http://opds-spec.org/acquisition`, "acquisition") and open access (`.../open-access`, "download") acquisition links are downloaded from. Buy, borrow, sample/preview and subscribe links are left out, and a publication with none in a comic book format isn't listed at all, so a store's search may list nothing.
- Listing a feed: groups are its navigation links, then for each OPDS 2.0 group a group for its "self" link (titled with the group's title) and its navigation links. Items are the feed's publications, then each group's, deduplicated by ID (a home page repeats publications across groups); groups aren't deduplicated, since links to the same feed may have different titles. Facets aren't listed.
- Item details: series and number from the first series (a whole position as "3", else "0.5"); year from the first four digits of `published` (OPDS.swift prefers `dcterms:issued`, so LANraragi's "C95" gives none rather than its "1970" `published`); cover is the cover link, else the thumbnail. File size is left `nil`: OPDS.swift doesn't read a link's `length`.
- Search: an OPDS 2.0 templated link is expanded with `query`; an href with `{searchTerms}` is used as an OpenSearch template directly; any other search link is fetched as an OpenSearch description, whose Atom URL (else its first URL) is filled in. The root feed (and description) are fetched on every first-page search, with no caching. A query is trimmed; a blank one finds nothing.
- Download names: the URL's last path component when its extension is a comic book format (so COPS gives "Alice's Adventures in Wonderland - Lewis Carroll.pdf"), else the title plus the item's format, or the response's media type's. `Content-Disposition` is ignored, to keep the Swift and Ruby libraries the same without a header parser. Slashes and colons become hyphens, and leading dots are dropped.
- Downloads stream with `URLSession.bytes(for:)` and write a chunk (1 MiB by default) at a time. The file is opened with `O_CREAT | O_EXCL`, so an existing file is never replaced, even one that appears during the request. The total is the response's `Content-Length`.
- Tests serve the real feeds OPDS.swift tests with through a `URLProtocol`, at their own URLs for test.opds.io and Feedbooks, and at `cops.example`, `lanraragi.example`, `private.example` and `elsewhere.example` for relative ones. Every request must send the test User-Agent.
