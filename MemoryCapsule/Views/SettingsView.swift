import SwiftUI
import SwiftData
import StoreKit

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.requestReview) private var requestReview
    @State private var showAbout = false
    @AppStorage("isBiometricLockEnabled") private var isBiometricLockEnabled = false
    @AppStorage("anniversaryRemindersEnabled") private var anniversaryRemindersEnabled = true
    @AppStorage("accentColorHex") private var accentColorHex = "#FF6B8A"

    @Query var capsules: [TimeCapsule]

    private let accentColors: [(name: String, hex: String)] = [
        ("Rose",   "#FF6B8A"),
        ("Gold",   "#FFD700"),
        ("Purple", "#9B72CF"),
        ("Blue",   "#4A90D9"),
        ("Green",  "#52B788"),
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0B0C1E").ignoresSafeArea()

                List {
                    // Header section
                    Section {
                        HStack(spacing: 16) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: "#A78BFA"), Color(hex: "#7C3AED")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 60, height: 60)
                                    .shadow(color: Color(hex: "#A78BFA").opacity(0.3), radius: 8, y: 4)

                                Image(systemName: "sparkles")
                                    .font(.title3)
                                    .foregroundStyle(.white)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text("MemoryCapsule")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                Text("Memory Constellation")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.5))
                            }
                            Spacer()
                        }
                        .padding(.vertical, 4)
                    }
                    .listRowBackground(Color.white.opacity(0.05))


                    // MARK: - Notifications
                    Section {
                        Toggle(isOn: Binding(
                            get: { anniversaryRemindersEnabled },
                            set: { newValue in
                                anniversaryRemindersEnabled = newValue
                                if !newValue {
                                    NotificationManager.shared.removeAllPendingNotifications()
                                }
                            }
                        )) {
                            Label("Anniversary Reminders", systemImage: "bell.badge.fill")
                                .foregroundStyle(.white)
                        }
                        .tint(Color(hex: "#A78BFA"))
                    } header: {
                        Text("notifications")
                            .font(.caption.smallCaps())
                    }
                    .listRowBackground(Color.white.opacity(0.05))

                    // MARK: - Appearance
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Accent Color")
                                .font(.subheadline)
                                .foregroundStyle(.white)

                            HStack(spacing: 14) {
                                ForEach(accentColors, id: \.hex) { item in
                                    let isSelected = accentColorHex == item.hex
                                    Button {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            accentColorHex = item.hex
                                        }
                                        HapticManager.selection()
                                    } label: {
                                        VStack(spacing: 4) {
                                            Circle()
                                                .fill(Color(hex: item.hex))
                                                .frame(width: 30, height: 30)
                                                .overlay {
                                                    Circle()
                                                        .strokeBorder(.white, lineWidth: isSelected ? 2.5 : 0)
                                                }
                                                .scaleEffect(isSelected ? 1.15 : 1.0)
                                                .shadow(
                                                    color: isSelected ? Color(hex: item.hex).opacity(0.5) : .clear,
                                                    radius: 6
                                                )

                                            Text(item.name)
                                                .font(.caption2)
                                                .foregroundStyle(isSelected ? .white : .white.opacity(0.4))
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    } header: {
                        Text("appearance")
                            .font(.caption.smallCaps())
                    }
                    .listRowBackground(Color.white.opacity(0.05))

                    // MARK: - Privacy
                    Section {
                        Toggle(isOn: Binding(
                            get: { isBiometricLockEnabled },
                            set: { newValue in
                                if newValue {
                                    Task {
                                        let success = await PrivacyLockManager.shared.authenticate(reason: "Secure your time capsules")
                                        if success {
                                            isBiometricLockEnabled = true
                                        }
                                    }
                                } else {
                                    isBiometricLockEnabled = false
                                }
                            }
                        )) {
                            Label("Require Face ID / Passcode", systemImage: "lock.shield.fill")
                                .foregroundStyle(.white)
                        }
                        .tint(Color(hex: "#A78BFA"))
                    } header: {
                        Text("privacy")
                            .font(.caption.smallCaps())
                    }
                    .listRowBackground(Color.white.opacity(0.05))



                    // MARK: - About
                    Section {
                        HStack {
                            Label("Version", systemImage: "info.circle.fill")
                                .foregroundStyle(.white)
                            Spacer()
                            Text("\(appVersion) (\(buildNumber))")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.5))
                        }

                        Button {
                            requestAppReview()
                        } label: {
                            HStack {
                                Label("Rate MemoryCapsule", systemImage: "star.fill")
                                    .foregroundStyle(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white.opacity(0.3))
                            }
                        }

                        Link(destination: URL(string: "https://memorycapsule.example.com/privacy")!) {
                            HStack {
                                Label("Privacy Policy", systemImage: "hand.raised.fill")
                                    .foregroundStyle(.white)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.3))
                            }
                        }

                        Button {
                            showAbout = true
                        } label: {
                            HStack {
                                Label("About MemoryCapsule", systemImage: "sparkles")
                                    .foregroundStyle(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white.opacity(0.3))
                            }
                        }
                    } header: {
                        Text("about")
                            .font(.caption.smallCaps())
                    }
                    .listRowBackground(Color.white.opacity(0.05))
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(.white.opacity(0.8))
                }
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
            }

            .preferredColorScheme(.dark)
        }
    }

    // MARK: - Helpers

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    private var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    private func requestAppReview() {
        requestReview()
    }


}
