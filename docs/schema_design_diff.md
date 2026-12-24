# テーブル定義書と実装スキーマの整合記録 (Issue #49)

全列の実装側の定義は `docs/schema_columns.md` を参照。定義書(原本)は README のリンク先スプレッドシート。

## 1. 実装を定義書に合わせた差分(マイグレーション 20261220054053)

| 対象 | 定義書 | 変更前の実装 | 変更後 |
|---|---|---|---|
| health_records.height / weight | decimal(5,1) | decimal(4,1) | decimal(5,1) |
| health_records.sleep_hours | decimal(4,1) | decimal(3,1) | decimal(4,1) |
| checkup_results.value | decimal(8,2) | decimal(10,2) | decimal(8,2) |
| 検査結果の文字列項目(item_name, unit, judgement) | string(255) | 長さ指定なし | string(255) |
| medical_checkups.institution_name の長さ | string(255) | 長さ指定なし | string(255) |
| appointments.institution_name | 必須・string(255)・名称 institution_name | facility_name・NULL可・100文字 | institution_name・NOT NULL・255 |
| appointments.notes | notes | note | notes |
| appointments.title | string(255) | 100文字 | string(255) |

- 既存データへの影響: 桁・長さは広げるだけ(検査値のみ狭まるが、超過する値があればPostgreSQLがエラーにして全体をロールバックし、黙って丸められない)。
- appointments の医療機関が空の既存行は「未入力」で補完してからNOT NULLにする。

## 2. 設計変更(講師承認済み・原本反映済み。承認の記録は #49 の報告コメント)

| 項目 | 定義書 | 実装 | 理由・影響 |
|---|---|---|---|
| medical_checkups.institution_name | NULL可 | NOT NULL・必須 | 医療機関のない健診記録は意味をなさないため。既にNOT NULLで運用しており、既存データへの影響なし |
| users.guest / users.guest_token | 記載なし | boolean(default false, NOT NULL) / string(index) | ゲストを専用セッション化(#48)するために追加。既存の通常ユーザーは guest=false |
| 文字数の上限 | string(255) | DBは255、アプリ層の入力上限は title・institution_name が100、notes が1000 | DBは最大値の安全網、アプリ層は利用上の上限として責任を分ける |

## 3. DBで保証する不変条件と、アプリ層の要件

- DB: NOT NULL(受診予定の医療機関など)、外部キー、一意制約(users.email)、CHECK制約(身長50〜250、体重・体脂肪率・血圧・睡眠時間の範囲)、decimalの桁数
- アプリ層: 空文字の拒否、文字数の上限(100/1000)、enum(status)の値、画面のエラーメッセージ
- テスト: `spec/models/db_constraints_spec.rb`(DB層)、`spec/models/appointment_spec.rb` ほか(アプリ層)

## 4. マイグレーションの検証(使い捨てテスト用DB)

- 空のDBから: 作成直後のテーブル数 0 → `db:migrate` → 業務5テーブルと適用済み7件、実行後の `db/schema.rb` は差分なし
- 既存データありのDB: 旧 schema.rb を読み込み、合成データを投入してから適用
  - 件数(users=1, health_records=1, medical_checkups=1, checkup_results=1, appointments=2)は適用前後で同じ
  - 値(身長170.5・体重65.4・睡眠7.5・LDL 145.5)は保たれた
  - 施設が空だった予約は「未入力」に補完され、施設ありの予約は保たれた