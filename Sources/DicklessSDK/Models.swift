import Foundation

// MARK: - Moderation

public struct ModerationCategory: Codable, Sendable {
    public let label: String
    public let confidence: Double
    public let flagged: Bool
}

public struct ModerateResponse: Codable, Sendable {
    public let safe: Bool
    public let categories: [ModerationCategory]
    public let overallScore: Double

    enum CodingKeys: String, CodingKey {
        case safe, categories
        case overallScore = "overall_score"
    }
}

// MARK: - PII Redaction

public struct RedactedEntity: Codable, Sendable {
    public let type: String
    public let original: String
    public let start: Int
    public let end: Int
}

public struct RedactResponse: Codable, Sendable {
    public let redacted: String
    public let entities: [RedactedEntity]
    public let entityCount: Int

    enum CodingKeys: String, CodingKey {
        case redacted, entities
        case entityCount = "entity_count"
    }
}

// MARK: - AI Gateway

public struct ChatMessage: Codable, Sendable {
    public let role: String
    public let content: String

    public init(role: String, content: String) {
        self.role = role
        self.content = content
    }
}

public struct ChatRequest: Codable, Sendable {
    public let model: String
    public let messages: [ChatMessage]
    public var provider: String?
    public var temperature: Double?
    public var maxTokens: Int?
    public var stream: Bool?
    public var gatewayMode: String?

    enum CodingKeys: String, CodingKey {
        case model, messages, provider, temperature, stream
        case maxTokens = "max_tokens"
        case gatewayMode = "gateway_mode"
    }

    public init(
        model: String,
        messages: [ChatMessage],
        provider: String? = nil,
        temperature: Double? = nil,
        maxTokens: Int? = nil,
        stream: Bool? = nil,
        gatewayMode: String? = nil
    ) {
        self.model = model
        self.messages = messages
        self.provider = provider
        self.temperature = temperature
        self.maxTokens = maxTokens
        self.stream = stream
        self.gatewayMode = gatewayMode
    }
}

public struct ChatChoice: Codable, Sendable {
    public let message: ChatMessage
    public let finishReason: String?

    enum CodingKeys: String, CodingKey {
        case message
        case finishReason = "finish_reason"
    }
}

public struct ChatUsage: Codable, Sendable {
    public let promptTokens: Int
    public let completionTokens: Int
    public let totalTokens: Int

    enum CodingKeys: String, CodingKey {
        case promptTokens = "prompt_tokens"
        case completionTokens = "completion_tokens"
        case totalTokens = "total_tokens"
    }
}

public struct ChatResponse: Codable, Sendable {
    public let id: String
    public let model: String
    public let provider: String
    public let choices: [ChatChoice]
    public let usage: ChatUsage
}

// MARK: - Prompt Sanitizer

public struct ThreatSpan: Codable, Sendable {
    public let start: Int
    public let end: Int
}

public struct DetectedThreat: Codable, Sendable {
    public let type: String
    public let pattern: String
    public let confidence: Double
    public let span: ThreatSpan?
}

public struct SanitizeResponse: Codable, Sendable {
    public let clean: Bool
    public let sanitized: String
    public let threatScore: Double
    public let threats: [DetectedThreat]

    enum CodingKeys: String, CodingKey {
        case clean, sanitized, threats
        case threatScore = "threat_score"
    }
}

// MARK: - URL Shortener

public struct ShortenResponse: Codable, Sendable {
    public let code: String
    public let shortUrl: String
    public let targetUrl: String
    public let qrCode: String?

    enum CodingKeys: String, CodingKey {
        case code
        case shortUrl = "short_url"
        case targetUrl = "target_url"
        case qrCode = "qr_code"
    }
}

public struct ShortUrlStats: Codable, Sendable {
    public let code: String
    public let targetUrl: String
    public let clicks: Int
    public let createdAt: String

    enum CodingKeys: String, CodingKey {
        case code, clicks
        case targetUrl = "target_url"
        case createdAt = "created_at"
    }
}

// MARK: - Roast

public struct RoastResponse: Codable, Sendable {
    public let roast: String
    public let type: String
    public let severity: String
}

// MARK: - Credits

public struct CreditBalance: Codable, Sendable {
    public let balanceCents: Int
    public let lifetimePurchasedCents: Int
    public let lifetimeUsedCents: Int
    public let lastToppedUp: String?

    enum CodingKeys: String, CodingKey {
        case balanceCents = "balance_cents"
        case lifetimePurchasedCents = "lifetime_purchased_cents"
        case lifetimeUsedCents = "lifetime_used_cents"
        case lastToppedUp = "last_topped_up"
    }
}

public struct CreditTransaction: Codable, Sendable {
    public let id: String
    public let type: String
    public let amountCents: Int
    public let balanceAfterCents: Int
    public let description: String
    public let aiProvider: String?
    public let model: String?
    public let tokensUsed: Int?
    public let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, type, description, model
        case amountCents = "amount_cents"
        case balanceAfterCents = "balance_after_cents"
        case aiProvider = "ai_provider"
        case tokensUsed = "tokens_used"
        case createdAt = "created_at"
    }
}

// MARK: - Validation

public struct ValidateResponse: Codable, Sendable {
    public let valid: Bool
    public let type: String
    public let value: String
    public let errors: [String]
}

// MARK: - OCR

public struct OcrResponse: Codable, Sendable {
    public let text: String
    public let confidence: Double
    public let language: String
    public let pageCount: Int

    enum CodingKeys: String, CodingKey {
        case text, confidence, language
        case pageCount = "page_count"
    }
}

// MARK: - Translation

public struct TranslateResponse: Codable, Sendable {
    public let translatedText: String
    public let detectedLanguage: String
    public let targetLanguage: String
    public let model: String

    enum CodingKeys: String, CodingKey {
        case model
        case translatedText = "translated_text"
        case detectedLanguage = "detected_language"
        case targetLanguage = "target_language"
    }
}

// MARK: - Screenshot

public struct ScreenshotResponse: Codable, Sendable {
    public let image: String
    public let format: String
    public let width: Int
    public let height: Int
    public let url: String
}

// MARK: - Sentiment Analysis

public struct SentimentResponse: Codable, Sendable {
    public let sentiment: String
    public let score: Double
    public let positive: Double
    public let negative: Double
    public let neutral: Double
}

// MARK: - Summarization

public struct SummarizeResponse: Codable, Sendable {
    public let summary: String
    public let originalLength: Int
    public let summaryLength: Int
    public let format: String

    enum CodingKeys: String, CodingKey {
        case summary, format
        case originalLength = "original_length"
        case summaryLength = "summary_length"
    }
}

// MARK: - Internal Request Bodies

struct RedactRequest: Encodable {
    let text: String
    let entities: [String]?
}

struct SanitizeRequest: Encodable {
    let prompt: String
    let strict: Bool
}

struct RoastRequest: Encodable {
    let text: String
    let type: String
    let severity: String
}

struct ModerateTextRequest: Encodable {
    let text: String
}

struct ModerateImageRequest: Encodable {
    let image: String
    let format: String?
}

struct ShortenRequest: Encodable {
    let url: String
    let customCode: String?

    enum CodingKeys: String, CodingKey {
        case url
        case customCode = "custom_code"
    }
}

struct ValidateRequest: Encodable {
    let type: String
    let value: String
    let deep: Bool?
}

struct OcrRequest: Encodable {
    let image: String
    let format: String?
    let language: String?
}

struct TranslateRequest: Encodable {
    let text: String
    let to: String
    let from: String?
    let model: String?
}

struct ScreenshotRequest: Encodable {
    let url: String
    let format: String?
    let width: Int?
    let height: Int?
    let fullPage: Bool?
    let waitFor: Int?

    enum CodingKeys: String, CodingKey {
        case url, format, width, height, waitFor
        case fullPage = "fullPage"
    }
}

struct SentimentRequest: Encodable {
    let text: String
    let granularity: String?
}

struct SummarizeRequest: Encodable {
    let text: String?
    let url: String?
    let maxLength: Int?
    let format: String?

    enum CodingKeys: String, CodingKey {
        case text, url, format
        case maxLength = "maxLength"
    }
}

// MARK: - Internal API Envelope

struct ApiResponse<T: Decodable>: Decodable {
    let success: Bool
    let data: T?
    let error: ApiError?
}

struct ApiError: Decodable {
    let code: String
    let message: String
}
