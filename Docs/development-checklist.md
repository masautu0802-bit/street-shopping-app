# 開発準備チェックリスト
## Street Shopping App - 実装開始前の最終確認

---

## ✅ 完了済みの準備

### 1. プロジェクト基盤
- ✅ Xcodeプロジェクト作成済み
- ✅ Gitリポジトリ初期化済み
- ✅ GitHubリモートリポジトリ設定済み
- ✅ .gitignore設定済み

### 2. ドキュメント整備
- ✅ 要件定義書作成済み (`Docs/requirements.md`)
- ✅ 外部設計書作成済み (`Docs/externaldesign.md`)
- ✅ 内部設計書作成済み (`Docs/internaldesign.md`)
- ✅ 進捗管理表作成済み (`Docs/progress.md`)
- ✅ SwiftUIベストプラクティス作成済み (`Docs/swiftui-best-practices.md`)
- ✅ 外部サービス整理済み (`Docs/external-services.md`)
- ✅ 依存関係管理ドキュメント作成済み (`Docs/dependencies.md`)

### 3. バックエンド（Supabase）
- ✅ Supabaseプロジェクト作成済み
- ✅ データベーステーブル作成済み
  - ✅ users テーブル
  - ✅ shops テーブル
  - ✅ products テーブル
  - ✅ shop_stats テーブル
- ✅ RLSポリシー設定済み
- ✅ Config.swift作成済み（認証情報設定済み）

### 4. Better Auth（オプション）
- ✅ バックエンドディレクトリ作成済み
- ✅ Node.jsパッケージインストール済み
- ⚠️ Better Authサーバー未構築（後回し推奨）

---

## ⚠️ 実装開始前に必要な準備

### 1. Xcodeプロジェクトの設定

#### 1-1. Swift Package Manager（SPM）でライブラリ追加

**必須ライブラリ**:

1. **Supabase Swift SDK**
   ```
   https://github.com/supabase/supabase-swift
   ```
   - バージョン: 最新版（2.x以降）
   - 必要なプロダクト: `Supabase`, `Auth`, `PostgREST`, `Storage`

**推奨ライブラリ**:

2. **Kingfisher**（画像キャッシング）
   ```
   https://github.com/onevcat/Kingfisher
   ```
   - バージョン: 最新版（7.x以降）

#### 1-2. Config.swiftをXcodeプロジェクトに追加

1. Xcodeでプロジェクトを開く
2. `Config.swift`をプロジェクトナビゲーターにドラッグ&ドロップ
3. 「Copy items if needed」にチェック
4. ターゲットに`Street-shopping-app`を選択

---

### 2. プロジェクト構造の作成

MVVMアーキテクチャに従ってフォルダ構成を作成します。

```
Street-shopping-app/
├── App/
│   └── Street_shopping_appApp.swift (既存)
├── Models/
│   ├── User.swift
│   ├── Shop.swift
│   ├── Product.swift
│   └── ShopStats.swift
├── Views/
│   ├── ShoppingStreet/
│   │   ├── ShoppingStreetView.swift
│   │   └── ShopCardView.swift
│   ├── ShopDetail/
│   │   └── ShopDetailView.swift
│   ├── Components/
│   │   ├── LoadingView.swift
│   │   └── ErrorView.swift
│   └── ContentView.swift (既存)
├── ViewModels/
│   ├── ShoppingStreetViewModel.swift
│   └── ShopDetailViewModel.swift
├── Services/
│   ├── SupabaseService.swift
│   └── AuthService.swift
├── Utilities/
│   ├── Extensions/
│   └── Constants/
└── Resources/
    └── Assets.xcassets/ (既存)
```

---

### 3. テストデータの投入（推奨）

開発・テスト用にSupabaseにテストデータを投入します。

```sql
-- テストユーザー作成
INSERT INTO users (id) VALUES 
  ('00000000-0000-0000-0000-000000000001');

-- テスト店舗作成
INSERT INTO shops (id, owner_id, title, theme, activity_score) VALUES 
  ('00000000-0000-0000-0000-000000000101', '00000000-0000-0000-0000-000000000001', 'カフェ雑貨の店', 'ナチュラル系雑貨', 100),
  ('00000000-0000-0000-0000-000000000102', '00000000-0000-0000-0000-000000000001', 'テック小物専門店', 'ガジェット・文房具', 80),
  ('00000000-0000-0000-0000-000000000103', '00000000-0000-0000-0000-000000000001', 'アウトドアセレクト', 'キャンプ・登山用品', 90);

-- テスト商品作成
INSERT INTO products (shop_id, ec_url, image_url, comment, reason) VALUES 
  ('00000000-0000-0000-0000-000000000101', 'https://example.com/mug', 'https://picsum.photos/400/400?random=1', 'シンプルなマグカップ', '毎日使いたくなるデザイン'),
  ('00000000-0000-0000-0000-000000000101', 'https://example.com/plate', 'https://picsum.photos/400/400?random=2', 'ナチュラルなお皿', '和洋どちらにも合う'),
  ('00000000-0000-0000-0000-000000000102', 'https://example.com/pen', 'https://picsum.photos/400/400?random=3', '書きやすいボールペン', '滑らかな書き心地'),
  ('00000000-0000-0000-0000-000000000103', 'https://example.com/tent', 'https://picsum.photos/400/400?random=4', 'ソロキャンプ用テント', '軽量で設営簡単');

-- 統計データ作成
INSERT INTO shop_stats (shop_id, visit_count, ec_click_count) VALUES 
  ('00000000-0000-0000-0000-000000000101', 150, 30),
  ('00000000-0000-0000-0000-000000000102', 120, 25),
  ('00000000-0000-0000-0000-000000000103', 200, 45);
```

---

### 4. Firebase Analytics（推奨）

KPI計測のためにFirebase Analyticsをセットアップします。

- [ ] Firebaseプロジェクト作成
- [ ] iOSアプリ追加
- [ ] `GoogleService-Info.plist`ダウンロード
- [ ] Firebase SDKをXcodeに追加

**参考**: `Docs/setup-guides/03-firebase-analytics-setup.md`

---

### 5. Apple Developerアカウント（リリース前に必要）

**タイミング**: Week 3までに登録推奨

- [ ] Apple Developerアカウント登録（年額$99）
- [ ] App ID作成
- [ ] 証明書作成

**参考**: `Docs/setup-guides/01-apple-developer-account.md`

---

## 🚀 実装開始の判断基準

### 最低限必要な準備（これがあれば実装開始可能）

1. ✅ Xcodeプロジェクト
2. ✅ Supabaseデータベース
3. ⬜ **Supabase Swift SDK追加** ← これだけ追加すれば開始可能
4. ⬜ **Config.swiftをXcodeに追加** ← これも必要

### 推奨される準備（より効率的な開発のため）

5. ⬜ Kingfisher追加（画像キャッシング）
6. ⬜ テストデータ投入
7. ⬜ Firebase Analytics設定

---

## 📋 実装開始の手順

### Step 1: Supabase Swift SDKの追加（必須）

1. Xcodeでプロジェクトを開く
2. `File` → `Add Package Dependencies...`
3. URLに入力: `https://github.com/supabase/supabase-swift`
4. バージョン: `Up to Next Major Version` (2.0.0以降)
5. 必要なプロダクトを選択:
   - `Supabase`
   - `Auth`
   - `PostgREST`
   - `Storage`

### Step 2: Config.swiftをプロジェクトに追加（必須）

1. Finderで`Config.swift`を確認
2. Xcodeのプロジェクトナビゲーターにドラッグ&ドロップ
3. 「Copy items if needed」にチェック
4. ターゲットに`Street-shopping-app`を選択

### Step 3: 基本的なモデルクラスの作成

`Models/Shop.swift`を作成して、データモデルを定義します。

```swift
import Foundation

struct Shop: Identifiable, Codable {
    let id: UUID
    let ownerId: UUID?
    let title: String
    let theme: String?
    let activityScore: Int
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case ownerId = "owner_id"
        case title
        case theme
        case activityScore = "activity_score"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
```

### Step 4: SupabaseServiceの作成

`Services/SupabaseService.swift`を作成して、Supabase接続を設定します。

```swift
import Foundation
import Supabase

class SupabaseService {
    static let shared = SupabaseService()
    
    let client: SupabaseClient
    
    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: Config.supabaseURL)!,
            supabaseKey: Config.supabaseAnonKey
        )
    }
    
    // 店舗一覧取得
    func fetchShops() async throws -> [Shop] {
        let response: [Shop] = try await client
            .from("shops")
            .select()
            .execute()
            .value
        
        return response
    }
}
```

---

## ✅ 実装開始可能な状態

以下の2つが完了すれば、**実装を開始できます**：

1. ✅ Supabase Swift SDKをXcodeに追加
2. ✅ Config.swiftをXcodeプロジェクトに追加

その他の準備（Firebase Analytics、テストデータ等）は、実装を進めながら並行して行うことができます。

---

## 📅 開発スケジュール（再確認）

| Week | 期間 | 主な内容 |
| --- | --- | --- |
| **Week 1** | 1/13 - 1/19 | 環境構築・基盤実装・データ設計 |
| **Week 2** | 1/20 - 1/26 | コア機能実装（商店街・店舗表示） |
| **Week 3** | 1/27 - 2/2 | 追加機能実装（検索・マイページ） |
| **Week 4** | 2/3 - 2/9 | 統合・テスト・調整 |
| **リリース準備** | 2/10 - 2/12 | 最終確認・リリース |

**現在**: Week 1（1/13）

---

## 🎯 次のアクション

### 今すぐ実施すべきこと

1. **Supabase Swift SDKをXcodeに追加**
2. **Config.swiftをXcodeプロジェクトに追加**
3. **基本的なモデルクラスを作成**（Shop.swift）
4. **SupabaseServiceを作成**

### 並行して実施できること

- テストデータの投入
- Firebase Analyticsのセットアップ
- プロジェクト構造の整理

---

## 💬 質問・確認事項

### Better Authについて

現在、Better Authのバックエンドサーバーが構築途中ですが、**まずはSupabase Authを使用して実装を開始することを推奨します**。

**理由**:
- ✅ 開発期間が短い（1ヶ月）
- ✅ Supabase Swift SDKが公式提供されている
- ✅ バックエンドサーバー不要
- ✅ すぐに実装を開始できる

Better Authは、Ver 1.1以降で検討することをお勧めします。

---

**準備完了状況**: 95%

**実装開始可能**: ✅ あと2ステップで開始可能

1. Supabase Swift SDK追加
2. Config.swiftをXcodeに追加

これらを実施しますか？

---

**作成日**: 2026年1月13日
