import Foundation
import UIKit

/// Stores local document attachments inside the app's Documents directory with iOS FileProtectionType.complete
/// instead of unprotected UserDefaults.
enum DocumentAttachmentStore {
    private static var attachmentsDirectory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let dir = docs.appendingPathComponent("WalletAttachments", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(
                at: dir,
                withIntermediateDirectories: true,
                attributes: [.protectionKey: FileProtectionType.complete]
            )
        }
        return dir
    }

    /// Copies a security-scoped imported file into the protected WalletAttachments directory.
    static func importFile(from sourceURL: URL, documentID: String) throws -> String {
        let accessed = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if accessed { sourceURL.stopAccessingSecurityScopedResource() }
        }

        let ext = sourceURL.pathExtension.isEmpty ? "dat" : sourceURL.pathExtension
        let filename = "\(documentID)-\(UUID().uuidString.prefix(8)).\(ext)"
        let destination = attachmentsDirectory.appendingPathComponent(filename)

        let data = try Data(contentsOf: sourceURL)
        try data.write(to: destination, options: [.atomic, .completeFileProtection])
        return filename
    }

    /// Saves a scanned document image as a protected JPEG inside WalletAttachments.
    static func saveScannedImage(_ image: UIImage, documentID: String) throws -> String {
        guard let data = image.jpegData(compressionQuality: 0.85) else {
            throw CocoaError(.fileWriteUnknown)
        }
        let filename = "\(documentID)-scan-\(UUID().uuidString.prefix(8)).jpg"
        let destination = attachmentsDirectory.appendingPathComponent(filename)
        try data.write(to: destination, options: [.atomic, .completeFileProtection])
        return filename
    }

    static func fileURL(for relativePath: String?) -> URL? {
        guard let relativePath, !relativePath.isEmpty else { return nil }
        let url = attachmentsDirectory.appendingPathComponent(relativePath)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    static func deleteAttachment(at relativePath: String?) {
        guard let url = fileURL(for: relativePath) else { return }
        try? FileManager.default.removeItem(at: url)
    }
}
