import Foundation

// MARK: - Auth Request
struct AuthRequestDTO: Encodable {
    let identityToken: String
    let nickname: String?
}

// MARK: - Auth Response
struct AuthResponseDTO: Decodable {
    let accessToken: String
    let refreshToken: String
    let expiresIn: Int
    let user: UserResponseDTO

    struct UserResponseDTO: Decodable {
        let id: Int
        let nickname: String?
        let profileImageUrl: String?
        let isNewUser: Bool
    }
}

// MARK: - Refresh Request
struct RefreshRequestDTO: Encodable {
    let refreshToken: String
}
