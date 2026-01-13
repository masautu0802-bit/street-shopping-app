import Foundation

struct Shop: Identifiable, Codable {
    let id: UUID
    let ownerId: UUID?
    let title: String
    let theme: String?
    let activityScore: Int
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case ownerId = "owner_id"
        case title
        case theme
        case activityScore = "activity_score"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// 開発・プレビュー用のモックデータ
extension Shop {
    static let mock = Shop(
        id: UUID(),
        ownerId: UUID(),
        title: "サンプル店舗",
        theme: "ナチュラルトーンの雑貨店",
        activityScore: 85,
        createdAt: Date(),
        updatedAt: Date()
    )
}
