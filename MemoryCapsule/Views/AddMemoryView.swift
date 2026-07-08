import SwiftUI
import SwiftData
import PhotosUI
import AVFoundation

@MainActor
struct AddMemoryView: View {
    let capsule: TimeCapsule
    @Environment(\.modelContext) var modelContext
    @Environment(\.dismiss) var dismiss

    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var loadedImages: [UIImage] = []
    @State private var selectedEmotion: Emotion = .joy
    @State private var textNote: String = ""

    init(capsule: TimeCapsule, initialNote: String = "") {
        self.capsule = capsule
        self._textNote = State(initialValue: initialNote)
    }
    
    // Audio Recording State
    @State private var audioRecorder: AVAudioRecorder?
    @State private var audioPlayer: AVAudioPlayer?
    @State private var isRecording = false
    @State private var recordedAudioURL: URL?
    @State private var isPlayingAudio = false
    @State private var audioLevel: CGFloat = 0.0
    @State private var recordingDuration: TimeInterval = 0
    @State private var recordingTask: Task<Void, Never>?
    @State private var isSaving = false

    var canSave: Bool {
        !loadedImages.isEmpty || !textNote
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0B0C1E").ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {

                        photoSection
                        
                        emotionSection

                        voiceSection

                        noteSection

                        Button {
                            Task { await saveMemory() }
                        } label: {
                            HStack(spacing: 8) {
                                if isSaving {
                                    ProgressView()
                                        .tint(.white)
                                        .scaleEffect(0.8)
                                } else {
                                    Image(
                                        systemName: "checkmark"
                                    )
                                    .font(.body.bold())
                                }
                                Text("Save Memory")
                                    .font(.body.bold())
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                        }
                        .glassEffect(
                            canSave
                                ? .regular.tint(
                                    selectedEmotion.color
                                        .opacity(0.5)
                                ).interactive()
                                : .regular,
                            in: RoundedRectangle(
                                cornerRadius: 16
                            )
                        )
                        .disabled(!canSave || isSaving)
                        .padding(.bottom, 32)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("New Memory")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
        }
        .preferredColorScheme(.dark)
        .photosPicker(
            isPresented: .constant(false),
            selection: $selectedPhotos,
            maxSelectionCount: 5,
            matching: .images
        )
        .onChange(of: selectedPhotos) { _, items in
            Task { await loadPhotos(items) }
        }
    }

    var photoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Photos", systemImage: "photo.stack.fill")
                .font(.subheadline.bold())
                .foregroundStyle(.white.opacity(0.8))

            if loadedImages.isEmpty {
                PhotosPicker(
                    selection: $selectedPhotos,
                    maxSelectionCount: 5,
                    matching: .images
                ) {
                    emptyPhotoPromptView()
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(Array(loadedImages.enumerated()), id: \.offset) { index, image in
                            imageThumbnail(image: image, index: index)
                        }

                        if loadedImages.count < 5 {
                            PhotosPicker(
                                selection: $selectedPhotos,
                                maxSelectionCount: 5,
                                matching: .images
                            ) {
                                addMorePhotosButton()
                            }
                        }
                    }
                }
            }
        }
    }

    nonisolated private func emptyPhotoPromptView() -> some View {
        VStack(spacing: 10) {
            Image(systemName: "photo.badge.plus")
                .font(.system(size: 32))
                .foregroundStyle(.white.opacity(0.3))
            Text("Add up to 5 photos")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 120)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        .white.opacity(0.15),
                        style: StrokeStyle(lineWidth: 1.5, dash: [6, 4])
                    )
                )
        )
    }

    nonisolated private func addMorePhotosButton() -> some View {
        VStack(spacing: 4) {
            Image(systemName: "plus")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.4))
            Text("Add more")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.3))
        }
        .frame(width: 90, height: 90)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                    .stroke(.white.opacity(0.12), lineWidth: 1)
                )
        )
    }

    private func imageThumbnail(image: UIImage, index: Int) -> some View {
        ZStack(alignment: .topTrailing) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 90, height: 90)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            Button {
                removeImage(at: index)
            } label: {
                ZStack {
                    Circle()
                        .fill(.black.opacity(0.7))
                        .frame(width: 22, height: 22)
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            .offset(x: 4, y: -4)
        }
    }

    private func removeImage(at index: Int) {
        loadedImages.remove(at: index)
        if index < selectedPhotos.count {
            selectedPhotos.remove(at: index)
        }
    }

    var emotionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(
                "How did this feel?",
                systemImage: "heart.fill"
            )
            .font(.subheadline.bold())
            .foregroundStyle(.white.opacity(0.8))

            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ],
                spacing: 10
            ) {
                ForEach(Emotion.allCases, id: \.self) {
                    emotion in
                    Button {
                        withAnimation(
                            .spring(response: 0.3,
                                    dampingFraction: 0.7)
                        ) {
                            selectedEmotion = emotion
                        }
                        HapticManager.light()
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: emotion.systemImage)
                                .font(.title3)
                                .foregroundStyle(
                                    selectedEmotion == emotion
                                        ? emotion.color
                                        : .white.opacity(0.5)
                                )
                            Text(emotion.displayName)
                                .font(.caption.bold())
                                .foregroundStyle(
                                    selectedEmotion == emotion
                                        ? .white
                                        : .white.opacity(0.4)
                                )
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                    }
                    .glassEffect(
                        selectedEmotion == emotion
                            ? .regular.tint(
                                emotion.color.opacity(0.35)
                            ).interactive()
                            : .regular.interactive(),
                        in: RoundedRectangle(cornerRadius: 14)
                    )
                }
            }
        }
    }

    var noteSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(
                "Note (optional)",
                systemImage: "text.alignleft"
            )
            .font(.subheadline.bold())
            .foregroundStyle(.white.opacity(0.8))

            TextField(
                "What made this moment special?",
                text: $textNote,
                axis: .vertical
            )
            .font(.body)
            .foregroundStyle(.white)
            .lineLimit(3...6)
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(
                                .white.opacity(0.12),
                                lineWidth: 1
                            )
                    )
            )
        }
    }

    @MainActor
    private func saveMemory() async {
        guard canSave else { return }
        isSaving = true

        let photosData = loadedImages.compactMap {
            $0.jpegData(compressionQuality: 0.8)
        }

        var audioData: Data? = nil
        if let url = recordedAudioURL {
            audioData = try? Data(contentsOf: url)
        }

        let memory = Memory(
            textNote: textNote,
            emotion: selectedEmotion,
            photosData: photosData,
            audioData: audioData,
            capsule: capsule
        )
        modelContext.insert(memory)

        HapticManager.success()
        dismiss()
    }

    private func loadPhotos(
        _ items: [PhotosPickerItem]
    ) async {
        var images: [UIImage] = []
        for item in items {
            if let data = try? await item.loadTransferable(
                type: Data.self
            ),
               let image = UIImage(data: data) {
                images.append(image)
            }
        }
        await MainActor.run {
            loadedImages = images
        }
    }

    // MARK: - Audio Recording UI & Helpers

    private let maxRecordingDuration: TimeInterval = 60
    @State private var waveformLevels: [CGFloat] = []

    var voiceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Voice Recording", systemImage: "mic.fill")
                .font(.subheadline.bold())
                .foregroundStyle(.white.opacity(0.8))

            VStack(spacing: 16) {
                if isRecording {
                    VStack(spacing: 12) {
                        // Waveform visualization
                        HStack(spacing: 2) {
                            ForEach(Array(waveformLevels.suffix(30).enumerated()), id: \.offset) { _, level in
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(selectedEmotion.color)
                                    .frame(width: 4, height: max(4, level * 40))
                                    .animation(.easeOut(duration: 0.1), value: level)
                            }
                        }
                        .frame(height: 44)
                        .frame(maxWidth: .infinity)

                        // Countdown timer
                        HStack {
                            Circle()
                                .fill(.red)
                                .frame(width: 8, height: 8)
                                .opacity(audioLevel > 0.1 ? 1.0 : 0.4)

                            Text(formatDuration(recordingDuration))
                                .font(.subheadline.monospacedDigit().bold())
                                .foregroundStyle(.white)

                            Text("/ \(formatDuration(maxRecordingDuration))")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.white.opacity(0.3))

                            Spacer()

                            // Remaining time
                            let remaining = maxRecordingDuration - recordingDuration
                            Text("\(Int(remaining))s left")
                                .font(.caption2.bold())
                                .foregroundStyle(remaining <= 10 ? .red : .white.opacity(0.4))
                        }

                        // Progress bar
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.white.opacity(0.1))
                                    .frame(height: 4)
                                Capsule()
                                    .fill(
                                        (maxRecordingDuration - recordingDuration) <= 10
                                            ? Color.red
                                            : selectedEmotion.color
                                    )
                                    .frame(width: geo.size.width * CGFloat(recordingDuration / maxRecordingDuration), height: 4)
                                    .animation(.linear(duration: 0.1), value: recordingDuration)
                            }
                        }
                        .frame(height: 4)

                        // Large stop button
                        Button(action: stopRecording) {
                            Image(systemName: "stop.fill")
                                .font(.title2.bold())
                                .foregroundStyle(.white)
                                .frame(width: 64, height: 64)
                                .background(
                                    Circle()
                                        .fill(Color.red.opacity(0.85))
                                        .shadow(color: .red.opacity(0.4), radius: 8, y: 2)
                                )
                        }
                    }
                    .padding(16)
                } else if recordedAudioURL != nil {
                    HStack(spacing: 12) {
                        Button(action: togglePlayback) {
                            Image(systemName: isPlayingAudio ? "pause.fill" : "play.fill")
                                .font(.title3)
                                .foregroundStyle(.white)
                                .frame(width: 44, height: 44)
                                .background(selectedEmotion.color.opacity(0.8))
                                .clipShape(Circle())
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Voice Memo")
                                .font(.subheadline.bold())
                                .foregroundStyle(.white)
                            Text("\(formatDuration(recordingDuration)) — Ready to seal")
                                .font(.caption2)
                                .foregroundStyle(.white.opacity(0.5))
                        }

                        Spacer()

                        Button(action: deleteRecording) {
                            Image(systemName: "trash.fill")
                                .font(.body)
                                .foregroundStyle(.red)
                                .frame(width: 36, height: 36)
                                .background(Color.white.opacity(0.06))
                                .clipShape(Circle())
                        }
                    }
                    .padding(12)
                } else {
                    Button(action: startRecording) {
                        VStack(spacing: 8) {
                            Image(systemName: "mic.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(selectedEmotion.color)
                            Text("Record a Voice Note")
                                .font(.subheadline.bold())
                                .foregroundStyle(.white)
                            Text("Up to 60 seconds")
                                .font(.caption2)
                                .foregroundStyle(.white.opacity(0.4))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 100)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.05))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .background {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(hex: "#1A1B2E").opacity(0.5))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
            }
        }
    }

    private func startRecording() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
            
            let filename = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).m4a")
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 12000,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            
            audioRecorder = try AVAudioRecorder(url: filename, settings: settings)
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.record()
            
            isRecording = true
            recordingDuration = 0
            waveformLevels = []
            
            recordingTask = Task { @MainActor in
                while !Task.isCancelled {
                    try? await Task.sleep(for: .milliseconds(100))
                    guard isRecording, let recorder = audioRecorder else { break }
                    recorder.updateMeters()
                    recordingDuration += 0.1
                    let level = recorder.averagePower(forChannel: 0)
                    let normal = max(0.0, CGFloat(level + 160) / 160)
                    audioLevel = normal
                    waveformLevels.append(normal)

                    // Auto-stop at 60 seconds
                    if recordingDuration >= maxRecordingDuration {
                        stopRecording()
                        HapticManager.medium()
                        break
                    }
                }
            }
        } catch {
            print("Failed to set up recording: \(error.localizedDescription)")  
        }
    }
    
    private func stopRecording() {
        recordingTask?.cancel()
        recordingTask = nil
        audioRecorder?.stop()
        isRecording = false
        recordedAudioURL = audioRecorder?.url
        
        let session = AVAudioSession.sharedInstance()
        try? session.setActive(false)
    }
    
    private func togglePlayback() {
        guard let url = recordedAudioURL else { return }
        
        if isPlayingAudio {
            audioPlayer?.pause()
            isPlayingAudio = false
        } else {
            do {
                if audioPlayer == nil {
                    audioPlayer = try AVAudioPlayer(contentsOf: url)
                }
                audioPlayer?.play()
                isPlayingAudio = true
                
                Task {
                    while audioPlayer?.isPlaying ?? false {
                        try? await Task.sleep(for: .seconds(0.1))
                    }
                    await MainActor.run {
                        isPlayingAudio = false
                    }
                }
            } catch {
                print("Failed to play: \(error.localizedDescription)")
            }
        }
    }
    
    private func deleteRecording() {
        if isPlayingAudio {
            audioPlayer?.stop()
            isPlayingAudio = false
        }
        audioPlayer = nil
        audioRecorder = nil
        recordedAudioURL = nil
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
