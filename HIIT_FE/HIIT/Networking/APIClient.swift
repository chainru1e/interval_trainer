import Foundation

final class APIClient: @unchecked Sendable {
    static let shared = APIClient()

    // MARK: - Base URL 설정
    // Environment.swift에서 DEBUG/RELEASE 분기
    private let baseURL = URL(string: Environment.apiBaseURL)!

    private let session: URLSession
    private let tokenManager = TokenManager.shared
    private var isRefreshing = false

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 10 // 백엔드 없을 때 빠르게 실패하도록 단축
        config.waitsForConnectivity = false
        self.session = URLSession(configuration: config)
    }

    // MARK: - Generic Request
    func request<T: Decodable>(
        _ endpoint: APIEndpoint,
        responseType: T.Type
    ) async throws -> T {
        var urlRequest = try endpoint.makeRequest(baseURL: baseURL)

        if endpoint.requiresAuth, let token = tokenManager.accessToken {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await performRequest(urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        if httpResponse.statusCode == 401 && endpoint.requiresAuth {
            try await refreshToken()
            if let newToken = tokenManager.accessToken {
                urlRequest.setValue("Bearer \(newToken)", forHTTPHeaderField: "Authorization")
            }
            let (retryData, retryResponse) = try await performRequest(urlRequest)
            guard let retryHttpResponse = retryResponse as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            return try handleResponse(data: retryData, httpResponse: retryHttpResponse)
        }

        return try handleResponse(data: data, httpResponse: httpResponse)
    }

    // MARK: - Request without response body
    func requestVoid(_ endpoint: APIEndpoint) async throws {
        var urlRequest = try endpoint.makeRequest(baseURL: baseURL)

        if endpoint.requiresAuth, let token = tokenManager.accessToken {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (_, response) = try await performRequest(urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard 200..<300 ~= httpResponse.statusCode else {
            throw APIError.serverError(code: httpResponse.statusCode, message: nil)
        }
    }

    // MARK: - Private Helpers
    private func performRequest(_ request: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await session.data(for: request)
        } catch {
            throw APIError.networkError(error)
        }
    }

    private func handleResponse<T: Decodable>(data: Data, httpResponse: HTTPURLResponse) throws -> T {
        guard 200..<300 ~= httpResponse.statusCode else {
            let errorBody = try? JSONDecoder().decode(ErrorResponse.self, from: data)
            throw APIError.serverError(code: httpResponse.statusCode, message: errorBody?.message)
        }

        do {
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    private func refreshToken() async throws {
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }

        guard let refreshToken = tokenManager.refreshToken else {
            tokenManager.clearTokens()
            throw APIError.unauthorized
        }

        let endpoint = AuthEndpoint.refresh(token: refreshToken)
        var urlRequest = try endpoint.makeRequest(baseURL: baseURL)
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let (data, response) = try await performRequest(urlRequest)

        guard let httpResponse = response as? HTTPURLResponse,
              200..<300 ~= httpResponse.statusCode else {
            tokenManager.clearTokens()
            throw APIError.unauthorized
        }

        do {
            let authResponse = try JSONDecoder().decode(AuthResponseDTO.self, from: data)
            tokenManager.saveTokens(
                accessToken: authResponse.accessToken,
                refreshToken: authResponse.refreshToken
            )
        } catch {
            tokenManager.clearTokens()
            throw APIError.unauthorized
        }
    }
}
