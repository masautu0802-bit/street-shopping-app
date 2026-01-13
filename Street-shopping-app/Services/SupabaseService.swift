import Foundation
import Supabase

/// Supabaseとの通信を管理するシングルトンサービス
class SupabaseService {
    static let shared = SupabaseService()
    
    let client: SupabaseClient
    
    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: Config.supabaseURL)!,
            supabaseKey: Config.supabaseAnonKey
        )
    }
    
    // MARK: - Shop Operations
    
    /// 全店舗を取得
    func fetchShops() async throws -> [Shop] {
        let shops: [Shop] = try await client
            .from("shops")
            .select()
            .order("activity_score", ascending: false)
            .execute()
            .value
        
        return shops
    }
    
    /// 特定の店舗の詳細を取得
    func fetchShopDetail(id: UUID) async throws -> Shop {
        let shop: Shop = try await client
            .from("shops")
            .select()
            .eq("id", value: id)
            .single()
            .execute()
            .value
        
        return shop
    }
    
    // MARK: - Product Operations
    
    /// 特定の店舗の商品一覧を取得
    func fetchProducts(shopId: UUID) async throws -> [Product] {
        let products: [Product] = try await client
            .from("products")
            .select()
            .eq("shop_id", value: shopId)
            .order("created_at", ascending: false)
            .execute()
            .value
        
        return products
    }
}
