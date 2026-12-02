import Testing

@testable import ComicBookSourceOPDS

@Suite struct DownloadFormatTests {
  @Test(arguments: [
    ("application/vnd.comicbook+zip", "cbz"),
    ("application/x-cbz", "cbz"),
    ("application/zip", "cbz"),
    ("application/vnd.comicbook-rar", "cbr"),
    ("application/x-cbr", "cbr"),
    ("application/x-rar-compressed", "cbr"),
    ("application/vnd.rar", "cbr"),
    ("application/x-cb7", "cb7"),
    ("application/x-7z-compressed", "cb7"),
    ("application/x-cbt", "cbt"),
    ("application/x-tar", "cbt"),
    ("application/pdf", "pdf"),
    ("application/epub+zip", "epub"),
  ])
  func knowsAComicBookFormatsMediaType(mediaType: String, format: String) {
    #expect(DownloadFormat.format(mediaType: mediaType) == format)
  }

  @Test func ignoresAMediaTypesCaseAndParameters() {
    #expect(DownloadFormat.format(mediaType: "Application/X-CBZ; charset=binary") == "cbz")
  }

  @Test func doesntKnowOtherMediaTypes() {
    #expect(DownloadFormat.format(mediaType: "application/x-mobipocket-ebook") == nil)
    #expect(DownloadFormat.format(mediaType: "text/html") == nil)
    #expect(DownloadFormat.format(mediaType: nil) == nil)
  }

  @Test func knowsAComicBookFormatsExtension() {
    #expect(DownloadFormat.format(pathExtension: "CBZ") == "cbz")
    #expect(DownloadFormat.format(pathExtension: "pdf") == "pdf")
    #expect(DownloadFormat.format(pathExtension: "mobi") == nil)
    #expect(DownloadFormat.format(pathExtension: "") == nil)
  }

  @Test func prefersCBZThenCBRCB7CBTPDFAndEPUB() {
    #expect(OPDSSource.formats == ["cbz", "cbr", "cb7", "cbt", "pdf", "epub"])
  }
}
