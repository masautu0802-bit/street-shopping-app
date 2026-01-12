# Better Auth 統合ガイド
## Street Shopping App - Better Auth採用について

---

## Better Authとは

Better Authは、TypeScript/JavaScript向けの認証フレームワークです。以下の特徴があります：

- ✅ フレームワーク非依存（Next.js、Express、Hono等に対応）
- ✅ 豊富な認証方式（Email/Password、OAuth、Passkey等）
- ✅ SupabaseのPostgreSQLデータベースと統合可能
- ✅ 柔軟なプラグインシステム
- ✅ オープンソース

---

## 重要な注意点

### ⚠️ Better Authは主にサーバーサイド向け

Better Authは、**バックエンドAPIサーバー**として動作する認証フレームワークです：

- ❌ **Swift/iOS向けのネイティブクライアントライブラリは存在しません**
- ✅ **REST APIとしてHTTPリクエストでアクセス可能**
- ✅ **Expo（React Native）には統合がありますが、SwiftUIにはありません**

### 📱 SwiftUIアプリでの使用パターン

SwiftUIアプリからBetter Authを使用する場合、以下の構成になります：

```
SwiftUI App (iOS)
    ↓ HTTPリクエスト
Better Auth API Server (Express/Hono/Next.js等)
    ↓
Supabase PostgreSQL (データベース)
```

---

## 統合パターンの選択

### 🎯 Option 1: Better Auth + バックエンドサーバー（推奨パターン）

Better AuthをバックエンドAPIサーバーとして構築し、SwiftUIアプリからHTTP API経由で使用します。

**構成**:
- **フロントエンド**: SwiftUI（iOSアプリ）
- **バックエンド**: Better Auth（Express/Hono/Next.js等）
- **データベース**: Supabase PostgreSQL（既存）

**メリット**:
- ✅ Better Authの機能をフル活用
- ✅ セキュリティが高い（サーバーサイドで認証処理）
- ✅ フレキシブルなカスタマイズ

**デメリット**:
- ❌ バックエンドサーバーの構築・運用が必要
- ❌ 追加のインフラコスト
- ❌ 開発・運用コストが増加

**必要なもの**:
1. バックエンドサーバー（Express、Hono、Next.js等）
2. Better Authの設定
3. Supabase PostgreSQLとの接続
4. SwiftUI側でのHTTP APIクライアント実装

---

### Option 2: Supabase Authを直接使用（現在の構成）

Supabase Authを直接使用し、Swift SDKで認証を行います。

**構成**:
- **フロントエンド**: SwiftUI（iOSアプリ）
- **認証**: Supabase Auth SDK（直接接続）
- **データベース**: Supabase PostgreSQL

**メリット**:
- ✅ セットアップが簡単
- ✅ Supabaseの機能を直接活用
- ✅ 追加サーバー不要
- ✅ コスト効率が良い

**デメリット**:
- ❌ Better Authの機能は使用不可

---

### Option 3: Better AuthとSupabaseを組み合わせる

Better Authをバックエンドに構築し、SupabaseのPostgreSQLをデータベースとして使用します。

**構成**:
- **フロントエンド**: SwiftUI（iOSアプリ）
- **バックエンド**: Better Auth（Express/Hono等）
- **データベース**: Supabase PostgreSQL（既存）

**メリット**:
- ✅ Better Authの機能を活用
- ✅ SupabaseのPostgreSQLを活用
- ✅ データベースは既存のSupabaseを使用

**デメリット**:
- ❌ バックエンドサーバーの構築が必要
- ❌ 開発・運用コストが増加

---

## 推奨アプローチ

### 現在のプロジェクト状況を考慮すると

1. **プロジェクト期間**: 1ヶ月（短期）
2. **開発体制**: 個人開発
3. **既存インフラ**: Supabase（既にセットアップ済み）

### 💡 推奨: **Option 2（Supabase Auth）を採用**

**理由**:
- ✅ 開発期間が短い（1ヶ月）
- ✅ 個人開発でリソースが限られている
- ✅ 既にSupabaseをセットアップ済み
- ✅ バックエンドサーバーの構築が不要
- ✅ コスト効率が良い（無料枠で十分）

### Better Authを採用する場合

**条件**:
- ✅ バックエンドサーバーの構築に時間を割ける
- ✅ サーバーの運用・管理が可能
- ✅ Better Authの機能が本当に必要

**必要な追加作業**:
1. バックエンドサーバーの構築（Express/Hono/Next.js）
2. Better Authのセットアップ
3. SwiftUI側でのHTTP APIクライアント実装
4. サーバーのデプロイ・運用

**推定時間**: 追加で1〜2週間

---

## Better Authを採用する場合の実装ガイド

もしBetter Authを採用する場合、以下の手順で実装します：

### ステップ1: バックエンドサーバーの選択

以下のいずれかを選択：

| フレームワーク | 推奨度 | 理由 |
| --- | --- | --- |
| **Hono** | ⭐⭐⭐ | 軽量、高速、TypeScript対応 |
| **Express** | ⭐⭐ | 広く使われている、情報が多い |
| **Next.js API Routes** | ⭐⭐ | フルスタック開発に適している |

**推奨**: **Hono**（軽量で高速、TypeScriptに最適化）

---

### ステップ2: Better Authのセットアップ

#### 1. プロジェクト作成

```bash
# バックエンドプロジェクトの作成
mkdir street-shopping-api
cd street-shopping-api
npm init -y
npm install better-auth hono @hono/node-server
npm install -D @types/node typescript tsx
```

#### 2. Better Authの設定

```ts title="auth.ts"
import { betterAuth } from "better-auth";
import { Pool } from "pg";

export const auth = betterAuth({
  database: new Pool({
    connectionString: process.env.DATABASE_URL, // Supabaseの接続文字列
  }),
  baseURL: process.env.BETTER_AUTH_URL || "http://localhost:3000",
  secret: process.env.BETTER_AUTH_SECRET!,
  emailAndPassword: {
    enabled: true,
  },
  socialProviders: {
    // 必要に応じて追加
  },
});
```

#### 3. サーバーの設定

```ts title="server.ts"
import { Hono } from "hono";
import { serve } from "@hono/node-server";
import { auth } from "./auth";

const app = new Hono();

// Better Authのハンドラーをマウント
app.all("/api/auth/*", (c) => auth.handler(c.req.raw));

// ヘルスチェック
app.get("/health", (c) => c.json({ status: "ok" }));

serve({
  fetch: app.fetch,
  port: 3000,
});

console.log("Better Auth server running on http://localhost:3000");
```

---

### ステップ3: SwiftUI側での実装

#### 1. HTTP APIクライアントの作成

```swift
// AuthService.swift
import Foundation

class AuthService {
    private let baseURL = "http://localhost:3000/api/auth"
    
    func signIn(email: String, password: String) async throws {
        let url = URL(string: "\(baseURL)/sign-in/email")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = [
            "email": email,
            "password": password
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw AuthError.invalidCredentials
        }
        
        // セッション情報を保存
        // ...
    }
    
    func signUp(email: String, password: String, name: String) async throws {
        // 同様の実装
    }
    
    func signOut() async throws {
        // 実装
    }
    
    func getSession() async throws -> Session? {
        // 実装
    }
}
```

#### 2. ViewModelでの使用

```swift
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    private let authService = AuthService()
    
    func signIn(email: String, password: String) async {
        do {
            try await authService.signIn(email: email, password: password)
            await MainActor.run {
                isAuthenticated = true
            }
        } catch {
            print("Sign in error: \(error)")
        }
    }
}
```

---

## 比較表

| 項目 | Supabase Auth | Better Auth |
| --- | --- | --- |
| **セットアップ時間** | 1時間 | 1〜2週間 |
| **インフラ** | 不要（Supabaseが提供） | 必要（サーバー構築） |
| **コスト** | 無料（初期） | サーバー運用費用 |
| **機能** | 基本的な認証機能 | 豊富な認証機能 |
| **カスタマイズ性** | 中 | 高 |
| **Swift SDK** | ✅ 公式提供 | ❌ HTTP API経由 |
| **開発コスト** | 低 | 高 |

---

## 最終推奨

### 現時点での推奨: **Supabase Auth**

**理由**:
1. ✅ **開発期間が短い（1ヶ月）**
2. ✅ **個人開発でリソースが限られている**
3. ✅ **既にSupabaseをセットアップ済み**
4. ✅ **Swift SDKが公式提供されている**
5. ✅ **バックエンドサーバー不要**

### Better Authを採用する場合

**推奨タイミング**:
- ✅ Ver 1.1以降で検討
- ✅ バックエンドサーバーを構築する余裕がある場合
- ✅ Better Authの特定機能が本当に必要な場合

---

## 次のステップ

### Supabase Authを採用する場合

1. ✅ Supabase Auth SDKをXcodeに追加
2. ✅ 認証機能の実装
3. ✅ セッション管理の実装

### Better Authを採用する場合

1. ⬜ バックエンドサーバーの構築（Hono推奨）
2. ⬜ Better Authのセットアップ
3. ⬜ SwiftUI側でのHTTP APIクライアント実装
4. ⬜ テスト・デバッグ

---

## ご質問

Better Authを採用したい理由を教えていただけますか？

- 特定の機能が必要ですか？（例: Passkey、複雑なOAuth設定）
- セキュリティ要件がありますか？
- 将来的な拡張性を重視しますか？

理由が明確になれば、より適切な提案ができます！

---

**作成日**: 2026年1月13日

**参考リンク**:
- [Better Auth公式サイト](https://better-auth.com/)
- [Better Authドキュメント](https://better-auth.com/docs)
- [Supabase Auth Swift SDK](https://github.com/supabase/supabase-swift)
