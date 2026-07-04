import AVFoundation
import SwiftUI

struct DictionaryLookupSheetView: View {
    var selection: LookupSelection
    var isSaved: Bool
    var onToggleSaved: () -> Void

    @State private var speechSynthesizer = AVSpeechSynthesizer()

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Capsule()
                .fill(Color.secondary.opacity(0.3))
                .frame(width: 38, height: 5)
                .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text(selection.entry?.word ?? selection.expression)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.echoText)

                    Spacer()

                    Button {
                        speak()
                    } label: {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.headline)
                            .frame(width: 42, height: 42)
                    }
                    .buttonStyle(.bordered)
                    .tint(.echoPurple)
                }

                if let phonetic = selection.entry?.phonetic, !phonetic.isEmpty {
                    Text("/\(phonetic)/")
                        .font(.callout)
                        .foregroundStyle(Color.secondary)
                }
            }

            if let entry = selection.entry {
                VStack(alignment: .leading, spacing: 10) {
                    Text("释义")
                        .font(.headline)
                        .foregroundStyle(Color.echoText)

                    Text(entry.translation.cleanDictionaryText)
                        .font(.body)
                        .lineSpacing(4)
                        .foregroundStyle(Color.echoText)
                }

                if !entry.definition.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("英文解释")
                            .font(.headline)
                            .foregroundStyle(Color.echoText)

                        Text(entry.definition.cleanDictionaryText)
                            .font(.subheadline)
                            .lineSpacing(4)
                            .foregroundStyle(Color.secondary)
                    }
                }

                Button {
                    onToggleSaved()
                } label: {
                    Label(isSaved ? "已加入学习中心" : "加入学习中心", systemImage: isSaved ? "checkmark.circle.fill" : "plus.circle.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                }
                .buttonStyle(.borderedProminent)
                .tint(isSaved ? .green : .echoPurple)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    if selection.isLoadingAI {
                        HStack(spacing: 10) {
                            ProgressView()

                            Text("本地词典暂未收录，正在用 AI 解释")
                                .font(.headline)
                                .foregroundStyle(Color.echoText)
                        }
                    } else {
                        Text("暂时没有查到")
                            .font(.headline)
                            .foregroundStyle(Color.echoText)

                        Text(selection.errorMessage ?? "可以换一个更短的单词或短语试试。")
                            .font(.body)
                            .lineSpacing(4)
                            .foregroundStyle(Color.secondary)
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(22)
        .presentationDetents([.medium])
        .presentationDragIndicator(.hidden)
    }

    private func speak() {
        let utterance = AVSpeechUtterance(string: selection.entry?.word ?? selection.expression)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.44
        speechSynthesizer.speak(utterance)
    }
}

private extension String {
    var cleanDictionaryText: String {
        replacingOccurrences(of: "\\n", with: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
