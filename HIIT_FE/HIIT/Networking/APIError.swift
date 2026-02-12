import Foundation

// MARK: - API Error
enum APIError: LocalizedError {
    case invalidResponse
    case unauthorized
    case serverError(code: Int, message: String?)
    case networkError(Error)
    case decodingError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "잘못된 서버 응답"
        case .unauthorized:
            return "인증이 필요합니다"
        case .serverError(let code, let message):
            return message ?? "서버 오류 (\(code))"
        case .networkError(let error):
            return "네트워크 오류: \(error.localizedDescription)"
        case .decodingError(let error):
            return "데이터 파싱 오류: \(error.localizedDescription)"
        }
    }
}

// MARK: - Server Error Response
struct ErrorResponse: Decodable {
    let code: String?
    let message: String?
}
