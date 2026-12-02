import Foundation
import OPDS
import Testing

@testable import ComicBookSourceOPDS

@Suite struct AcquisitionTests {
  let feedURL = URL(string: "https://comics.example/opds/new")!

  func publication(_ links: [OPDS.Link]) -> OPDS.Publication {
    OPDS.Publication(title: "Saga 1", links: links)
  }

  func link(_ href: String, rel: String = OPDS.Relation.acquisition, type: String? = nil) -> OPDS.Link {
    OPDS.Link(href: href, rels: [rel], type: type)
  }

  @Test func prefersCBZToTheOtherFormats() {
    let saga = publication([
      link("/saga-1.epub", type: "application/epub+zip"),
      link("/saga-1.pdf", type: "application/pdf"),
      link("/saga-1.cbr", type: "application/x-cbr"),
      link("/saga-1.cbz", type: "application/vnd.comicbook+zip"),
    ])

    let acquisition = Acquisition(publication: saga, feedURL: feedURL)

    #expect(acquisition == Acquisition(url: URL(string: "https://comics.example/saga-1.cbz")!, format: "cbz"))
  }

  @Test func prefersTheFirstOfTwoLinksInTheSameFormat() {
    let saga = publication([
      link("first.cbz", type: "application/x-cbz"),
      link("second.cbz", type: "application/x-cbz"),
    ])

    #expect(Acquisition(publication: saga, feedURL: feedURL)?.url.absoluteString == "https://comics.example/opds/first.cbz")
  }

  @Test func takesOpenAccessLinksInEitherVersionsName() {
    let opds1 = publication([link("/saga-1.pdf", rel: OPDS.Relation.openAccess, type: "application/pdf")])
    let opds2 = publication([link("/saga-1.pdf", rel: "download", type: "application/pdf")])

    #expect(Acquisition(publication: opds1, feedURL: feedURL)?.format == "pdf")
    #expect(Acquisition(publication: opds2, feedURL: feedURL)?.format == "pdf")
  }

  @Test func leavesOutLinksToBuyBorrowSampleOrSubscribe() {
    let saga = publication([
      link("/buy.cbz", rel: OPDS.Relation.buy, type: "application/x-cbz"),
      link("/borrow.cbz", rel: OPDS.Relation.borrow, type: "application/x-cbz"),
      link("/sample.cbz", rel: OPDS.Relation.sample, type: "application/x-cbz"),
      link("/preview.cbz", rel: "preview", type: "application/x-cbz"),
      link("/subscribe.cbz", rel: OPDS.Relation.subscribe, type: "application/x-cbz"),
    ])

    #expect(Acquisition(publication: saga, feedURL: feedURL) == nil)
  }

  @Test func leavesOutLinksToOtherFormats() {
    let saga = publication([
      link("/saga-1.mobi", type: "application/x-mobipocket-ebook"),
      link("/saga-1", type: "text/html"),
    ])

    #expect(Acquisition(publication: saga, feedURL: feedURL) == nil)
  }

  @Test func readsTheFormatOfALinkWithoutATypeFromItsExtension() {
    let saga = publication([link("/Saga%201.CBZ")])

    #expect(Acquisition(publication: saga, feedURL: feedURL)?.format == "cbz")
  }
}
