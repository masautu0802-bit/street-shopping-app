import Foundation
import SwiftUI
import Combine

@MainActor
class MyPageViewModel: ObservableObject {
    nonisolated(unsafe) var objectWillChange = ObservableObjectPublisher()
    
    @Published var currentUser: User?
    @Published var myShop: Shop?
    @Published var favoriteShops: [Shop] = []
    @Published var isLoading = false
    
    func fetchData() async {
        isLoading = true
        defer { isLoading = false }
        
        // 本来は Supabase から取得
        try? await Task.sleep(nanoseconds: 500_000_000)
        
        // モックデータ
        self.currentUser = .mock
        // 出店前という設定（myShop = nil）
        self.myShop = nil
        
        self.favoriteShops = [
            Shop(id: UUID(), ownerId: UUID(), title: "お気に入りのお店 A", theme: "こだわりの文房具", activityScore: 80, createdAt: Date(), updatedAt: Date()),
            Shop(id: UUID(), ownerId: UUID(), title: "お気に入りのお店 B", theme: "季節の焼き菓子", activityScore: 90, createdAt: Date(), updatedAt: Date())
        ]
    }
}
