# Supabaseセットアップガイド
## Street Shopping App - セットアップガイド #2

---

## 概要

Supabaseは、本アプリのバックエンドとして以下の機能を提供します：

- ✅ PostgreSQLデータベース
- ✅ REST API（自動生成）
- ✅ ユーザー認証
- ✅ ファイルストレージ
- ✅ リアルタイム機能

---

## 前提条件

- Googleアカウント、GitHubアカウント、またはメールアドレス
- インターネット接続

---

## ステップ1: アカウント作成

### 1. Supabase公式サイトにアクセス

https://supabase.com/

### 2. サインアップ

1. 右上の「Start your project」をクリック
2. サインアップ方法を選択：
   - **GitHub（推奨）**: GitHubアカウントで連携
   - Google: Googleアカウントで連携
   - Email: メールアドレスで登録

3. 必要に応じて認証を完了

### 3. ダッシュボードにアクセス

- サインアップ完了後、自動的にダッシュボードに遷移
- https://app.supabase.com/ で常時アクセス可能

---

## ステップ2: プロジェクト作成

### 1. 新規プロジェクト作成

1. ダッシュボードで「New project」をクリック

2. **Organization（組織）の選択または作成**
   - 初回の場合、自動的に作成される
   - 組織名: 自分の名前やプロジェクト名（例: `street-shopping-app`）

3. **プロジェクト設定を入力**

| 項目 | 設定値 | 説明 |
| --- | --- | --- |
| **Name** | `street-shopping-app` | プロジェクト名（小文字、ハイフン可） |
| **Database Password** | 強力なパスワード | 自動生成を推奨（コピーして保存） |
| **Region** | `Northeast Asia (Tokyo)` | 日本の場合は東京を選択 |
| **Pricing Plan** | `Free` | 無料プランを選択 |

4. 「Create new project」をクリック

### 2. プロジェクトの起動を待つ

- プロジェクトの起動には約2分かかります
- 進捗バーが表示されます

---

## ステップ3: データベースのセットアップ

### 1. テーブル作成

プロジェクトが起動したら、データベーステーブルを作成します。

#### 左サイドバーから「Table Editor」を選択

#### テーブル1: `users`

1. 「Create a new table」をクリック
2. 以下の設定で作成：

```sql
-- usersテーブル
CREATE TABLE users (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- RLS（Row Level Security）を有効化
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
```

#### テーブル2: `shops`

```sql
-- shopsテーブル
CREATE TABLE shops (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  owner_id UUID REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  theme TEXT,
  activity_score INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- インデックス作成
CREATE INDEX idx_shops_owner_id ON shops(owner_id);
CREATE INDEX idx_shops_activity_score ON shops(activity_score);

-- RLSを有効化
ALTER TABLE shops ENABLE ROW LEVEL SECURITY;
```

#### テーブル3: `products`

```sql
-- productsテーブル
CREATE TABLE products (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  shop_id UUID REFERENCES shops(id) ON DELETE CASCADE,
  ec_url TEXT NOT NULL,
  image_url TEXT NOT NULL,
  comment TEXT,
  reason TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- インデックス作成
CREATE INDEX idx_products_shop_id ON products(shop_id);

-- RLSを有効化
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
```

#### テーブル4: `shop_stats`

```sql
-- shop_statsテーブル
CREATE TABLE shop_stats (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  shop_id UUID REFERENCES shops(id) ON DELETE CASCADE UNIQUE,
  visit_count INTEGER DEFAULT 0,
  ec_click_count INTEGER DEFAULT 0,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- インデックス作成
CREATE INDEX idx_shop_stats_shop_id ON shop_stats(shop_id);

-- RLSを有効化
ALTER TABLE shop_stats ENABLE ROW LEVEL SECURITY;
```

### 2. SQL Editorで実行

1. 左サイドバーから「SQL Editor」を選択
2. 「New query」をクリック
3. 上記のSQLを1つずつコピー&ペースト
4. 「Run」をクリックして実行

---

## ステップ4: Row Level Security（RLS）ポリシーの設定

セキュリティのため、RLSポリシーを設定します。

### 初期設定（全員が読み取り可能）

```sql
-- 全員がshopsを読み取れる
CREATE POLICY "Enable read access for all users" ON shops
  FOR SELECT USING (true);

-- 全員がproductsを読み取れる
CREATE POLICY "Enable read access for all users" ON products
  FOR SELECT USING (true);

-- 全員がshop_statsを読み取れる
CREATE POLICY "Enable read access for all users" ON shop_stats
  FOR SELECT USING (true);

-- 認証ユーザーは自分のshopを作成・更新・削除できる
CREATE POLICY "Enable insert for authenticated users only" ON shops
  FOR INSERT WITH CHECK (auth.uid() = owner_id);

CREATE POLICY "Enable update for owners only" ON shops
  FOR UPDATE USING (auth.uid() = owner_id);

CREATE POLICY "Enable delete for owners only" ON shops
  FOR DELETE USING (auth.uid() = owner_id);
```

---

## ステップ5: テストデータの投入

動作確認用にテストデータを投入します。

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

## ステップ6: API認証情報の取得

Swift SDKから接続するために、認証情報を取得します。

### 1. Project Settings を開く

左サイドバー下部の「Settings」→「API」を選択

### 2. 必要な情報をコピー

| 項目 | 説明 | 使用場所 |
| --- | --- | --- |
| **Project URL** | `https://xxxxx.supabase.co` | `Config.swift` |
| **Project API keys** の `anon` `public` | 公開API キー | `Config.swift` |
| **Project API keys** の `service_role` | サービスロールキー | **使用しない**（サーバー側のみ） |

### 3. Config.swiftに設定

```swift
// Config.swift
import Foundation

enum Config {
    static let supabaseURL = "https://xxxxx.supabase.co"
    static let supabaseAnonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

⚠️ **重要**: `service_role`キーは**絶対にクライアントアプリに含めない**でください。

---

## ステップ7: Storageの設定

画像アップロード用のストレージバケットを作成します。

### 1. Storageページを開く

左サイドバーから「Storage」を選択

### 2. 新しいバケットを作成

1. 「Create a new bucket」をクリック
2. 以下の設定で作成：

| 項目 | 設定値 |
| --- | --- |
| **Name** | `shop-images` |
| **Public bucket** | ✅ チェックを入れる（公開画像のため） |

3. 「Create bucket」をクリック

### 3. Storageポリシーの設定

```sql
-- 全員が画像を読み取れる
CREATE POLICY "Public Access" ON storage.objects FOR SELECT USING (bucket_id = 'shop-images');

-- 認証ユーザーのみがアップロードできる
CREATE POLICY "Authenticated users can upload" ON storage.objects 
  FOR INSERT WITH CHECK (bucket_id = 'shop-images' AND auth.role() = 'authenticated');
```

---

## ステップ8: 認証の設定

### 1. Authenticationページを開く

左サイドバーから「Authentication」を選択

### 2. 認証プロバイダーの設定

「Providers」タブで以下を有効化：

- ✅ **Email**（デフォルトで有効）
- ✅ **Anonymous**（匿名ログイン）

### 3. Anonymous認証を有効化

1. 「Anonymous」を選択
2. 「Enable Anonymous sign-ins」をONに
3. 「Save」をクリック

---

## ステップ9: 動作確認

### ブラウザで確認

1. 「Table Editor」で各テーブルにデータが表示されることを確認
2. 「API Docs」で自動生成されたAPIドキュメントを確認

---

## 次のステップ

✅ Supabaseのセットアップが完了しました！

次は、Xcodeプロジェクトに**Supabase Swift SDK**を追加します。

→ [dependencies.md](../dependencies.md) を参照

---

## トラブルシューティング

### プロジェクトが起動しない

- ブラウザをリフレッシュ
- 数分待ってから再度アクセス

### SQLエラーが出る

- SQL文の構文を確認
- テーブルが既に存在していないか確認

### API接続ができない

- Project URLとAPI Keyが正しいか確認
- `anon/public`キーを使用しているか確認（`service_role`は使用禁止）

---

## セキュリティのベストプラクティス

### ✅ 推奨

- RLS（Row Level Security）を必ず有効化
- `anon`キーのみをクライアントで使用
- 機密情報は環境変数で管理

### ❌ 禁止

- `service_role`キーをクライアントに含める
- RLSを無効化したまま本番運用
- データベースパスワードをコードにハードコード

---

## 参考リンク

- [Supabase公式ドキュメント](https://supabase.com/docs)
- [Supabase Swift SDK](https://github.com/supabase/supabase-swift)
- [PostgreSQL Tutorial](https://www.postgresqltutorial.com/)

---

**作成日**: 2026年1月13日

**前のガイド**: [01-apple-developer-account.md](./01-apple-developer-account.md)  
**次のガイド**: [03-firebase-analytics-setup.md](./03-firebase-analytics-setup.md)
