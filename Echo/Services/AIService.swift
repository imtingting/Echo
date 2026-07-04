import Foundation

protocol AIService {
    func generateScript(from journal: String) async throws -> VlogScriptDraft
}

enum AIServiceError: LocalizedError {
    case missingAPIKey
    case invalidURL
    case invalidResponse
    case emptyResponse
    case server(statusCode: Int, message: String)
    case invalidJSON

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            "没有找到 DeepSeek API key。请在 Xcode Scheme 的环境变量里设置 DEEPSEEK_API_KEY。"
        case .invalidURL:
            "AI 服务地址无效。"
        case .invalidResponse:
            "AI 服务返回了无法识别的响应。"
        case .emptyResponse:
            "AI 没有返回脚本内容，请重试。"
        case .server(let statusCode, let message):
            "AI 服务请求失败（\(statusCode)）：\(message)"
        case .invalidJSON:
            "AI 返回的 JSON 格式不符合预期，请重试。"
        }
    }
}

