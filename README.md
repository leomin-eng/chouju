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

現時点の起動確認URLは `http://localhost:3000/up` です。トップページは `http://localhost:3000/` です。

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

## 卒業制作の判定表

判定は「実装済み」「未実装」「未検証」の3種類です。「実装済み」は、実際の画面とテストで確認できたものだけに付けています。最終更新日: 2026-12-20。

### 卒業制作チェックシート(9要件)

| 区分 | 要件 | 判定 | 根拠 | 備考 |
| 開発 | Ruby on Railsを使ったアプリケーションであること | 実装済み | Rails 8.1.4.1。`Gemfile` | |
| 開発 | トップページを作成すること | 実装済み | `home#index`、`spec/requests/home_spec.rb` | |
| 開発 | トップページでサービスの概要やコンセプト、機能の説明がなされていること | 実装済み | `app/views/home/index.html.erb` | 説明に載せている「受診計画」は実装済み(`spec/requests/appointments_spec.rb`) |
| 開発 | モデルとデータベースに適切なバリデーションが組まれていること | 実装済み | `spec/models`のModel Spec、`spec/requests`の失敗系テスト。DBは`null: false`と外部キー制約 | |
| 画面遷移 | 初めてアプリケーションにアクセスした際、トップページを表示させること | 実装済み | ルートが`home#index`。`home_spec.rb` | |
| 画面遷移 | ログイン後、コンテンツの利用を開始するのに相応しい画面に遷移させること | 実装済み | `user_sessions_spec.rb`、`guest_sessions_spec.rb`(一般は健康記録、管理者はユーザー管理へ) | |
| 画面遷移 | 不適切であったり、不要な画面遷移をさせないこと | 実装済み | `access_control_spec.rb`、`error_pages_spec.rb`(404/500) | 本番で一般ゲスト・管理者ゲストの実画面を確認済み(2026-12-24、#55) |
| 機能 | ログイン機能を実装すること | 実装済み | Devise。`user_registrations_spec.rb`、`user_sessions_spec.rb` | |
| 機能 | 管理者機能を実装すること | 実装済み | `admin_users_spec.rb`、`access_control_spec.rb`、`guest_safety_spec.rb` | 本番の管理者アカウントでの動作を確認済み(2026-12-20) |

### カタログ設計(9機能)

| # | 機能 | 優先度 | 判定 | 根拠・備考 |
| --- | --- | --- | --- | --- |
| 1 | BMI表示機能 | 低 | 実装済み | `HealthRecord#bmi`(`spec/models/health_record_spec.rb`、`spec/requests/health_records_spec.rb`)。本番で確認済み(2026-12-20) |
| 2 | ヘルスケアデータ管理機能 | 低 | 実装済み | 健康記録のCRUD(`health_records_spec.rb`)。BMIも身長・体重から計算して表示 |
| 3 | 各種健診等データの保存閲覧機能 | 中 | 実装済み | 健診と検査項目のCRUD、検査項目ごとの比較(`medical_checkups_spec.rb`、`checkup_results_spec.rb`) |
| 4 | AIによる診断機能 | 低 | 未実装 | Issue #21 |
| 5 | 健康診断の受診計画作成機能 | 中 | 実装済み | 受診予定のCRUDとカレンダー表示(`spec/requests/appointments_spec.rb`、`spec/requests/appointment_calendar_spec.rb`)。本番で確認済み(2026-12-20) |
| 6 | メール通知機能 | 低 | 未実装 | Issue #20 |
| 7 | トップページ表示機能 | 高 | 実装済み | `home_spec.rb` |
| 8 | アカウント登録・ログイン機能 | 高 | 実装済み | Devise。`user_registrations_spec.rb`、`user_sessions_spec.rb` |
| 9 | 管理者機能 | 高 | 実装済み | ユーザー管理(閲覧、編集、削除)と、健康記録・健診情報・受診計画の管理(閲覧、削除)。範囲は「管理者が管理できる範囲」を参照 |

## 管理者が管理できる範囲

| 区分 | 一覧 | 詳細で見られる項目 | できる操作 |
|---|---|---|---|
| ユーザー | あり | 名前・メール・権限 | 編集・削除(通常の管理者のみ。対象がゲストのときは不可) |
| 健康記録 | あり | ユーザー名・測定日時・身長・体重・BMI | 削除(通常の管理者のみ) |
| 健診情報 | あり | ユーザー名・健診日・健診機関・検査結果(項目・値・単位・判定) | 削除(通常の管理者のみ。検査結果も一緒に削除される) |
| 受診計画 | あり | ユーザー名・タイトル・予定日時・健診機関名・状態 | 削除(通常の管理者のみ) |

- 健康記録・健診情報・受診計画の内容は、本人が管理するため、管理者は閲覧と削除だけができます(個別の編集はできません)。
- ゲスト管理者は、自分のゲストセッションのデータだけを閲覧できます。削除ボタンは表示されず、サーバー側でも拒否されます。
- 一般ユーザー・未ログインの人は、管理画面に入れません(サーバー側で拒否されます)。
- 健診情報を削除すると、その検査結果も一緒に削除されます。ユーザー自身は削除されません。

## ゲストログイン

ログイン画面の「ゲストログイン」から、登録なしで一般ユーザーと管理者の両方を試せます。

- ゲストのアカウントは、パスワードを推測できない形で自動作成します。
- ゲスト管理者は、ユーザー管理を閲覧のみできます。ほかのユーザーの名前とメールは伏せて表示し、編集と削除はできません。
- ゲストのアカウント自体は、誰からも編集・削除できません。
- 根拠: `spec/requests/guest_sessions_spec.rb`、`spec/requests/guest_safety_spec.rb`

## デモデータ

開発環境では、次のコマンドでデモデータを作れます。すべて架空のデータで、実際の健康データは含みません。

```bash
bin/rails db:seed
```

- 各テーブルに5件以上を作成します(ユーザー6件、健康記録7件、健診5件、検査項目15件、受診予定6件)。何度実行しても重複しません。
- 開発用の架空アカウントは、`admin@example.com`(管理者)、`user@example.com`、`demo1@example.com`から`demo4@example.com`です。パスワードは開発専用の値で、本番では使いません。
- `db/seeds.rb`は、本番環境では実行を中止します。本番にデモアカウントを作らないためです。
- ゲストログインは seed に頼らず、ボタンを押すたびに専用のデモデータを作り、ログアウトで削除します。ログアウトせずに閉じた場合は、作成から24時間が過ぎたあとの次回ゲストログイン時にまとめて削除します。

## デプロイ(Heroku)

1. Herokuにアプリを作成し、PostgreSQLアドオンを追加します。
2. `RAILS_MASTER_KEY`を`heroku config:set`で設定します(値はGitに含めません)。
3. `git push heroku main`でデプロイします。`Procfile`のreleaseフェーズで`bin/rails db:migrate`が実行されます。
4. 本番では`db:seed`を実行しません。本番の管理者アカウントは、強いパスワードで別途作成します。

### 本番の動作確認結果

| 確認項目 | 結果 |
| --- | --- |
| トップページの表示 | 確認済み |
| アカウント登録とログイン | 確認済み |
| 健康記録の登録・編集・削除 | 確認済み |
| 健診と検査項目の登録、検査項目ごとの比較 | 確認済み(2026-12-13) |
| ゲストログイン(一般・管理者)、管理画面での個人情報の伏せ表示 | 確認済み(2026-12-16) |
| エラーページ(400・404・406・422・500) | 確認済み(2026-12-20)。独自の日本語ページに統一。400・404・406・500は本番で表示を確認、404・422・500の応答はリクエストテストで検証 |
| 本物の管理者アカウントでの管理者機能 | 確認済み(2026-12-20。管理画面でユーザー一覧を確認) |

## 残課題

- 未実装の機能: メール通知(#20)、AI分析(#21)(いずれも卒業要件外)
- System Specは未作成。現在はModel SpecとRequest Specで確認している。