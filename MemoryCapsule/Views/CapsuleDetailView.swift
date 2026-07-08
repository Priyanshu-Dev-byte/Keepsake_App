import SwiftUI
import SwiftData

struct CapsuleDetailView: View {
    let capsule: TimeCapsule

    @State private var showAddMemory = false
    @State private var showReminders = false
    @State private var showSealConfirm = false
    @State private var showUnsealConfirm = false
    @State private var showSealAnimation = false
    @State private var showCardSheet = false
    @State private var showDeleteCapsuleAlert = false
    @State private var showExporter = false
    @State private var exportDocument: MemoryCapsuleDocument?
    @State private var showShareError = false
    @State private var shareErrorMessage = ""
    @Environment(\.modelContext) var modelContext
    @Environment(\.dismiss) private var dismiss

    private var totalPhotos: Int {
        capsule.memories.flatMap { $0.photosData }.count
    }

    var body: some View {
        ZStack {
            Color(hex: "0B0C1E").ignoresSafeArea()

            VStack(spacing: 0) {
                ConstellationView(capsule: capsule)
                    .frame(maxWidth: .infinity,
                           maxHeight: .infinity)

                bottomBar
            }
        }
        .navigationTitle(capsule.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if !capsule.memories.isEmpty {
                    Button {
                        showCardSheet = true
                    } label: {
                        Label("Create Card", systemImage: "photo.on.rectangle.angled")
                    }
                    .tint(.white)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    shareConstellationImage()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundStyle(.white)
                }
                .accessibilityLabel("Share constellation image")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        shareConstellationImage()
                    } label: {
                        Label("Share Constellation", systemImage: "star.square.on.square")
                    }

                    Button {
                        saveConstellationToPhotos()
                    } label: {
                        Label("Save to Photos", systemImage: "photo.badge.arrow.down")
                    }

                    Divider()

                    Button {
                        exportCapsule()
                    } label: {
                        Label("Export as JSON", systemImage: "doc.badge.arrow.up")
                    }

                    Button(role: .destructive) {
                        showDeleteCapsuleAlert = true
                    } label: {
                        Label("Delete Capsule", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundStyle(.white)
                }
            }
        }
        .alert("Share Error", isPresented: $showShareError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(shareErrorMessage)
        }
        .sheet(isPresented: $showAddMemory) {
            AddMemoryView(capsule: capsule)
        }
        .sheet(isPresented: $showReminders) {
            RemindersView(capsule: capsule)
        }
        .sheet(isPresented: $showCardSheet) {
            CollageExportView(capsule: capsule)
        }
        .overlay {
            if showSealAnimation {
                SealAnimationView(capsule: capsule) {
                    showSealAnimation = false
                }
            }
        }
        .confirmationDialog(
            "Seal this capsule?",
            isPresented: $showSealConfirm,
            titleVisibility: .visible
        ) {
            Button("Seal Capsule", role: .destructive) {
                sealCapsule()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will lock the memories until you choose to unseal it.")
        }
        .confirmationDialog(
            "Unseal this capsule?",
            isPresented: $showUnsealConfirm,
            titleVisibility: .visible
        ) {
            Button("Unseal Capsule", role: .destructive) {
                unsealCapsule()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will allow you to add more memories to the capsule.")
        }
        .confirmationDialog(
            "Delete this capsule?",
            isPresented: $showDeleteCapsuleAlert,
            titleVisibility: .visible
        ) {
            Button("Delete Capsule", role: .destructive) {
                NotificationManager.shared.cancelAnniversaryReminder(for: capsule)
                NotificationManager.shared.cancelReunionReminder(for: capsule)
                NotificationManager.shared.cancelAllReminders(for: capsule)
                modelContext.delete(capsule)
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will permanently delete the capsule and all its memories, photos, and reminders.")
        }
        .fileExporter(
            isPresented: $showExporter,
            document: exportDocument,
            contentType: .json,
            defaultFilename: capsule.name
        ) { result in
            switch result {
            case .success(let url):
                print("Capsule exported to: \(url.path)")
            case .failure(let error):
                print("Export failed: \(error.localizedDescription)")
            }
        }
    }

    var bottomBar: some View {
        HStack(spacing: 12) {
            Button {
                showReminders = true
            } label: {
                Image(systemName: "bell.fill")
                    .font(.body.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
            }
            .glassEffect(
                .regular.tint(.orange.opacity(0.3)).interactive(),
                in: RoundedRectangle(cornerRadius: 16)
            )

            Button {
                showDeleteCapsuleAlert = true
            } label: {
                Image(systemName: "trash.fill")
                    .font(.body.bold())
                    .foregroundStyle(.red)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
            }
            .glassEffect(
                .regular.tint(.red.opacity(0.35)).interactive(),
                in: RoundedRectangle(cornerRadius: 16)
            )

            if capsule.isSealed {
                Button {
                    showUnsealConfirm = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "lock.open.fill")
                            .font(.body.bold())
                        Text("Unseal Capsule")
                            .font(.subheadline.bold())
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }
                .glassEffect(
                    .regular.tint(.blue.opacity(0.3)).interactive(),
                    in: RoundedRectangle(cornerRadius: 16)
                )
            } else {
                Button {
                    showAddMemory = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus")
                            .font(.body.bold())
                        Text("Add Memory")
                            .font(.subheadline.bold())
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }
                .glassEffect(
                    .regular.tint(.blue.opacity(0.3)).interactive(),
                    in: RoundedRectangle(cornerRadius: 16)
                )

                Button {
                    showSealConfirm = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "seal.fill")
                            .font(.body.bold())
                        Text("Seal")
                            .font(.subheadline.bold())
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)
                }
                .glassEffect(
                    .regular.tint(.purple.opacity(0.4))
                        .interactive(),
                    in: RoundedRectangle(cornerRadius: 16)
                )
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 20)
        .padding(.top, 8)
    }

    private func sealCapsule() {
        capsule.isSealed = true
        let sealDate = Date()
        capsule.sealedDate = sealDate
        if let anniversaryDate = Calendar.current.date(byAdding: .year, value: 1, to: sealDate) {
            capsule.anniversaryDate = anniversaryDate
            Task {
                await NotificationManager.shared.requestPermission()
                NotificationManager.shared.scheduleAnniversaryReminder(for: capsule)
            }
        }
        showSealAnimation = true
        HapticManager.success()
    }

    private func unsealCapsule() {
        capsule.isSealed = false
        capsule.sealedDate = nil
        capsule.anniversaryDate = nil
        NotificationManager.shared.cancelAnniversaryReminder(for: capsule)
        UINotificationFeedbackGenerator()
            .notificationOccurred(.success)
    }

    private func exportCapsule() {
        let memoriesPayload = capsule.memories.map { memory in
            MemoryTransferPayload(
                textNote: memory.textNote,
                emotionRaw: memory.emotionRaw,
                createdDate: memory.createdDate,
                photosData: memory.photosData,
                audioData: memory.audioData
            )
        }
        
        let payload = CapsuleTransferPayload(
            name: capsule.name,
            milestoneTypeRaw: capsule.milestoneTypeRaw,
            accentColorHex: capsule.accentColorHex,
            anniversaryMessage: capsule.anniversaryMessage,
            isReunion: capsule.isReunion,
            reunionDate: capsule.reunionDate,
            memories: memoriesPayload
        )
        
        do {
            let data = try JSONEncoder().encode(payload)
            exportDocument = MemoryCapsuleDocument(data: data)
            showExporter = true
        } catch {
            shareErrorMessage = "Failed to encode capsule: \(error.localizedDescription)"
            showShareError = true
        }
    }

    private func shareConstellationImage() {
        guard let image = ConstellationExporter.renderImage(for: capsule) else {
            shareErrorMessage = "Failed to render constellation image."
            showShareError = true
            return
        }
        ConstellationExporter.shareImage(image)
    }

    private func saveConstellationToPhotos() {
        guard let image = ConstellationExporter.renderImage(for: capsule) else {
            shareErrorMessage = "Failed to render constellation image."
            showShareError = true
            return
        }
        Task {
            do {
                try await ConstellationExporter.saveToPhotos(image)
                HapticManager.success()
            } catch {
                shareErrorMessage = "Failed to save to Photos: \(error.localizedDescription)"
                showShareError = true
            }
        }
    }
}
