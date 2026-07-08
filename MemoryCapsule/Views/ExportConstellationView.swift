import SwiftUI

/// Renders a capsule's constellation as a standalone image for export/sharing.
/// Designed for ImageRenderer output at 1170×2532 (iPhone 16 Pro resolution).
struct ExportConstellationView: View {
    let capsuleName: String
    let milestoneEmoji: String
    let sealDate: Date?
    let memories: [Memory]
    let showWatermark: Bool
    let watermarkText: String?

    private let canvasWidth: CGFloat = 1170
    private let canvasHeight: CGFloat = 2532

    init(
        capsule: TimeCapsule
    ) {
        self.capsuleName = capsule.name
        self.milestoneEmoji = capsule.milestoneType.systemImage
        self.sealDate = capsule.sealedDate
        self.memories = capsule.memories
        self.showWatermark = false
        self.watermarkText = nil
    }

    init(
        capsules: [TimeCapsule],
        year: Int
    ) {
        self.capsuleName = "My MemoryCapsule"
        self.milestoneEmoji = "sparkles"
        self.sealDate = nil
        self.memories = capsules.flatMap { $0.memories }
        self.showWatermark = true
        self.watermarkText = "My MemoryCapsule — \(year)"
    }

    var body: some View {
        ZStack {
            // Background
            Color(hex: "#0B0C1E")

            // Stars
            constellationCanvas

            // Overlay text
            VStack {
                // Header
                headerOverlay
                    .padding(.top, 120)

                Spacer()

                // Emotion legend
                emotionLegend
                    .padding(.bottom, showWatermark ? 60 : 100)

                // Watermark
                if showWatermark, let text = watermarkText {
                    Text(text)
                        .font(.system(size: 24, weight: .light))
                        .foregroundStyle(.white.opacity(0.3))
                        .padding(.bottom, 60)
                }
            }
        }
        .frame(width: canvasWidth, height: canvasHeight)
    }

    private var headerOverlay: some View {
        VStack(spacing: 12) {
            Image(systemName: milestoneEmoji)
                .font(.system(size: 48))
                .foregroundStyle(.white.opacity(0.8))

            Text(capsuleName)
                .font(.system(size: 44, weight: .bold))
                .foregroundStyle(.white)

            if let sealDate {
                Text("Sealed \(sealDate.formatted(.dateTime.month(.wide).day().year()))")
                    .font(.system(size: 20))
                    .foregroundStyle(.white.opacity(0.5))
            }

            Text("\(memories.count) memories")
                .font(.system(size: 18))
                .foregroundStyle(.white.opacity(0.4))
        }
    }

    private var constellationCanvas: some View {
        Canvas { context, size in
            let padding: CGFloat = 100
            let availW = size.width - padding * 2
            let availH = size.height - padding * 2 - 400 // Leave room for header/footer

            for (i, memory) in memories.enumerated() {
                let hash1 = abs(memory.id.uuidString.hashValue)
                let hash2 = abs(memory.id.uuidString.reversed().description.hashValue)

                let x = padding + CGFloat(hash1 % 10000) / 10000.0 * availW
                let y = padding + 300 + CGFloat(hash2 % 10000) / 10000.0 * availH

                let emotion = memory.emotion
                let radius: CGFloat = 12

                // Glow
                let glowRect = CGRect(x: x - 36, y: y - 36, width: 72, height: 72)
                context.fill(
                    Circle().path(in: glowRect),
                    with: .color(emotion.color.opacity(0.2))
                )

                // Star core
                let coreRect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                context.fill(
                    Circle().path(in: coreRect),
                    with: .color(emotion.color)
                )

                // Connecting threads to nearby stars
                if i > 0 {
                    let prevMemory = memories[i - 1]
                    let prevHash1 = abs(prevMemory.id.uuidString.hashValue)
                    let prevHash2 = abs(prevMemory.id.uuidString.reversed().description.hashValue)
                    let prevX = padding + CGFloat(prevHash1 % 10000) / 10000.0 * availW
                    let prevY = padding + 300 + CGFloat(prevHash2 % 10000) / 10000.0 * availH

                    var path = Path()
                    path.move(to: CGPoint(x: prevX, y: prevY))
                    path.addLine(to: CGPoint(x: x, y: y))
                    context.stroke(path, with: .color(.white.opacity(0.12)), lineWidth: 1)
                }
            }
        }
    }

    private var emotionLegend: some View {
        let presentEmotions = Set(memories.map { $0.emotion })
        let sorted = Emotion.allCases.filter { presentEmotions.contains($0) }

        return HStack(spacing: 20) {
            ForEach(sorted) { emotion in
                HStack(spacing: 6) {
                    Circle()
                        .fill(emotion.color)
                        .frame(width: 10, height: 10)
                    Text(emotion.displayName)
                        .font(.system(size: 16))
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
        }
    }
}

// MARK: - Share Helper

@MainActor
enum ConstellationExporter {

    /// Renders the constellation view as a UIImage.
    static func renderImage(for capsule: TimeCapsule) -> UIImage? {
        let view = ExportConstellationView(capsule: capsule)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1.0 // Already at device resolution
        return renderer.uiImage
    }

    /// Renders global constellation for all capsules.
    static func renderGlobalImage(capsules: [TimeCapsule]) -> UIImage? {
        let year = Calendar.current.component(.year, from: .now)
        let view = ExportConstellationView(capsules: capsules, year: year)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1.0
        return renderer.uiImage
    }

    /// Presents UIActivityViewController for sharing an image.
    static func shareImage(_ image: UIImage) {
        let activityVC = UIActivityViewController(
            activityItems: [image],
            applicationActivities: nil
        )

        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootVC = windowScene.windows.first?.rootViewController else {
            return
        }

        // Handle iPad popover
        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = rootVC.view
            popover.sourceRect = CGRect(
                x: rootVC.view.bounds.midX,
                y: rootVC.view.bounds.midY,
                width: 0,
                height: 0
            )
            popover.permittedArrowDirections = []
        }

        rootVC.present(activityVC, animated: true)
    }

    /// Saves image directly to Photos library.
    static func saveToPhotos(_ image: UIImage) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            PHPhotoLibrarySaveHelper.save(image) { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }
}

import Photos

/// Helper to bridge PHPhotoLibrary completion handler.
private enum PHPhotoLibrarySaveHelper {
    static func save(_ image: UIImage, completion: @escaping @Sendable (Error?) -> Void) {
        PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.creationRequestForAsset(from: image)
        } completionHandler: { _, error in
            DispatchQueue.main.async {
                completion(error)
            }
        }
    }
}
