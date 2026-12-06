# ChouJu

健康記録を管理するWebアプリケーションです。
（身長・体重・血圧・睡眠時間などの記録、受診計画、健診情報の管理）

## 開発環境

- 言語：Ruby 4.0.10
- フレームワーク：Rails 8.1.4.1
- データベース：PostgreSQL 18.6

## 実行手順

RubyとPostgreSQLをインストールしてから実行してください。以下はLinux（WSLを含む）の例です。

```bash
git clone https://github.com/leomin-eng/chouju.git
cd chouju

bundle install
sudo service postgresql start

# PostgreSQLに現在のOSユーザーのロールがない場合のみ実行
# sudo -u postgres createuser --createdb "$(whoami)"

bin/rails db:prepare
bin/rails s
```

現時点の起動確認URLは http://localhost:3000/up です。トップページは後続Issueで実装します。

## テスト・品質確認

開発用とテスト用のデータベースは分離してください。既定のテストDB名は `chouju_test` です。接続先を変更する場合はテスト専用の `DATABASE_URL` を設定してください。

```bash
RAILS_ENV=test bin/rails db:prepare
RAILS_ENV=test ruby script/ci_rspec.rb

bin/rubocop
bin/brakeman --no-pager
bin/bundler-audit
bin/importmap audit
```

全体の確認には `bin/ci` も使用できます。`script/ci_rspec.rb` は `bundle exec rspec` を実行し、JSON結果から実行件数を検証します。RSpecは `spec/**/*_spec.rb` を対象とし、将来追加するsystem specも含めて実行します。

GitHub Actionsでは一時的なPostgreSQL 18サービスを起動し、テストDBの準備後にRSpecを実行します。CI内の接続情報は一時的なテスト環境専用で、本番DBには使用しません。テストが0件の場合は失敗として扱います。CIの成功を確認してからPRをマージしてください。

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