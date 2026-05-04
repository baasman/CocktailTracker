import Foundation
import SwiftData
import UIKit

/// Centralized save logic. Every code site that persists a Cocktail (with or without photo)
/// goes through here so error handling and photo+DB atomicity are uniform.
///
/// Atomicity rule: if a Cocktail save involves a NEW photo, the photo is written to disk
/// FIRST. If the SwiftData save then fails, the photo is rolled back (deleted) so we don't
/// orphan files on disk.
@MainActor
struct SaveAction {
    let context: ModelContext
    let toast: ToastCenter

    /// Persists a cocktail. If `newPhoto` is provided, saves it to PhotoStore first
    /// and sets `cocktail.photoFilename` before committing. On failure, rolls back the photo.
    func save(_ cocktail: Cocktail, newPhoto: UIImage? = nil) {
        var savedFilename: String?

        do {
            if let image = newPhoto {
                let filename = try PhotoStore.save(image)
                savedFilename = filename
                cocktail.photoFilename = filename
            }
            if context.insertedModelsArray.contains(where: { $0 === cocktail }) == false,
               cocktail.modelContext == nil {
                context.insert(cocktail)
            }
            try context.save()
        } catch {
            if let filename = savedFilename {
                PhotoStore.delete(filename: filename)
                cocktail.photoFilename = nil
            }
            toast.show("Couldn't save. Tap to retry.")
        }
    }

    /// Deletes a cocktail and any associated photo file. Cascade delete handles
    /// children/ingredients/ratings via @Relationship.
    func delete(_ cocktail: Cocktail) {
        let filename = cocktail.photoFilename
        do {
            context.delete(cocktail)
            try context.save()
            if let filename {
                PhotoStore.delete(filename: filename)
            }
        } catch {
            toast.show("Couldn't delete. Tap to retry.")
        }
    }
}
