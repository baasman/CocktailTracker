import Testing
import UIKit
@testable import CocktailTracker

struct PhotoStoreTests {

    /// Cleans the photos directory before/after each test to keep them isolated.
    init() {
        PhotoStore._resetForTesting()
    }

    private func makeImage(color: UIColor = .red, size: CGSize = CGSize(width: 32, height: 32)) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { ctx in
            color.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
        }
    }

    @Test func save_happyPath_returnsNonEmptyFilename() throws {
        let filename = try PhotoStore.save(makeImage())
        #expect(filename.isEmpty == false)
        #expect(filename.hasSuffix(".jpg"))
    }

    @Test func read_existingFile_returnsImage() throws {
        let filename = try PhotoStore.save(makeImage())
        let loaded = PhotoStore.read(filename: filename)
        #expect(loaded != nil)
    }

    @Test func read_missingFile_returnsNil() {
        let loaded = PhotoStore.read(filename: "does-not-exist.jpg")
        #expect(loaded == nil)
    }

    @Test func delete_missingFile_isIdempotent() {
        // Should not throw; idempotent on missing files.
        PhotoStore.delete(filename: "does-not-exist.jpg")
        // Reaching here = pass
    }

    @Test func delete_existingFile_removesIt() throws {
        let filename = try PhotoStore.save(makeImage())
        #expect(PhotoStore.read(filename: filename) != nil)
        PhotoStore.delete(filename: filename)
        #expect(PhotoStore.read(filename: filename) == nil)
    }
}
