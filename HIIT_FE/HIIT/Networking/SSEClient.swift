import Foundation

/// SSE(Server-Sent Events) 클라이언트
/// - 서버에서 실시간 이벤트를 수신하여 AsyncStream으로 전달
/// - 지수 백오프 자동 재연결
/// - JWT 토큰 인증
actor SSEClient {

    enum SSEEvent {
        case newWorkout(SocialFeedItem)
        case connected
        case heartbeat
    }

    private var task: Task<Void, Never>?
    private let tokenManager = TokenManager.shared
    private var retryDelay: TimeInterval = 1.0
    private let maxRetryDelay: TimeInterval = 30.0

    /// SSE 스트림 연결 시작 - AsyncStream으로 이벤트 수신
    func connect() -> AsyncStream<SSEEvent> {
        disconnect()

        return AsyncStream { continuation in
            task = Task { [weak self] in
                guard let self else {
                    continuation.finish()
                    return
                }

                while !Task.isCancelled {
                    do {
                        try await self.streamEvents(continuation: continuation)
                    } catch {
                        if Task.isCancelled { break }
                        let delay = await self.retryDelay
                        print("[SSE] 연결 실패, \(delay)초 후 재시도: \(error.localizedDescription)")
                        try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                        await self.increaseRetryDelay()
                    }
                }
                continuation.finish()
            }

            continuation.onTermination = { _ in
                Task { [weak self] in
                    await self?.disconnect()
                }
            }
        }
    }

    /// SSE 연결 해제
    func disconnect() {
        task?.cancel()
        task = nil
        retryDelay = 1.0
    }

    // MARK: - Private

    private func streamEvents(continuation: AsyncStream<SSEEvent>.Continuation) async throws {
        guard let url = URL(string: Environment.apiBaseURL + "/api/sse/feed") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.setValue("text/event-stream", forHTTPHeaderField: "Accept")
        request.setValue("no-cache", forHTTPHeaderField: "Cache-Control")

        if let token = tokenManager.accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        // SSE는 장시간 연결이므로 타임아웃 없음
        request.timeoutInterval = 300

        let (bytes, response) = try await URLSession.shared.bytes(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        // 401이면 토큰 만료 - 재연결 시 새 토큰 사용됨
        if httpResponse.statusCode == 401 {
            throw URLError(.userAuthenticationRequired)
        }

        guard 200..<300 ~= httpResponse.statusCode else {
            throw URLError(.badServerResponse)
        }

        // 성공적 연결 → 재시도 딜레이 초기화
        retryDelay = 1.0

        var eventName = ""
        var dataBuffer = ""

        for try await line in bytes.lines {
            if Task.isCancelled { break }

            if line.hasPrefix("event:") {
                eventName = String(line.dropFirst(6)).trimmingCharacters(in: .whitespaces)
            } else if line.hasPrefix("data:") {
                dataBuffer += String(line.dropFirst(5)).trimmingCharacters(in: .whitespaces)
            } else if line.isEmpty {
                // 빈 줄 = 이벤트 종료
                if let event = parseEvent(name: eventName, data: dataBuffer) {
                    continuation.yield(event)
                }
                eventName = ""
                dataBuffer = ""
            }
        }
    }

    private func parseEvent(name: String, data: String) -> SSEEvent? {
        switch name {
        case "NEW_WORKOUT":
            guard let jsonData = data.data(using: .utf8) else { return nil }
            // SSE 이벤트의 data 필드는 SocialFeedEvent JSON
            // 그 안의 "data" 필드가 SocialFeedItem에 해당
            if let wrapper = try? JSONDecoder().decode(SSEWorkoutWrapper.self, from: jsonData) {
                return .newWorkout(wrapper.data)
            }
            return nil
        case "connected":
            return .connected
        case "heartbeat":
            return .heartbeat
        default:
            return nil
        }
    }

    private func increaseRetryDelay() {
        retryDelay = min(retryDelay * 2, maxRetryDelay)
    }
}

// MARK: - SSE 이벤트 파싱용 래퍼

private struct SSEWorkoutWrapper: Decodable {
    let eventType: String
    let workoutId: Int
    let data: SocialFeedItem
    let timestamp: String
}
