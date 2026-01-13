import SwiftUI

struct ShopDetailView: View {
    @StateObject var viewModel: ShopDetailViewModel
    @Environment(\.dismiss) private var dismiss
    
    // ポップな色合いの背景
    private let shelfColor = Color(white: 0.96)
    
    var body: some View {
        ZStack {
            // 背景：店内の雰囲気
            Color.white.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // 店のヘッダー看板
                    shopHeader
                    
                    // 商品の棚（Shelves）
                    VStack(spacing: 0) {
                        ForEach(viewModel.products) { product in
                            ProductShelfItem(product: product)
                        }
                    }
                    .padding(.top, 20)
                    
                    // 終わりの挨拶
                    VStack(spacing: 12) {
                        Text("ごゆっくりどうぞ。")
                            .font(.system(size: 14, weight: .light))
                            .foregroundColor(.gray)
                        Image(systemName: "hand.wave")
                            .foregroundColor(.gray.opacity(0.5))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 80)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {}) {
                    Image(systemName: "heart")
                }
            }
        }
        .task {
            await viewModel.fetchData()
        }
    }
    
    private var shopHeader: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(viewModel.shop.title)
                .font(.system(size: 32, weight: .black))
                .tracking(2)
                .padding(.horizontal, 24)
            
            if let theme = viewModel.shop.theme {
                Text(theme)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 24)
            }
            
            // 賑わい統計
            if let stats = viewModel.stats {
                HStack(spacing: 20) {
                    Label("\(stats.visitCount)", systemImage: "person.2.fill")
                    Label("\(stats.ecClickCount)", systemImage: "hand.tap.fill")
                }
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.black)
                .clipShape(Capsule())
                .padding(.horizontal, 24)
            }
        }
        .padding(.vertical, 40)
        .background(
            ZStack(alignment: .bottom) {
                Color.white
                Rectangle()
                    .fill(Color.primary.opacity(0.05))
                    .frame(height: 1)
            }
        )
    }
}

// 棚に置かれた商品を表現するコンポーネント
struct ProductShelfItem: View {
    let product: Product
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: 20) {
                // 商品写真（棚の上に置かれているイメージ）
                AsyncImage(url: URL(string: product.imageUrl)) { image in
                    image.resizable().aspectRatio(1, contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.1)
                }
                .frame(width: 160, height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 2))
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                
                // 店主の推しコメント（ポップなラベル）
                VStack(alignment: .leading, spacing: 12) {
                    if let comment = product.comment {
                        Text(comment)
                            .font(.system(size: 14, weight: .medium))
                            .lineSpacing(4)
                    }
                    
                    if let reason = product.reason {
                        Text("推しポイント: \(reason)")
                            .font(.system(size: 10))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.blue.opacity(0.7))
                            .clipShape(RoundedRectangle(cornerRadius: 2))
                    }
                    
                    Link(destination: URL(string: product.ecUrl)!) {
                        HStack {
                            Text("くわしく見る")
                            Image(systemName: "arrow.up.right")
                        }
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.primary)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 2)
                                .stroke(Color.primary, lineWidth: 1)
                        )
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 40)
            
            // 棚板（Shelf Board）
            Rectangle()
                .fill(Color(white: 0.92))
                .frame(height: 8)
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 2)
        }
    }
}

#Preview {
    NavigationView {
        ShopDetailView(viewModel: ShopDetailViewModel(shop: .mock))
    }
}
