import SwiftUI
import Photos

struct CollageExportView: View {
    let capsule: TimeCapsule
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedMemories: [Memory] = []
    @State private var template: CollageCardTemplate = .constellation
    @State private var size: CollageCardSize = .squarePost
    @State private var customCaption: String = ""
    
    @State private var showEditSheet = false
    @State private var isSaving = false
    @State private var exportError: String? = nil
    
    @State private var showShareSheet = false
    @State private var renderedImageForShare: UIImage? = nil
    
    var configuration: CollageCardConfiguration {
        CollageCardConfiguration(
            capsule: capsule,
            selectedMemoryIDs: selectedMemories.map { $0.id },
            template: template,
            size: size,
            customCaption: customCaption.isEmpty ? nil : customCaption
        )
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0B0C1E").ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Live Card Preview
                        previewSection
                        
                        // Configuration Options Card
                        configurationSection
                        
                        // Memory Selection & Reordering
                        memoriesSection
                        
                        // Export Buttons
                        actionSection
                    }
                    .padding()
                }
                
                if isSaving {
                    loadingOverlay
                }
            }
            .navigationTitle("Collage Card")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(.white.opacity(0.8))
                }
            }
            .onAppear {
                initializeSelection()
            }
            .sheet(isPresented: $showEditSheet) {
                EditCollageMemoriesView(
                    capsule: capsule,
                    selectedMemories: $selectedMemories
                )
            }
            .sheet(isPresented: $showShareSheet, onDismiss: { renderedImageForShare = nil }) {
                if let renderedImageForShare {
                    ActivityView(activityItems: [renderedImageForShare])
                        .presentationDetents([.medium, .large])
                }
            }
            .alert("Error", isPresented: Binding(
                get: { exportError != nil },
                set: { if !$0 { exportError = nil } }
            )) {
                Button("OK", role: .cancel) { }
            } message: {
                if let exportError {
                    Text(exportError)
                }
            }
        }
    }
    
    // MARK: - Sections
    
    private var previewSection: some View {
        VStack(spacing: 12) {
            // High fidelity preview frame
            ZStack {
                MemoryCollageView(
                    configuration: configuration,
                    memories: selectedMemories,
                    isExporting: false
                )
                .background(Color(hex: "131428"))
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .shadow(color: .black.opacity(0.4), radius: 12, x: 0, y: 8)
                .padding(.horizontal, 4)
            }
            
            Text("Preview shows live ratio and design")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.4))
        }
    }
    
    private var configurationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("CARD OPTIONS")
                .font(.caption.bold())
                .foregroundStyle(.white.opacity(0.5))
                .padding(.leading, 4)
            
            VStack(spacing: 20) {
                // Template Selector
                VStack(alignment: .leading, spacing: 8) {
                    Text("Template Style")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white.opacity(0.8))
                    
                    Picker("Template", selection: $template) {
                        ForEach(CollageCardTemplate.allCases) { style in
                            Text(style.displayName).tag(style)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Divider().background(Color.white.opacity(0.1))
                
                // Size Selector
                VStack(alignment: .leading, spacing: 8) {
                    Text("Card Aspect Ratio")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white.opacity(0.8))
                    
                    Picker("Size", selection: $size) {
                        ForEach(CollageCardSize.allCases) { cardSize in
                            Text(cardSize.displayName).tag(cardSize)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Divider().background(Color.white.opacity(0.1))
                
                // Caption Override Field
                VStack(alignment: .leading, spacing: 8) {
                    Text("Custom Title (Optional)")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white.opacity(0.8))
                    
                    TextField(capsule.name, text: $customCaption)
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .foregroundStyle(.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                }
            }
            .padding()
            .background(Color(hex: "131428").opacity(0.6))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
    
    private var memoriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("FEATURED PHOTOS (\(selectedMemories.count))")
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.5))
                
                Spacer()
                
                Button(action: { showEditSheet = true }) {
                    Label("Edit Layout", systemImage: "slider.horizontal.3")
                        .font(.caption.bold())
                        .foregroundStyle(.purple)
                }
            }
            .padding(.horizontal, 4)
            
            if selectedMemories.isEmpty {
                Text("No memories selected. Tap Edit Layout to add.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.4))
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(hex: "131428").opacity(0.6))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(selectedMemories) { memory in
                            ZStack(alignment: .topTrailing) {
                                if let photoData = memory.photoData, let uiImage = UIImage(data: photoData) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 72, height: 72)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                        .clipped()
                                } else {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(memory.emotionColor.opacity(0.2))
                                        .frame(width: 72, height: 72)
                                        .overlay(
                                            Text(memory.emotion.emoji)
                                                .font(.title2)
                                        )
                                }
                                
                                // Remove button
                                Button(action: { removeMemory(memory) }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.subheadline)
                                        .foregroundStyle(.white, .red)
                                }
                                .offset(x: 4, y: -4)
                            }
                        }
                    }
                    .padding(.top, 4)
                    .padding(.horizontal, 4)
                }
            }
        }
    }
    
    private var actionSection: some View {
        VStack(spacing: 14) {
            // Share via Action Sheet Button
            Button(action: prepareAndShareImage) {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("Share Memory Card")
                }
                .font(.body.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .foregroundStyle(.white)
                .background(
                    LinearGradient(
                        colors: [.purple, .blue],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }
    
    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            
            VStack(spacing: 16) {
                ProgressView()
                    .tint(.purple)
                    .scaleEffect(1.5)
                
                Text("Rendering Memory Card...")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
            }
            .padding(32)
            .background(Color(hex: "131428"))
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }
    
    // MARK: - Actions
    
    private func initializeSelection() {
        // Run selector to extract 6 to 9 balanced memories
        selectedMemories = FeaturedMemorySelector.selectFeaturedMemories(from: capsule, max: 9)
    }
    
    private func removeMemory(_ memory: Memory) {
        withAnimation {
            selectedMemories.removeAll { $0.id == memory.id }
        }
    }
    
    private func prepareAndShareImage() {
        isSaving = true
        
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.1))
            guard let renderedImage = CollageImageRenderer.render(
                configuration: self.configuration,
                memories: self.selectedMemories
            ) else {
                self.exportError = CollageExportError.renderingFailed.localizedDescription
                self.isSaving = false
                return
            }
            
            self.renderedImageForShare = renderedImage
            self.isSaving = false
            self.showShareSheet = true
        }
    }
}

// MARK: - Edit/Swap/Reorder Memory Sheet

struct EditCollageMemoriesView: View {
    let capsule: TimeCapsule
    @Binding var selectedMemories: [Memory]
    @Environment(\.dismiss) var dismiss
    
    var availableMemories: [Memory] {
        let selectedIDs = Set(selectedMemories.map { $0.id })
        return capsule.memories.filter { !selectedIDs.contains($0.id) }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0B0C1E").ignoresSafeArea()
                
                List {
                    // Selected Memories (Drag & Drop Reordering)
                    Section {
                        if selectedMemories.isEmpty {
                            Text("No memories selected")
                                .foregroundStyle(.white.opacity(0.4))
                        } else {
                            ForEach(selectedMemories) { memory in
                                HStack(spacing: 12) {
                                    if let photoData = memory.photoData, let uiImage = UIImage(data: photoData) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 48, height: 48)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                            .clipped()
                                    } else {
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(memory.emotionColor.opacity(0.2))
                                            .frame(width: 48, height: 48)
                                            .overlay(Text(memory.emotion.emoji))
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(memory.notePreview)
                                            .font(.subheadline.bold())
                                            .foregroundStyle(.white)
                                            .lineLimit(1)
                                        Text("\(memory.emotion.displayName) • \(memory.formattedDate)")
                                            .font(.caption)
                                            .foregroundStyle(.white.opacity(0.5))
                                    }
                                }
                                .listRowBackground(Color(hex: "131428").opacity(0.6))
                            }
                            .onMove(perform: moveSelected)
                            .onDelete(perform: deleteSelected)
                        }
                    } header: {
                        Text("Selected Collage Star Grid (Max 9)")
                            .foregroundStyle(.white.opacity(0.6))
                    } footer: {
                        Text("Drag rows to reorder layout sequence. Delete rows to swap with items below.")
                            .foregroundStyle(.white.opacity(0.4))
                    }
                    
                    // Available Memories from Capsule
                    Section {
                        if availableMemories.isEmpty {
                            Text("All capsule memories have been added")
                                .foregroundStyle(.white.opacity(0.4))
                        } else {
                            ForEach(availableMemories) { memory in
                                Button(action: { addMemory(memory) }) {
                                    HStack(spacing: 12) {
                                        if let photoData = memory.photoData, let uiImage = UIImage(data: photoData) {
                                            Image(uiImage: uiImage)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 48, height: 48)
                                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                                .clipped()
                                        } else {
                                            RoundedRectangle(cornerRadius: 8)
                                                .fill(memory.emotionColor.opacity(0.2))
                                                .frame(width: 48, height: 48)
                                                .overlay(Text(memory.emotion.emoji))
                                        }
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(memory.notePreview)
                                                .font(.subheadline.bold())
                                                .foregroundStyle(.white)
                                                .lineLimit(1)
                                            Text("\(memory.emotion.displayName) • \(memory.formattedDate)")
                                                .font(.caption)
                                                .foregroundStyle(.white.opacity(0.5))
                                        }
                                        
                                        Spacer()
                                        
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title3)
                                            .foregroundStyle(.purple)
                                    }
                                }
                                .listRowBackground(Color(hex: "131428").opacity(0.6))
                                .disabled(selectedMemories.count >= 9)
                            }
                        }
                    } header: {
                        Text("Available Memories")
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Reorder & Select")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Text("Done")
                            .font(.body.bold())
                            .foregroundStyle(.white)
                    }
                }
            }
        }
    }
    
    private func moveSelected(from source: IndexSet, to destination: Int) {
        selectedMemories.move(fromOffsets: source, toOffset: destination)
    }
    
    private func deleteSelected(at offsets: IndexSet) {
        selectedMemories.remove(atOffsets: offsets)
    }
    
    private func addMemory(_ memory: Memory) {
        guard selectedMemories.count < 9 else { return }
        withAnimation {
            selectedMemories.append(memory)
        }
    }
}

// MARK: - UIActivityViewController Wrapper

struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]? = nil
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
