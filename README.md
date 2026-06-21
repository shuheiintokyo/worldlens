# WorldLens

世界の主要英語メディアの論点を日本語で紹介し、英語読解をサポートするビジネスパーソン向けニュースダイジェスト。

## ファイル構成

```
worldlens/
├── index.html      # フロントページ（Supabase + localStorageキャッシュ）
├── admin.html      # 記事管理・SQL生成ツール
├── config.js       # Supabase設定（URL・anon key）
├── schema.sql      # DBスキーマ + 初期データ（初回のみ実行）
└── README.md
```

## セットアップ手順

### 1. Supabase でスキーマを作成

Supabase Dashboard → SQL Editor → `schema.sql` の内容を貼り付けて実行。

### 2. GitHub Pages でホスト

```bash
git clone https://github.com/shuheiintokyo/worldlens.git
cd worldlens
# ファイルをコピーしてpush
git add .
git commit -m "initial commit"
git push origin main
```

GitHub → Settings → Pages → Source: `main` ブランチ に設定。

### 3. 記事の追加

`admin.html` を開き：
1. フォームに記事情報を入力
2. 「SQL を生成」をクリック → SQLがクリップボードにコピーされる
3. Supabase SQL Editor に貼り付けて実行

## 技術スタック

- **フロント**: 純粋なHTML/CSS/JS（フレームワークなし）
- **DB**: Supabase（PostgreSQL）無料tier
- **キャッシュ**: localStorage（24時間TTL）
- **ホスト**: GitHub Pages（無料）

## Supabase 無料tierの制限

| 項目 | 無料 |
|---|---|
| Database | 500 MB |
| Monthly active users | 50,000 |
| Egress | 5 GB/月 |

キャッシュ設計により実際のリクエスト数は大幅に削減されます。
