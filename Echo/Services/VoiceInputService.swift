import AVFoundation
import Combine
import Foundation
import Speech

final class VoiceInputService: ObservableObject {
    @Published var transcribedText = ""
    @Published var isRecording = false
    @Published var isTranscribing = false
    @Published var errorMessage: String?

    private let audioEngine = AVAudioEngine()
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "zh-CN"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var recognitionSessionID = UUID()

    func requestPermissions() async -> Bool {
        let microphoneAllowed = await requestMicrophonePermission()
        guard microphoneAllowed else {
            errorMessage = "需要麦克风权限才能录制你的中文日记。请在系统设置中开启权限。"
            return false
        }

        let speechAllowed = await requestSpeechPermission()
        guard speechAllowed else {
            errorMessage = "需要语音识别权限才能把口述日记转成文字。请在系统设置中开启权限。"
            return false
        }

        errorMessage = nil
        return true
    }

    func startRecording() throws {
        cancelRecognition()
        let sessionID = UUID()
        recognitionSessionID = sessionID
        transcribedText = ""
        isTranscribing = false

        guard let speechRecognizer, speechRecognizer.isAvailable else {
            errorMessage = "当前语音识别服务不可用，请稍后再试。"
            return
        }

        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        recognitionRequest = request

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()

        isRecording = true
        errorMessage = nil

        recognitionTask = speechRecognizer.recognitionTask(with: request) { [weak self] result, error in
            Task { @MainActor in
                guard let self else { return }
                guard self.recognitionSessionID == sessionID else { return }

                if let result {
                    self.transcribedText = result.bestTranscription.formattedString
                }

                if let error {
                    self.errorMessage = error.localizedDescription
                    self.finishTranscription(sessionID: sessionID)
                    return
                }

                if result?.isFinal == true {
                    self.finishTranscription(sessionID: sessionID)
                }
            }
        }
    }

    func stopRecording() {
        guard isRecording || audioEngine.isRunning else { return }

        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        isRecording = false
        isTranscribing = true

        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func cancelRecording() {
        stopAudio()
        cancelRecognition()
        isRecording = false
        isTranscribing = false
        errorMessage = nil
    }

    func reset() {
        cancelRecording()
        transcribedText = ""
        errorMessage = nil
    }

    private func cancelRecognition() {
        recognitionSessionID = UUID()
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil
    }

    private func finishTranscription(sessionID: UUID) {
        guard recognitionSessionID == sessionID else { return }

        stopAudio()
        recognitionRequest = nil
        recognitionTask = nil
        isRecording = false
        isTranscribing = false
    }

    private func stopAudio() {
        if audioEngine.isRunning {
            audioEngine.stop()
        }

        audioEngine.inputNode.removeTap(onBus: 0)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func requestMicrophonePermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { allowed in
                continuation.resume(returning: allowed)
            }
        }
    }

    private func requestSpeechPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }
}
