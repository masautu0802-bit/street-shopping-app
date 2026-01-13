import SwiftUI

struct ShoppingStreetView: View {
    @StateObject private var viewModel = ShoppingStreetViewModel()
    @State private var isShowingMyPage = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 0) { // Spacingを0にして道をつなげる
                    // Welcome spacing
                    Color.clear.frame(height: 40)
                    
                    if viewModel.isLoading && viewModel.shops.isEmpty {
                        ProgressView()
                            .padding(.top, 100)
                    } else {
                        ForEach(Array(viewModel.shops.enumerated()), id: \.element.id) { index, shop in
                            VStack(spacing: 0) {
                                ShopCardView(shop: shop, side: index % 2 == 0 ? .left : .right)
                                
                                // 2店舗ごとに空き地
                                if (index + 1) % 2 == 0 {
                                    Image(systemName: "plus.circle")
                                        .foregroundColor(.clear) // アンカー用
                                    EmptyLotView(side: index % 4 == 1 ? .left : .right)
                                }
                            }
                        }
                        
                        // 最後の空き地
                        EmptyLotView(side: .right)
                            .padding(.bottom, 100)
                    }
                }
            }
            .background(Color.white) // 全体の背景を白に固定
            .navigationTitle("商店街")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        isShowingMyPage = true
                    }) {
                        Image(systemName: "person.circle")
                            .foregroundColor(.primary)
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {}) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.primary)
                    }
                }
            }
        }
        .sheet(isPresented: $isShowingMyPage) {
            MyPageView()
        }
        .task {
            await viewModel.fetchShops()
        }
    }
}

#Preview {
    ShoppingStreetView()
}
