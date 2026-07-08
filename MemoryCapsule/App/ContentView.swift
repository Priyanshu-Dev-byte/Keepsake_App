import SwiftUI

struct ContentView: View {
    @AppStorage("isBiometricLockEnabled") private var isBiometricLockEnabled = false
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var isUnlocked = false
    @State private var showOnboarding = false
    @Environment(\.scenePhase) private var scenePhase
    @Binding var navigateToCapsuleID: UUID?

    var body: some View {
        ZStack {
            TabView {
                Tab("Capsules", systemImage: "capsule.fill") {
                    NavigationStack {
                        HomeView()
                    }
                }
                Tab("Constellation", systemImage: "sparkles") {
                    NavigationStack {
                        ConstellationGalleryView()
                    }
                }
                Tab("Insights", systemImage: "chart.bar.fill") {
                    NavigationStack {
                        EmotionInsightsView()
                    }
                }
            }

            if isBiometricLockEnabled && !isUnlocked {
                lockScreenOverlay
            }

        }
        .preferredColorScheme(.dark)
        .onAppear {
            triggerLockCheck()
            if !hasCompletedOnboarding {
                showOnboarding = true
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background {
                isUnlocked = false
            } else if newPhase == .active {
                triggerLockCheck()
            }
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView()
        }
    }

    // MARK: - Lock Screen

    private var lockScreenOverlay: some View {
        ZStack {
            Color(hex: "#0B0C1E").ignoresSafeArea()
            BackgroundStarsView().ignoresSafeArea()

            VStack(spacing: 24) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(hex: "#A78BFA").opacity(0.3), .clear],
                                center: .center,
                                startRadius: 10,
                                endRadius: 90
                            )
                        )
                        .frame(width: 180, height: 180)

                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "#A78BFA"), Color(hex: "#7C3AED")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }

                VStack(spacing: 8) {
                    Text("MemoryCapsule Locked")
                        .font(.title2.bold())
                        .foregroundStyle(.white)

                    Text("Your memories are locked behind biometric security.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.5))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }

                Button {
                    triggerLockCheck()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "faceid")
                        Text("Unlock MemoryCapsule")
                    }
                    .font(.body.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 14)
                }
                .glassEffect(
                    .regular.tint(.purple.opacity(0.4)).interactive(),
                    in: RoundedRectangle(cornerRadius: 16)
                )
                .accessibilityLabel("Unlock MemoryCapsule with Face ID or passcode")
            }
        }
        .transition(.opacity)
        .zIndex(100)
    }

    private func triggerLockCheck() {
        guard isBiometricLockEnabled else {
            isUnlocked = true
            return
        }

        Task {
            let success = await PrivacyLockManager.shared.authenticate(reason: "Access your memory vaults")
            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                isUnlocked = success
            }
        }
    }
}
