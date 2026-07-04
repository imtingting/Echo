import Foundation

struct DictionaryEntry: Identifiable, Equatable {
    var id: String { normalizedWord }
    var word: String
    var normalizedWord: String
    var phonetic: String
    var definition: String
    var translation: String
    var pos: String
}

struct LookupSelection: Identifiable, Equatable {
    var id = UUID()
    var expression: String
    var entry: DictionaryEntry?
    var isLoadingAI = false
    var errorMessage: String?
}
