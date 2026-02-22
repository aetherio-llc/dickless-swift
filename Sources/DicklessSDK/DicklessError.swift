import Foundation

public enum DicklessError: Error, LocalizedError {
    case api(code: String, message: String)
    case network(Error)
    case decoding(Error)

    public var errorDescription: String? {
        switch self {
        case .api(let code, let message):
            return "API error (\(code)): \(message)"
        case .network(let error):
            return "Network error: \(error.localizedDescription)"
        case .decoding(let error):
            return "Decoding error: \(error.localizedDescription)"
        }
    }
}
