import SwiftUI
import Photos

enum CollageExportError: LocalizedError {
    case permissionDenied
    case renderingFailed
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "Photos Library permission was denied. Please enable permission in Settings to save your memory card."
        case .renderingFailed:
            return "Could not generate the collage image. Please try again."
        case .unknown:
            return "An unexpected error occurred."
        }
    }
}

@MainActor
struct CollageImageRenderer {
    /// Renders the MemoryCollageView into a high-fidelity UIImage at the specified target resolution
    static func render(configuration: CollageCardConfiguration, memories: [Memory]) -> UIImage? {
        // Create the rendering view with isExporting = true to force the target resolution frame
        let renderView = MemoryCollageView(
            configuration: configuration,
            memories: memories,
            isExporting: true
        )
        
        let renderer = ImageRenderer(content: renderView)
        // Ensure scale is exactly 1.0 to get exact target pixel boundaries (e.g. 1080px wide)
        renderer.scale = 1.0
        renderer.isOpaque = true
        renderer.proposedSize = ProposedViewSize(
            width: configuration.size.targetWidth,
            height: configuration.size.targetHeight
        )
        
        return renderer.uiImage
    }
    
    /// Requests write-only Photos Library access if needed, and saves the image to the Camera Roll.
    /// Runs on a background execution context to keep the UI fully responsive.
    static func saveToPhotos(image: UIImage) async throws -> Bool {
        let status = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        
        switch status {
        case .notDetermined:
            let result = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
            guard result == .authorized || result == .limited else {
                throw CollageExportError.permissionDenied
            }
        case .denied, .restricted:
            throw CollageExportError.permissionDenied
        case .authorized, .limited:
            break
        @unknown default:
            throw CollageExportError.unknown
        }
        
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.creationRequestForAsset(from: image)
        }
        return true
    }
}
