# Firebase Analyticsセットアップガイド
## Street Shopping App - セットアップガイド #3

---

## 概要

Firebase Analyticsは、以下のKPI測定に使用します：

- ✅ 滞在時間
- ✅ 回遊数（店舗→店舗の遷移）
- ✅ お気に入り店舗数の平均
- ✅ 来店者数（店舗詳細表示数）
- ✅ EC遷移数

また、Firebase Crashlyticsでクラッシュレポートも同時に設定します。

---

## ステップ1: Firebaseプロジェクト作成

### 1. Firebase Consoleにアクセス

https://console.firebase.google.com/

### 2. Googleアカウントでログイン

Gmailアカウントがあればそのまま使用可能

### 3. プロジェクトを作成

1. 「プロジェクトを追加」をクリック
2. **プロジェクト名**: `Street Shopping App`
3. 「続行」をクリック
4. **Google アナリティクス**: ✅ 有効にする（推奨）
5. 「続行」をクリック
6. **アナリティクスの場所**: `日本`
7. 利用規約に同意
8. 「プロジェクトを作成」をクリック

プロジェクト作成には約30秒かかります。

---

## ステップ2: iOSアプリを追加

### 1. iOSアプリを追加

1. プロジェクトの概要ページで「iOSアプリにFirebaseを追加」をクリック
2. または、⚙️（設定）→「プロジェクトの設定」→「アプリを追加」→「iOS」

### 2. アプリ情報を入力

| 項目 | 入力値 | 説明 |
| --- | --- | --- |
| **iOS バンドル ID** | `com.yourname.street-shopping-app` | Xcodeの Bundle Identifier と同じ |
| **アプリのニックネーム** | `Street Shopping App` | 任意（管理用） |
| **App Store ID** | 空欄 | リリース後に入力可能 |

⚠️ **重要**: Bundle IDはXcodeプロジェクトと完全に一致させてください。

### 3. 「アプリを登録」をクリック

---

## ステップ3: GoogleService-Info.plistをダウンロード

### 1. 設定ファイルをダウンロード

「GoogleService-Info.plist をダウンロード」をクリック

### 2. Xcodeに追加

1. ダウンロードした`GoogleService-Info.plist`をFinderで確認
2. Xcodeでプロジェクトを開く
3. `GoogleService-Info.plist`をXcodeのプロジェクトナビゲーターにドラッグ&ドロップ
4. 「Copy items if needed」にチェック✅
5. 「Add to targets」で`Street-shopping-app`にチェック✅
6. 「Finish」をクリック

⚠️ **重要**: `GoogleService-Info.plist`は`.gitignore`に追加されているため、Gitにコミットされません。

### 3. Firebaseコンソールで「次へ」をクリック

---

## ステップ4: Firebase SDKを追加

### 1. Swift Package Managerで追加

1. Xcodeのメニューバーから「File」→「Add Package Dependencies...」を選択
2. 検索バーに以下のURLを入力：

```
https://github.com/firebase/firebase-ios-sdk
```

3. 「Dependency Rule」で「Up to Next Major Version」を選択
4. バージョンは最新を選択（10.x以降）
5. 「Add Package」をクリック

### 2. 必要なプロダクトを選択

以下のプロダクトにチェックを入れます：

- ✅ **FirebaseAnalytics**（アプリ分析）
- ✅ **FirebaseCrashlytics**（クラッシュレポート）

他のプロダクトは**チェックを外す**

### 3. 「Add Package」をクリック

パッケージのダウンロードとリンクが完了するまで待ちます。

### 4. Firebaseコンソールで「次へ」をクリック

---

## ステップ5: Firebaseを初期化

### 1. App.swiftを編集

```swift
// Street_shopping_appApp.swift
import SwiftUI
import FirebaseCore

@main
struct Street_shopping_appApp: App {
    
    // Firebaseを初期化
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

### 2. Crashlyticsを有効化（任意）

より詳細なクラッシュレポートが必要な場合：

```swift
import SwiftUI
import FirebaseCore
import FirebaseCrashlytics

@main
struct Street_shopping_appApp: App {
    
    init() {
        FirebaseApp.configure()
        
        // Crashlyticsの設定
        #if DEBUG
        // デバッグ時はクラッシュレポートを送信しない
        Crashlytics.crashlytics().setCrashlyticsCollectionEnabled(false)
        #endif
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

### 3. ビルドして実行

1. Xcodeで「Product」→「Run」（または Cmd + R）
2. シミュレーターまたは実機で起動
3. 数秒待つ

### 4. Firebaseコンソールで確認

1. Firebaseコンソールに戻る
2. 「次へ」をクリック
3. 「コンソールに進む」をクリック
4. 数分後、「Analytics」→「ダッシュボード」でデータが表示されれば成功

---

## ステップ6: イベントトラッキングの実装

### 基本的なイベントトラッキング

```swift
import FirebaseAnalytics

// 画面表示イベント
Analytics.logEvent(AnalyticsEventScreenView, parameters: [
    AnalyticsParameterScreenName: "shopping_street",
    AnalyticsParameterScreenClass: "ShoppingStreetView"
])

// カスタムイベント
Analytics.logEvent("shop_view", parameters: [
    "shop_id": shopId,
    "shop_name": shopName
])

// EC遷移イベント
Analytics.logEvent("ec_click", parameters: [
    "product_id": productId,
    "ec_url": ecURL
])
```

### ViewModelでの実装例

```swift
class ShopDetailViewModel: ObservableObject {
    func trackShopView(shop: Shop) {
        Analytics.logEvent("shop_view", parameters: [
            "shop_id": shop.id.uuidString,
            "shop_name": shop.title
        ])
    }
    
    func trackECClick(product: Product) {
        Analytics.logEvent("ec_click", parameters: [
            "product_id": product.id.uuidString,
            "shop_id": product.shopId.uuidString
        ])
    }
}
```

---

## ステップ7: Crashlyticsの設定

### 1. dSYMアップロードスクリプトの追加

クラッシュレポートのシンボリケーション（読みやすくする）ために必要です。

1. Xcodeでプロジェクトファイルを選択
2. 「TARGETS」→「Street-shopping-app」を選択
3. 「Build Phases」タブを選択
4. 左上の「+」→「New Run Script Phase」をクリック
5. 以下のスクリプトを追加：

```bash
# Type a script or drag a script file from your workspace to insert its path.
"${BUILT_PRODUCTS_DIR}/${FRAMEWORKS_FOLDER_PATH}/FirebaseCrashlytics.framework/run"
```

6. スクリプト名を「Run Firebase Crashlytics」に変更（任意）

### 2. dSYMファイルのアップロード設定

1. 同じく「Build Phases」で新しい「Run Script Phase」を追加
2. 以下のスクリプトを追加：

```bash
"${BUILT_PRODUCTS_DIR}/${FRAMEWORKS_FOLDER_PATH}/FirebaseCrashlytics.framework/upload-symbols" \
  -gsp "${PROJECT_DIR}/Street-shopping-app/GoogleService-Info.plist" \
  -p ios "${DWARF_DSYM_FOLDER_PATH}/${DWARF_DSYM_FILE_NAME}"
```

### 3. テストクラッシュの送信

```swift
import FirebaseCrashlytics

// テストクラッシュ（開発時のみ）
Button("Test Crash") {
    fatalError("Test Crash")
}
```

実行後、アプリを再起動すると、Firebaseコンソールにクラッシュレポートが表示されます。

---

## 計測したいKPI一覧

### イベント名の定義

| KPI | イベント名 | パラメータ |
| --- | --- | --- |
| **滞在時間** | `session_start` | 自動収集 |
| **商店街表示** | `screen_view` | `screen_name: "shopping_street"` |
| **店舗表示** | `shop_view` | `shop_id`, `shop_name` |
| **商品表示** | `product_view` | `product_id`, `shop_id` |
| **EC遷移** | `ec_click` | `product_id`, `ec_url` |
| **お気に入り追加** | `add_to_favorites` | `shop_id` |
| **お気に入り削除** | `remove_from_favorites` | `shop_id` |
| **検索実行** | `search` | `search_term` |
| **店舗作成** | `shop_create` | `shop_id` |

---

## ステップ8: 動作確認

### DebugViewで確認

開発中はリアルタイムでイベントを確認できます。

1. Xcodeでアプリを実行
2. Firebaseコンソール → Analytics → DebugView
3. アプリを操作
4. DebugViewにイベントがリアルタイムで表示される

⚠️ **注意**: DebugViewを使用するには、以下のコマンドを実行：

```bash
# デバイスのUDIDを確認
xcrun simctl list devices

# DebugViewを有効化（シミュレーター）
xcrun simctl spawn booted log config --mode "level:debug" --subsystem com.google.firebase.analytics

# DebugViewを有効化（実機）
# Xcodeで Edit Scheme → Run → Arguments → Arguments Passed On Launch に追加
-FIRDebugEnabled
```

---

## トラブルシューティング

### イベントが表示されない

- アプリを再起動
- 数分〜数時間待つ（リアルタイムではない場合あり）
- DebugViewで確認

### GoogleService-Info.plistが見つからない

- Xcodeのプロジェクトナビゲーターで確認
- ターゲットに追加されているか確認

### ビルドエラー

- Clean Build Folder（Shift + Cmd + K）
- DerivedDataを削除
- Xcodeを再起動

---

## プライバシー設定

### App Tracking Transparency (ATT)

iOS 14.5以降では、トラッキングに許可が必要です。

Info.plistに以下を追加：

```xml
<key>NSUserTrackingUsageDescription</key>
<string>より良いアプリ体験のため、利用状況を分析させていただきます。</string>
```

コードで許可をリクエスト：

```swift
import AppTrackingTransparency

func requestTrackingPermission() {
    if #available(iOS 14, *) {
        ATTrackingManager.requestTrackingAuthorization { status in
            switch status {
            case .authorized:
                print("Tracking authorized")
            case .denied:
                print("Tracking denied")
            default:
                break
            }
        }
    }
}
```

---

## 参考リンク

- [Firebase iOS SDK - GitHub](https://github.com/firebase/firebase-ios-sdk)
- [Firebase Analytics - 公式ドキュメント](https://firebase.google.com/docs/analytics)
- [Firebase Crashlytics - 公式ドキュメント](https://firebase.google.com/docs/crashlytics)

---

**作成日**: 2026年1月13日

**前のガイド**: [02-supabase-setup.md](./02-supabase-setup.md)  
**次のガイド**: [04-xcode-spm-setup.md](./04-xcode-spm-setup.md)
