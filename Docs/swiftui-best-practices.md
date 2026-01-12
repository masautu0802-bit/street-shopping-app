# SwiftUI ベストプラクティス
## Street Shopping App 開発用リファレンス

---

## 目次

1. [アーキテクチャ設計](#1-アーキテクチャ設計)
2. [プロジェクト構造](#2-プロジェクト構造)
3. [データフローとステート管理](#3-データフローとステート管理)
4. [ビューの設計](#4-ビューの設計)
5. [パフォーマンス最適化](#5-パフォーマンス最適化)
6. [UI/UXのベストプラクティス](#6-uiuxのベストプラクティス)
7. [テストとデバッグ](#7-テストとデバッグ)
8. [コーディング規約](#8-コーディング規約)

---

## 1. アーキテクチャ設計

### 1.1 MVVMアーキテクチャの採用

**推奨理由**
- SwiftUIとの相性が良い
- テスタビリティが高い
- ビジネスロジックとUIの分離が明確

**基本構造**

```
Model（データモデル）
  ↕
ViewModel（ビジネスロジック）
  ↕
View（UI）
```

### 1.2 レイヤーの責務

| レイヤー | 責務 | 例 |
| --- | --- | --- |
| **Model** | データ構造の定義 | `Shop`, `Product`, `User` |
| **ViewModel** | ビジネスロジック、状態管理 | `ShoppingStreetViewModel` |
| **View** | UI表示、ユーザー操作の受付 | `ShoppingStreetView` |
| **Service** | 外部APIとの通信 | `SupabaseService` |

### 1.3 依存性の注入

```swift
// ✅ Good: ViewModelを外部から注入
struct ShoppingStreetView: View {
    @StateObject var viewModel: ShoppingStreetViewModel
    
    var body: some View {
        // ...
    }
}

// ✅ Good: Serviceを外部から注入
class ShoppingStreetViewModel: ObservableObject {
    private let supabaseService: SupabaseService
    
    init(supabaseService: SupabaseService = .shared) {
        self.supabaseService = supabaseService
    }
}
```

---

## 2. プロジェクト構造

### 2.1 推奨フォルダ構成

```
Street-shopping-app/
├── App/
│   └── Street_shopping_appApp.swift
├── Models/
│   ├── Shop.swift
│   ├── Product.swift
│   ├── User.swift
│   └── ShopStats.swift
├── Views/
│   ├── ShoppingStreet/
│   │   ├── ShoppingStreetView.swift
│   │   └── ShopCardView.swift
│   ├── ShopDetail/
│   │   ├── ShopDetailView.swift
│   │   └── ProductListView.swift
│   ├── ProductDetail/
│   │   └── ProductDetailView.swift
│   ├── Search/
│   │   └── SearchView.swift
│   ├── MyPage/
│   │   └── MyPageView.swift
│   └── Components/
│       ├── LoadingView.swift
│       └── ErrorView.swift
├── ViewModels/
│   ├── ShoppingStreetViewModel.swift
│   ├── ShopDetailViewModel.swift
│   ├── ProductDetailViewModel.swift
│   ├── SearchViewModel.swift
│   └── MyPageViewModel.swift
├── Services/
│   ├── SupabaseService.swift
│   ├── AuthService.swift
│   └── ImageCacheService.swift
├── Utilities/
│   ├── Extensions/
│   │   ├── Color+Extensions.swift
│   │   └── View+Extensions.swift
│   └── Constants/
│       └── AppConstants.swift
└── Resources/
    └── Assets.xcassets/
```

### 2.2 ファイル命名規則

| 種類 | 命名規則 | 例 |
| --- | --- | --- |
| View | `〇〇View.swift` | `ShoppingStreetView.swift` |
| ViewModel | `〇〇ViewModel.swift` | `ShoppingStreetViewModel.swift` |
| Model | `〇〇.swift` | `Shop.swift` |
| Service | `〇〇Service.swift` | `SupabaseService.swift` |
| Extension | `型名+Extensions.swift` | `Color+Extensions.swift` |

---

## 3. データフローとステート管理

### 3.1 Property Wrapperの使い分け

| Property Wrapper | 使用場面 | ライフサイクル | 例 |
| --- | --- | --- | --- |
| `@State` | View内のローカル状態 | Viewと同じ | ボタンの選択状態 |
| `@Binding` | 親から子へのデータ共有 | 親が管理 | モーダルの表示/非表示 |
| `@StateObject` | ViewModelの初期化 | Viewと同じ | `@StateObject var vm = VM()` |
| `@ObservedObject` | 外部から渡されたViewModel | 親が管理 | `@ObservedObject var vm: VM` |
| `@EnvironmentObject` | アプリ全体で共有 | ルートから注入 | 認証状態 |
| `@Published` | ViewModelのプロパティ | ViewModelと同じ | `@Published var shops: [Shop]` |

### 3.2 @Stateの適切な使用

```swift
// ✅ Good: シンプルなローカル状態
struct ShopCardView: View {
    @State private var isFavorite = false
    
    var body: some View {
        Button(action: { isFavorite.toggle() }) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
        }
    }
}

// ❌ Bad: 複雑なビジネスロジックを@Stateで管理
struct ShoppingStreetView: View {
    @State private var shops: [Shop] = []
    @State private var isLoading = false
    @State private var error: Error?
    
    // これはViewModelに移すべき
}
```

### 3.3 ViewModelの実装パターン

```swift
import SwiftUI
import Combine

@MainActor
class ShoppingStreetViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var shops: [Shop] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    private let supabaseService: SupabaseService
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init(supabaseService: SupabaseService = .shared) {
        self.supabaseService = supabaseService
    }
    
    // MARK: - Public Methods
    func fetchShops() async {
        isLoading = true
        errorMessage = nil
        
        do {
            shops = try await supabaseService.fetchShops()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func refreshShops() async {
        await fetchShops()
    }
}
```

### 3.4 @EnvironmentObjectの活用

```swift
// ✅ アプリ全体で共有する状態（認証情報など）
class AuthManager: ObservableObject {
    @Published var currentUser: User?
    @Published var isAuthenticated = false
}

// App.swift
@main
struct StreetShoppingApp: App {
    @StateObject private var authManager = AuthManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authManager)
        }
    }
}

// View内で使用
struct MyPageView: View {
    @EnvironmentObject var authManager: AuthManager
    
    var body: some View {
        if authManager.isAuthenticated {
            Text("Hello, \(authManager.currentUser?.name ?? "")")
        }
    }
}
```

---

## 4. ビューの設計

### 4.1 ビューの分割原則

**Single Responsibility Principle（単一責任の原則）**

```swift
// ❌ Bad: 1つのViewに全てを詰め込む
struct ShoppingStreetView: View {
    var body: some View {
        ScrollView {
            ForEach(shops) { shop in
                VStack {
                    Text(shop.name)
                    Image(shop.imageURL)
                    Text(shop.description)
                    // ... 100行以上のコード
                }
            }
        }
    }
}

// ✅ Good: コンポーネントに分割
struct ShoppingStreetView: View {
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(shops) { shop in
                    ShopCardView(shop: shop)
                }
            }
        }
    }
}

struct ShopCardView: View {
    let shop: Shop
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ShopImageView(imageURL: shop.imageURL)
            ShopInfoView(shop: shop)
            ShopStatsView(stats: shop.stats)
        }
    }
}
```

### 4.2 再利用可能なコンポーネント

```swift
// ✅ 汎用的なコンポーネント
struct AsyncImageView: View {
    let url: URL?
    let placeholder: Image
    
    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                ProgressView()
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            case .failure:
                placeholder
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            @unknown default:
                EmptyView()
            }
        }
    }
}
```

### 4.3 ViewBuilderの活用

```swift
// ✅ 条件分岐を見やすく
struct ShopDetailView: View {
    @StateObject var viewModel: ShopDetailViewModel
    
    var body: some View {
        contentView
    }
    
    @ViewBuilder
    private var contentView: some View {
        if viewModel.isLoading {
            LoadingView()
        } else if let error = viewModel.errorMessage {
            ErrorView(message: error, retryAction: viewModel.fetchShopDetail)
        } else if let shop = viewModel.shop {
            ShopContentView(shop: shop)
        } else {
            EmptyStateView()
        }
    }
}
```

### 4.4 Previewの活用

```swift
struct ShopCardView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // 通常状態
            ShopCardView(shop: .sample)
                .previewDisplayName("Normal")
            
            // ダークモード
            ShopCardView(shop: .sample)
                .preferredColorScheme(.dark)
                .previewDisplayName("Dark Mode")
            
            // 小画面
            ShopCardView(shop: .sample)
                .previewDevice("iPhone SE (3rd generation)")
                .previewDisplayName("iPhone SE")
            
            // 大画面
            ShopCardView(shop: .sample)
                .previewDevice("iPhone 15 Pro Max")
                .previewDisplayName("iPhone 15 Pro Max")
        }
    }
}

// サンプルデータの定義
extension Shop {
    static var sample: Shop {
        Shop(
            id: UUID(),
            title: "サンプルショップ",
            theme: "カフェ雑貨",
            activityScore: 100,
            createdAt: Date()
        )
    }
}
```

---

## 5. パフォーマンス最適化

### 5.1 LazyVStack/LazyHStackの使用

```swift
// ✅ Good: 縦スクロールで大量のアイテムを表示
struct ShoppingStreetView: View {
    let shops: [Shop]
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(shops) { shop in
                    ShopCardView(shop: shop)
                }
            }
        }
    }
}

// ❌ Bad: VStackは全て一度に生成される
ScrollView {
    VStack(spacing: 16) {
        ForEach(shops) { shop in
            ShopCardView(shop: shop)
        }
    }
}
```

### 5.2 AsyncImageのキャッシング

```swift
// ✅ URLCacheを活用
class ImageCacheService {
    static let shared = ImageCacheService()
    
    private let cache: URLCache
    
    init() {
        let cachesURL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        let diskCacheURL = cachesURL.appendingPathComponent("ImageCache")
        
        cache = URLCache(
            memoryCapacity: 50_000_000, // 50 MB
            diskCapacity: 100_000_000,  // 100 MB
            directory: diskCacheURL
        )
        
        URLCache.shared = cache
    }
}
```

### 5.3 ページネーションの実装

```swift
class ShoppingStreetViewModel: ObservableObject {
    @Published var shops: [Shop] = []
    @Published var isLoading = false
    
    private var currentPage = 0
    private let pageSize = 20
    
    func loadMoreShopsIfNeeded(currentShop shop: Shop?) async {
        guard let shop = shop else {
            await loadMoreShops()
            return
        }
        
        let thresholdIndex = shops.index(shops.endIndex, offsetBy: -5)
        if shops.firstIndex(where: { $0.id == shop.id }) == thresholdIndex {
            await loadMoreShops()
        }
    }
    
    private func loadMoreShops() async {
        guard !isLoading else { return }
        
        isLoading = true
        
        do {
            let newShops = try await supabaseService.fetchShops(
                page: currentPage,
                pageSize: pageSize
            )
            shops.append(contentsOf: newShops)
            currentPage += 1
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}

// View側
struct ShoppingStreetView: View {
    @StateObject var viewModel: ShoppingStreetViewModel
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(viewModel.shops) { shop in
                    ShopCardView(shop: shop)
                        .onAppear {
                            Task {
                                await viewModel.loadMoreShopsIfNeeded(currentShop: shop)
                            }
                        }
                }
            }
        }
    }
}
```

### 5.4 重い計算の最適化

```swift
// ✅ 計算結果をキャッシュ
class ShopDetailViewModel: ObservableObject {
    @Published var shop: Shop?
    
    // 高コストな計算結果をキャッシュ
    private var cachedPopularProducts: [Product]?
    
    var popularProducts: [Product] {
        if let cached = cachedPopularProducts {
            return cached
        }
        
        let products = shop?.products
            .sorted { $0.clickCount > $1.clickCount }
            .prefix(5)
        
        cachedPopularProducts = Array(products ?? [])
        return cachedPopularProducts ?? []
    }
    
    func updateShop(_ shop: Shop) {
        self.shop = shop
        // shopが変わったらキャッシュをクリア
        cachedPopularProducts = nil
    }
}
```

---

## 6. UI/UXのベストプラクティス

### 6.1 カラーシステムの統一

```swift
// Assets.xcassetsでカラーセットを定義
extension Color {
    static let primaryColor = Color("PrimaryColor")
    static let secondaryColor = Color("SecondaryColor")
    static let backgroundColor = Color("BackgroundColor")
    static let textPrimary = Color("TextPrimary")
    static let textSecondary = Color("TextSecondary")
}

// ✅ セマンティックカラーを使用
struct ShopCardView: View {
    var body: some View {
        VStack {
            Text("店舗名")
                .foregroundColor(.textPrimary)
            Text("説明")
                .foregroundColor(.textSecondary)
        }
        .background(Color.backgroundColor)
    }
}
```

### 6.2 ダークモード対応

```swift
// Assets.xcassetsで各カラーのLight/Dark variantを設定

// システムカラーを優先的に使用
Text("タイトル")
    .foregroundColor(.primary)

Text("サブタイトル")
    .foregroundColor(.secondary)

// プレビューで確認
struct ShopCardView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ShopCardView(shop: .sample)
                .preferredColorScheme(.light)
            
            ShopCardView(shop: .sample)
                .preferredColorScheme(.dark)
        }
    }
}
```

### 6.3 アニメーションの活用

```swift
// ✅ 適度なアニメーション
struct ShopCardView: View {
    @State private var isPressed = false
    
    var body: some View {
        VStack {
            // ...
        }
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .onLongPressGesture(minimumDuration: .infinity, maximumDistance: .infinity, pressing: { pressing in
            isPressed = pressing
        }, perform: { })
    }
}

// ✅ 画面遷移のアニメーション
NavigationLink(destination: ShopDetailView(shop: shop)) {
    ShopCardView(shop: shop)
}
.transition(.move(edge: .trailing))
```

### 6.4 ローディング表示

```swift
struct LoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("読み込み中...")
                .foregroundColor(.secondary)
                .font(.callout)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.backgroundColor.opacity(0.8))
    }
}

// ViewModel内で使用
@Published var isLoading = false

// View内で使用
if viewModel.isLoading {
    LoadingView()
}
```

### 6.5 エラー表示

```swift
struct ErrorView: View {
    let message: String
    let retryAction: () async -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(.red)
            
            Text("エラーが発生しました")
                .font(.headline)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("再試行") {
                Task {
                    await retryAction()
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
```

### 6.6 空状態の表示

```swift
struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text(title)
                .font(.headline)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            if let actionTitle = actionTitle, let action = action {
                Button(actionTitle, action: action)
                    .buttonStyle(.borderedProminent)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// 使用例
EmptyStateView(
    icon: "storefront",
    title: "店舗がありません",
    message: "まだ店舗が登録されていません。\n最初の店舗を作成してみましょう！",
    actionTitle: "店舗を作成",
    action: { viewModel.showCreateShop() }
)
```

---

## 7. テストとデバッグ

### 7.1 Previewでのデバッグ

```swift
struct ShoppingStreetView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // 正常状態
            ShoppingStreetView(viewModel: .init(shops: .samples))
                .previewDisplayName("Normal")
            
            // 読み込み中
            ShoppingStreetView(viewModel: .init(isLoading: true))
                .previewDisplayName("Loading")
            
            // エラー状態
            ShoppingStreetView(viewModel: .init(error: "ネットワークエラー"))
                .previewDisplayName("Error")
            
            // 空状態
            ShoppingStreetView(viewModel: .init(shops: []))
                .previewDisplayName("Empty")
        }
    }
}
```

### 7.2 ViewModelのユニットテスト

```swift
import XCTest
@testable import StreetShoppingApp

final class ShoppingStreetViewModelTests: XCTestCase {
    var viewModel: ShoppingStreetViewModel!
    var mockService: MockSupabaseService!
    
    override func setUp() {
        super.setUp()
        mockService = MockSupabaseService()
        viewModel = ShoppingStreetViewModel(supabaseService: mockService)
    }
    
    func testFetchShopsSuccess() async {
        // Given
        let expectedShops = [Shop.sample1, Shop.sample2]
        mockService.shopsToReturn = expectedShops
        
        // When
        await viewModel.fetchShops()
        
        // Then
        XCTAssertEqual(viewModel.shops, expectedShops)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
    }
    
    func testFetchShopsFailure() async {
        // Given
        mockService.shouldFail = true
        
        // When
        await viewModel.fetchShops()
        
        // Then
        XCTAssertTrue(viewModel.shops.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNotNil(viewModel.errorMessage)
    }
}
```

### 7.3 デバッグ用のヘルパー

```swift
extension View {
    func debugPrint(_ value: Any) -> some View {
        #if DEBUG
        print(value)
        #endif
        return self
    }
    
    func debugBorder(_ color: Color = .red) -> some View {
        #if DEBUG
        return self.border(color)
        #else
        return self
        #endif
    }
}

// 使用例
Text("デバッグ")
    .debugBorder()
    .onAppear {
        debugPrint("View appeared")
    }
```

---

## 8. コーディング規約

### 8.1 命名規則

```swift
// ✅ Good: 明確で説明的な名前
class ShoppingStreetViewModel: ObservableObject {
    @Published var shops: [Shop] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func fetchShops() async { }
    func refreshShops() async { }
}

// ❌ Bad: 曖昧な名前
class SSVM: ObservableObject {
    @Published var data: [Shop] = []
    @Published var loading = false
    @Published var err: String?
    
    func fetch() async { }
    func refresh() async { }
}
```

### 8.2 コメント

```swift
// ✅ Good: 必要な箇所にのみコメント
/// 店舗一覧を取得する
/// - Parameters:
///   - page: ページ番号（0から開始）
///   - pageSize: 1ページあたりの件数
/// - Returns: 店舗の配列
func fetchShops(page: Int, pageSize: Int) async throws -> [Shop] {
    // APIエンドポイント
    let endpoint = "/shops"
    
    // TODO: エラーハンドリングの改善
    return try await supabase
        .from(endpoint)
        .select()
        .range(from: page * pageSize, to: (page + 1) * pageSize - 1)
        .execute()
        .value
}

// ❌ Bad: 不要なコメント
// shopの配列を定義
var shops: [Shop] = []

// forループで処理
for shop in shops {
    // プリント
    print(shop)
}
```

### 8.3 MARK の活用

```swift
class ShoppingStreetViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var shops: [Shop] = []
    @Published var isLoading = false
    
    // MARK: - Private Properties
    private let supabaseService: SupabaseService
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init(supabaseService: SupabaseService = .shared) {
        self.supabaseService = supabaseService
    }
    
    // MARK: - Public Methods
    func fetchShops() async {
        // ...
    }
    
    // MARK: - Private Methods
    private func calculateScore() -> Int {
        // ...
    }
}
```

### 8.4 Extensionの活用

```swift
// ✅ Good: 関連する機能をまとめる
extension ShoppingStreetViewModel {
    // MARK: - Favorite Management
    func addToFavorites(shop: Shop) {
        // ...
    }
    
    func removeFromFavorites(shop: Shop) {
        // ...
    }
    
    func isFavorite(shop: Shop) -> Bool {
        // ...
    }
}

// ✅ Good: Protocolの適合を別extensionに
extension Shop: Identifiable {
    var id: UUID { shopId }
}

extension Shop: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(shopId)
    }
}
```

---

## 参考リンク

### 公式ドキュメント
- [SwiftUI - Apple Developer](https://developer.apple.com/jp/swiftui/)
- [SwiftUI Tutorials](https://developer.apple.com/tutorials/swiftui)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)

### コミュニティリソース
- [Swift by Sundell](https://www.swiftbysundell.com/)
- [Hacking with Swift](https://www.hackingwithswift.com/)
- [SwiftUI Lab](https://swiftui-lab.com/)

### アーキテクチャ
- [The Composable Architecture (TCA)](https://github.com/pointfreeco/swift-composable-architecture)
- [MVVM in SwiftUI](https://www.hackingwithswift.com/books/ios-swiftui/introducing-mvvm-into-your-swiftui-project)

---

**最終更新日**: 2026年1月13日

**次回更新予定**: プロジェクト進行に応じて随時更新
