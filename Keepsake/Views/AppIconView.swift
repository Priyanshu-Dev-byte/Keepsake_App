import SwiftUI

/// Programmatic App Icon view (1024×1024) — renders a constellation
/// of 5 stars in a gentle arc with connecting threads on a deep navy background.
struct AppIconView: View {
    /// Star data: position (relative 0–1), color from emotion palette
    private let stars: [(x: CGFloat, y: CGFloat, color: Color, radius: CGFloat)] = [
        (0.22, 0.42, Color(hex: "#FFD700"), 28),   // Joy — gold
        (0.35, 0.28, Color(hex: "#4A90D9"), 22),   // Pride — blue
        (0.52, 0.35, Color(hex: "#FF6B8A"), 32),   // Love — rose (largest, center)
        (0.68, 0.26, Color(hex: "#9B72CF"), 24),   // Nostalgia — purple
        (0.78, 0.40, Color(hex: "#52B788"), 20),   // Hope — green
    ]

    private let connections: [(Int, Int)] = [
        (0, 1), (1, 2), (2, 3), (3, 4), (0, 2), (2, 4)
    ]

    var body: some View {
        Canvas { context, size in
            // Background
            let bgRect = CGRect(origin: .zero, size: size)

            // Radial gradient: #1A1B2E center → #0B0C1E edges
            let centerColor = Color(hex: "#1A1B2E")
            let edgeColor = Color(hex: "#0B0C1E")

            context.fill(
                Path(bgRect),
                with: .color(edgeColor)
            )

            // Center glow
            let glowRadius = size.width * 0.6
            let glowRect = CGRect(
                x: size.width / 2 - glowRadius,
                y: size.height / 2 - glowRadius,
                width: glowRadius * 2,
                height: glowRadius * 2
            )
            var glowCtx = context
            glowCtx.opacity = 0.4
            glowCtx.addFilter(.blur(radius: glowRadius * 0.5))
            glowCtx.fill(
                Circle().path(in: glowRect),
                with: .color(centerColor)
            )

            // Draw connecting threads
            for conn in connections {
                let from = starPoint(stars[conn.0], in: size)
                let to = starPoint(stars[conn.1], in: size)

                var path = Path()
                path.move(to: from)
                path.addLine(to: to)

                context.stroke(
                    path,
                    with: .color(.white.opacity(0.3)),
                    lineWidth: 2
                )
            }

            // Draw stars
            for star in stars {
                let pos = starPoint(star, in: size)

                // Outer glow
                let outerGlowSize = star.radius * 6
                let outerRect = CGRect(
                    x: pos.x - outerGlowSize,
                    y: pos.y - outerGlowSize,
                    width: outerGlowSize * 2,
                    height: outerGlowSize * 2
                )
                var outerCtx = context
                outerCtx.opacity = 0.3
                outerCtx.addFilter(.blur(radius: star.radius * 2))
                outerCtx.fill(
                    Circle().path(in: outerRect),
                    with: .color(star.color)
                )

                // Inner glow
                let innerGlowSize = star.radius * 2.5
                let innerRect = CGRect(
                    x: pos.x - innerGlowSize,
                    y: pos.y - innerGlowSize,
                    width: innerGlowSize * 2,
                    height: innerGlowSize * 2
                )
                var innerCtx = context
                innerCtx.opacity = 0.5
                innerCtx.addFilter(.blur(radius: star.radius))
                innerCtx.fill(
                    Circle().path(in: innerRect),
                    with: .color(star.color)
                )

                // Core star
                let coreRect = CGRect(
                    x: pos.x - star.radius,
                    y: pos.y - star.radius,
                    width: star.radius * 2,
                    height: star.radius * 2
                )
                context.fill(
                    Circle().path(in: coreRect),
                    with: .color(star.color)
                )

                // White center
                let whiteRadius = star.radius * 0.35
                let whiteRect = CGRect(
                    x: pos.x - whiteRadius,
                    y: pos.y - whiteRadius,
                    width: whiteRadius * 2,
                    height: whiteRadius * 2
                )
                context.fill(
                    Circle().path(in: whiteRect),
                    with: .color(.white.opacity(0.8))
                )
            }

            // Add some background ambient stars
            let ambientStars: [(x: CGFloat, y: CGFloat, size: CGFloat, opacity: Double)] = [
                (0.12, 0.15, 3, 0.3), (0.88, 0.12, 2, 0.2), (0.15, 0.72, 2.5, 0.25),
                (0.82, 0.68, 3, 0.2), (0.45, 0.82, 2, 0.15), (0.92, 0.48, 2, 0.3),
                (0.08, 0.55, 2, 0.2), (0.58, 0.12, 1.5, 0.25), (0.72, 0.82, 2, 0.2),
                (0.30, 0.60, 1.5, 0.15), (0.65, 0.65, 2, 0.2), (0.42, 0.15, 1.5, 0.2),
            ]

            for ambient in ambientStars {
                let pos = CGPoint(x: ambient.x * size.width, y: ambient.y * size.height)
                let rect = CGRect(x: pos.x - ambient.size, y: pos.y - ambient.size,
                                  width: ambient.size * 2, height: ambient.size * 2)
                context.fill(
                    Circle().path(in: rect),
                    with: .color(.white.opacity(ambient.opacity))
                )
            }
        }
        .frame(width: 1024, height: 1024)
    }

    private func starPoint(
        _ star: (x: CGFloat, y: CGFloat, color: Color, radius: CGFloat),
        in size: CGSize
    ) -> CGPoint {
        CGPoint(x: star.x * size.width, y: star.y * size.height)
    }

    /// Renders the icon to a UIImage for export.
    @MainActor
    static func renderToImage() -> UIImage? {
        let view = AppIconView()
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1.0
        return renderer.uiImage
    }
}
