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

- [チェックシート](https://docs.google.com/spreadsheets/d/1Ax1T0DVyJsjmypDhBlJqr1qOeMaPZ5O9nEW0qEzxhM0/edit?usp=sharing)
- [カタログ設計](https://docs.google.com/spreadsheets/d/11ZjLrFQnUtkQkX0AxhYA6QL40P4xA0z6V4YXT4We9JY/edit?usp=sharing)
- [テーブル定義書](https://docs.google.com/spreadsheets/d/1yruIFuGd1cmYm_jRsU_ErlgyupKo0ni5jMEQeizTsWc/edit?usp=sharing)
- [ワイヤーフレーム](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&title=app.drawio&dark=auto#Uhttps%3A%2F%2Fdrive.google.com%2Fuc%3Fid%3D1L1vR30inOn5HGskEbs_dti3l7gGisG4p%26export%3Ddownload)

### ER図

![ER図](docs/er.png)

### 画面遷移図

![画面遷移図(1/2)](docs/screen-transition1.png)
![画面遷移図(2/2)](docs/screen-transition2.png)