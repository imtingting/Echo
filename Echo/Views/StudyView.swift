import SwiftData
import SwiftUI

struct StudyView: View {
    enum Section: String, CaseIterable, Identifiable {
        case vocabulary = "词汇本"
        case review = "复习"

        var id: String { rawValue }
    }

    @Query private var vocabulary: [Vocabulary]
    @State private var selectedSection: Section = .vocabulary

    private var dueCount: Int {
        let now = Date()
        return vocabulary.filter { $0.nextReviewAt <= now }.count
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("学习")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.echoText)

                    Text("沉淀表达，按节奏复习")
                        .font(.callout)
                        .foregroundStyle(Color.secondary)
                }

                HStack(spacing: 12) {
                    StudyMetricCard(title: "词汇", value: "\(vocabulary.count)", systemImage: "book")
                    StudyMetricCard(title: "待复习", value: "\(dueCount)", systemImage: "checkmark.circle")
                }

                Picker("学习模块", selection: $selectedSection) {
                    ForEach(Section.allCases) { section in
                        Text(section.rawValue).tag(section)
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)
            .padding(.bottom, 12)
            .background(Color.echoBackground)

            Group {
                switch selectedSection {
                case .vocabulary:
                    VocabularyView()
                case .review:
                    ReviewView()
                }
            }
        }
        .background(Color.echoBackground)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct StudyMetricCard: View {
    var title: String
    var value: String
    var systemImage: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.headline)
                .foregroundStyle(Color.echoPurple)
                .frame(width: 30, height: 30)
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
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.black.opacity(0.05))
        }
    }
}

struct StudyView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            StudyView()
        }
        .modelContainer(for: [Vocabulary.self, SavedJournal.self], inMemory: true)
    }
}
