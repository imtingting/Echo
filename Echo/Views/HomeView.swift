import SwiftUI

struct HomeView: View {
    @StateObject private var voiceService = VoiceInputService()
    @State private var journalText = ""
    @State private var elapsedSeconds = 0
    @State private var timerTask: Task<Void, Never>?
    @State private var generationState: ScriptGenerationState = .idle

    var onGenerateScript: (VlogScriptDraft) -> Void
    private let aiService: any AIService

    init(
        aiService: any AIService = DeepSeekAIService(),
        onGenerateScript: @escaping (VlogScriptDraft) -> Void
    ) {
        self.aiService = aiService
        self.onGenerateScript = onGenerateScript
    }

    private var canGenerate: Bool {
        !journalText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !voiceService.isRecording
            && !voiceService.isTranscribing
            && !generationState.isLoading
    }

    private var inputState: HomeInputState {
        if voiceService.isRecording { return .recording }
        if voiceService.isTranscribing { return .transcribing }
        if !journalText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return .ready }
        return .empty
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                recorderPanel
                transcriptEditor
                generationFeedback
                generateButton
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)
            .padding(.bottom, 32)
        }
        .background(Color.echoBackground)
        .navigationTitle("记录今天")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: voiceService.isTranscribing) { _, isTranscribing in
            guard !isTranscribing else { return }
            commitTranscriptionIfNeeded()
        }
        .onDisappear {
            stopTimer()
            voiceService.cancelRecording()
        }
    }
}

private enum HomeInputState {
    case empty
    case recording
    case transcribing
    case ready
}

private enum ScriptGenerationState {
    case idle
    case loading
    case failed(String)

    var isLoading: Bool {
        if case .loading = self {
            return true
        }

        return false
    }
}

private extension HomeView {
    var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("记录今天")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(Color.echoText)

            Text("用英语练中文说说你今天都做了什么吧")
                .font(.callout)
                .foregroundStyle(Color.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var recorderPanel: some View {
        VStack(spacing: 26) {
            VoiceWaveformView(isRecording: voiceService.isRecording)
                .frame(height: 126)
                .accessibilityHidden(true)

            VStack(spacing: 6) {
                Text(formattedElapsedTime)
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(Color.echoText)

                Text(statusMessage)
                    .font(.footnote)
                    .foregroundStyle(Color.secondary)
            }

            recordingControls
        }
        .padding(22)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.black.opacity(0.05))
        }
    }

    var transcriptEditor: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("文字日记", systemImage: "text.quote")
                    .font(.headline)
                    .foregroundStyle(Color.echoText)

                Spacer()

                Text("\(journalText.count) 字")
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
            }

            TextEditor(text: $journalText)
                .frame(minHeight: 150)
                .scrollContentBackground(.hidden)
                .padding(12)
                .background(Color.white)
                .disabled(voiceService.isRecording || voiceService.isTranscribing || generationState.isLoading)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(alignment: .topLeading) {
                    if journalText.isEmpty {
                        Text(transcriptPlaceholder)
                            .font(.callout)
                            .foregroundStyle(Color.secondary.opacity(0.7))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 20)
                            .allowsHitTesting(false)
                    }
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(Color.black.opacity(0.06))
                }

            if let errorMessage = voiceService.errorMessage {
                Label(errorMessage, systemImage: "exclamationmark.triangle")
                    .font(.footnote)
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    var generateButton: some View {
        Button {
            generateScript()
        } label: {
            HStack(spacing: 10) {
                if generationState.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "wand.and.sparkles")
                }

                Text(generationState.isLoading ? "生成中..." : "生成英文脚本")
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
        }
        .buttonStyle(.borderedProminent)
        .tint(.echoPurple)
        .disabled(!canGenerate)
    }

    @ViewBuilder
    var generationFeedback: some View {
        switch generationState {
        case .idle, .loading:
            EmptyView()
        case .failed(let message):
            Label(message, systemImage: "exclamationmark.triangle")
                .font(.footnote)
                .foregroundStyle(.orange)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    var recordingControls: some View {
        VStack(spacing: 16) {
            Button {
                primaryRecordingAction()
            } label: {
                Image(systemName: primaryRecordingIcon)
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 86, height: 86)
                    .background(
                        Circle()
                            .fill(voiceService.isTranscribing ? Color.gray.opacity(0.55) : Color.echoPurple)
                            .shadow(color: Color.echoPurple.opacity(0.34), radius: 18, y: 9)
                    )
            }
            .disabled(voiceService.isTranscribing || generationState.isLoading)
            .accessibilityLabel(primaryRecordingLabel)

            switch inputState {
            case .empty:
                EmptyView()
            case .recording:
                Button {
                    cancelRecording()
                } label: {
                    Label("取消录音", systemImage: "xmark")
                }
                .buttonStyle(SecondaryPillButtonStyle())
            case .transcribing:
                HStack(spacing: 10) {
                    ProgressView()
                        .tint(.echoPurple)

                    Text("正在整理成文字")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.secondary)
                }
                .frame(height: 38)
            case .ready:
                HStack(spacing: 14) {
                    Button {
                        rerecord()
                    } label: {
                        Label("重新录制", systemImage: "arrow.counterclockwise")
                    }
                    .buttonStyle(SecondaryPillButtonStyle())

                    Button {
                        clearText()
                    } label: {
                        Label("清空文本", systemImage: "trash")
                    }
                    .buttonStyle(SecondaryPillButtonStyle())
                }
            }
        }
    }

    var statusMessage: String {
        switch inputState {
        case .empty:
            "点击开始记录今天"
        case .recording:
            "正在听你说，说完后点停止"
        case .transcribing:
            "转写中..."
        case .ready:
            "可以编辑文字，再生成英文脚本"
        }
    }

    var transcriptPlaceholder: String {
        switch inputState {
        case .empty:
            "录音结束后，中文转写会出现在这里；你也可以直接输入。"
        case .recording:
            "正在录音，停止后会自动转写到这里。"
        case .transcribing:
            "正在把你的口述整理成中文文字..."
        case .ready:
            ""
        }
    }

    var primaryRecordingIcon: String {
        switch inputState {
        case .recording:
            "stop.fill"
        case .transcribing:
            "hourglass"
        case .empty, .ready:
            "mic.fill"
        }
    }

    var primaryRecordingLabel: String {
        switch inputState {
        case .recording:
            "停止录音"
        case .transcribing:
            "正在转写"
        case .empty, .ready:
            "开始录音"
        }
    }

    var formattedElapsedTime: String {
        let minutes = elapsedSeconds / 60
        let seconds = elapsedSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    func primaryRecordingAction() {
        guard !generationState.isLoading else { return }

        if voiceService.isRecording {
            voiceService.stopRecording()
            stopTimer()
            return
        }

        Task {
            let hasPermission = await voiceService.requestPermissions()
            guard hasPermission else { return }

            do {
                elapsedSeconds = 0
                generationState = .idle
                try voiceService.startRecording()
                startTimer()
            } catch {
                voiceService.errorMessage = error.localizedDescription
                stopTimer()
            }
        }
    }

    func startTimer() {
        stopTimer()
        timerTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                if !Task.isCancelled {
                    elapsedSeconds += 1
                }
            }
        }
    }

    func stopTimer() {
        timerTask?.cancel()
        timerTask = nil
    }

    func clearDraft() {
        voiceService.reset()
        journalText = ""
        elapsedSeconds = 0
        stopTimer()
    }

    func clearText() {
        voiceService.reset()
        journalText = ""
        elapsedSeconds = 0
        generationState = .idle
    }

    func cancelRecording() {
        voiceService.cancelRecording()
        elapsedSeconds = 0
        stopTimer()
    }

    func rerecord() {
        voiceService.reset()
        journalText = ""
        elapsedSeconds = 0
        generationState = .idle
        primaryRecordingAction()
    }

    func commitTranscriptionIfNeeded() {
        let transcription = voiceService.transcribedText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !transcription.isEmpty else { return }
        journalText = transcription
    }

    func generateScript() {
        let journal = journalText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !journal.isEmpty else { return }

        generationState = .loading

        Task {
            do {
                let script = try await aiService.generateScript(from: journal)
                generationState = .idle
                onGenerateScript(script)
            } catch {
                generationState = .failed(error.localizedDescription)
            }
        }
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            HomeView { _ in }
        }
    }
}
