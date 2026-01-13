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
