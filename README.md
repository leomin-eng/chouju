# ChouJu

健康記録を管理するWebアプリケーションです。
（身長・体重・血圧・睡眠時間などの記録、受診計画、健診情報の管理）

## 開発環境

- 言語：Ruby 4.0.6
- フレームワーク：Rails 8.1.4.1
- データベース：PostgreSQL 18.6

## 実行手順

```bash
# 1. クローン
git clone https://github.com/leomin-eng/chouju.git
cd chouju

# 2. 依存関係のインストール
bundle install

# 3. PostgreSQLの起動
sudo service postgresql start

# 4. データベースの作成
bin/rails db:create

# 5. 起動
bin/rails s
```

起動後、ブラウザで http://localhost:3000 にアクセスしてください。

## 設計資料

- [チェックシート]([共有リンク])
- [カタログ設計]([共有リンク])
- [テーブル定義書]([共有リンク])
- [ワイヤーフレーム]([共有リンク])

### ER図

![ER図](docs/er.png)

### 画面遷移図

![画面遷移図](docs/screen-transition.png)