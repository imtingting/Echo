import Foundation
import SQLite3

struct LocalDictionaryService {
    enum DictionaryError: Error {
        case missingDatabase
    }

    private let databaseURL: URL

    init(databaseURL: URL? = Bundle.main.url(forResource: "echo_dictionary", withExtension: "sqlite")) throws {
        guard let databaseURL else {
            throw DictionaryError.missingDatabase
        }

        self.databaseURL = databaseURL
    }

    func lookup(_ expression: String) -> DictionaryEntry? {
        let key = expression.dictionaryLookupKey
        guard !key.isEmpty else { return nil }

        return lookupExact(key)
    }

    private func lookupExact(_ key: String) -> DictionaryEntry? {
        var database: OpaquePointer?
        guard sqlite3_open_v2(databaseURL.path, &database, SQLITE_OPEN_READONLY, nil) == SQLITE_OK else {
            return nil
        }
        defer { sqlite3_close(database) }

        let sql = """
        SELECT word, normalized_word, phonetic, definition, translation, pos
        FROM dictionary_entries
        WHERE normalized_word = ?
        LIMIT 1
        """

        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(database, sql, -1, &statement, nil) == SQLITE_OK else {
            return nil
        }
        defer { sqlite3_finalize(statement) }

        sqlite3_bind_text(statement, 1, key, -1, SQLITE_TRANSIENT)

        guard sqlite3_step(statement) == SQLITE_ROW else {
            return nil
        }

        return DictionaryEntry(
            word: stringValue(statement, index: 0),
            normalizedWord: stringValue(statement, index: 1),
            phonetic: stringValue(statement, index: 2),
            definition: stringValue(statement, index: 3),
            translation: stringValue(statement, index: 4),
            pos: stringValue(statement, index: 5)
        )
    }

    private func stringValue(_ statement: OpaquePointer?, index: Int32) -> String {
        guard let cString = sqlite3_column_text(statement, index) else {
            return ""
        }

        return String(cString: cString)
    }
}

private let SQLITE_TRANSIENT = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

extension String {
    var dictionaryLookupKey: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: ".,!?;:\"“”‘’()[]{}"))
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
    }

    var isLookupEligibleExpression: Bool {
        let key = dictionaryLookupKey
        guard !key.isEmpty else { return false }

        let words = key.split(separator: " ")
        guard (1...6).contains(words.count) else { return false }

        return key.range(of: #"^[a-z][a-z' .-]*$"#, options: .regularExpression) != nil
    }
}
