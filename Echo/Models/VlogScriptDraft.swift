import Foundation

struct VlogScriptDraft: Identifiable, Hashable {
    let id: UUID
    var sourceJournal: String
    var casualText: String
    var nativeText: String
    var advancedText: String
    var recommendedVocabulary: [RecommendedVocabulary]

    init(
        id: UUID = UUID(),
        sourceJournal: String,
        casualText: String,
        nativeText: String,
        advancedText: String,
        recommendedVocabulary: [RecommendedVocabulary]
    ) {
        self.id = id
        self.sourceJournal = sourceJournal
        self.casualText = casualText
        self.nativeText = nativeText
        self.advancedText = advancedText
        self.recommendedVocabulary = recommendedVocabulary
    }

    static func mock(from journal: String) -> VlogScriptDraft {
        VlogScriptDraft(
            sourceJournal: journal,
            casualText: """
            Today was a pretty busy but productive day. I started by talking through what happened in Chinese, and now I am turning it into a simple English vlog script. It feels good to capture the day and practice a few useful phrases at the same time.
            """,
            nativeText: """
            Today was one of those packed but satisfying days. I talked through everything that happened, cleaned it up into English, and now it sounds much more like something I could say naturally in a vlog.
            """,
            advancedText: """
            Today felt full, but genuinely worthwhile. After reflecting on the day in Chinese, I transformed the details into a more polished English vlog script, which helped me notice useful expressions I can actually reuse.
            """,
            recommendedVocabulary: [
                RecommendedVocabulary(
                    word: "productive",
                    meaning: "高效的；有成果的",
                    exampleSentence: "Today was busy but productive."
                ),
                RecommendedVocabulary(
                    word: "talk through",
                    meaning: "详细说一遍；梳理",
                    exampleSentence: "I talked through everything that happened today."
                ),
                RecommendedVocabulary(
                    word: "polished",
                    meaning: "更精炼的；更自然的",
                    exampleSentence: "The script sounds more polished now."
                )
            ]
        )
    }
}

struct RecommendedVocabulary: Identifiable, Hashable, Codable {
    let id: UUID
    var word: String
    var meaning: String
    var exampleSentence: String

    init(id: UUID = UUID(), word: String, meaning: String, exampleSentence: String) {
        self.id = id
        self.word = word
        self.meaning = meaning
        self.exampleSentence = exampleSentence
    }
}
