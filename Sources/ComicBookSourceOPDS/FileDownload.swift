//
// FileDownload.swift
// ComicBookSourceOPDS
//

import ComicBookSource
import Foundation

/// Writes a response's bytes to a new file a chunk at a time, reporting progress after each one.
///
/// The file is created only when there's none at its URL, in the same step, so a file is never
/// replaced. When writing fails or its task is cancelled, the partial file is removed.
struct FileDownload {
  let destination: URL
  let totalBytes: Int64?
  let chunkSize: Int

  /// Writes `bytes` to the destination, calling `progress` before the first chunk and after each one.
  func write(
    _ bytes: URLSession.AsyncBytes,
    progress: @Sendable (ComicBookSource.DownloadProgress) -> Void
  ) async throws {
    let writer = try create()
    defer { try? writer.close() }

    do {
      var bytesWritten: Int64 = 0
      var chunk = Data(capacity: chunkSize)
      progress(ComicBookSource.DownloadProgress(bytesWritten: bytesWritten, totalBytes: totalBytes))

      for try await byte in bytes {
        chunk.append(byte)
        guard chunk.count >= chunkSize else { continue }

        try Task.checkCancellation()
        try writer.write(contentsOf: chunk)
        bytesWritten += Int64(chunk.count)
        chunk.removeAll(keepingCapacity: true)
        progress(ComicBookSource.DownloadProgress(bytesWritten: bytesWritten, totalBytes: totalBytes))
      }

      if !chunk.isEmpty {
        try writer.write(contentsOf: chunk)
        bytesWritten += Int64(chunk.count)
        progress(ComicBookSource.DownloadProgress(bytesWritten: bytesWritten, totalBytes: totalBytes))
      }
    } catch {
      try? FileManager.default.removeItem(at: destination)
      throw error
    }
  }

  /// A new, empty file at the destination, to write to.
  ///
  /// Throws `ComicBookSourceError.destinationExists` when there's a file there already.
  private func create() throws -> FileHandle {
    let descriptor = open(destination.path(percentEncoded: false), O_WRONLY | O_CREAT | O_EXCL, 0o644)
    guard descriptor != -1 else {
      let code = errno
      if code == EEXIST { throw ComicBookSourceError.destinationExists(destination) }
      throw POSIXError(POSIXErrorCode(rawValue: code) ?? .EIO)
    }

    return FileHandle(fileDescriptor: descriptor, closeOnDealloc: true)
  }
}
