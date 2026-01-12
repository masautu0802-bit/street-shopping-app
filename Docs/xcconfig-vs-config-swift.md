# .xcconfig vs Config.swift
## 環境変数管理のベストプラクティス

---

## 2つのアプローチ

### Option 1: .xcconfig（推奨）

**メリット**:
- ✅ Xcodeネイティブの機能
- ✅ ビルド設定に統合
- ✅ Debug/Release環境で異なる値を設定可能
- ✅ コンパイル時に値が埋め込まれる
- ✅ より安全（実行時に変更不可）

**デメリット**:
- ⚠️ Info.plistを経由する必要がある
- ⚠️ セットアップがやや複雑

---

### Option 2: Config.swift（シンプル）

**メリット**:
- ✅ セットアップが簡単
- ✅ Swiftコードから直接アクセス
- ✅ 型安全

**デメリット**:
- ⚠️ ソースコードに含まれる（セキュリティリスク）
- ⚠️ .gitignoreで除外が必須

---

## 推奨: .xcconfigを使用する方法

既に`.xcconfig`ファイルが作成されているので、こちらを使用することを推奨します。

### ステップ1: .xcconfigファイルの確認

現在の`.xcconfig`ファイル:

```
SUPABASE_URL=https://sviwckxdtpfpyfxpznev.supabase.co
SUPABASE_ANON_KEY=sb_publishable_2cl36QzGIbTvF7semh7Tag_BmNagm0k
BETTER_AUTH_SECRET=xPL6MSFLouaX3gyMyTq1YRYysO1g1C2S
BETTER_AUTH_URL=http://localhost:3000
```

**修正が必要**: スペースを削除

```xcconfig
SUPABASE_URL = https://sviwckxdtpfpyfxpznev.supabase.co
SUPABASE_ANON_KEY = sb_publishable_2cl36QzGIbTvF7semh7Tag_BmNagm0k
BETTER_AUTH_SECRET = xPL6MSFLouaX3gyMyTq1YRYysO1g1C2S
BETTER_AUTH_URL = http://localhost:3000
```

---

### ステップ2: .xcconfigをXcodeプロジェクトに追加

1. Xcodeでプロジェクトを開く
2. プロジェクトナビゲーターで`.xcconfig`ファイルをドラッグ&ドロップ
3. 「Copy items if needed」にチェック

---

### ステップ3: Build Configurationに設定

1. プロジェクトファイル（青いアイコン）を選択
2. 「Info」タブを選択
3. 「Configurations」セクションで:
   - **Debug**: `.xcconfig`を選択
   - **Release**: `.xcconfig`を選択

---

### ステップ4: Info.plistに値を追加

`.xcconfig`の値をアプリから読み取るには、`Info.plist`を経由する必要があります。

1. `Info.plist`を開く（または作成）
2. 以下のキーを追加:

```xml
<key>SUPABASE_URL</key>
<string>$(SUPABASE_URL)</string>
<key>SUPABASE_ANON_KEY</key>
<string>$(SUPABASE_ANON_KEY)</string>
<key>BETTER_AUTH_SECRET</key>
<string>$(BETTER_AUTH_SECRET)</string>
<key>BETTER_AUTH_URL</key>
<string>$(BETTER_AUTH_URL)</string>
```

---

### ステップ5: Swiftコードから読み取る

`Config.swift`を以下のように変更:

```swift
// Config.swift
import Foundation

enum Config {
    // MARK: - Supabase Configuration
    
    /// Supabase Project URL
    static var supabaseURL: String {
        guard let url = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String else {
            fatalError("SUPABASE_URL not found in Info.plist")
        }
        return url
    }
    
    /// Supabase Anon/Public Key
    static var supabaseAnonKey: String {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String else {
            fatalError("SUPABASE_ANON_KEY not found in Info.plist")
        }
        return key
    }
    
    // MARK: - Better Auth Configuration (Optional)
    
    static var betterAuthSecret: String? {
        return Bundle.main.object(forInfoDictionaryKey: "BETTER_AUTH_SECRET") as? String
    }
    
    static var betterAuthURL: String? {
        return Bundle.main.object(forInfoDictionaryKey: "BETTER_AUTH_URL") as? String
    }
    
    // MARK: - App Configuration
    
    /// アプリのバージョン
    static let appVersion = "1.0.0"
    
    /// デバッグモード
    #if DEBUG
    static let isDebugMode = true
    #else
    static let isDebugMode = false
    #endif
    
    // MARK: - API Configuration
    
    /// APIタイムアウト（秒）
    static let apiTimeout: TimeInterval = 30.0
    
    /// ページネーションのデフォルトサイズ
    static let defaultPageSize = 20
    
    // MARK: - Cache Configuration
    
    /// 画像キャッシュの最大メモリサイズ（バイト）
    static let maxImageCacheMemorySize = 50_000_000 // 50 MB
    
    /// 画像キャッシュの最大ディスクサイズ（バイト）
    static let maxImageCacheDiskSize = 100_000_000 // 100 MB
}
```

---

## より良いアプローチ: 環境ごとに分ける

### ファイル構成

```
Street-shopping-app/
├── Config/
│   ├── Debug.xcconfig
│   ├── Release.xcconfig
│   └── Config.swift
```

### Debug.xcconfig

```xcconfig
// Debug.xcconfig
SUPABASE_URL = https://sviwckxdtpfpyfxpznev.supabase.co
SUPABASE_ANON_KEY = sb_publishable_2cl36QzGIbTvF7semh7Tag_BmNagm0k
BETTER_AUTH_URL = http://localhost:3000
```

### Release.xcconfig

```xcconfig
// Release.xcconfig
SUPABASE_URL = https://sviwckxdtpfpyfxpznev.supabase.co
SUPABASE_ANON_KEY = sb_publishable_2cl36QzGIbTvF7semh7Tag_BmNagm0k
BETTER_AUTH_URL = https://api.yourapp.com
```

### Build Configurationに設定

- **Debug**: `Debug.xcconfig`
- **Release**: `Release.xcconfig`

---

## セキュリティのベストプラクティス

### .gitignoreに追加

```gitignore
# Config files with sensitive data
*.xcconfig
Config.swift
Secrets.swift
```

### テンプレートファイルを用意

```xcconfig
// .xcconfig.template
SUPABASE_URL = YOUR_SUPABASE_URL_HERE
SUPABASE_ANON_KEY = YOUR_SUPABASE_ANON_KEY_HERE
BETTER_AUTH_SECRET = YOUR_BETTER_AUTH_SECRET_HERE
BETTER_AUTH_URL = YOUR_BETTER_AUTH_URL_HERE
```

---

## 比較表

| 項目 | .xcconfig | Config.swift |
| --- | --- | --- |
| **セットアップ** | やや複雑 | 簡単 |
| **セキュリティ** | 高い | 中程度 |
| **環境分離** | 容易 | 手動 |
| **ビルド統合** | ネイティブ | 手動 |
| **型安全** | なし | あり |
| **推奨度** | ⭐⭐⭐ | ⭐⭐ |

---

## 最終推奨

### このプロジェクトでは

**`.xcconfig` + `Config.swift`の組み合わせを推奨**

1. **`.xcconfig`**: 環境変数の定義
2. **`Config.swift`**: 環境変数の読み取り + アプリ設定

**理由**:
- ✅ セキュリティが高い
- ✅ 環境ごとに設定を分けやすい
- ✅ Xcodeネイティブの機能を活用
- ✅ 型安全なアクセス

---

## 実装手順（推奨）

### 1. .xcconfigファイルを修正

スペースを適切に配置:

```xcconfig
SUPABASE_URL = https://sviwckxdtpfpyfxpznev.supabase.co
SUPABASE_ANON_KEY = sb_publishable_2cl36QzGIbTvF7semh7Tag_BmNagm0k
BETTER_AUTH_SECRET = xPL6MSFLouaX3gyMyTq1YRYysO1g1C2S
BETTER_AUTH_URL = http://localhost:3000
```

### 2. .xcconfigをXcodeプロジェクトに追加

### 3. Build Configurationに設定

### 4. Info.plistに値を追加

### 5. Config.swiftを更新（上記のコード参照）

---

これで、`.xcconfig`を使用した安全な環境変数管理ができます！

---

**作成日**: 2026年1月13日
