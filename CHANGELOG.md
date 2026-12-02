# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- The package's scaffolding: scripts, CI, Swift Testing, swift format, and real saved OPDS feeds served to the tests by a `URLProtocol`.
- **`OPDSSource`**: an OPDS catalog as a `ComicBookSource.Source`, made from its root feed's `catalogURL`, a `userAgent`, an optional `username` and `password`, and a `URLSession`. It's named for the catalog's host unless given a name, its home is the catalog, and its `credentials` are `usernameAndPassword`, which a public catalog leaves blank.
- **`OPDSSource.formats`**: the formats a catalog's files are downloaded in, best first: cbz, cbr, cb7, cbt, pdf and epub. Each is known by its media types, such as `application/vnd.comicbook+zip` and `application/x-cbz`, ignoring case and parameters; a plain ZIP, RAR, 7z or TAR archive is taken to be a comic book one.
- **`OPDSSource.browse(_:cursor:)`**: the catalog's root feed, or the feed a group links to, OPDS 1.2 or 2.0, with its navigation links as groups. A group's ID is its link's absolute URL, resolved against the feed's own. A group whose ID isn't a web URL, or whose feed isn't found, throws `groupNotFound`.
- **`OPDSSourceError.httpStatus`**: the catalog answered with a failure, and for which URL.
