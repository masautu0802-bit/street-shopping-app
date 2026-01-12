# 依存関係管理
## Street Shopping App - 必要なライブラリ

---

## Swift Package Manager (SPM) について

このプロジェクトでは、**Swift Package Manager (SPM)** を使用してライブラリを管理します。
SPMはApple公式のパッケージマネージャーで、Xcodeに統合されています。

---

## 必須ライブラリ

### 1. Supabase Swift SDK ⭐ 最重要

**目的**: バックエンド機能（データベース、認証、ストレージ）

**リポジトリ**: `https://github.com/supabase/supabase-swift`

**バージョン**: 最新版（2.x以降推奨）

**含まれる機能**:
- Supabase Database (PostgreSQL)
- Supabase Auth (認証)
- Supabase Storage (ファイルストレージ)
- Supabase Realtime (リアルタイム更新)

**使用箇所**:
- 店舗データの取得・保存
- 商品データの取得・保存
- ユーザー認証
- 画像のアップロード

---

## 推奨ライブラリ

### 2. Kingfisher

**目的**: 画像の非同期読み込み・キャッシング

**リポジトリ**: `https://github.com/onevcat/Kingfisher`

**バージョン**: 7.x以降

**メリット**:
- 自動的な画像キャッシング（メモリ・ディスク）
- プレースホルダー表示
- 画像のダウンロード進捗表示
- SwiftUI対応

**使用箇所**:
- 店舗画像の表示
- 商品画像の表示
- プロフィール画像の表示

**代替案**: SwiftUIの`AsyncImage`でも可能だが、Kingfisherの方が高機能

---

### 3. SwiftLint

**目的**: コード品質の維持・コーディング規約のチェック

**リポジトリ**: `https://github.com/realm/SwiftLint`

**バージョン**: 最新版

**メリット**:
- コーディング規約の自動チェック
- コードの一貫性を保つ
- バグの早期発見

**注意**: ビルド時に実行されるため、開発環境のセットアップが必要

---

## 検討中のライブラリ（必要に応じて追加）

### 4. Lottie

**目的**: 高品質なアニメーション

**リポジトリ**: `https://github.com/airbnb/lottie-ios`

**用途**: ローディングアニメーション、空状態のアニメーション

**導入タイミング**: UI/UX改善フェーズ（Week 4）

---

### 5. KeychainAccess

**目的**: セキュアなデータ保存

**リポジトリ**: `https://github.com/kishikawakatsumi/KeychainAccess`

**用途**: 認証トークンの保存

**導入タイミング**: 認証機能実装時（Week 3）

**注意**: Supabase SDKが既に安全にトークンを管理しているため、不要な可能性あり

---

## インストール手順

### ステップ1: Xcodeでプロジェクトを開く

```bash
cd /Users/masa/Desktop/dev/Street-shopping-app
open Street-shopping-app.xcodeproj
```

### ステップ2: パッケージを追加

1. Xcodeのメニューバーから **「File」→「Add Package Dependencies...」** を選択

2. 右上の検索バーに以下のURLを入力して追加：

#### 必須パッケージ

**Supabase Swift SDK**
```
https://github.com/supabase/supabase-swift
```
- Dependency Rule: 「Up to Next Major Version」を選択
- Version: 2.0.0 以降

#### 推奨パッケージ

**Kingfisher**
```
https://github.com/onevcat/Kingfisher
```
- Dependency Rule: 「Up to Next Major Version」を選択
- Version: 7.0.0 以降

3. 「Add Package」をクリック

4. ターゲット選択画面で **「Street-shopping-app」** を選択

5. 必要なプロダクト（モジュール）にチェックを入れる：
   - Supabase SDK: `Supabase`, `Auth`, `PostgREST`, `Storage`
   - Kingfisher: `Kingfisher`

6. 「Add Package」をクリックして完了

---

## 使用方法

### Supabase Swift SDKの初期設定

```swift
// Street_shopping_appApp.swift または AppDelegate.swift
import Supabase

let supabase = SupabaseClient(
    supabaseURL: URL(string: "YOUR_SUPABASE_URL")!,
    supabaseKey: "YOUR_SUPABASE_ANON_KEY"
)
```

**設定ファイルの作成**

環境変数を安全に管理するために、`Config.swift`を作成：

```swift
// Config.swift
enum Config {
    static let supabaseURL = "YOUR_SUPABASE_URL"
    static let supabaseAnonKey = "YOUR_SUPABASE_ANON_KEY"
}
```

⚠️ **重要**: 実際の値は`.gitignore`で除外されるファイルに記載

---

### Kingfisherの使用方法

```swift
import SwiftUI
import Kingfisher

struct ShopImageView: View {
    let imageURL: URL?
    
    var body: some View {
        KFImage(imageURL)
            .placeholder {
                ProgressView()
            }
            .retry(maxCount: 3, interval: .seconds(2))
            .fade(duration: 0.25)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: 300, height: 200)
            .clipped()
            .cornerRadius(12)
    }
}
```

---

## パッケージの確認方法

### コマンドラインで確認

```bash
cd /Users/masa/Desktop/dev/Street-shopping-app
xcodebuild -list
```

### Xcodeで確認

1. プロジェクトナビゲーター（左サイドバー）で、プロジェクトファイル（青いアイコン）を選択
2. 「Package Dependencies」タブを選択
3. 追加されたパッケージのリストが表示されます

---

## パッケージの更新方法

### 特定のパッケージを更新

1. Xcodeのメニューバーから **「File」→「Packages」→「Update to Latest Package Versions」** を選択

### 全パッケージを更新

1. プロジェクトナビゲーターでプロジェクトファイルを選択
2. 「Package Dependencies」タブを選択
3. 各パッケージを選択して「Update to Latest Package Versions」をクリック

---

## トラブルシューティング

### パッケージが読み込めない場合

```bash
# パッケージのキャッシュをクリア
rm -rf ~/Library/Developer/Xcode/DerivedData
rm -rf ~/Library/Caches/org.swift.swiftpm

# Xcodeを再起動
```

### ビルドエラーが発生する場合

1. 「Product」→「Clean Build Folder」（Shift + Cmd + K）
2. Xcodeを再起動
3. プロジェクトを再度ビルド

---

## 現在のパッケージ一覧

| パッケージ名 | バージョン | ステータス | 導入日 |
| --- | --- | --- | --- |
| Supabase Swift SDK | - | ⬜ 未導入 | - |
| Kingfisher | - | ⬜ 未導入 | - |
| SwiftLint | - | ⬜ 未導入 | - |

### ステータス凡例
- ⬜ 未導入
- 🟡 導入中
- ✅ 導入済み
- ❌ 削除済み

---

## パッケージの依存関係グラフ

```
Street-shopping-app
├── Supabase (必須)
│   ├── Auth
│   ├── PostgREST
│   ├── Storage
│   ├── Realtime
│   └── Functions
├── Kingfisher (推奨)
└── SwiftLint (推奨・開発用)
```

---

## セキュリティ上の注意

### 機密情報の管理

1. **Supabase URL・APIキーを直接コードに書かない**
   - 環境変数またはConfig.swiftで管理
   - `.gitignore`に追加

2. **Config.swiftのテンプレート作成**

```swift
// Config.swift.template (Gitにコミット)
enum Config {
    static let supabaseURL = "YOUR_SUPABASE_URL_HERE"
    static let supabaseAnonKey = "YOUR_SUPABASE_ANON_KEY_HERE"
}
```

```swift
// Config.swift (Gitにコミットしない)
enum Config {
    static let supabaseURL = "https://xxxxx.supabase.co"
    static let supabaseAnonKey = "eyJhbGc..."
}
```

3. **.gitignoreに追加**

```
# Config files with sensitive data
Config.swift
Secrets.swift
```

---

## 次のステップ

- [ ] Xcodeでプロジェクトを開く
- [ ] Supabase Swift SDKを追加
- [ ] Kingfisherを追加（推奨）
- [ ] Supabaseプロジェクトの作成（https://supabase.com/）
- [ ] Config.swiftの作成とSupabase認証情報の設定
- [ ] 動作確認用の簡易テストコードを書く

---

**最終更新日**: 2026年1月13日

**参考リンク**:
- [Swift Package Manager - Apple](https://www.swift.org/package-manager/)
- [Supabase Swift Documentation](https://supabase.com/docs/reference/swift/introduction)
- [Kingfisher Documentation](https://github.com/onevcat/Kingfisher/wiki)
