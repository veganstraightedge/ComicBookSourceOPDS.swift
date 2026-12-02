import Foundation
import Testing

@Suite struct FixtureURLProtocolTests {
  @Test func servesASavedFeed() async throws {
    var request = URLRequest(url: URL(string: "https://cops.example/feed.php")!)
    request.setValue(FixtureURLProtocol.userAgent, forHTTPHeaderField: "User-Agent")

    let (data, response) = try await FixtureURLProtocol.session.data(for: request)

    #expect((response as? HTTPURLResponse)?.statusCode == 200)
    #expect(String(decoding: data, as: UTF8.self).contains("<title>COPS demo</title>"))
  }

  @Test func refusesARequestWithoutTheTestUserAgent() async throws {
    let request = URLRequest(url: URL(string: "https://cops.example/feed.php")!)

    let (_, response) = try await FixtureURLProtocol.session.data(for: request)

    #expect((response as? HTTPURLResponse)?.statusCode == 403)
  }
}
