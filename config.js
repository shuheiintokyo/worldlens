// ============================================================
//  WorldLens — Supabase 設定
//  このファイルは .gitignore に追加してください
//  ただし anon key は公開しても安全（読み取り専用）
// ============================================================
const SUPABASE_URL  = 'https://fedztzeieqifpjogamel.supabase.co';
const SUPABASE_ANON = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZlZHp0emVpZXFpZnBqb2dhbWVsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODIwMzY5NzMsImV4cCI6MjA5NzYxMjk3M30.EcCrDGhA5qmW2EvwnzqMQFMEFouEJPcQ6N8Iho2omtw';
const CACHE_KEY     = 'wl_articles_v1';
const CACHE_TTL_MS  = 24 * 60 * 60 * 1000; // 24時間
