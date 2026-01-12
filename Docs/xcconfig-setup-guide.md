# .xcconfigセットアップガイド
## Street Shopping App - Xcode設定ファイルの使い方

---

## ファイルの場所

`.xcconfig`ファイルは、プロジェクトルートにあります：

```
/Users/masa/Desktop/dev/Street-shopping-app/Config.xcconfig
```

**注意**: Finderで隠しファイル（ドットで始まるファイル）を表示するには：

### Finderで隠しファイルを表示する方法

1. **キーボードショートカット**: `Cmd + Shift + .`（ピリオド）
2. **またはターミナル**: `defaults write com.apple.finder AppleShowAllFiles TRUE && killall Finder`

---

## Xcodeプロジェクトへの追加手順

### ステップ1: Config.xcconfigをXcodeに追加

1. **Xcodeでプロジェクトを開く**
   - `Street-shopping-app.xcodeproj`を開く

2. **プロジェクトナビゲーターでプロジェクトを選択**
   - 青いアイコン（プロジェクトファイル）を選択

3. **ファイルを追加**
   - `Config.xcconfig`をFinderから見つける
   - Xcodeのプロジェクトナビゲーターにドラッグ&ドロップ
   - または: 右クリック → "Add Files to Street-shopping-app..."

4. **オプション設定**
   - 「Copy items if needed」: ✅ チェック（推奨）
   - 「Add to targets」: `Street-shopping-app`にチェック

---

### ステップ2: Build Configurationに設定

1. **プロジェクト設定を開く**
   - プロジェクトファイル（青いアイコン）を選択
   - 「PROJECT」セクション（ターゲットではなく）を選択

2. **Infoタブを選択**

3. **Configurationsセクションを開く**

4. **各Configurationに`.xcconfig`を設定**
   - **Debug**: `Config.xcconfig`を選択
   - **Release**: `Config.xcconfig`を選択

   **方法**: 
   - Debug行の「Config」列をクリック
   - ドロップダウンから「Config.xcconfig」を選択
   - Release行も同様に設定

---

### ステップ3: Info.plistに環境変数を追加

`.xcconfig`の値をアプリから読み取るには、`Info.plist`を経由する必要があります。

#### 3-1. Info.plistを開く（または作成）

1. プロジェクトナビゲーターで`Info.plist`を探す
2. 見つからない場合、Xcodeで自動生成される場合があります
3. 必要に応じて手動で作成

#### 3-2. Info.plistに以下のキーを追加

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <!-- 既存のキー... -->
    
    <!-- Supabase Configuration -->
    <key>SUPABASE_URL</key>
    <string>$(SUPABASE_URL)</string>
    <key>SUPABASE_ANON_KEY</key>
    <string>$(SUPABASE_ANON_KEY)</string>
    
    <!-- Better Auth Configuration (Optional) -->
    <key>BETTER_AUTH_SECRET</key>
    <string>$(BETTER_AUTH_SECRET)</string>
    <key>BETTER_AUTH_URL</key>
    <string>$(BETTER_AUTH_URL)</string>
</dict>
</plist>
```

**重要**: `$(変数名)`の形式で記述することで、`.xcconfig`から値を読み取ります。

---

### ステップ4: Config.swiftを更新

`Config.swift`を以下のように更新します：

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

## 動作確認

### 1. ビルドして確認

1. Xcodeでプロジェクトをビルド（Cmd + B）
2. エラーがないか確認

### 2. デバッグ出力で確認

`Config.swift`に以下のコードを一時的に追加：

```swift
print("Supabase URL: \(Config.supabaseURL)")
print("Supabase Key: \(Config.supabaseAnonKey.prefix(20))...")
```

実行して、正しい値が表示されるか確認します。

---

## トラブルシューティング

### .xcconfigファイルが見つからない

**Finderで表示する方法**:
1. キーボードショートカット: `Cmd + Shift + .`
2. またはターミナル: 
   ```bash
   defaults write com.apple.finder AppleShowAllFiles TRUE
   killall Finder
   ```

### 値が読み取れない

1. **Build Configurationが正しく設定されているか確認**
   - プロジェクト設定 → Info → Configurations

2. **Info.plistにキーが追加されているか確認**
   - `$(変数名)`の形式になっているか

3. **ビルドをクリーン**
   - Product → Clean Build Folder (Shift + Cmd + K)
   - 再度ビルド

### ビルドエラーが出る

1. `.xcconfig`の構文を確認
   - スペースは `=` の前後に必要
   - コメントは `//` で始める

2. **ファイルの文字エンコーディング**
   - UTF-8で保存されているか確認

---

## セキュリティのベストプラクティス

### .gitignoreに追加

```gitignore
# Config files with sensitive data
Config.xcconfig
*.xcconfig
Config.swift
```

### テンプレートファイルを作成

```xcconfig
// Config.xcconfig.template
// このファイルをConfig.xcconfigにコピーして値を設定してください

SUPABASE_URL = YOUR_SUPABASE_URL_HERE
SUPABASE_ANON_KEY = YOUR_SUPABASE_ANON_KEY_HERE
BETTER_AUTH_SECRET = YOUR_BETTER_AUTH_SECRET_HERE
BETTER_AUTH_URL = YOUR_BETTER_AUTH_URL_HERE
```

このテンプレートファイルはGitにコミットしても問題ありません。

---

## まとめ

### セットアップ手順

1. ✅ `Config.xcconfig`ファイルを作成（完了）
2. ⬜ Xcodeプロジェクトに追加
3. ⬜ Build Configurationに設定
4. ⬜ Info.plistに環境変数を追加
5. ⬜ Config.swiftを更新

### 次のステップ

上記の手順を完了すれば、`.xcconfig`から環境変数を読み取れるようになります！

---

**作成日**: 2026年1月13日
