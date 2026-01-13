import Foundation

struct Product: Identifiable, Codable {
    let id: UUID
    let shopId: UUID
    let ecUrl: String
    let imageUrl: String
    let comment: String?
    let reason: String?
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case shopId = "shop_id"
        case ecUrl = "ec_url"
        case imageUrl = "image_url"
        case comment
        case reason
        case createdAt = "created_at"
    }
}

extension Product {
    static let mock = Product(
        id: UUID(),
        shopId: UUID(),
        ecUrl: "https://example.com/product",
        imageUrl: "https://picsum.photos/400/400",
        comment: "使い心地の良いマグカップです。",
        reason: "毎日のコーヒータイムを楽しくしてくれます。",
        createdAt: Date()
    )
}
