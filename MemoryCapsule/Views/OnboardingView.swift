import SwiftUI
import SwiftData

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var currentPage = 0

    var body: some View {
        ZStack {
            Color(hex: "#0B0C1E").ignoresSafeArea()

            TabView(selection: $currentPage) {
                onboardingPage1.tag(0)
                onboardingPage2.tag(1)
                onboardingPage3.tag(2)
                onboardingPage4.tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.spring(response: 0.5, dampingFraction: 0.85), value: currentPage)

            // Custom star dot indicators
            VStack {
                // Skip button (screens 1-3 only)
                HStack {
                    Spacer()
                    if currentPage < 3 {
                        Button("Skip") {
                            completeOnboarding()
                        }
                        .font(.subheadline.bold())
                        .foregroundStyle(.white.opacity(0.5))
                        .padding(.trailing, 20)
                        .padding(.top, 12)
                        .accessibilityLabel("Skip onboarding")
                    }
                }

                Spacer()

                // Star dot indicators
                HStack(spacing: 10) {
                    ForEach(0..<4, id: \.self) { index in
                        Text("★")
                            .font(.system(size: index == currentPage ? 14 : 10))
                            .foregroundStyle(
                                index == currentPage
                                    ? Color(hex: "#FFD700")
                                    : .white.opacity(0.3)
                            )
                            .scaleEffect(index == currentPage ? 1.2 : 1.0)
                            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentPage)
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Page 1: Camera Roll

    private var onboardingPage1: some View {
        ZStack {
            // Animated constellation background
            OnboardingConstellationView()
                .opacity(0.6)

            VStack(spacing: 20) {
                Spacer()

                Text("Your memories deserve more\nthan a camera roll")
                    .font(.system(size: 28, weight: .bold, design: .default))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                Text("MemoryCapsule turns your milestones into constellations of emotion — every photo a star, every feeling a color.")
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.horizontal, 32)

                Spacer()
                Spacer()
            }
            .padding(.horizontal, 24)
        }
    }

    // MARK: - Page 2: Capsules

    private var onboardingPage2: some View {
        VStack(spacing: 20) {
            Spacer()

            Text("Create a capsule for\nevery milestone")
                .font(.system(size: 28, weight: .bold, design: .default))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            // Animated capsule cards
            OnboardingCapsuleCards()
                .frame(height: 260)
                .padding(.vertical, 16)

            Text("Seal it when the moment is complete. Reopen it whenever you want to relive how it felt.")
                .font(.body)
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .padding(.horizontal, 32)

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Page 3: Emotions

    private var onboardingPage3: some View {
        VStack(spacing: 20) {
            Spacer()

            Text("Tag every memory\nwith how it felt")
                .font(.system(size: 28, weight: .bold, design: .default))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            // Emotion chips
            OnboardingEmotionChips()
                .padding(.vertical, 24)

            Text("Joy. Nostalgia. Pride. Love. Bittersweet. Hope.\nYour feelings become the colors of your stars.")
                .font(.body)
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .padding(.horizontal, 32)

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Page 4: Constellation CTA

    private var onboardingPage4: some View {
        ZStack {
            OnboardingConstellationView()
                .opacity(0.5)

            VStack(spacing: 20) {
                Spacer()

                Text("Your personal\nconstellation")
                    .font(.system(size: 28, weight: .bold, design: .default))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                Text("Every memory a star. Every capsule a cluster.\nYour life story, mapped across the sky.")
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.horizontal, 32)

                Spacer()

                Button {
                    completeOnboarding()
                } label: {
                    HStack(spacing: 8) {
                        Text("Start Keeping Memories")
                            .font(.headline)
                        Image(systemName: "arrow.right")
                            .font(.headline)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                }
                .glassEffect(
                    .regular.tint(Color(hex: "#FF6B8A").opacity(0.5)).interactive(),
                    in: RoundedRectangle(cornerRadius: 20)
                )
                .padding(.horizontal, 24)
                .accessibilityLabel("Start Keeping Memories")

                Spacer().frame(height: 60)
            }
            .padding(.horizontal, 24)
        }
    }

    private func completeOnboarding() {
        hasCompletedOnboarding = true
        seedWelcomeData()
        dismiss()
    }

    private func seedWelcomeData() {
        let welcomeCapsule = TimeCapsule(
            name: "Welcome Vault",
            milestoneType: .other,
            accentColorHex: "#A78BFA"
        )
        
        let memory1 = Memory(
            textNote: "Welcome to your first time capsule! This memory is a star in your constellation. Tapping on a star lets you view the memory card.",
            emotion: .joy,
            capsule: welcomeCapsule
        )
        memory1.createdDate = Date().addingTimeInterval(-86400 * 2)
        
        let memory2 = Memory(
            textNote: "You can create custom capsules for graduations, birthdays, or family trips. Once sealed, a capsule becomes a time-locked vault!",
            emotion: .hope,
            capsule: welcomeCapsule
        )
        memory2.createdDate = Date().addingTimeInterval(-86400 * 1)
        
        let memory3 = Memory(
            textNote: "Check out the Insights tab to see your generative Mood Aura. The more memories you log, the richer your analysis becomes!",
            emotion: .nostalgia,
            capsule: welcomeCapsule
        )
        memory3.createdDate = Date()
        
        welcomeCapsule.memories = [memory1, memory2, memory3]
        
        modelContext.insert(welcomeCapsule)
        try? modelContext.save()
    }
}

// MARK: - Onboarding Constellation Animation

private struct OnboardingConstellationView: View {
    @State private var phase: CGFloat = 0

    private let stars: [(x: CGFloat, y: CGFloat, color: Color)] = [
        (0.2, 0.25, Color(hex: "#FFD700")),  // Joy
        (0.5, 0.18, Color(hex: "#4A90D9")),  // Pride
        (0.75, 0.3, Color(hex: "#FF6B8A")),  // Love
        (0.35, 0.42, Color(hex: "#9B72CF")), // Nostalgia
        (0.65, 0.5, Color(hex: "#52B788")),  // Hope
        (0.45, 0.35, Color(hex: "#7B8FA1")), // Bittersweet
    ]

    private let connections: [(Int, Int)] = [
        (0, 1), (1, 2), (0, 3), (3, 5), (5, 4), (1, 5)
    ]

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                // Draw connecting threads
                for conn in connections {
                    let from = starPoint(stars[conn.0], in: size)
                    let to = starPoint(stars[conn.1], in: size)

                    var path = Path()
                    path.move(to: from)
                    path.addLine(to: to)

                    context.stroke(
                        path,
                        with: .color(.white.opacity(0.15)),
                        lineWidth: 1
                    )
                }

                // Draw stars
                for (i, star) in stars.enumerated() {
                    let pos = starPoint(star, in: size)
                    let pulsePhase = sin(phase + CGFloat(i) * 1.2) * 0.3 + 0.7
                    let radius: CGFloat = 5 + pulsePhase * 3

                    // Glow
                    let glowRect = CGRect(
                        x: pos.x - radius * 3,
                        y: pos.y - radius * 3,
                        width: radius * 6,
                        height: radius * 6
                    )
                    context.fill(
                        Circle().path(in: glowRect),
                        with: .color(star.color.opacity(0.15 * Double(pulsePhase)))
                    )

                    // Core
                    let coreRect = CGRect(
                        x: pos.x - radius,
                        y: pos.y - radius,
                        width: radius * 2,
                        height: radius * 2
                    )
                    context.fill(
                        Circle().path(in: coreRect),
                        with: .color(star.color.opacity(0.8))
                    )
                }
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                phase = .pi * 2
            }
        }
    }

    private func starPoint(_ star: (x: CGFloat, y: CGFloat, color: Color), in size: CGSize) -> CGPoint {
        CGPoint(x: star.x * size.width, y: star.y * size.height)
    }
}

// MARK: - Onboarding Capsule Cards

private struct OnboardingCapsuleCards: View {
    @State private var appeared = false

    private let capsules: [(name: String, emoji: String, color: String)] = [
        ("Graduation", "🎓", "#D4A843"),
        ("Wedding", "💍", "#F5E6D3"),
        ("Trip", "✈️", "#7EC8E3"),
        ("Birthday", "🎂", "#FF7EB3"),
    ]

    var body: some View {
        HStack(spacing: 12) {
            ForEach(Array(capsules.enumerated()), id: \.offset) { index, capsule in
                VStack(spacing: 12) {
                    Text(capsule.emoji)
                        .font(.system(size: 36))

                    Text(capsule.name)
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                }
                .frame(width: 80, height: 110)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(hex: capsule.color).opacity(0.15))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(Color(hex: capsule.color).opacity(0.3), lineWidth: 1)
                        )
                )
                .offset(y: appeared ? 0 : 40 + CGFloat(index) * 15)
                .opacity(appeared ? 1 : 0)
                .animation(
                    .spring(response: 0.6, dampingFraction: 0.7)
                        .delay(0.15 * Double(index)),
                    value: appeared
                )
            }
        }
        .onAppear {
            withAnimation {
                appeared = true
            }
        }
    }
}

// MARK: - Onboarding Emotion Chips

private struct OnboardingEmotionChips: View {
    @State private var activeIndex = 0
    @State private var pulseTask: Task<Void, Never>?

    var body: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ],
            spacing: 12
        ) {
            ForEach(Array(Emotion.allCases.enumerated()), id: \.element.id) { index, emotion in
                HStack(spacing: 6) {
                    Circle()
                        .fill(emotion.color)
                        .frame(width: 10, height: 10)
                        .shadow(
                            color: activeIndex == index ? emotion.color.opacity(0.8) : .clear,
                            radius: 6
                        )

                    Text(emotion.displayName)
                        .font(.caption.bold())
                        .foregroundStyle(
                            activeIndex == index ? .white : .white.opacity(0.5)
                        )
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            activeIndex == index
                                ? emotion.color.opacity(0.2)
                                : Color.white.opacity(0.05)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(
                                    activeIndex == index
                                        ? emotion.color.opacity(0.5)
                                        : Color.white.opacity(0.1),
                                    lineWidth: 1
                                )
                        )
                )
                .scaleEffect(activeIndex == index ? 1.08 : 1.0)
                .animation(.spring(response: 0.35, dampingFraction: 0.7), value: activeIndex)
            }
        }
        .padding(.horizontal, 8)
        .onAppear {
            startPulseSequence()
        }
        .onDisappear {
            pulseTask?.cancel()
            pulseTask = nil
        }
    }

    private func startPulseSequence() {
        pulseTask = Task {
            while !Task.isCancelled {
                for i in 0..<Emotion.allCases.count {
                    try? await Task.sleep(for: .seconds(0.8))
                    await MainActor.run {
                        withAnimation {
                            activeIndex = i
                        }
                    }
                }
            }
        }
    }
}
