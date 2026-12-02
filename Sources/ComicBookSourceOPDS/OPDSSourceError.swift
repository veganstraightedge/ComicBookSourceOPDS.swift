//
// OPDSSourceError.swift
// ComicBookSourceOPDS
//

import Foundation

/// Why a request to an OPDS catalog failed, when it isn't a `ComicBookSourceError`.
public enum OPDSSourceError: Error, Equatable, Sendable {
  /// The catalog answered the request for this URL with an HTTP status other than a success, such as
  /// 500.
  case httpStatus(Int, url: URL)
}

extension OPDSSourceError: LocalizedError {
  /// What went wrong, in a sentence.
  public var errorDescription: String? {
    switch self {
    case .httpStatus(let status, let url):
      "The catalog answered \(url.absoluteString) with HTTP status \(status)."
    }
  }
}
