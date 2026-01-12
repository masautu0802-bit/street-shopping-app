# 内部設計書  
## 縦スクロール商店街アプリ

---

## 1. システム構成

### 1.1 想定技術スタック

- フロントエンド：iOS（SwiftUI）
- バックエンド：Supabase
- 認証：匿名ログイン / 簡易ログイン
- データベース：PostgreSQL

---

## 2. データ設計

### 2.1 users テーブル

| カラム名 | 型 | 備考 |
| --- | --- | --- |
| id | UUID | |
| created_at | timestamp | |

---

### 2.2 shops テーブル

| カラム名 | 型 | 備考 |
| --- | --- | --- |
| id | UUID | |
| owner_id | UUID | users.id |
| title | text | 店名 |
| theme | text | 任意 |
| activity_score | int | 活動度 |
| created_at | timestamp | |
| updated_at | timestamp | |

---

### 2.3 products テーブル

| カラム名 | 型 | 備考 |
| --- | --- | --- |
| id | UUID | |
| shop_id | UUID | shops.id |
| ec_url | text | 必須 |
| image_url | text | 必須 |
| comment | text | 任意 |
| reason | text | 任意 |
| created_at | timestamp | |

---

### 2.4 shop_stats テーブル

| カラム名 | 型 |
| --- | --- |
| shop_id | UUID |
| visit_count | int |
| ec_click_count | int |

---

## 3. 表示ロジック

### 3.1 店表示スコア（例）

```text
表示スコア =
  activity_score
+ 新規店ブースト
+ ランダム係数
