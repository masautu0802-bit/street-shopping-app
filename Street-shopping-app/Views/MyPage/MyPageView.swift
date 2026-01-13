import SwiftUI

struct MyPageView: View {
    @StateObject private var viewModel = MyPageViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var isShowingCreateShop = false
    
    var body: some View {
        NavigationView {
            List {
                // プロフィールセクション
                Section {
                    HStack(spacing: 16) {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .frame(width: 60, height: 60)
                            .foregroundColor(.gray.opacity(0.3))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("ゲストユーザー")
                                .font(.headline)
                            Text("匿名ログイン中")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                // 出店管理セクション
                Section(header: Text("ショップ")) {
                    if let shop = viewModel.myShop {
                        NavigationLink(destination: Text("ショップ編集画面")) {
                            Label(shop.title, systemImage: "storefront")
                        }
                    } else {
                        Button(action: {
                            isShowingCreateShop = true
                        }) {
                            Label("自分のお店を持つ", systemImage: "plus.circle")
                                .foregroundColor(.blue)
                        }
                    }
                }
                
                // お気に入りセクション
                Section(header: Text("お気に入り")) {
                    if viewModel.favoriteShops.isEmpty {
                        Text("まだお気に入りはありません")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(viewModel.favoriteShops) { shop in
                            NavigationLink(destination: ShopDetailView(viewModel: ShopDetailViewModel(shop: shop))) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(shop.title)
                                        .font(.subheadline)
                                    if let theme = shop.theme {
                                        Text(theme)
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
                
                // その他設定
                Section {
                    Button(action: {}) {
                        Text("ログアウト")
                            .foregroundColor(.red)
                    }
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationTitle("マイページ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $isShowingCreateShop) {
                CreateShopView()
            }
        }
        .task {
            await viewModel.fetchData()
        }
    }
}

#Preview {
    MyPageView()
}
