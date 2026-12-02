//
// DownloadFormat.swift
// ComicBookSourceOPDS
//

import Foundation

/// The comic book format an acquisition link gives, from its media type or its file's extension.
enum DownloadFormat {
  /// The formats a catalog's files are downloaded in, as lowercase extensions, best first.
  static let preferred = ["cbz", "cbr", "cb7", "cbt", "pdf", "epub"]

  /// The format each media type is, by its lowercase type and subtype.
  ///
  /// A plain ZIP, RAR, 7z or TAR archive in a comic book catalog is taken to be a comic book one.
  private static let mediaTypes = [
    "application/epub+zip": "epub",
    "application/pdf": "pdf",
    "application/vnd.comicbook+zip": "cbz",
    "application/vnd.comicbook-rar": "cbr",
    "application/vnd.rar": "cbr",
    "application/x-7z-compressed": "cb7",
    "application/x-cb7": "cb7",
    "application/x-cbr": "cbr",
    "application/x-cbt": "cbt",
    "application/x-cbz": "cbz",
    "application/x-rar-compressed": "cbr",
    "application/x-tar": "cbt",
    "application/zip": "cbz",
  ]

  /// The format a file of `mediaType` is, ignoring case and parameters, or `nil` when it isn't a
  /// comic book format.
  static func format(mediaType: String?) -> String? {
    guard let mediaType else { return nil }

    let essence = mediaType.split(separator: ";", maxSplits: 1).first ?? ""
    return mediaTypes[essence.trimmingCharacters(in: .whitespaces).lowercased()]
  }

  /// The format a file with `pathExtension` is, ignoring case, or `nil` when it isn't a comic book
  /// format.
  static func format(pathExtension: String) -> String? {
    let format = pathExtension.lowercased()
    return preferred.contains(format) ? format : nil
  }
}
