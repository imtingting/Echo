import Foundation
import SwiftData

@Model
final class Vocabulary {
    var word: String
    var meaning: String
    var exampleSentence: String
    var sourceText: String
    var createdAt: Date
    var masteryScore: Int
    var nextReviewAt: Date
    var reviewCount: Int

    init(
        word: String,
        meaning: String,
        exampleSentence: String,
        sourceText: String,
        createdAt: Date = .now,
        masteryScore: Int = 0,
        nextReviewAt: Date = .now,
        reviewCount: Int = 0
    ) {
        self.word = word
        self.meaning = meaning
        self.exampleSentence = exampleSentence
        self.sourceText = sourceText
        self.createdAt = createdAt
        self.masteryScore = masteryScore
        self.nextReviewAt = nextReviewAt
        self.reviewCount = reviewCount
    }
}
