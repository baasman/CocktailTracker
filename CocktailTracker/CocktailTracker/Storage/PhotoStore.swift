import Foundation
import UIKit

/// Stores photos as files on disk under `Documents/photos/`, with only the filename
/// (not the full path) persisted in SwiftData. This keeps the database small and avoids
/// stale-path issues across app reinstalls (Documents container UUID can change).
enum PhotoStore {
    enum PhotoError: Error {
        case encodingFailed
        case writeFailed(underlying: Error)
    }

    private static var photosDirectory: URL {
        URL.documentsDirectory.appending(path: "photos", directoryHint: .isDirectory)
    }

    /// Ensures the photos directory exists. Idempotent.
    private static func ensureDirectory() throws {
        try FileManager.default.createDirectory(
            at: photosDirectory,
            withIntermediateDirectories: true
        )
    }

    /// Saves a UIImage as JPEG. Returns the filename only (not path).
    /// Caller persists the filename in `Cocktail.photoFilename`.
    @discardableResult
    static func save(_ image: UIImage, quality: CGFloat = 0.85) throws -> String {
        try ensureDirectory()
        guard let data = image.jpegData(compressionQuality: quality) else {
            throw PhotoError.encodingFailed
        }
        let filename = "\(UUID().uuidString).jpg"
        let url = photosDirectory.appending(path: filename)
        do {
            try data.write(to: url, options: .atomic)
            return filename
        } catch {
            throw PhotoError.writeFailed(underlying: error)
        }
    }

    /// Reads a UIImage by filename. Returns nil if the file doesn't exist.
    /// Missing files are not an error — the SwiftData entry may have outlived its photo.
    static func read(filename: String) -> UIImage? {
        let url = photosDirectory.appending(path: filename)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    /// Deletes a photo file by filename. Idempotent — missing file is a no-op.
    static func delete(filename: String) {
        let url = photosDirectory.appending(path: filename)
        try? FileManager.default.removeItem(at: url)
    }

    /// Test-only: clears the entire photos directory.
    /// Used by PhotoStoreTests in cleanup. Do not call from production code.
    static func _resetForTesting() {
        try? FileManager.default.removeItem(at: photosDirectory)
    }
}
