# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- The package's scaffolding: scripts, CI, Swift Testing, swift format, and real saved OPDS feeds served to the tests by a `URLProtocol`.
- **`OPDSSource`**: an OPDS catalog as a `ComicBookSource.Source`, made from its root feed's `catalogURL`, a `userAgent`, an optional `username` and `password`, and a `URLSession`. It's named for the catalog's host unless given a name, its home is the catalog, and its `credentials` are `usernameAndPassword`, which a public catalog leaves blank.
