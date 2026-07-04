import SwiftData
import SwiftUI

struct VocabularyView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Vocabulary.createdAt, order: .reverse) private var vocabulary: [Vocabulary]
    @State private var searchText = ""

    private var filteredVocabulary: [Vocabulary] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return vocabulary }

        return vocabulary.filter { item in
            item.word.localizedCaseInsensitiveContains(query)
                || item.meaning.localizedCaseInsensitiveContains(query)
                || item.exampleSentence.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        Group {
            if vocabulary.isEmpty {
                emptyState
            } else {
                List {
                    Section {
                        ForEach(filteredVocabulary) { item in
                            NavigationLink {
                                VocabularyDetailView(vocabulary: item)
                            } label: {
                                VocabularyRow(vocabulary: item)
                            }
                        }
                        .onDelete(perform: deleteVocabulary)
                    } header: {
                        Text("全部词汇 \(filteredVocabulary.count)")
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
        }
        .background(Color.echoBackground)
        .searchable(text: $searchText, prompt: "搜索单词、释义或例句")
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "book.closed")
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(Color.echoPurple)

            Text("还没有收藏词汇")
                .font(.title3.bold())
                .foregroundStyle(Color.echoText)

            Text("生成英文脚本后，点推荐词汇旁边的星标，就会沉淀到这里。")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.secondary)
                .padding(.horizontal, 34)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func deleteVocabulary(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(filteredVocabulary[index])
        }
    }
}

private struct VocabularyRow: View {
    let vocabulary: Vocabulary

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(vocabulary.word)
                    .font(.headline)
                    .foregroundStyle(Color.echoText)

                Spacer()

                MasteryBadge(score: vocabulary.masteryScore)
            }

            Text(vocabulary.meaning)
                .font(.subheadline)
                .foregroundStyle(Color.secondary)
                .lineLimit(2)

            Text(vocabulary.exampleSentence)
                .font(.footnote)
                .foregroundStyle(Color.secondary)
                .lineLimit(2)
        }
        .padding(.vertical, 6)
    }
}

struct VocabularyDetailView: View {
    let vocabulary: Vocabulary

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(vocabulary.word)
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.echoText)

                        Spacer()

                        MasteryBadge(score: vocabulary.masteryScore)
                    }

                    Text(vocabulary.meaning)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Color.secondary)
                }

                detailSection(title: "例句", systemImage: "quote.opening") {
                    Text(vocabulary.exampleSentence)
                        .font(.body)
                        .lineSpacing(4)
                        .foregroundStyle(Color.echoText)
                }

                detailSection(title: "来源脚本", systemImage: "doc.text") {
                    Text(vocabulary.sourceText)
                        .font(.callout)
                        .lineSpacing(4)
                        .foregroundStyle(Color.secondary)
                }

                detailSection(title: "学习状态", systemImage: "chart.line.uptrend.xyaxis") {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("复习次数：\(vocabulary.reviewCount)", systemImage: "repeat")
                        Label("下次复习：\(vocabulary.nextReviewAt.formatted(date: .abbreviated, time: .omitted))", systemImage: "calendar")
                        Label("收藏时间：\(vocabulary.createdAt.formatted(date: .abbreviated, time: .shortened))", systemImage: "star")
                    }
                    .font(.callout)
                    .foregroundStyle(Color.secondary)
                }
            }
            .padding(22)
        }
        .background(Color.echoBackground)
        .navigationTitle("单词详情")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func detailSection<Content: View>(
        title: String,
        systemImage: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .foregroundStyle(Color.echoText)

            content()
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

private struct MasteryBadge: View {
    let score: Int

    var body: some View {
        Text("掌握 \(score)")
            .font(.caption.weight(.semibold))
            .foregroundStyle(Color.echoPurple)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.echoPurple.opacity(0.12))
            .clipShape(Capsule())
    }
}

struct VocabularyView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            VocabularyView()
        }
        .modelContainer(for: Vocabulary.self, inMemory: true)
    }
}
