import SwiftUI
import SwiftData

struct ScriptView: View {
    enum Version: String, CaseIterable, Identifiable {
        case casual = "Casual"
        case native = "Native"
        case advanced = "Advanced"

        var id: String { rawValue }
    }

    let script: VlogScriptDraft
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Vocabulary.createdAt, order: .reverse) private var vocabulary: [Vocabulary]
    @Query(sort: \SavedJournal.savedAt, order: .reverse) private var savedJournals: [SavedJournal]
    @State private var selectedVersion: Version = .native
    @State private var lookupSelection: LookupSelection?
    @State private var selectedLookupExpression: String?
    @State private var scriptTextHeight: CGFloat = 1

    private let dictionaryService = try? LocalDictionaryService()
    private let aiDictionaryService = DeepSeekAIService()

    private var selectedText: String {
        switch selectedVersion {
        case .casual:
            script.casualText
        case .native:
            script.nativeText
        case .advanced:
            script.advancedText
        }
    }

    private var recommendedExpressionKeys: Set<String> {
        Set(script.recommendedVocabulary.map { $0.word.normalizedVocabularyKey })
    }

    private var savedExpressionsInSelectedText: [Vocabulary] {
        vocabulary.filter { selectedText.localizedCaseInsensitiveContains($0.word) }
    }

    private var customSavedExpressions: [Vocabulary] {
        savedExpressionsInSelectedText.filter { !recommendedExpressionKeys.contains($0.word.normalizedVocabularyKey) }
    }

    private var scriptHighlights: ScriptHighlightSet {
        ScriptHighlightSet(
            recommended: script.recommendedVocabulary.map(\.word),
            saved: savedExpressionsInSelectedText.map(\.word),
            selected: selectedLookupExpression
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Picker("脚本版本", selection: $selectedVersion) {
                    ForEach(Version.allCases) { version in
                        Text(version.rawValue).tag(version)
                    }
                }
                .pickerStyle(.segmented)

                VStack(alignment: .leading, spacing: 14) {
                    SelectableScriptTextView(
                        text: selectedText,
                        highlights: scriptHighlights,
                        dynamicHeight: $scriptTextHeight,
                        onSelectExpression: showLookup
                    )
                    .frame(height: scriptTextHeight)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .clipped()

                    Divider()

                    Label("长按选中脚本里的单词或短语，可以快速查词并加入学习中心。", systemImage: "text.magnifyingglass")
                        .font(.footnote)
                        .foregroundStyle(Color.secondary)
                }
                .padding(18)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(Color.black.opacity(0.06))
                }

                saveJournalButton

                if !customSavedExpressions.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("我收藏的表达")
                            .font(.headline)
                            .foregroundStyle(Color.echoText)

                        ForEach(customSavedExpressions) { item in
                            SavedVocabularyExpressionCard(vocabulary: item) {
                                modelContext.delete(item)
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("AI 推荐表达")
                        .font(.headline)
                        .foregroundStyle(Color.echoText)

                    ForEach(script.recommendedVocabulary) { item in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                HStack(spacing: 8) {
                                    Text(item.word)
                                        .font(.headline)
                                        .foregroundStyle(Color.echoText)

                                    Text("AI 推荐")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(Color.green)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 3)
                                        .background(Color.green.opacity(0.12))
                                        .clipShape(Capsule())
                                }

                                Spacer()

                                Button {
                                    toggleSaved(item)
                                } label: {
                                    Image(systemName: isSaved(item) ? "star.fill" : "star")
                                }
                                .buttonStyle(.plain)
                                .foregroundStyle(Color.echoPurple)
                                .accessibilityLabel(isSaved(item) ? "取消收藏 \(item.word)" : "收藏 \(item.word)")
                            }

                            Text(item.meaning)
                                .font(.subheadline)
                                .foregroundStyle(Color.secondary)

                            Text(item.exampleSentence)
                                .font(.footnote)
                                .foregroundStyle(Color.secondary)
                        }
                        .padding(14)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(Color.black.opacity(0.05))
                        }
                    }
                }
            }
            .padding(22)
        }
        .background(Color.echoBackground)
        .navigationTitle("AI智能转写")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $lookupSelection) { selection in
            DictionaryLookupSheetView(
                selection: selection,
                isSaved: isSaved(selection.expression),
                onToggleSaved: {
                    toggleSaved(selection)
                }
            )
        }
        .onChange(of: selectedVersion) { _, _ in
            selectedLookupExpression = nil
            lookupSelection = nil
        }
    }
}

private extension ScriptView {
    var isJournalSaved: Bool {
        savedJournals.contains { savedJournal in
            savedJournal.sourceJournal == script.sourceJournal
                && savedJournal.nativeText == script.nativeText
        }
    }

    var saveJournalButton: some View {
        Button {
            saveJournal()
        } label: {
            Label(isJournalSaved ? "已保存到日记本" : "保存到日记本", systemImage: isJournalSaved ? "checkmark.circle.fill" : "tray.and.arrow.down")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
        }
        .buttonStyle(.borderedProminent)
        .tint(isJournalSaved ? .green : .echoPurple)
        .disabled(isJournalSaved)
    }

    func saveJournal() {
        guard !isJournalSaved else { return }

        let journal = SavedJournal(
            sourceJournal: script.sourceJournal,
            casualText: script.casualText,
            nativeText: script.nativeText,
            advancedText: script.advancedText,
            recommendedVocabulary: script.recommendedVocabulary
        )
        modelContext.insert(journal)
    }

    func isSaved(_ item: RecommendedVocabulary) -> Bool {
        isSaved(item.word)
    }

    func isSaved(_ expression: String) -> Bool {
        vocabulary.contains { savedItem in
            savedItem.word.normalizedVocabularyKey == expression.normalizedVocabularyKey
        }
    }

    func toggleSaved(_ item: RecommendedVocabulary) {
        if let existing = vocabulary.first(where: { $0.word.normalizedVocabularyKey == item.word.normalizedVocabularyKey }) {
            modelContext.delete(existing)
            return
        }

        let newItem = Vocabulary(
            word: item.word,
            meaning: item.meaning,
            exampleSentence: item.exampleSentence,
            sourceText: selectedText
        )
        modelContext.insert(newItem)
    }

    func showLookup(_ expression: String) {
        selectedLookupExpression = expression
        let localEntry = dictionaryService?.lookup(expression)
        let selection = LookupSelection(
            expression: expression,
            entry: localEntry,
            isLoadingAI: localEntry == nil
        )
        lookupSelection = LookupSelection(
            id: selection.id,
            expression: selection.expression,
            entry: selection.entry,
            isLoadingAI: selection.isLoadingAI,
            errorMessage: selection.errorMessage
        )

        if localEntry == nil {
            Task {
                await explainWithAI(expression: expression, selectionID: selection.id)
            }
        }
    }

    @MainActor
    func explainWithAI(expression: String, selectionID: UUID) async {
        do {
            let entry = try await aiDictionaryService.explainExpression(expression)
            guard lookupSelection?.id == selectionID else { return }

            lookupSelection = LookupSelection(
                id: selectionID,
                expression: expression,
                entry: entry,
                isLoadingAI: false
            )
        } catch {
            guard lookupSelection?.id == selectionID else { return }

            lookupSelection = LookupSelection(
                id: selectionID,
                expression: expression,
                entry: nil,
                isLoadingAI: false,
                errorMessage: (error as? LocalizedError)?.errorDescription ?? "AI 暂时没有返回解释，请稍后再试。"
            )
        }
    }

    func toggleSaved(_ selection: LookupSelection) {
        if let existing = vocabulary.first(where: { $0.word.normalizedVocabularyKey == selection.expression.normalizedVocabularyKey }) {
            modelContext.delete(existing)
            return
        }

        guard let entry = selection.entry else { return }

        let newItem = Vocabulary(
            word: entry.word,
            meaning: entry.translation.cleanDictionaryDisplayText,
            exampleSentence: sentenceContaining(selection.expression, in: selectedText),
            sourceText: selectedText
        )
        modelContext.insert(newItem)
    }

    func sentenceContaining(_ expression: String, in text: String) -> String {
        let sentences = text.components(separatedBy: CharacterSet(charactersIn: ".!?"))
        return sentences.first { $0.localizedCaseInsensitiveContains(expression) }?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .appending(".") ?? text
    }
}

extension String {
    var normalizedVocabularyKey: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
    }

    var cleanDictionaryDisplayText: String {
        replacingOccurrences(of: "\\n", with: "\n")
            .components(separatedBy: "\n")
            .prefix(3)
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

struct SavedVocabularyExpressionCard: View {
    var vocabulary: Vocabulary
    var onRemove: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .firstTextBaseline) {
                HStack(spacing: 8) {
                    Text(vocabulary.word)
                        .font(.headline)
                        .foregroundStyle(Color.echoText)

                    Text("自选")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.orange)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Color.orange.opacity(0.14))
                        .clipShape(Capsule())
                }

                Spacer()

                Button {
                    onRemove()
                } label: {
                    Image(systemName: "star.fill")
                        .font(.headline)
                        .foregroundStyle(Color.orange)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("取消收藏 \(vocabulary.word)")
            }

            Text(vocabulary.meaning)
                .font(.subheadline)
                .foregroundStyle(Color.secondary)

            Text(vocabulary.exampleSentence)
                .font(.footnote)
                .lineSpacing(3)
                .foregroundStyle(Color.secondary)

            Label("已进入学习中心", systemImage: "checkmark.circle.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.green)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.orange.opacity(0.3))
        }
    }
}

struct ScriptView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ScriptView(script: .mock(from: "今天开了三个会，下午一直在改方案。"))
        }
        .modelContainer(for: [Vocabulary.self, SavedJournal.self], inMemory: true)
    }
}
