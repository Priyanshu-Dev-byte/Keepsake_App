import SwiftUI

struct MemoryCollageView: View {
    let configuration: CollageCardConfiguration
    let memories: [Memory]
    
    // Whether this is being rendered inside the export pipeline (no interactive scaling, full quality)
    var isExporting: Bool = false
    
    private var capsule: TimeCapsule {
        configuration.capsule
    }
    
    private var dominantEmotion: Emotion {
        let emotions = memories.map { $0.emotion }
        guard !emotions.isEmpty else { return .joy }
        
        var counts: [Emotion: Int] = [:]
        for e in emotions {
            counts[e, default: 0] += 1
        }
        return counts.sorted { $0.value > $1.value }.first?.key ?? .joy
    }
    
    private var dateRangeText: String {
        if capsule.isSealed, let sealedDate = capsule.sealedDate {
            return "Sealed on " + sealedDate.formatted(date: .abbreviated, time: .omitted)
        }
        
        let dates = memories.map { $0.createdDate }
        guard !dates.isEmpty else {
            return capsule.formattedDate
        }
        
        let minDate = dates.min() ?? Date()
        let maxDate = dates.max() ?? Date()
        
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        
        if Calendar.current.isDate(minDate, inSameDayAs: maxDate) {
            return formatter.string(from: minDate)
        } else {
            return "\(formatter.string(from: minDate)) – \(formatter.string(from: maxDate))"
        }
    }
    
    private var emotionSummaryText: String {
        let emotions = memories.map { $0.emotion }
        guard !emotions.isEmpty else { return "Empty Story" }
        
        var counts: [Emotion: Int] = [:]
        for e in emotions {
            counts[e, default: 0] += 1
        }
        
        let sorted = counts.sorted { $0.value > $1.value }
        if sorted.count == 1 {
            return "Dominant: \(sorted[0].key.displayName)"
        } else if sorted.count >= 2 {
            return "Mostly \(sorted[0].key.displayName) & \(sorted[1].key.displayName)"
        }
        return "Mixed Emotions"
    }
    
    var body: some View {
        ZStack {
            // Main Background Color matching the MemoryCapsule Theme
            Color(hex: "0B0C1E")
                .ignoresSafeArea()
            
            // Subtly blended mesh gradient matching dominant emotion color
            LinearGradient(
                colors: [dominantEmotion.color.opacity(0.18), .clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Layout Area
                GeometryReader { geo in
                    ZStack {
                        if memories.isEmpty {
                            emptyStateView
                        } else {
                            switch configuration.template {
                            case .constellation:
                                renderConstellation(in: geo.size)
                            case .grid:
                                renderGrid(in: geo.size)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .padding(24)
                
                // Caption / Information Block
                captionBlock
            }
            
            // Unsealed Watermark
            if !capsule.isSealed {
                unsealedWatermark
            }
        }
        .frame(
            width: isExporting ? configuration.size.targetWidth : nil,
            height: isExporting ? configuration.size.targetHeight : nil
        )
        .aspectRatio(configuration.size.aspectRatio, contentMode: .fit)
        .clipped()
    }
    
    // MARK: - Subviews
    
    private var captionBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Capsule Title / Custom Caption Override
            Text(configuration.customCaption ?? capsule.name)
                .font(.system(.title2, design: .rounded).bold())
                .foregroundStyle(.white)
                .lineLimit(2)
            
            HStack {
                // Date Range / Sealed Status
                Label(dateRangeText, systemImage: capsule.isSealed ? "lock.fill" : "calendar")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
                
                Spacer()
                
                // Dynamic Emotion Summary
                HStack(spacing: 4) {
                    Circle()
                        .fill(dominantEmotion.color)
                        .frame(width: 8, height: 8)
                    Text(emotionSummaryText)
                        .font(.caption.bold())
                        .foregroundStyle(dominantEmotion.color)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .background(
            Color(hex: "070814")
                .opacity(0.9)
        )
    }
    
    private var unsealedWatermark: some View {
        VStack {
            HStack {
                Spacer()
                Text("UNSEALED DRAFT")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .kerning(3)
                    .foregroundStyle(.red.opacity(0.85))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color.red.opacity(0.12))
                            .overlay(Capsule().stroke(Color.red.opacity(0.3), lineWidth: 1))
                    )
                    .shadow(color: .red.opacity(0.3), radius: 6)
                    .padding(20)
            }
            Spacer()
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 40))
                .foregroundStyle(.white.opacity(0.25))
            Text("No Photos Selected")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.4))
        }
    }
    
    // MARK: - Constellation Template
    
    private func renderConstellation(in size: CGSize) -> some View {
        let nodePositions = ConstellationCollageLayout.nodePositions(in: CGRect(origin: .zero, size: size), count: memories.count)
        
        let counts = Dictionary(grouping: memories, by: { $0.emotion }).mapValues { $0.count }
        let maxCount = counts.values.max() ?? 1
        
        let nodeSizes: [CGFloat] = memories.map { memory in
            let count = counts[memory.emotion] ?? 1
            let ratio = CGFloat(count) / CGFloat(maxCount)
            // Sizing between 64 and 92 dynamically based on emotional intensity
            return 64.0 + ratio * 28.0
        }
        
        return ZStack {
            // Draw Connecting lines on a canvas below nodes
            Canvas { context, canvasSize in
                let connections = ConstellationCollageLayout.connections(for: memories.count)
                for conn in connections {
                    guard conn.fromIndex < nodePositions.count, conn.toIndex < nodePositions.count else { continue }
                    let p1 = nodePositions[conn.fromIndex]
                    let p2 = nodePositions[conn.toIndex]
                    
                    var path = Path()
                    path.move(to: p1)
                    path.addLine(to: p2)
                    
                    context.stroke(
                        path,
                        with: .color(.white.opacity(0.22)),
                        style: StrokeStyle(lineWidth: 1.5, dash: [5, 5])
                    )
                }
            }
            .allowsHitTesting(false)
            
            // Constellation node items
            ConstellationCollageLayout {
                ForEach(Array(memories.enumerated()), id: \.element.id) { index, memory in
                    let size = nodeSizes[index]
                    NodeView(memory: memory)
                        .frame(width: size, height: size)
                }
            }
        }
    }
    
    // MARK: - Grid Template
    
    private func renderGrid(in size: CGSize) -> some View {
        GridCollageLayout(spacing: 12) {
            ForEach(memories) { memory in
                GeometryReader { geo in
                    ZStack {
                        if let photoData = memory.photoData, let uiImage = UIImage(data: photoData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: geo.size.width, height: geo.size.height)
                                .clipped()
                        } else {
                            // Empty memory card placeholder with emotion color
                            ZStack {
                                LinearGradient(
                                    colors: [memory.emotionColor, memory.emotionColor.opacity(0.4)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                Image(systemName: memory.emotion.systemImage)
                                    .font(.system(size: min(geo.size.width, geo.size.height) * 0.35))
                                    .foregroundStyle(.white.opacity(0.8))
                            }
                        }
                    }
                    .contentShape(RoundedRectangle(cornerRadius: 12))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                dominantEmotion.color.opacity(0.45),
                                lineWidth: 2
                            )
                    )
                    .shadow(color: dominantEmotion.glowColor.opacity(0.15), radius: 6)
                }
            }
        }
    }
}

// MARK: - NodeView (Helper View for Constellation Template)

struct NodeView: View {
    let memory: Memory
    
    var body: some View {
        ZStack {
            if let photoData = memory.photoData, let uiImage = UIImage(data: photoData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .clipShape(Circle())
            } else {
                // Gradient placeholder if no photo
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [memory.emotionColor, memory.emotionColor.opacity(0.35)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Image(systemName: memory.emotion.systemImage)
                    .font(.body)
                    .foregroundStyle(.white)
            }
            
            // Emotion ring overlay
            Circle()
                .stroke(memory.emotionColor, lineWidth: 2)
                .shadow(color: memory.emotion.glowColor, radius: 4)
        }
        .contentShape(Circle())
    }
}
