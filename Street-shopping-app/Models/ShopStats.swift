import Foundation

struct ShopStats: Identifiable, Codable {
    let id: UUID
    let shopId: UUID
    let visitCount: Int
    let ecClickCount: Int
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case shopId = "shop_id"
        case visitCount = "visit_count"
        case ecClickCount = "ec_click_count"
        case updatedAt = "updated_at"
    }
}

extension ShopStats {
    static let mock = ShopStats(
        id: UUID(),
        shopId: UUID(),
        visitCount: 150,
        ecClickCount: 45,
        updatedAt: Date()
    )
}
