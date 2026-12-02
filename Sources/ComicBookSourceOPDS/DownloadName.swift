//
// DownloadName.swift
// ComicBookSourceOPDS
//

import Foundation

/// The name a downloaded file is saved under.
///
/// It's the last part of the file's URL when that ends in a comic book format's extension, such as
/// "Saga 1.cbz". Otherwise it's the item's title, with its format as its extension when that's known.
/// Slashes and colons become hyphens, and leading dots and surrounding spaces are dropped, so the
/// name can't lead out of the folder or hide the file.
struct DownloadName {
  let url: URL
  let title: String
  let format: String?

  var name: String {
    if DownloadFormat.format(pathExtension: url.pathExtension) != nil {
      return Self.safe(url.lastPathComponent)
    }

    let name = Self.safe(title)
    return format.map { "\(name).\($0)" } ?? name
  }

  /// `name` as a file name in a folder: "download" when nothing's left of it.
  private static func safe(_ name: String) -> String {
    let replaced = name.replacing("/", with: "-").replacing(":", with: "-")
    let trimmed = replaced.trimmingCharacters(in: .whitespacesAndNewlines)
    let shown = String(trimmed.drop { $0 == "." }).trimmingCharacters(in: .whitespacesAndNewlines)

    return shown.isEmpty ? "download" : shown
  }
}
