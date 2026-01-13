import Foundation

struct User: Identifiable, Codable {
    let id: UUID
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case createdAt = "created_at"
    }
}

extension User {
    static let mock = User(
        id: UUID(),
        createdAt: Date()
    )
}
