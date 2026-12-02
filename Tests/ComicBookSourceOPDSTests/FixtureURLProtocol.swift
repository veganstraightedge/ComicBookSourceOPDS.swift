import Foundation

/// Answers requests with the real feeds and files saved in `Fixtures/`, as the catalogs they came
/// from would, so no test touches the network.
///
/// A request without the test User-Agent is refused as forbidden, so a passing test shows it's sent.
/// A file is sent a kilobyte at a time, so downloads report progress more than once.
final class FixtureURLProtocol: URLProtocol, @unchecked Sendable {
  static let userAgent = "ComicBookSourceOPDSTests/1.0"
  static let username = "reader"
  static let password = "secret"

  private static let navigationFeed = "application/atom+xml;profile=opds-catalog;kind=navigation"
  private static let acquisitionFeed = "application/atom+xml;profile=opds-catalog;kind=acquisition"
  private static let opdsJSON = "application/opds+json"
  private static let openSearch = "application/opensearchdescription+xml"
  private static let lanraragiArchive = "fa74bc15e7dd2b6ec0dc2e10cc7cd4942867318a"

  /// How each URL is answered.
  private static let routes: [String: FixtureRoute] = [
    // COPS, an OPDS 1.2 catalog of ebooks, searched with OpenSearch
    "https://cops.example/feed.php": .file("opds1/cops-navigation.xml", type: navigationFeed),
    "https://cops.example/feed.php?page=10": .file("opds1/cops-recent-additions.xml", type: acquisitionFeed),
    "https://cops.example/feed.php?page=8": .file("opensearch/cops.xml", type: openSearch),
    "https://cops.example/feed.php?query=alice": .file("opds1/cops-recent-additions.xml", type: acquisitionFeed),
    "https://cops.example/download/19/Alice%27s%20Adventures%20in%20Wonderland%20-%20Lewis%20Carroll.pdf":
      .file("files/single_page.pdf", type: "application/pdf"),

    // LANraragi, an OPDS 1.2 catalog of comic book archives, a page at a time
    "https://lanraragi.example/api/opds": .file("opds1/lanraragi-page-2.xml", type: acquisitionFeed),
    "https://lanraragi.example/api/opds?start=15": .file("opds1/lanraragi-page-2.xml", type: acquisitionFeed),
    "https://lanraragi.example/api/archives/\(lanraragiArchive)/download":
      .file("files/simple.cbz", type: "application/x-cbz"),

    // The same LANraragi feed behind a username and password, and another server to be sent to
    "https://private.example/api/opds":
      .file("opds1/lanraragi-page-2.xml", type: acquisitionFeed).needingAuthorization(),
    "https://private.example/api/archives/\(lanraragiArchive)/download":
      .file("files/simple.cbz", type: "application/x-cbz").needingAuthorization(),
    "https://private.example/elsewhere": FixtureRoute.redirect(to: "https://elsewhere.example/api/opds")
      .needingAuthorization(),
    "https://elsewhere.example/api/opds":
      .file("opds1/lanraragi-page-2.xml", type: acquisitionFeed).refusingAuthorization(),

    // The OPDS 2.0 test catalog
    "https://test.opds.io/2.0/home.json": .file("opds2/test-catalog-home.json", type: opdsJSON),
    "https://test.opds.io/2.0/navigation.json": .file("opds2/test-catalog-navigation.json", type: opdsJSON),
    "https://test.opds.io/2.0/publications.json": .file("opds2/test-catalog-publications.json", type: opdsJSON),

    // Feedbooks, an OPDS 2.0 catalog searched with a templated link
    "https://catalog.feedbooks.com/catalog.json": .file("opds2/feedbooks-catalog.json", type: opdsJSON),
    "https://catalog.feedbooks.com/search.json?query=verne": .file("opds2/feedbooks-search-verne.json", type: opdsJSON),
  ]

  /// A URL session whose requests are all answered here.
  static var session: URLSession {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [FixtureURLProtocol.self]
    return URLSession(configuration: configuration)
  }

  override class func canInit(with request: URLRequest) -> Bool { true }

  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    guard let url = request.url else { return answer(status: 400) }
    guard request.value(forHTTPHeaderField: "User-Agent") == Self.userAgent else { return answer(status: 403) }
    guard let route = Self.routes[url.absoluteString] else { return answer(status: 404) }

    let authorization = request.value(forHTTPHeaderField: "Authorization")
    if route.needsAuthorization, authorization != Self.expectedAuthorization { return answer(status: 401) }
    if route.refusesAuthorization, authorization != nil { return answer(status: 400) }

    if let location = route.redirect, let destination = URL(string: location) {
      return redirect(to: destination)
    }
    guard let file = route.file, let body = Self.fixture(file) else { return answer(status: 404) }
    answer(status: 200, body: body, headers: route.contentType.map { ["Content-Type": $0] } ?? [:])
  }

  override func stopLoading() {}

  private static var expectedAuthorization: String {
    "Basic " + Data("\(username):\(password)".utf8).base64EncodedString()
  }

  private func answer(status: Int, body: Data = Data(), headers: [String: String] = [:]) {
    var headerFields = headers
    headerFields["Content-Length"] = String(body.count)
    let response = HTTPURLResponse(
      url: request.url!,
      statusCode: status,
      httpVersion: "HTTP/1.1",
      headerFields: headerFields
    )!
    client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)

    var start = body.startIndex
    while start < body.endIndex {
      let end = min(start + 1_024, body.endIndex)
      client?.urlProtocol(self, didLoad: body[start..<end])
      start = end
    }
    client?.urlProtocolDidFinishLoading(self)
  }

  private func redirect(to destination: URL) {
    let response = HTTPURLResponse(
      url: request.url!,
      statusCode: 302,
      httpVersion: "HTTP/1.1",
      headerFields: ["Location": destination.absoluteString]
    )!
    var redirected = request
    redirected.url = destination
    client?.urlProtocol(self, wasRedirectedTo: redirected, redirectResponse: response)
  }

  private static func fixture(_ path: String) -> Data? {
    guard let url = Bundle.module.url(forResource: "Fixtures/\(path)", withExtension: nil) else { return nil }
    return try? Data(contentsOf: url)
  }
}
