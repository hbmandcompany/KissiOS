import Foundation
import Photos
import UIKit

enum PhotoLibrarySaveError: LocalizedError {
    case denied
    case downloadFailed
    case imageDecodeFailed
    case nothingSaved

    var errorDescription: String? {
        switch self {
        case .denied: return "Allow Kiss.photography to add photos in Settings to save packs."
        case .downloadFailed: return "Could not download one or more images."
        case .imageDecodeFailed: return "Could not read image data."
        case .nothingSaved: return "No images were saved. Check your connection and try again."
        }
    }
}

/// Saves remote images into the user’s photo library. Requires `NSPhotoLibraryAddUsageDescription`.
enum PhotoLibrarySaver {

    static func requestAddAccess() async throws {
        let status = await withCheckedContinuation { (continuation: CheckedContinuation<PHAuthorizationStatus, Never>) in
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { continuation.resume(returning: $0) }
        }
        switch status {
        case .authorized, .limited:
            return
        default:
            throw PhotoLibrarySaveError.denied
        }
    }

    static func saveUIImage(_ image: UIImage) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            } completionHandler: { success, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if success {
                    continuation.resume()
                } else {
                    continuation.resume(throwing: PhotoLibrarySaveError.nothingSaved)
                }
            }
        }
    }

    static func saveRemoteImage(from url: URL) async throws {
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw PhotoLibrarySaveError.downloadFailed
        }
        guard let image = UIImage(data: data) else {
            throw PhotoLibrarySaveError.imageDecodeFailed
        }
        try await saveUIImage(image)
    }

    /// Downloads each URL and saves as a separate asset. Skips individual failures; throws if none succeed.
    static func savePack(from urls: [URL]) async throws -> Int {
        try await requestAddAccess()
        var saved = 0
        for url in urls {
            do {
                try await saveRemoteImage(from: url)
                saved += 1
            } catch {
                continue
            }
        }
        guard saved > 0 else { throw PhotoLibrarySaveError.nothingSaved }
        return saved
    }
}
