import Foundation
import SwiftData

@Model
final class SavedJournal {
    var sourceJournal: String
    var casualText: String
    var nativeText: String
    var advancedText: String
    var recommendedVocabularyData: Data
    var createdAt: Date
    var savedAt: Date

    init(
        sourceJournal: String,
        casualText: String,
        nativeText: String,
        advancedText: String,
        recommendedVocabulary: [RecommendedVocabulary],
        createdAt: Date = .now,
        savedAt: Date = .now
    ) {
        self.sourceJournal = sourceJournal
        self.casualText = casualText
        self.nativeText = nativeText
        self.advancedText = advancedText
        self.recommendedVocabularyData = (try? JSONEncoder().encode(recommendedVocabulary)) ?? Data()
        self.createdAt = createdAt
        self.savedAt = savedAt
    }

    var recommendedVocabulary: [RecommendedVocabulary] {
        (try? JSONDecoder().decode([RecommendedVocabulary].self, from: recommendedVocabularyData)) ?? []
    }

    func toDraft() -> VlogScriptDraft {
        VlogScriptDraft(
            sourceJournal: sourceJournal,
            casualText: casualText,
            nativeText: nativeText,
            advancedText: advancedText,
            recommendedVocabulary: recommendedVocabulary
        )
    }
}
