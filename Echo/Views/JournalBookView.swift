import SwiftData
import SwiftUI

struct JournalBookView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SavedJournal.savedAt, order: .reverse) private var journals: [SavedJournal]
    @State private var searchText = ""
    @State private var selectedDate = Date()
    @State private var isSearchPresented = false

    private var calendar: Calendar {
        Calendar.current
    }

    private var filteredJournals: [SavedJournal] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let journalsInMonth = journals.filter {
            calendar.isDate($0.savedAt, equalTo: selectedDate, toGranularity: .month)
        }

        guard !query.isEmpty else { return journalsInMonth }

        return journalsInMonth.filter { journal in
            journal.sourceJournal.localizedCaseInsensitiveContains(query)
                || journal.casualText.localizedCaseInsensitiveContains(query)
                || journal.nativeText.localizedCaseInsensitiveContains(query)
                || journal.advancedText.localizedCaseInsensitiveContains(query)
        }
    }

    private var groupedJournals: [(date: Date, journals: [SavedJournal])] {
        Dictionary(grouping: filteredJournals) { journal in
            calendar.startOfDay(for: journal.savedAt)
        }
        .map { (date: $0.key, journals: $0.value.sorted { $0.savedAt > $1.savedAt }) }
        .sorted { $0.date > $1.date }
    }

    private var entryDates: Set<Date> {
        Set(journals.map { calendar.startOfDay(for: $0.savedAt) })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                calendarStrip

                if journals.isEmpty {
                    emptyState
                } else if filteredJournals.isEmpty {
                    noResultsState
                } else {
                    timeline
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)
            .padding(.bottom, 30)
        }
        .background(Color.echoBackground)
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $searchText, isPresented: $isSearchPresented, prompt: "搜索中文日记或英文脚本")
    }
}

private extension JournalBookView {
    var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 8) {
                Text("日记")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.echoText)

                Text("回顾你的每一天，见证成长的回响")
                    .font(.callout)
                    .foregroundStyle(Color.secondary)
            }

            Spacer()

            HStack(spacing: 12) {
                Button {
                    selectedDate = Date()
                } label: {
                    Image(systemName: "calendar")
                        .font(.headline)
                        .foregroundStyle(Color.echoText)
                        .frame(width: 46, height: 46)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .shadow(color: .black.opacity(0.05), radius: 10, y: 4)
                }
                .accessibilityLabel("回到本月")

                Button {
                    isSearchPresented = true
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.headline)
                        .foregroundStyle(Color.echoText)
                        .frame(width: 46, height: 46)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .shadow(color: .black.opacity(0.05), radius: 10, y: 4)
                }
                .accessibilityLabel("搜索日记")
            }
        }
    }

    var calendarStrip: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                Button {
                    moveMonth(by: -1)
                } label: {
                    Image(systemName: "chevron.left")
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.secondary)

                Spacer()

                Text(monthTitle(for: selectedDate))
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color.echoText)

                Spacer()

                Button {
                    moveMonth(by: 1)
                } label: {
                    Image(systemName: "chevron.right")
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.secondary)
            }

            HStack(spacing: 0) {
                ForEach(weekDates(containing: selectedDate), id: \.self) { date in
                    Button {
                        selectedDate = date
                    } label: {
                        VStack(spacing: 8) {
                            Text(weekdayText(for: date))
                                .font(.caption)
                                .foregroundStyle(Color.secondary)

                            Text(dayText(for: date))
                                .font(.body.weight(calendar.isDate(date, inSameDayAs: selectedDate) ? .bold : .regular))
                                .foregroundStyle(calendar.isDate(date, inSameDayAs: selectedDate) ? .white : Color.echoText)
                                .frame(width: 36, height: 36)
                                .background {
                                    if calendar.isDate(date, inSameDayAs: selectedDate) {
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(Color.green)
                                    }
                                }

                            Circle()
                                .fill(entryDates.contains(calendar.startOfDay(for: date)) ? Color.green : Color.clear)
                                .frame(width: 6, height: 6)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(18)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 18, y: 8)
    }

    var timeline: some View {
        VStack(alignment: .leading, spacing: 26) {
            ForEach(groupedJournals, id: \.date) { group in
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text(dayHeader(for: group.date))
                            .font(.title3.bold())
                            .foregroundStyle(Color.echoText)

                        Spacer()

                        Text("\(group.journals.count) 条记录")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.echoPurple)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Color.echoPurple.opacity(0.12))
                            .clipShape(Capsule())
                    }

                    VStack(spacing: 0) {
                        ForEach(Array(group.journals.enumerated()), id: \.element.persistentModelID) { index, journal in
                            TimelineJournalRow(
                                journal: journal,
                                color: timelineColor(for: index),
                                isLast: index == group.journals.count - 1,
                                onDelete: {
                                    modelContext.delete(journal)
                                }
                            )
                        }
                    }
                }
            }
        }
    }

    var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "book.pages")
                .font(.system(size: 46, weight: .semibold))
                .foregroundStyle(Color.echoPurple)

            Text("还没有保存日记")
                .font(.title3.bold())
                .foregroundStyle(Color.echoText)

            Text("生成英文脚本后，点“保存到日记本”，以后就能在这里回看。")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.secondary)
                .padding(.horizontal, 34)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 72)
    }

    var noResultsState: some View {
        VStack(spacing: 14) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 38, weight: .semibold))
                .foregroundStyle(Color.echoPurple)

            Text("没有找到记录")
                .font(.headline)
                .foregroundStyle(Color.echoText)

            Text("试试切换月份，或换一个关键词搜索。")
                .font(.body)
                .foregroundStyle(Color.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 64)
    }

    func moveMonth(by value: Int) {
        selectedDate = calendar.date(byAdding: .month, value: value, to: selectedDate) ?? selectedDate
    }

    func weekDates(containing date: Date) -> [Date] {
        let weekday = calendar.component(.weekday, from: date)
        let daysFromMonday = (weekday + 5) % 7
        let monday = calendar.date(byAdding: .day, value: -daysFromMonday, to: calendar.startOfDay(for: date)) ?? date

        return (0..<7).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: monday)
        }
    }

    func monthTitle(for date: Date) -> String {
        let year = calendar.component(.year, from: date)
        let month = calendar.component(.month, from: date)
        return "\(year)年\(month)月"
    }

    func weekdayText(for date: Date) -> String {
        let symbols = ["日", "一", "二", "三", "四", "五", "六"]
        let weekday = calendar.component(.weekday, from: date)
        return symbols[max(0, min(symbols.count - 1, weekday - 1))]
    }

    func dayText(for date: Date) -> String {
        "\(calendar.component(.day, from: date))"
    }

    func dayHeader(for date: Date) -> String {
        let day = calendar.component(.day, from: date)
        let month = calendar.component(.month, from: date)
        return "\(month)月\(day)日  周\(weekdayText(for: date))"
    }

    func timelineColor(for index: Int) -> Color {
        let colors: [Color] = [.echoPurple, .green, .blue, .pink, .orange]
        return colors[index % colors.count]
    }
}

private struct TimelineJournalRow: View {
    let journal: SavedJournal
    let color: Color
    let isLast: Bool
    var onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Circle()
                    .fill(color.opacity(0.18))
                    .frame(width: 24, height: 24)
                    .overlay {
                        Circle()
                            .fill(color)
                            .frame(width: 10, height: 10)
                    }

                if !isLast {
                    Rectangle()
                        .fill(Color.black.opacity(0.08))
                        .frame(width: 1)
                        .frame(maxHeight: .infinity)
                        .padding(.top, 4)
                }
            }
            .frame(width: 28, height: 132)

            NavigationLink {
                JournalDetailView(journal: journal)
            } label: {
                JournalTimelineCard(journal: journal)
            }
            .buttonStyle(.plain)
            .contextMenu {
                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Label("删除", systemImage: "trash")
                }
            }
        }
    }
}

private struct JournalTimelineCard: View {
    let journal: SavedJournal

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 7) {
                Text(journal.savedAt.formatted(date: .omitted, time: .shortened))
                    .font(.subheadline)
                    .foregroundStyle(Color.secondary)

                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(emoji(for: journal.sourceJournal))
                        .font(.title2)

                    Text(title(for: journal.sourceJournal))
                        .font(.headline)
                        .foregroundStyle(Color.echoText)
                        .lineLimit(1)
                }

                Text(journal.sourceJournal)
                    .font(.subheadline)
                    .foregroundStyle(Color.secondary)
                    .lineLimit(1)

                Text("推荐 \(journal.recommendedVocabulary.count) 个表达 〉")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.green)
            }

            Spacer(minLength: 8)

            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(thumbnailColor(for: journal.sourceJournal).opacity(0.16))

                Image(systemName: thumbnailSymbol(for: journal.sourceJournal))
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(thumbnailColor(for: journal.sourceJournal))
            }
            .frame(width: 70, height: 70)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 116)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 12, y: 6)
        .overlay(alignment: .topTrailing) {
            Image(systemName: "ellipsis")
                .font(.headline)
                .foregroundStyle(Color.secondary)
                .padding(14)
        }
    }

    private func title(for text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "今天的记录" }

        if let separator = trimmed.firstIndex(where: { "，。！？,.!?".contains($0) }) {
            return String(trimmed[..<separator]).prefixText(12)
        }

        return trimmed.prefixText(12)
    }

    private func emoji(for text: String) -> String {
        if text.contains("雨") { return "🌧" }
        if text.contains("会") || text.localizedCaseInsensitiveContains("meeting") { return "💼" }
        if text.contains("跑") || text.contains("公园") { return "⛅️" }
        if text.contains("饭") || text.contains("吃") || text.contains("聚餐") { return "🍲" }
        if text.contains("书") || text.contains("读") { return "📚" }
        if text.contains("旅行") || text.contains("飞机") { return "✈️" }
        return "✨"
    }

    private func thumbnailSymbol(for text: String) -> String {
        if text.contains("雨") { return "cloud.rain" }
        if text.contains("会") { return "laptopcomputer" }
        if text.contains("跑") { return "figure.run" }
        if text.contains("饭") || text.contains("吃") { return "fork.knife" }
        if text.contains("书") || text.contains("读") { return "book.closed" }
        if text.contains("旅行") || text.contains("飞机") { return "airplane" }
        return "sparkles"
    }

    private func thumbnailColor(for text: String) -> Color {
        if text.contains("雨") { return .echoPurple }
        if text.contains("会") { return .green }
        if text.contains("跑") { return .blue }
        if text.contains("饭") || text.contains("吃") { return .orange }
        if text.contains("书") || text.contains("读") { return .cyan }
        if text.contains("旅行") || text.contains("飞机") { return .blue }
        return .echoPurple
    }
}

private extension String {
    func prefixText(_ count: Int) -> String {
        if self.count <= count {
            return self
        }

        return String(prefix(count)) + "..."
    }
}

struct JournalDetailView: View {
    enum Version: String, CaseIterable, Identifiable {
        case casual = "Casual"
        case native = "Native"
        case advanced = "Advanced"

        var id: String { rawValue }
    }

    let journal: SavedJournal
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Vocabulary.createdAt, order: .reverse) private var vocabulary: [Vocabulary]
    @State private var selectedVersion: Version = .native
    @State private var lookupSelection: LookupSelection?
    @State private var selectedLookupExpression: String?
    @State private var scriptTextHeight: CGFloat = 1

    private let dictionaryService = try? LocalDictionaryService()
    private let aiDictionaryService = DeepSeekAIService()

    private var selectedScriptText: String {
        switch selectedVersion {
        case .casual:
            journal.casualText
        case .native:
            journal.nativeText
        case .advanced:
            journal.advancedText
        }
    }

    private var recommendedExpressionKeys: Set<String> {
        Set(journal.recommendedVocabulary.map { $0.word.normalizedVocabularyKey })
    }

    private var savedExpressionsInSelectedText: [Vocabulary] {
        vocabulary.filter { selectedScriptText.localizedCaseInsensitiveContains($0.word) }
    }

    private var customSavedExpressions: [Vocabulary] {
        savedExpressionsInSelectedText.filter { !recommendedExpressionKeys.contains($0.word.normalizedVocabularyKey) }
    }

    private var scriptHighlights: ScriptHighlightSet {
        ScriptHighlightSet(
            recommended: journal.recommendedVocabulary.map(\.word),
            saved: savedExpressionsInSelectedText.map(\.word),
            selected: selectedLookupExpression
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(journal.savedAt.formatted(date: .complete, time: .omitted))
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.echoText)

                        Text("单次记录档案")
                            .font(.callout)
                            .foregroundStyle(Color.secondary)
                    }

                    HStack(spacing: 12) {
                        JournalSummaryMetric(
                            title: "AI 推荐",
                            value: "\(journal.recommendedVocabulary.count)",
                            systemImage: "sparkles"
                        )

                        JournalSummaryMetric(
                            title: "已收藏",
                            value: "\(savedExpressionCount)",
                            systemImage: "star.fill"
                        )
                    }
                }

                JournalDetailSection(title: "记录信息", systemImage: "calendar") {
                    VStack(alignment: .leading, spacing: 10) {
                        DetailInfoRow(
                            title: "生成时间",
                            value: journal.createdAt.formatted(date: .abbreviated, time: .shortened)
                        )

                        DetailInfoRow(
                            title: "保存时间",
                            value: journal.savedAt.formatted(date: .abbreviated, time: .shortened)
                        )
                    }
                }

                JournalDetailSection(title: "中文原文", systemImage: "text.quote") {
                    Text(journal.sourceJournal)
                        .font(.body)
                        .lineSpacing(4)
                        .foregroundStyle(Color.echoText)
                }

                JournalDetailSection(title: "英文脚本", systemImage: "sparkles") {
                    VStack(alignment: .leading, spacing: 14) {
                        Picker("脚本版本", selection: $selectedVersion) {
                            ForEach(Version.allCases) { version in
                                Text(version.rawValue).tag(version)
                            }
                        }
                        .pickerStyle(.segmented)

                        SelectableScriptTextView(
                            text: selectedScriptText,
                            highlights: scriptHighlights,
                            dynamicHeight: $scriptTextHeight,
                            onSelectExpression: showLookup
                        )
                        .frame(height: scriptTextHeight)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .clipped()

                        Label("长按选中脚本里的单词或短语，可以快速查词并加入学习中心。", systemImage: "text.magnifyingglass")
                            .font(.footnote)
                            .foregroundStyle(Color.secondary)
                    }
                }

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

                if !journal.recommendedVocabulary.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .firstTextBaseline) {
                            Label("AI 推荐表达", systemImage: "lightbulb")
                                .font(.headline)
                                .foregroundStyle(Color.echoText)

                            Spacer()

                            Text("\(journal.recommendedVocabulary.count) 个")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color.secondary)
                        }

                        Text("这些是 AI 从本次脚本里挑出的可学习表达，收藏后会进入学习中心。")
                            .font(.footnote)
                            .foregroundStyle(Color.secondary)

                        ForEach(journal.recommendedVocabulary) { item in
                            RecommendedExpressionCard(
                                item: item,
                                isSaved: isSaved(item),
                                onToggleSaved: {
                                    toggleSaved(item)
                                }
                            )
                        }
                    }
                }
            }
            .padding(22)
        }
        .background(Color.echoBackground)
        .navigationTitle("日记详情")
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

private extension JournalDetailView {
    var savedExpressionCount: Int {
        savedExpressionsInSelectedText.count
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
            sourceText: selectedScriptText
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
            exampleSentence: sentenceContaining(selection.expression, in: selectedScriptText),
            sourceText: selectedScriptText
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

private struct JournalSummaryMetric: View {
    var title: String
    var value: String
    var systemImage: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.headline)
                .foregroundStyle(Color.echoPurple)
                .frame(width: 32, height: 32)
                .background(Color.echoPurple.opacity(0.12))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.headline)
                    .foregroundStyle(Color.echoText)

                Text(title)
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.black.opacity(0.05))
        }
    }
}

private struct DetailInfoRow: View {
    var title: String
    var value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(Color.secondary)

            Spacer()

            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.echoText)
        }
    }
}

private struct JournalDetailSection<Content: View>: View {
    var title: String
    var systemImage: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .foregroundStyle(Color.echoText)

            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.black.opacity(0.06))
        }
    }
}

private struct RecommendedExpressionCard: View {
    var item: RecommendedVocabulary
    var isSaved: Bool
    var onToggleSaved: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .firstTextBaseline) {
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
                    onToggleSaved()
                } label: {
                    Image(systemName: isSaved ? "star.fill" : "star")
                        .font(.headline)
                        .foregroundStyle(isSaved ? Color.orange : Color.echoPurple)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isSaved ? "取消收藏 \(item.word)" : "收藏 \(item.word)")
            }

            Text(item.meaning)
                .font(.subheadline)
                .foregroundStyle(Color.secondary)

            Text(item.exampleSentence)
                .font(.footnote)
                .lineSpacing(3)
                .foregroundStyle(Color.secondary)

            HStack(spacing: 6) {
                Image(systemName: isSaved ? "checkmark.circle.fill" : "plus.circle")
                    .font(.caption)

                Text(isSaved ? "已进入学习中心" : "收藏后进入学习中心")
                    .font(.caption.weight(.semibold))
            }
            .foregroundStyle(isSaved ? Color.green : Color.echoPurple)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(isSaved ? Color.green.opacity(0.35) : Color.black.opacity(0.05))
        }
    }
}

struct JournalBookView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            JournalBookView()
        }
        .modelContainer(for: [Vocabulary.self, SavedJournal.self], inMemory: true)
    }
}
