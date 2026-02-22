import Foundation

public final class DicklessClient: @unchecked Sendable {
    private let apiKey: String
    private let baseURL: String
    private let defaultGatewayMode: String?
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    /// Creates a new DicklessClient.
    ///
    /// - Parameters:
    ///   - apiKey: Your dickless.io API key.
    ///   - baseURL: Base URL for the API. Defaults to `https://dickless.io`.
    ///   - defaultGatewayMode: Default gateway mode applied to all chat requests (e.g. `"fallback"`, `"loadbalance"`).
    public init(
        apiKey: String,
        baseURL: String = "https://dickless.io",
        defaultGatewayMode: String? = nil
    ) {
        self.apiKey = apiKey
        self.baseURL = baseURL
        self.defaultGatewayMode = defaultGatewayMode
        self.session = URLSession.shared
        self.decoder = JSONDecoder()
        self.encoder = JSONEncoder()
    }

    // MARK: - Internal HTTP

    private func request<T: Decodable>(
        _ method: String,
        path: String,
        body: (any Encodable)? = nil
    ) async throws -> T {
        guard let url = URL(string: "\(baseURL)\(path)") else {
            throw DicklessError.api(code: "INVALID_URL", message: "Could not construct URL for path: \(path)")
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = method
        urlRequest.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let body = body {
            do {
                urlRequest.httpBody = try encoder.encode(AnyEncodable(body))
            } catch {
                throw DicklessError.decoding(error)
            }
        }

        let data: Data

        do {
            (data, _) = try await session.data(for: urlRequest)
        } catch {
            throw DicklessError.network(error)
        }

        let apiResponse: ApiResponse<T>
        do {
            apiResponse = try decoder.decode(ApiResponse<T>.self, from: data)
        } catch {
            throw DicklessError.decoding(error)
        }

        if let apiError = apiResponse.error, !apiResponse.success {
            throw DicklessError.api(code: apiError.code, message: apiError.message)
        }

        guard let result = apiResponse.data else {
            throw DicklessError.api(
                code: "NO_DATA",
                message: "API returned success but no data"
            )
        }

        return result
    }

    // MARK: - Content Moderation

    /// Moderate text content for policy violations.
    ///
    /// - Parameter text: The text to moderate.
    /// - Returns: A `ModerateResponse` with safety results and category scores.
    public func moderateText(_ text: String) async throws -> ModerateResponse {
        try await request("POST", path: "/api/v1/moderate/text", body: ModerateTextRequest(text: text))
    }

    /// Moderate an image for policy violations.
    ///
    /// - Parameters:
    ///   - image: A URL or base64-encoded image string.
    ///   - format: Optional image format hint (e.g. `"png"`, `"jpeg"`).
    /// - Returns: A `ModerateResponse` with safety results and category scores.
    public func moderateImage(_ image: String, format: String? = nil) async throws -> ModerateResponse {
        try await request("POST", path: "/api/v1/moderate/image", body: ModerateImageRequest(image: image, format: format))
    }

    // MARK: - PII Redaction

    /// Redact personally identifiable information from text.
    ///
    /// - Parameters:
    ///   - text: The text to redact.
    ///   - entities: Optional list of entity types to redact (e.g. `["email", "phone"]`).
    /// - Returns: A `RedactResponse` with the redacted text and detected entities.
    public func redact(_ text: String, entities: [String]? = nil) async throws -> RedactResponse {
        try await request("POST", path: "/api/v1/redact", body: RedactRequest(text: text, entities: entities))
    }

    // MARK: - AI Gateway

    /// Send a chat completion request through the AI gateway.
    ///
    /// - Parameter request: A `ChatRequest` describing the model, messages, and options.
    /// - Returns: A `ChatResponse` with the model's reply, usage stats, and provider info.
    public func chat(_ request: ChatRequest) async throws -> ChatResponse {
        var req = request
        if req.gatewayMode == nil, let mode = defaultGatewayMode {
            req = ChatRequest(
                model: req.model,
                messages: req.messages,
                provider: req.provider,
                temperature: req.temperature,
                maxTokens: req.maxTokens,
                stream: req.stream,
                gatewayMode: mode
            )
        }
        return try await self.request("POST", path: "/api/v1/ai/chat", body: req)
    }

    // MARK: - Credits

    /// Retrieve the current credit balance.
    ///
    /// - Returns: A `CreditBalance` with current and lifetime credit info.
    public func getCreditBalance() async throws -> CreditBalance {
        try await request("GET", path: "/api/v1/ai/manage/credits/balance")
    }

    /// Retrieve recent credit transactions.
    ///
    /// - Returns: An array of `CreditTransaction` records.
    public func getCreditTransactions() async throws -> [CreditTransaction] {
        try await request("GET", path: "/api/v1/ai/manage/credits/transactions")
    }

    // MARK: - Prompt Sanitizer

    /// Sanitize a prompt for injection attacks and other threats.
    ///
    /// - Parameters:
    ///   - prompt: The prompt text to sanitize.
    ///   - strict: Enable strict mode for more aggressive threat detection.
    /// - Returns: A `SanitizeResponse` with the sanitized text and detected threats.
    public func sanitize(_ prompt: String, strict: Bool = false) async throws -> SanitizeResponse {
        try await request("POST", path: "/api/v1/sanitize", body: SanitizeRequest(prompt: prompt, strict: strict))
    }

    // MARK: - URL Shortener

    /// Shorten a URL.
    ///
    /// - Parameters:
    ///   - url: The target URL to shorten.
    ///   - customCode: Optional custom short code.
    /// - Returns: A `ShortenResponse` with the short URL and metadata.
    public func shorten(_ url: String, customCode: String? = nil) async throws -> ShortenResponse {
        try await request("POST", path: "/api/v1/shorten", body: ShortenRequest(url: url, customCode: customCode))
    }

    /// Get analytics for a shortened URL.
    ///
    /// - Parameter code: The short URL code.
    /// - Returns: A `ShortUrlStats` with click count and metadata.
    public func getShortUrlStats(_ code: String) async throws -> ShortUrlStats {
        try await request("GET", path: "/api/v1/shorten/\(code)/stats")
    }

    // MARK: - Validation

    /// Validate a value against a given type.
    ///
    /// - Parameters:
    ///   - type: The validation type (e.g. `"email"`, `"url"`, `"phone"`).
    ///   - value: The value to validate.
    ///   - deep: Optional deep validation flag.
    /// - Returns: A `ValidateResponse` with validation results.
    public func validate(_ type: String, value: String, deep: Bool? = nil) async throws -> ValidateResponse {
        try await request("POST", path: "/api/v1/validate", body: ValidateRequest(type: type, value: value, deep: deep))
    }

    // MARK: - OCR

    /// Extract text from an image using OCR.
    ///
    /// - Parameters:
    ///   - image: A URL or base64-encoded image string.
    ///   - format: Optional image format hint (e.g. `"png"`, `"jpeg"`).
    ///   - language: Optional language hint.
    /// - Returns: An `OcrResponse` with extracted text and metadata.
    public func ocr(_ image: String, format: String? = nil, language: String? = nil) async throws -> OcrResponse {
        try await request("POST", path: "/api/v1/ocr", body: OcrRequest(image: image, format: format, language: language))
    }

    // MARK: - Translation

    /// Translate text to a target language.
    ///
    /// - Parameters:
    ///   - text: The text to translate.
    ///   - to: Target language code (e.g. `"es"`, `"fr"`, `"de"`).
    ///   - from: Optional source language code. Pass `nil` for auto-detection.
    ///   - model: Optional translation model.
    /// - Returns: A `TranslateResponse` with the translated text.
    public func translate(_ text: String, to: String, from: String? = nil, model: String? = nil) async throws -> TranslateResponse {
        try await request("POST", path: "/api/v1/translate", body: TranslateRequest(text: text, to: to, from: from, model: model))
    }

    // MARK: - Screenshot

    /// Capture a screenshot of a web page.
    ///
    /// - Parameters:
    ///   - url: The URL to capture.
    ///   - format: Optional image format (e.g. `"png"`, `"jpeg"`).
    ///   - width: Optional viewport width.
    ///   - height: Optional viewport height.
    ///   - fullPage: Optional full-page capture flag.
    ///   - waitFor: Optional wait time in milliseconds.
    /// - Returns: A `ScreenshotResponse` with the captured image.
    public func screenshot(
        _ url: String,
        format: String? = nil,
        width: Int? = nil,
        height: Int? = nil,
        fullPage: Bool? = nil,
        waitFor: Int? = nil
    ) async throws -> ScreenshotResponse {
        try await request(
            "POST",
            path: "/api/v1/screenshot",
            body: ScreenshotRequest(url: url, format: format, width: width, height: height, fullPage: fullPage, waitFor: waitFor)
        )
    }

    // MARK: - Sentiment Analysis

    /// Analyse text for sentiment.
    ///
    /// - Parameters:
    ///   - text: The text to analyse.
    ///   - granularity: Optional granularity (e.g. `"sentence"`, `"paragraph"`).
    /// - Returns: A `SentimentResponse` with sentiment scores.
    public func sentiment(_ text: String, granularity: String? = nil) async throws -> SentimentResponse {
        try await request("POST", path: "/api/v1/sentiment", body: SentimentRequest(text: text, granularity: granularity))
    }

    // MARK: - Summarization

    /// Summarize text or a web page.
    ///
    /// - Parameters:
    ///   - text: Optional text to summarize.
    ///   - url: Optional URL to summarize.
    ///   - maxLength: Optional maximum summary length.
    ///   - format: Optional output format.
    /// - Returns: A `SummarizeResponse` with the summary.
    public func summarize(
        text: String? = nil,
        url: String? = nil,
        maxLength: Int? = nil,
        format: String? = nil
    ) async throws -> SummarizeResponse {
        try await request(
            "POST",
            path: "/api/v1/summarize",
            body: SummarizeRequest(text: text, url: url, maxLength: maxLength, format: format)
        )
    }

    // MARK: - Roast

    /// Generate a roast.
    ///
    /// - Parameters:
    ///   - text: The text or topic to roast.
    ///   - type: Roast type (e.g. `"general"`, `"code"`, `"resume"`). Defaults to `"general"`.
    ///   - severity: Roast severity (e.g. `"mild"`, `"medium"`, `"brutal"`). Defaults to `"brutal"`.
    /// - Returns: A `RoastResponse` with the generated roast.
    public func roast(
        _ text: String,
        type: String = "general",
        severity: String = "brutal"
    ) async throws -> RoastResponse {
        try await request(
            "POST",
            path: "/api/v1/roast",
            body: RoastRequest(text: text, type: type, severity: severity)
        )
    }
}

// MARK: - AnyEncodable Helper

/// Type-erased Encodable wrapper to allow encoding heterogeneous dictionaries.
private struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void

    init(_ wrapped: any Encodable) {
        self._encode = { encoder in
            try wrapped.encode(to: encoder)
        }
    }

    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}
