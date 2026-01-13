import Foundation
import SwiftUI
import Combine

@MainActor
class ShoppingStreetViewModel: ObservableObject {
    @Published var shops: [Shop] = []
    @Published var isLoading = false
    @Published var error: Error?
    
    func fetchShops() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // 本来は SupabaseService.shared.fetchShops() を呼ぶ
            // SDKが未導入のため、一旦モックデータを返す
            try await Task.sleep(nanoseconds: 1 * 1_000_000_000)
            self.shops = [
                Shop(id: UUID(), ownerId: UUID(), title: "まどろみ珈琲", theme: "朝の光が心地よい小さな焙煎所", activityScore: 90, createdAt: Date(), updatedAt: Date()),
                Shop(id: UUID(), ownerId: UUID(), title: "ページの隅", theme: "詩集と、古い小説と、誰かの日記", activityScore: 85, createdAt: Date(), updatedAt: Date()),
                Shop(id: UUID(), ownerId: UUID(), title: "時間の重なり", theme: "誰かが着ていた服を、また誰かが着る", activityScore: 70, createdAt: Date(), updatedAt: Date()),
                Shop(id: UUID(), ownerId: UUID(), title: "土の記憶", theme: "ひとつずつ、手で", activityScore: 80, createdAt: Date(), updatedAt: Date()),
                Shop(id: UUID(), ownerId: UUID(), title: "緑の居場所", theme: "部屋に、ひとつ息づく緑を", activityScore: 95, createdAt: Date(), updatedAt: Date())
            ]
        } catch {
            self.error = error
        }
    }
}
