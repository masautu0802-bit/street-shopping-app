# Better Auth バックエンドサーバーセットアップガイド
## Street Shopping App - Better Auth API Server

---

## 概要

Better Authを使用するには、バックエンドAPIサーバーが必要です。このガイドでは、Honoフレームワークを使用してBetter Authサーバーを構築します。

**注意**: このバックエンドサーバーは、SwiftUIアプリとは別のプロジェクトとして構築します。

---

## 前提条件

- Node.js (v18以上) がインストールされていること
- npm または yarn がインストールされていること
- Supabaseプロジェクトが既にセットアップされていること

---

## ステップ1: プロジェクトの作成

### 1. バックエンドディレクトリの作成

```bash
# プロジェクトルートに移動
cd /Users/masa/Desktop/dev/Street-shopping-app

# バックエンドディレクトリを作成
mkdir backend
cd backend
```

### 2. npmプロジェクトの初期化

```bash
npm init -y
```

### 3. 必要なパッケージのインストール

```bash
# Better AuthとHonoサーバー
npm install better-auth hono @hono/node-server

# PostgreSQL接続（Supabase用）
npm install pg

# 型定義と開発ツール
npm install -D @types/node @types/pg typescript tsx

# 環境変数管理
npm install dotenv
```

---

## ステップ2: TypeScript設定

### tsconfig.jsonの作成

```json title="tsconfig.json"
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ESNext",
    "lib": ["ES2022"],
    "moduleResolution": "node",
    "esModuleInterop": true,
    "skipLibCheck": true,
    "strict": true,
    "resolveJsonModule": true,
    "outDir": "./dist",
    "rootDir": "./src"
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules"]
}
```

### package.jsonにスクリプトを追加

```json title="package.json"
{
  "scripts": {
    "dev": "tsx watch src/server.ts",
    "build": "tsc",
    "start": "node dist/server.js"
  }
}
```

---

## ステップ3: 環境変数の設定

### .envファイルの作成

```env title=".env"
# Better Auth設定
BETTER_AUTH_SECRET=your-secret-key-here
BETTER_AUTH_URL=http://localhost:3000

# Supabase接続（データベース）
DATABASE_URL=postgresql://postgres:[YOUR-PASSWORD]@db.sviwckxdtpfpyfxpznev.supabase.co:5432/postgres

# Supabase設定（認証情報）
SUPABASE_URL=https://sviwckxdtpfpyfxpznev.supabase.co
SUPABASE_ANON_KEY=sb_publishable_2cl36QzGIbTvF7semh7Tag_BmNagm0k
```

**重要**: 
- `BETTER_AUTH_SECRET`は安全なランダム文字列に変更してください
- `DATABASE_URL`の`[YOUR-PASSWORD]`をSupabaseのデータベースパスワードに置き換えてください
- `.env`ファイルは`.gitignore`に追加してください

### .gitignoreに追加

```gitignore title=".gitignore"
node_modules/
dist/
.env
*.log
```

---

## ステップ4: Better Authの設定

### auth.tsの作成

```ts title="src/auth.ts"
import { betterAuth } from "better-auth";
import { Pool } from "pg";
import "dotenv/config";

export const auth = betterAuth({
  database: new Pool({
    connectionString: process.env.DATABASE_URL,
  }),
  baseURL: process.env.BETTER_AUTH_URL || "http://localhost:3000",
  secret: process.env.BETTER_AUTH_SECRET!,
  emailAndPassword: {
    enabled: true,
  },
  // 匿名ログイン（要件定義に記載）
  plugins: [
    // anonymous() プラグインが必要な場合
  ],
});
```

---

## ステップ5: サーバーの作成

### server.tsの作成

```ts title="src/server.ts"
import { Hono } from "hono";
import { serve } from "@hono/node-server";
import { cors } from "hono/cors";
import { auth } from "./auth";
import "dotenv/config";

const app = new Hono();

// CORS設定（iOSアプリからのアクセスを許可）
app.use("*", cors({
  origin: ["http://localhost:8080", "app://localhost"], // iOSシミュレーター用
  credentials: true,
  allowMethods: ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
  allowHeaders: ["Content-Type", "Authorization", "Cookie"],
}));

// Better Authのハンドラーをマウント
app.all("/api/auth/*", (c) => auth.handler(c.req.raw));

// ヘルスチェックエンドポイント
app.get("/health", (c) => {
  return c.json({ 
    status: "ok",
    service: "Better Auth API Server",
    version: "1.0.0"
  });
});

// ルートエンドポイント
app.get("/", (c) => {
  return c.json({ 
    message: "Better Auth API Server",
    endpoints: {
      health: "/health",
      auth: "/api/auth/*"
    }
  });
});

const port = Number(process.env.PORT) || 3000;

serve({
  fetch: app.fetch,
  port: port,
});

console.log(`✅ Better Auth server running on http://localhost:${port}`);
console.log(`📡 Auth endpoints: http://localhost:${port}/api/auth/*`);
```

**注意**: Hono v5の場合、corsのインポート方法が異なる場合があります。必要に応じて調整してください。

---

## ステップ6: データベースマイグレーション

Better Authが使用するテーブルを作成します。

### マイグレーションの実行

```bash
# Better Auth CLIでスキーマを生成
npx @better-auth/cli generate

# マイグレーションを実行
npx @better-auth/cli migrate
```

または、手動でSQLを実行する場合：

```sql
-- Better Authが必要とするテーブル
-- (Better Auth CLIを使用することを推奨)
```

---

## ステップ7: サーバーの起動

### 開発モードで起動

```bash
npm run dev
```

### 本番モードで起動

```bash
npm run build
npm start
```

サーバーが起動すると、以下のメッセージが表示されます：

```
✅ Better Auth server running on http://localhost:3000
📡 Auth endpoints: http://localhost:3000/api/auth/*
```

---

## ステップ8: 動作確認

### ヘルスチェック

```bash
curl http://localhost:3000/health
```

レスポンス例：
```json
{
  "status": "ok",
  "service": "Better Auth API Server",
  "version": "1.0.0"
}
```

### Better Authエンドポイントの確認

```bash
curl http://localhost:3000/api/auth/ok
```

---

## プロジェクト構造

```
backend/
├── src/
│   ├── auth.ts          # Better Auth設定
│   └── server.ts        # サーバー本体
├── dist/                # ビルド成果物（自動生成）
├── node_modules/        # 依存関係（自動生成）
├── .env                 # 環境変数（.gitignore）
├── .gitignore
├── package.json
├── tsconfig.json
└── README.md
```

---

## 次のステップ

バックエンドサーバーが起動したら：

1. ✅ SwiftUIアプリからHTTP APIクライアントを実装
2. ✅ 認証機能の実装（サインイン、サインアップ、サインアウト）
3. ✅ セッション管理の実装

---

## トラブルシューティング

### ポートが既に使用されている場合

```bash
# 別のポートを指定
PORT=3001 npm run dev
```

### データベース接続エラーの場合

- `.env`の`DATABASE_URL`が正しいか確認
- Supabaseのデータベースパスワードが正しいか確認
- Supabaseの接続設定で外部接続が許可されているか確認

### CORSエラーの場合

`server.ts`のCORS設定を確認し、iOSアプリのオリジンを追加してください。

---

## 参考リンク

- [Better Auth公式ドキュメント](https://better-auth.com/docs)
- [Hono公式ドキュメント](https://hono.dev/)
- [Supabase PostgreSQL接続](https://supabase.com/docs/guides/database/connecting-to-postgres)

---

**作成日**: 2026年1月13日
