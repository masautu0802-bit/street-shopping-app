import Foundation
import SwiftUI
import Combine

@MainActor
class ShopDetailViewModel: ObservableObject {
    let shop: Shop
    @Published var products: [Product] = []
    @Published var stats: ShopStats?
    @Published var isLoading = false
    @Published var error: Error?
    
    init(shop: Shop) {
        self.shop = shop
    }
    
    func fetchData() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // 本来は SupabaseService.shared.fetchProducts(shopId: shop.id) 等を呼ぶ
            // SDKが未導入のため、一旦モックデータを返す
            try await Task.sleep(nanoseconds: 1 * 500_000_000)
            
            self.products = [
                Product(id: UUID(), shopId: shop.id, ecUrl: "https://example.com/p1", imageUrl: "https://picsum.photos/600/600?random=11", comment: "店主一押しのアイテムです。", reason: "使い心地が非常に良く、長く愛用いただけます。", createdAt: Date()),
                Product(id: UUID(), shopId: shop.id, ecUrl: "https://example.com/p2", imageUrl: "https://picsum.photos/600/600?random=12", comment: "季節限定の新商品です。", reason: "今しか手に入らない特別な一品です。", createdAt: Date()),
                Product(id: UUID(), shopId: shop.id, ecUrl: "https://example.com/p3", imageUrl: "https://picsum.photos/600/600?random=13", comment: "ギフトにも最適なセットです。", reason: "大切な人への贈り物に選ばれています。", createdAt: Date())
            ]
            
            self.stats = ShopStats(id: UUID(), shopId: shop.id, visitCount: 234, ecClickCount: 47, updatedAt: Date())
            
        } catch {
            self.error = error
        }
    }
}
