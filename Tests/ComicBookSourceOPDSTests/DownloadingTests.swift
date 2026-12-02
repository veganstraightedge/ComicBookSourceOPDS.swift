import ComicBookSource
import Foundation
import Synchronization
import Testing

@testable import ComicBookSourceOPDS

@Suite struct DownloadingTests {
  let simpleCBZ = Bundle.module.url(forResource: "Fixtures/files/simple", withExtension: "cbz")!
  let archiveURL = "https://lanraragi.example/api/archives/fa74bc15e7dd2b6ec0dc2e10cc7cd4942867318a/download"

  func source(
    _ catalog: String, username: String? = nil, password: String? = nil, chunkSize: Int = 1_048_576
  )
    -> OPDSSource
  {
    OPDSSource(
      catalogURL: URL(string: catalog)!,
      username: username,
      password: password,
      userAgent: FixtureURLProtocol.userAgent,
      session: FixtureURLProtocol.session,
      chunkSize: chunkSize
    )
  }

  var lanraragi: OPDSSource { source("https://lanraragi.example/api/opds") }

  func temporaryFolder() -> URL {
    FileManager.default.temporaryDirectory.appending(component: "ComicBookSourceOPDSTests-\(UUID().uuidString)")
  }

  @Test func downloadsAnItemNamedForItsTitleAndFormat() async throws {
    let folder = temporaryFolder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let item = ComicBookSource.Item(id: archiveURL, title: "Fate GO MEMO 3", format: "cbz")

    let file = try await lanraragi.download(item, to: folder) { _ in }

    #expect(file == folder.appending(component: "Fate GO MEMO 3.cbz"))
    #expect(try Data(contentsOf: file) == Data(contentsOf: simpleCBZ))
  }

  @Test func namesAFileForItsURLWhenItEndsInAComicBookFormat() async throws {
    let folder = temporaryFolder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let cops = source("https://cops.example/feed.php")
    let alice = try #require(
      try await cops.browse(ComicBookSource.Group(id: "https://cops.example/feed.php?page=10", title: "Recent"))
        .items.first
    )

    let file = try await cops.download(alice, to: folder) { _ in }

    #expect(file.lastPathComponent == "Alice's Adventures in Wonderland - Lewis Carroll.pdf")
  }

  @Test func readsTheFormatFromTheResponseForAnItemWithoutOne() async throws {
    let folder = temporaryFolder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let item = ComicBookSource.Item(id: archiveURL, title: "Fate GO MEMO 3")

    let file = try await lanraragi.download(item, to: folder) { _ in }

    #expect(file.lastPathComponent == "Fate GO MEMO 3.cbz")
  }

  @Test func keepsATitlesSlashesAndColonsOutOfItsFileName() async throws {
    let folder = temporaryFolder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let item = ComicBookSource.Item(id: archiveURL, title: " .Fate/GO: MEMO 3 ", format: "cbz")

    let file = try await lanraragi.download(item, to: folder) { _ in }

    #expect(file.lastPathComponent == "Fate-GO- MEMO 3.cbz")
  }

  @Test func reportsProgressAChunkAtATime() async throws {
    let folder = temporaryFolder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let item = ComicBookSource.Item(id: archiveURL, title: "Fate GO MEMO 3", format: "cbz")
    let reports = Mutex<[ComicBookSource.DownloadProgress]>([])

    _ = try await source("https://lanraragi.example/api/opds", chunkSize: 4_096).download(item, to: folder) { progress in
      reports.withLock { $0.append(progress) }
    }

    #expect(
      reports.withLock { $0 } == [
        ComicBookSource.DownloadProgress(bytesWritten: 0, totalBytes: 10_638),
        ComicBookSource.DownloadProgress(bytesWritten: 4_096, totalBytes: 10_638),
        ComicBookSource.DownloadProgress(bytesWritten: 8_192, totalBytes: 10_638),
        ComicBookSource.DownloadProgress(bytesWritten: 10_638, totalBytes: 10_638),
      ]
    )
  }

  @Test func neverReplacesAFile() async throws {
    let folder = temporaryFolder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let existing = folder.appending(component: "Fate GO MEMO 3.cbz")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    try Data("mine".utf8).write(to: existing)
    let item = ComicBookSource.Item(id: archiveURL, title: "Fate GO MEMO 3", format: "cbz")

    await #expect(throws: ComicBookSourceError.destinationExists(existing)) {
      try await lanraragi.download(item, to: folder) { _ in }
    }
    #expect(try Data(contentsOf: existing) == Data("mine".utf8))
  }

  @Test func refusesAnItemWhoseIDIsntAWebURL() async throws {
    let item = ComicBookSource.Item(id: "Image/Saga/Saga 1.cbz", title: "Saga 1")

    await #expect(throws: ComicBookSourceError.itemNotFound(id: "Image/Saga/Saga 1.cbz")) {
      try await lanraragi.download(item, to: temporaryFolder()) { _ in }
    }
  }

  @Test func refusesAnItemWhoseFileIsntFound() async throws {
    let id = "https://lanraragi.example/api/archives/missing/download"
    let item = ComicBookSource.Item(id: id, title: "Missing", format: "cbz")
    let folder = temporaryFolder()
    defer { try? FileManager.default.removeItem(at: folder) }

    await #expect(throws: ComicBookSourceError.itemNotFound(id: id)) {
      try await lanraragi.download(item, to: folder) { _ in }
    }
    #expect(!FileManager.default.fileExists(atPath: folder.appending(component: "Missing.cbz").path()))
  }

  @Test func signsInToDownload() async throws {
    let folder = temporaryFolder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let id = "https://private.example/api/archives/fa74bc15e7dd2b6ec0dc2e10cc7cd4942867318a/download"
    let item = ComicBookSource.Item(id: id, title: "Fate GO MEMO 3", format: "cbz")
    let signedIn = source(
      "https://private.example/api/opds",
      username: FixtureURLProtocol.username,
      password: FixtureURLProtocol.password
    )

    let file = try await signedIn.download(item, to: folder) { _ in }

    #expect(try Data(contentsOf: file) == Data(contentsOf: simpleCBZ))
  }

  @Test func isRefusedADownloadWithoutSigningIn() async throws {
    let id = "https://private.example/api/archives/fa74bc15e7dd2b6ec0dc2e10cc7cd4942867318a/download"
    let item = ComicBookSource.Item(id: id, title: "Fate GO MEMO 3", format: "cbz")

    await #expect(throws: ComicBookSourceError.unauthorized("The catalog answered with HTTP status 401.")) {
      try await source("https://private.example/api/opds").download(item, to: temporaryFolder()) { _ in }
    }
  }
}
