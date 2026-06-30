import SwiftUI
import SwiftData

struct EmotionInsightsView: View {
    @Query var memories: [Memory]
    @Query var capsules: [TimeCapsule]

    var body: some View {
        ZStack {
            Color(hex: "0B0C1E").ignoresSafeArea()
            BackgroundStarsView().ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    if memories.isEmpty {
                        emptyStateView
                    } else {
                        moodAuraSection
                        
                        emotionDistributionSection
                        
                        capsuleInsightsSection
                        
                        personalityInsightsSection
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle("Emotional Insights")
        .preferredColorScheme(.dark)
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
                .frame(height: 80)
            
            Image(systemName: "chart.pie.fill")
                .font(.system(size: 64))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.purple, .blue],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .purple.opacity(0.3), radius: 10)
            
            VStack(spacing: 8) {
                Text("Aura is forming...")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                
                Text("Add memories to your capsules to generate your emotional insights dashboard.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            
            Spacer()
        }
    }

    // MARK: - Mood Aura (Generative Mood Color/Gradient)

    private var moodAuraSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Mood Aura")
                .font(.subheadline.bold())
                .foregroundStyle(.white.opacity(0.7))
                .padding(.leading, 4)

            VStack(spacing: 16) {
                // Generative Aura Gradient
                ZStack {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(auraGradient)
                        .frame(height: 160)
                        .blur(radius: 8)
                        .opacity(0.8)

                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1.5)
                        .frame(height: 160)
                    
                    VStack(spacing: 6) {
                        Text("Aura of the Month")
                            .font(.caption.bold())
                            .foregroundStyle(.white.opacity(0.8))
                            .shadow(radius: 2)
                        
                        Text(dominantMoodName.uppercased())
                            .font(.system(size: 28, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                        
                        Text(moodAuraDescription)
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                            .shadow(radius: 2)
                    }
                }
            }
        }
    }

    // MARK: - Distribution Charts

    private var emotionDistributionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Emotion Distribution")
                .font(.subheadline.bold())
                .foregroundStyle(.white.opacity(0.7))
                .padding(.leading, 4)

            VStack(spacing: 16) {
                ForEach(Emotion.allCases) { emotion in
                    let count = countForEmotion(emotion)
                    let percentage = totalMemoriesCount > 0 ? Double(count) / Double(totalMemoriesCount) : 0.0
                    
                    VStack(spacing: 6) {
                        HStack {
                            HStack(spacing: 6) {
                                Text(emotion.emoji)
                                Text(emotion.displayName)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.white)
                            }
                            
                            Spacer()
                            
                            Text("\(count) memories (\(Int(percentage * 100))%)")
                                .font(.caption.bold())
                                .foregroundStyle(.white.opacity(0.6))
                        }

                        // Custom Progress Bar
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.white.opacity(0.06))
                                    .frame(height: 8)
                                
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [emotion.color, emotion.color.opacity(0.6)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: geo.size.width * CGFloat(percentage), height: 8)
                                    .shadow(color: emotion.color.opacity(0.4), radius: 3)
                            }
                        }
                        .frame(height: 8)
                    }
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(hex: "13152C").opacity(0.6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
        }
    }

    // MARK: - Capsule Insights

    private var capsuleInsightsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Capsule Highlights")
                .font(.subheadline.bold())
                .foregroundStyle(.white.opacity(0.7))
                .padding(.leading, 4)

            VStack(spacing: 12) {
                if unsealedCapsuleCount > 0 {
                    HStack(spacing: 12) {
                        Image(systemName: "capsule.fill")
                            .font(.title3)
                            .foregroundStyle(.blue)
                            .frame(width: 40, height: 40)
                            .background(Color.blue.opacity(0.15))
                            .clipShape(Circle())
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Active Capsules")
                                .font(.subheadline.bold())
                                .foregroundStyle(.white)
                            Text("\(unsealedCapsuleCount) capsules are currently open for sealing new memories.")
                                .font(.caption2)
                                .foregroundStyle(.white.opacity(0.5))
                        }
                        Spacer()
                    }
                }
                
                if let mostActive = capsuleWithMostMemories {
                    HStack(spacing: 12) {
                        Image(systemName: "circle.grid.3x3.fill")
                            .font(.title3)
                            .foregroundStyle(.purple)
                            .frame(width: 40, height: 40)
                            .background(Color.purple.opacity(0.15))
                            .clipShape(Circle())
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Most Documented")
                                .font(.subheadline.bold())
                                .foregroundStyle(.white)
                            Text("'\(mostActive.name)' contains \(mostActive.memories.count) memories.")
                                .font(.caption2)
                                .foregroundStyle(.white.opacity(0.5))
                        }
                        Spacer()
                    }
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(hex: "13152C").opacity(0.6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
        }
    }

    // MARK: - Written Insights

    private var personalityInsightsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Personal Reflection")
                .font(.subheadline.bold())
                .foregroundStyle(.white.opacity(0.7))
                .padding(.leading, 4)

            VStack(alignment: .leading, spacing: 10) {
                Label("Your Mental Landscape", systemImage: "sparkles")
                    .font(.caption.bold())
                    .foregroundStyle(.purple)
                
                Text(personalizedAnalysisText)
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.9))
                    .lineSpacing(4)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "1E1B4B").opacity(0.4), Color(hex: "0F172A").opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(
                            colors: [.purple.opacity(0.25), .blue.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
        }
    }

    // MARK: - Computed Properties for Stats

    private var totalMemoriesCount: Int {
        memories.count
    }

    private var unsealedCapsuleCount: Int {
        capsules.filter { !$0.isSealed }.count
    }

    private func countForEmotion(_ emotion: Emotion) -> Int {
        memories.filter { $0.emotionRaw == emotion.rawValue }.count
    }

    private var capsuleWithMostMemories: TimeCapsule? {
        capsules.max(by: { $0.memories.count < $1.memories.count })
    }

    private var dominantMoodName: String {
        guard !memories.isEmpty else { return "Unknown" }
        var counts: [String: Int] = [:]
        for memory in memories {
            counts[memory.emotionRaw, default: 0] += 1
        }
        if let dominantRaw = counts.max(by: { $0.value < $1.value })?.key {
            return Emotion(rawValue: dominantRaw)?.displayName ?? "Reflective"
        }
        return "Reflective"
    }

    private var auraGradient: LinearGradient {
        var emotionCounts: [(Emotion, Int)] = []
        for emotion in Emotion.allCases {
            let count = countForEmotion(emotion)
            if count > 0 {
                emotionCounts.append((emotion, count))
            }
        }
        
        emotionCounts.sort(by: { $0.1 > $1.1 })
        
        var gradientColors: [Color] = []
        if emotionCounts.isEmpty {
            gradientColors = [.purple, .blue]
        } else {
            gradientColors = emotionCounts.prefix(3).map { $0.0.color }
            if gradientColors.count == 1 {
                gradientColors.append(gradientColors[0].opacity(0.5))
            }
        }
        
        return LinearGradient(
            colors: gradientColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var moodAuraDescription: String {
        guard !memories.isEmpty else { return "A balanced mix of emotions." }
        var counts: [String: Int] = [:]
        for memory in memories {
            counts[memory.emotionRaw, default: 0] += 1
        }
        
        guard let dominantRaw = counts.max(by: { $0.value < $1.value })?.key,
              let dominantEmotion = Emotion(rawValue: dominantRaw) else {
            return "Your aura is balanced and peaceful."
        }
        
        switch dominantEmotion {
        case .joy:
            return "Your aura is glowing with warm yellow radiance, indicating a season filled with gratitude and happy milestones."
        case .nostalgia:
            return "Deep indigo hues dominate your landscape, indicating a reflective mind that loves to look back on cherished times."
        case .pride:
            return "Strong azure blues represent a mindset of growth and achievement. You are celebrating hard-earned milestones."
        case .love:
            return "Soft crimson and pink tones suggest deep connections, highlighting memories centered around relationships and affection."
        case .bittersweet:
            return "Muted grey and secondary colors denote a period of transition, embracing the beauty and melancholy of change."
        case .hope:
            return "Vibrant emerald green reflects a forward-looking attitude, full of anticipation, new projects, and positive expectations."
        }
    }

    private var personalizedAnalysisText: String {
        guard !memories.isEmpty else { return "Capture your memories to begin analysis." }
        
        var counts: [String: Int] = [:]
        for memory in memories {
            counts[memory.emotionRaw, default: 0] += 1
        }
        
        guard let dominantRaw = counts.max(by: { $0.value < $1.value })?.key,
              let dominantEmotion = Emotion(rawValue: dominantRaw) else {
            return "You are building a rich archive of life's moments. Keep sealing memories to discover trends in your journey."
        }
        
        let percentageStr = String(format: "%.0f%%", Double(counts[dominantRaw]!) / Double(memories.count) * 100)
        
        var message = "Your dominant emotion is \(dominantEmotion.displayName), accounting for \(percentageStr) of your saved moments. "
        
        switch dominantEmotion {
        case .joy:
            message += "You have a wonderful talent for noticing and preserving happiness. Cultivating these positive records is associated with increased daily resilience."
        case .nostalgia:
            message += "You hold a special place for history and personal records. Looking back at your path is a great way to ground yourself during times of high stress."
        case .pride:
            message += "You are actively tracking milestones and personal progress. Take a moment to appreciate how far you've come; you've earned every bit of success."
        case .love:
            message += "Your memory cards are full of personal connections and meaningful relationships. This focus on connection shows a strong emotional support system."
        case .bittersweet:
            message += "You appreciate the complex nature of life's transitions. Capturing bittersweet times shows a highly developed emotional depth."
        case .hope:
            message += "You are looking forward to new horizons with positive energy. This proactive mindset is great for turning dreams into real memories."
        }
        
        if let mostActive = capsuleWithMostMemories, mostActive.memories.count >= 3 {
            message += "\n\nSpecifically, the capsule '\(mostActive.name)' stands out as a major anchor of your emotional archive."
        }
        
        return message
    }
}
