import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct HomeView: View {
    @Query(sort: \TimeCapsule.createdDate, order: .reverse)
    var capsules: [TimeCapsule]
    
    @State private var showCreateCapsule = false
    @State private var showSettingsSheet = false
    @State private var openingCapsule: TimeCapsule? = nil
    @State private var searchText = ""
    @State private var selectedCategory: MilestoneType? = nil
    
    @State private var selectedCapsuleForPrompt: TimeCapsule? = nil
    @State private var showPromptCapsulePicker = false
    @State private var showPromptMemoryView = false

    let dailyPrompts = [
        "What made you smile today?",
        "Describe a small victory you had today.",
        "What is something beautiful you saw recently?",
        "Write down a lesson you learned this week.",
        "What song or sound captures your mood right now?",
        "Who are you most grateful for today and why?",
        "Describe the color of your day.",
        "What are you looking forward to tomorrow?",
        "If today was a chapter in a book, what would the title be?",
        "What made you feel peaceful or calm today?"
    ]

    var promptOfTheDay: String {
        let day = Calendar.current.component(.day, from: Date())
        let index = day % dailyPrompts.count
        return dailyPrompts[index]
    }
    
    @Environment(\.modelContext) var modelContext

    var filteredCapsules: [TimeCapsule] {
        capsules.filter { capsule in
            let matchesSearch = searchText.isEmpty ||
                capsule.name.localizedCaseInsensitiveContains(searchText) ||
                capsule.memories.contains(where: { $0.textNote.localizedCaseInsensitiveContains(searchText) })
            
            let matchesCategory = selectedCategory == nil ||
                capsule.milestoneType == selectedCategory
            
            return matchesSearch && matchesCategory
        }
    }

    var body: some View {
        ZStack {
            Color(hex: "0B0C1E").ignoresSafeArea()

            VStack(spacing: 0) {
                if !capsules.isEmpty {
                    categorySelector
                        .padding(.top, 8)
                }

                if capsules.isEmpty {
                    Spacer()
                    VStack(spacing: 20) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 56))
                            .foregroundStyle(.white.opacity(0.3))

                        VStack(spacing: 8) {
                            Text("No capsules yet")
                                .font(.title2.bold())
                                .foregroundStyle(.white)
                            Text("Seal your first milestone")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.5))
                        }

                        Button {
                            showCreateCapsule = true
                        } label: {
                            Label("Create Capsule", systemImage: "plus")
                                .font(.body.bold())
                                .foregroundStyle(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 14)
                        }
                        .glassEffect(
                            .regular.tint(.purple.opacity(0.4)).interactive(),
                            in: RoundedRectangle(cornerRadius: 16)
                        )
                    }
                    Spacer()
                } else if filteredCapsules.isEmpty {
                    Spacer()
                    VStack(spacing: 20) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 56))
                            .foregroundStyle(.white.opacity(0.3))

                        VStack(spacing: 8) {
                            Text("No capsules found")
                                .font(.title2.bold())
                                .foregroundStyle(.white)
                            Text("Try adjusting your search or category filters")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.5))
                        }

                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                searchText = ""
                                selectedCategory = nil
                            }
                        } label: {
                            Text("Reset Filters")
                                .font(.body.bold())
                                .foregroundStyle(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                        }
                        .glassEffect(
                            .regular.interactive(),
                            in: RoundedRectangle(cornerRadius: 16)
                        )
                    }
                    Spacer()
                } else {
                    ScrollView {
                        DailyPromptCard(prompt: promptOfTheDay) {
                            handlePromptTap()
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 4)

                        LazyVGrid(
                            columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ],
                            spacing: 16
                        ) {
                            ForEach(filteredCapsules) { capsule in
                                if capsule.isSealed {
                                    Button {
                                        openingCapsule = capsule
                                    } label: {
                                        CapsuleCard(capsule: capsule)
                                    }
                                    .buttonStyle(.plain)
                                } else {
                                    NavigationLink(value: capsule) {
                                        CapsuleCard(capsule: capsule)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(16)
                        .padding(.bottom, 100)
                    }
                }
            }
        }
        .navigationTitle("MemoryCapsule")
        .navigationDestination(for: TimeCapsule.self) { capsule in
            CapsuleDetailView(capsule: capsule)
        }
        .searchable(text: $searchText, prompt: "Search capsules...")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 8) {
                    Button {
                        showCreateCapsule = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.body.bold())
                            .frame(width: 36, height: 36)
                    }
                    .glassEffect(
                        .regular.interactive(),
                        in: .circle
                    )
                    
                    Button {
                        showSettingsSheet = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.body)
                            .frame(width: 36, height: 36)
                    }
                    .glassEffect(
                        .regular.interactive(),
                        in: .circle
                    )
                }
            }
        }
        .sheet(isPresented: $showCreateCapsule) {
            CreateCapsuleView()
        }
        .sheet(isPresented: $showSettingsSheet) {
            SettingsView()
        }
        .fullScreenCover(item: $openingCapsule) { capsule in
            OpenCapsuleView(capsule: capsule)
        }
        .sheet(isPresented: $showPromptCapsulePicker) {
            CapsulePickerSheet(capsules: capsules.filter { !$0.isSealed }) { capsule in
                selectedCapsuleForPrompt = capsule
            }
        }
        .sheet(isPresented: $showPromptMemoryView) {
            if let capsule = selectedCapsuleForPrompt {
                AddMemoryView(capsule: capsule, initialNote: "Reflection: \(promptOfTheDay)\n\n")
            }
        }
        .onChange(of: showPromptCapsulePicker) { _, newValue in
            if !newValue && selectedCapsuleForPrompt != nil {
                Task { @MainActor in
                    try? await Task.sleep(for: .seconds(0.3))
                    showPromptMemoryView = true
                }
            }
        }
        .onChange(of: showPromptMemoryView) { _, newValue in
            if !newValue {
                selectedCapsuleForPrompt = nil
            }
        }
        .preferredColorScheme(.dark)
    }

    private var categorySelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        selectedCategory = nil
                    }
                } label: {
                    Text("All")
                        .font(.subheadline.bold())
                        .foregroundStyle(selectedCategory == nil ? .white : .white.opacity(0.6))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                }
                .glassEffect(
                    selectedCategory == nil ?
                        .regular.tint(.purple.opacity(0.4)).interactive() :
                        .regular.interactive(),
                    in: .capsule
                )
                
                ForEach(MilestoneType.allCases) { category in
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            selectedCategory = category
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: category.systemImage)
                            Text(category.displayName)
                        }
                        .font(.subheadline.bold())
                        .foregroundStyle(selectedCategory == category ? .white : .white.opacity(0.6))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                    }
                    .glassEffect(
                        selectedCategory == category ?
                            .regular.tint(category.primaryColor.opacity(0.4)).interactive() :
                            .regular.interactive(),
                        in: .capsule
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }

    private func importCapsule(from url: URL) {
        guard url.startAccessingSecurityScopedResource() else {
            print("Failed to start accessing security scoped resource")
            return
        }
        defer {
            url.stopAccessingSecurityScopedResource()
        }
        
        do {
            let data = try Data(contentsOf: url)
            let payload = try JSONDecoder().decode(CapsuleTransferPayload.self, from: data)
            
            let milestone = MilestoneType(rawValue: payload.milestoneTypeRaw) ?? .other
            let capsule = TimeCapsule(
                name: payload.name,
                milestoneType: milestone,
                accentColorHex: payload.accentColorHex
            )
            capsule.anniversaryMessage = payload.anniversaryMessage
            capsule.isReunion = payload.isReunion
            capsule.reunionDate = payload.reunionDate
            
            for memPayload in payload.memories {
                let emotion = Emotion(rawValue: memPayload.emotionRaw) ?? .joy
                let memory = Memory(
                    textNote: memPayload.textNote,
                    emotion: emotion,
                    photosData: memPayload.photosData,
                    audioData: memPayload.audioData,
                    capsule: capsule
                )
                memory.createdDate = memPayload.createdDate
                capsule.memories.append(memory)
            }
            
            modelContext.insert(capsule)
            try modelContext.save()
            
            HapticManager.success()
        } catch {
            print("Import failed: \(error.localizedDescription)")
        }
    }

    private func handlePromptTap() {
        let unsealed = capsules.filter { !$0.isSealed }
        if unsealed.isEmpty {
            let newCapsule = TimeCapsule(
                name: "Daily Reflections",
                milestoneType: .other,
                accentColorHex: "#A78BFA"
            )
            modelContext.insert(newCapsule)
            selectedCapsuleForPrompt = newCapsule
            showPromptMemoryView = true
        } else if unsealed.count == 1 {
            selectedCapsuleForPrompt = unsealed.first
            showPromptMemoryView = true
        } else {
            showPromptCapsulePicker = true
        }
    }
}

struct DailyPromptCard: View {
    let prompt: String
    let onAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Daily Reflection", systemImage: "sparkles")
                    .font(.caption.bold())
                    .foregroundStyle(.purple.opacity(0.8))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .fill(.purple.opacity(0.15))
                    )
                Spacer()
            }
            
            Text(prompt)
                .font(.title3.bold())
                .foregroundStyle(.white)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            
            HStack {
                Text("Capture today's reflection")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
                Spacer()
                Button(action: onAction) {
                    HStack(spacing: 4) {
                        Text("Reflect")
                        Image(systemName: "arrow.right")
                    }
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(LinearGradient(
                                colors: [.purple, .blue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                    )
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "13152C").opacity(0.6))
                .shadow(color: .purple.opacity(0.1), radius: 10, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    LinearGradient(
                        colors: [.purple.opacity(0.3), .blue.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }
}

struct CapsulePickerSheet: View {
    let capsules: [TimeCapsule]
    let onSelect: (TimeCapsule) -> Void
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0B0C1E").ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 12) {
                        Text("Select a Capsule for your daily reflection")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.6))
                            .padding(.bottom, 8)
                        
                        ForEach(capsules) { capsule in
                            Button {
                                onSelect(capsule)
                                dismiss()
                            } label: {
                                HStack {
                                    Circle()
                                        .fill(capsule.accentColor)
                                        .frame(width: 12, height: 12)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(capsule.name)
                                            .font(.body.bold())
                                            .foregroundStyle(.white)
                                        Text(capsule.milestoneType.displayName)
                                            .font(.caption)
                                            .foregroundStyle(.white.opacity(0.5))
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.3))
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(Color.white.opacity(0.05))
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Select Capsule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
        }
    }
}
