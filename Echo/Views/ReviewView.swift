import SwiftData
import SwiftUI

struct ReviewView: View {
    @Query(sort: \Vocabulary.nextReviewAt, order: .forward) private var vocabulary: [Vocabulary]
    @State private var reviewQueue: [Vocabulary] = []
    @State private var currentIndex = 0
    @State private var isAnswerVisible = false
    @State private var completedCount = 0

    private var dueVocabulary: [Vocabulary] {
        let now = Date()
        return vocabulary.filter { $0.nextReviewAt <= now }
    }

    private var currentVocabulary: Vocabulary? {
        guard currentIndex < reviewQueue.count else { return nil }
        return reviewQueue[currentIndex]
    }

    var body: some View {
        Group {
            if vocabulary.isEmpty {
                emptyVocabularyState
            } else if let currentVocabulary {
                reviewContent(for: currentVocabulary)
            } else {
                completedState
            }
        }
        .background(Color.echoBackground)
        .onAppear {
            resetReviewQueue()
        }
    }
}

private extension ReviewView {
    func reviewContent(for vocabulary: Vocabulary) -> some View {
        VStack(spacing: 22) {
            progressHeader

            Spacer(minLength: 10)

            FlashcardView(vocabulary: vocabulary, isAnswerVisible: isAnswerVisible)

            Spacer(minLength: 10)

            if isAnswerVisible {
                ratingControls(for: vocabulary)
            } else {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isAnswerVisible = true
                    }
                } label: {
                    Label("显示答案", systemImage: "eye")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                }
                .buttonStyle(.borderedProminent)
                .tint(.echoPurple)
            }
        }
        .padding(22)
    }

    var progressHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("今日复习")
                    .font(.headline)
                    .foregroundStyle(Color.echoText)

                Text("\(completedCount) 已完成 / \(reviewQueue.count) 到期")
                    .font(.footnote)
                    .foregroundStyle(Color.secondary)
            }

            Spacer()

            Text("\(min(currentIndex + 1, reviewQueue.count))/\(reviewQueue.count)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.echoPurple)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.echoPurple.opacity(0.12))
                .clipShape(Capsule())
        }
    }

    func ratingControls(for vocabulary: Vocabulary) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                reviewButton(.again, for: vocabulary)
                reviewButton(.hard, for: vocabulary)
            }

            HStack(spacing: 10) {
                reviewButton(.good, for: vocabulary)
                reviewButton(.easy, for: vocabulary)
            }
        }
    }

    func reviewButton(_ rating: ReviewRating, for vocabulary: Vocabulary) -> some View {
        Button {
            submit(rating, for: vocabulary)
        } label: {
            VStack(spacing: 4) {
                Text(rating.title)
                    .font(.headline)

                Text(rating.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 58)
        }
        .buttonStyle(.bordered)
        .tint(rating.tint)
    }

    var emptyVocabularyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "star")
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(Color.echoPurple)

            Text("还没有可复习的词")
                .font(.title3.bold())
                .foregroundStyle(Color.echoText)

            Text("先在 AI 脚本页收藏推荐词汇，再回到这里开始 Flashcard 复习。")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.secondary)
                .padding(.horizontal, 34)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    var completedState: some View {
        VStack(spacing: 18) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 52, weight: .semibold))
                .foregroundStyle(Color.echoPurple)

            Text("今日复习完成")
                .font(.title2.bold())
                .foregroundStyle(Color.echoText)

            Text("你已经处理完所有到期词汇。新的复习会按掌握情况自动安排。")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.secondary)
                .padding(.horizontal, 34)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    func submit(_ rating: ReviewRating, for vocabulary: Vocabulary) {
        vocabulary.masteryScore = min(100, max(0, vocabulary.masteryScore + rating.masteryDelta))
        vocabulary.nextReviewAt = Calendar.current.date(
            byAdding: .day,
            value: rating.intervalInDays,
            to: Date()
        ) ?? Date()
        vocabulary.reviewCount += 1

        withAnimation(.easeInOut(duration: 0.2)) {
            completedCount += 1
            isAnswerVisible = false
            currentIndex += 1
        }
    }

    func resetReviewQueue() {
        reviewQueue = dueVocabulary
        currentIndex = 0
        completedCount = 0
        isAnswerVisible = false
    }
}

private struct FlashcardView: View {
    let vocabulary: Vocabulary
    let isAnswerVisible: Bool

    var body: some View {
        VStack(spacing: 22) {
            Text(vocabulary.word)
                .font(.system(size: 38, weight: .bold, design: .rounded))
                .foregroundStyle(Color.echoText)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)

            if isAnswerVisible {
                VStack(spacing: 16) {
                    Text(vocabulary.meaning)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Color.echoPurple)
                        .multilineTextAlignment(.center)

                    Divider()

                    Text(vocabulary.exampleSentence)
                        .font(.body)
                        .lineSpacing(4)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color.secondary)
                }
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            } else {
                Text("先回想释义和例句，再显示答案")
                    .font(.body)
                    .foregroundStyle(Color.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(26)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 320)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.black.opacity(0.06))
        }
    }
}

private enum ReviewRating {
    case again
    case hard
    case good
    case easy

    var title: String {
        switch self {
        case .again:
            "Again"
        case .hard:
            "Hard"
        case .good:
            "Good"
        case .easy:
            "Easy"
        }
    }

    var subtitle: String {
        switch self {
        case .again:
            "明天"
        case .hard:
            "3 天后"
        case .good:
            "7 天后"
        case .easy:
            "14 天后"
        }
    }

    var masteryDelta: Int {
        switch self {
        case .again:
            -10
        case .hard:
            5
        case .good:
            10
        case .easy:
            20
        }
    }

    var intervalInDays: Int {
        switch self {
        case .again:
            1
        case .hard:
            3
        case .good:
            7
        case .easy:
            14
        }
    }

    var tint: Color {
        switch self {
        case .again:
            .red
        case .hard:
            .orange
        case .good:
            .echoPurple
        case .easy:
            .green
        }
    }
}

struct ReviewView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ReviewView()
        }
        .modelContainer(for: Vocabulary.self, inMemory: true)
    }
}
