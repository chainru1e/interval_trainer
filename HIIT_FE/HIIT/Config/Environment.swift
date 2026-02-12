import Foundation

/// 앱 환경 설정
/// - DEBUG (개발): 로컬 Mac 서버에 접속
/// - RELEASE (배포): 운영 서버에 접속
enum Environment {

    // MARK: - API Base URL

    static let apiBaseURL: String = {
        #if DEBUG
        // 로컬 개발: Mac의 IP 주소 (같은 Wi-Fi)
        return "http://192.168.0.57:8080"
        #else
        // 운영 배포 시 변경
        return "https://api.hiit-app.com"
        #endif
    }()

    // MARK: - Flags

    /// 디버그 모드 여부
    static var isDebug: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    /// 오프라인 퍼스트 모드 (항상 true — Nike Run Club 스타일)
    static let offlineFirst = true
}
