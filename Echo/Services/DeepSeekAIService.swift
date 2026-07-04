import Foundation

struct DeepSeekAIService: AIService {
    private let configuration: AIServiceConfiguration
    private let urlSession: URLSession
    private let decoder = JSONDecoder()

    init(
        configuration: AIServiceConfiguration = .deepSeekDefault,
        urlSession: URLSession = .shared
    ) {
        self.configuration = configuration
        self.urlSession = urlSession
    }

    func generateScript(from journal: String) async throws -> VlogScriptDraft {
        let apiKey = configuration.apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !apiKey.isEmpty else {
            throw AIServiceError.missingAPIKey
        }

        guard let url = URL(string: configuration.baseURL.appendingPathComponent("chat/completions")) else {
            throw AIServiceError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 60
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(chatRequest(for: journal))

        let (data, response) = try await urlSession.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIServiceError.invalidResponse
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            let message = decodeErrorMessage(from: data)
            throw AIServiceError.server(statusCode: httpResponse.statusCode, message: message)
        }

        let completion = try decoder.decode(DeepSeekChatCompletionResponse.self, from: data)
        guard let content = completion.choices.first?.message.content?.trimmingCharacters(in: .whitespacesAndNewlines),
              !content.isEmpty else {
            throw AIServiceError.emptyResponse
        }

        let scriptResponse = try decodeScriptResponse(from: content)
        return scriptResponse.toDraft(sourceJournal: journal)
    }

    func explainExpression(_ expression: String) async throws -> DictionaryEntry {
        let apiKey = configuration.apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !apiKey.isEmpty else {
            throw AIServiceError.missingAPIKey
        }

        guard let url = URL(string: configuration.baseURL.appendingPathComponent("chat/completions")) else {
            throw AIServiceError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 40
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(dictionaryChatRequest(for: expression))

        let (data, response) = try await urlSession.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIServiceError.invalidResponse
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            let message = decodeErrorMessage(from: data)
            throw AIServiceError.server(statusCode: httpResponse.statusCode, message: message)
        }

        let completion = try decoder.decode(DeepSeekChatCompletionResponse.self, from: data)
        guard let content = completion.choices.first?.message.content?.trimmingCharacters(in: .whitespacesAndNewlines),
              !content.isEmpty else {
            throw AIServiceError.emptyResponse
        }

        let lookupResponse = try decodeDictionaryResponse(from: content)
        return lookupResponse.toEntry(fallbackExpression: expression)
    }
}

private extension DeepSeekAIService {
    func dictionaryChatRequest(for expression: String) -> DeepSeekChatCompletionRequest {
        DeepSeekChatCompletionRequest(
            model: configuration.model,
            messages: [
                DeepSeekMessage(
                    role: "system",
                    content: """
                    You are a concise English-Chinese dictionary for Chinese native speakers.

                    Explain the selected English word or expression.

                    Return valid JSON only. Do not include markdown, code fences, comments, or extra text.
                    The JSON object must exactly use this shape:
                    {
                      "word": "string",
                      "phonetic": "string",
                      "definition": "short English definition",
                      "translation": "简洁中文释义，可包含词性",
                      "exampleSentence": "one natural English example sentence"
                    }

                    Requirements:
                    1. Keep the Chinese translation concise and useful.
                    2. If the expression is a phrase, explain the phrase as a whole.
                    3. If phonetic is uncertain for a phrase, return an empty string.
                    4. Do not over-explain context.
                    """
                ),
                DeepSeekMessage(
                    role: "user",
                    content: expression
                )
            ],
            responseFormat: DeepSeekResponseFormat(type: "json_object"),
            thinking: DeepSeekThinking(type: "disabled"),
            temperature: 0.2,
            maxTokens: 500
        )
    }

    func chatRequest(for journal: String) -> DeepSeekChatCompletionRequest {
        DeepSeekChatCompletionRequest(
            model: configuration.model,
            messages: [
                DeepSeekMessage(
                    role: "system",
                    content: """
                    You are an English speaking coach for Chinese native speakers.

                    Transform the user's Chinese daily journal into natural English vlog-style scripts.

                    Return valid JSON only. Do not include markdown, code fences, comments, or extra text.
                    The JSON object must exactly use this shape:
                    {
                      "casual": "string",
                      "native": "string",
                      "advanced": "string",
                      "recommendedVocabulary": [
                        {
                          "word": "string",
                          "meaning": "Chinese meaning",
                          "exampleSentence": "English example sentence"
                        }
                      ]
                    }

                    Requirements:
                    1. Generate three versions:
                       - casual: simple and natural daily vlog style
                       - native: idiomatic native-speaker style
                       - advanced: richer vocabulary but still natural
                    2. Keep the meaning faithful to the user's original diary.
                    3. Do not make up major events.
                    4. Extract 5-10 useful vocabulary items or expressions.
                    5. Keep each script concise enough for a short vlog.
                    """
                ),
                DeepSeekMessage(
                    role: "user",
                    content: """
                    User journal:
                    \(journal)
                    """
                )
            ],
            responseFormat: DeepSeekResponseFormat(type: "json_object"),
            thinking: DeepSeekThinking(type: "disabled"),
            temperature: 0.7,
            maxTokens: 1800
        )
    }

    func decodeScriptResponse(from content: String) throws -> AIScriptResponse {
        let jsonText = cleanedJSONText(from: content)
        guard let data = jsonText.data(using: .utf8) else {
            throw AIServiceError.invalidJSON
        }

        do {
            return try decoder.decode(AIScriptResponse.self, from: data)
        } catch {
            throw AIServiceError.invalidJSON
        }
    }

    func decodeDictionaryResponse(from content: String) throws -> AIDictionaryResponse {
        let jsonText = cleanedJSONText(from: content)
        guard let data = jsonText.data(using: .utf8) else {
            throw AIServiceError.invalidJSON
        }

        do {
            return try decoder.decode(AIDictionaryResponse.self, from: data)
        } catch {
            throw AIServiceError.invalidJSON
        }
    }

    func cleanedJSONText(from content: String) -> String {
        if let start = content.firstIndex(of: "{"),
           let end = content.lastIndex(of: "}"),
           start <= end {
            return String(content[start...end])
        }

        return content
    }

    func decodeErrorMessage(from data: Data) -> String {
        if let apiError = try? decoder.decode(DeepSeekErrorResponse.self, from: data) {
            return apiError.error.message
        }

        return String(data: data, encoding: .utf8) ?? "Unknown error"
    }
}

struct AIServiceConfiguration {
    var apiKey: String
    var baseURL: String
    var model: String

    static var deepSeekDefault: AIServiceConfiguration {
        let environment = ProcessInfo.processInfo.environment
        return AIServiceConfiguration(
            apiKey: environment["DEEPSEEK_API_KEY"] ?? environment["AI_API_KEY"] ?? "",
            baseURL: environment["DEEPSEEK_BASE_URL"] ?? environment["AI_BASE_URL"] ?? "https://api.deepseek.com",
            model: environment["DEEPSEEK_MODEL"] ?? environment["AI_MODEL"] ?? "deepseek-v4-flash"
        )
    }
}

private extension String {
    func appendingPathComponent(_ pathComponent: String) -> String {
        trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            + "/"
            + pathComponent.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }
}

private struct DeepSeekChatCompletionRequest: Encodable {
    var model: String
    var messages: [DeepSeekMessage]
    var responseFormat: DeepSeekResponseFormat
    var thinking: DeepSeekThinking
    var temperature: Double
    var maxTokens: Int

    enum CodingKeys: String, CodingKey {
        case model
        case messages
        case responseFormat = "response_format"
        case thinking
        case temperature
        case maxTokens = "max_tokens"
    }
}

private struct DeepSeekMessage: Encodable {
    var role: String
    var content: String
}

private struct DeepSeekResponseFormat: Encodable {
    var type: String
}

private struct DeepSeekThinking: Encodable {
    var type: String
}

private struct DeepSeekChatCompletionResponse: Decodable {
    var choices: [Choice]

    struct Choice: Decodable {
        var message: Message
    }

    struct Message: Decodable {
        var content: String?
    }
}

private struct DeepSeekErrorResponse: Decodable {
    var error: APIError

    struct APIError: Decodable {
        var message: String
    }
}

private struct AIScriptResponse: Decodable {
    var casual: String
    var native: String
    var advanced: String
    var recommendedVocabulary: [AIVocabulary]

    func toDraft(sourceJournal: String) -> VlogScriptDraft {
        VlogScriptDraft(
            sourceJournal: sourceJournal,
            casualText: casual,
            nativeText: native,
            advancedText: advanced,
            recommendedVocabulary: recommendedVocabulary.map {
                RecommendedVocabulary(
                    word: $0.word,
                    meaning: $0.meaning,
                    exampleSentence: $0.exampleSentence
                )
            }
        )
    }
}

private struct AIVocabulary: Decodable {
    var word: String
    var meaning: String
    var exampleSentence: String
}

private struct AIDictionaryResponse: Decodable {
    var word: String
    var phonetic: String
    var definition: String
    var translation: String
    var exampleSentence: String

    func toEntry(fallbackExpression: String) -> DictionaryEntry {
        let displayWord = word.trimmingCharacters(in: .whitespacesAndNewlines)
        return DictionaryEntry(
            word: displayWord.isEmpty ? fallbackExpression : displayWord,
            normalizedWord: fallbackExpression.dictionaryLookupKey,
            phonetic: phonetic,
            definition: [definition, exampleSentence]
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
                .joined(separator: "\n"),
            translation: translation,
            pos: ""
        )
    }
}
