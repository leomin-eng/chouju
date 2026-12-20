# 実装スキーマの全列一覧(db/schema.rb と同じDBから自動生成)

## users

| 列名 | 型 | NULL | デフォルト | PK/FK/UNIQUE |
|---|---|---|---|---|
| id | bigint | NOT NULL | nil | PK |
| name | character varying(255) | NOT NULL | nil |  |
| email | character varying(255) | NOT NULL | nil | UNIQUE |
| encrypted_password | character varying(255) | NOT NULL | nil |  |
| admin | boolean | NOT NULL | "false" |  |
| remember_created_at | timestamp(6) without time zone | NULL可 | nil |  |
| created_at | timestamp(6) without time zone | NOT NULL | nil |  |
| updated_at | timestamp(6) without time zone | NOT NULL | nil |  |
| guest | boolean | NOT NULL | "false" |  |
| guest_token | character varying | NULL可 | nil |  |

## health_records

| 列名 | 型 | NULL | デフォルト | PK/FK/UNIQUE |
|---|---|---|---|---|
| id | bigint | NOT NULL | nil | PK |
| user_id | bigint | NOT NULL | nil | FK |
| height | numeric(5,1) | NULL可 | nil |  |
| weight | numeric(5,1) | NULL可 | nil |  |
| body_fat_percentage | numeric(4,1) | NULL可 | nil |  |
| blood_pressure_systolic | integer | NULL可 | nil |  |
| blood_pressure_diastolic | integer | NULL可 | nil |  |
| sleep_hours | numeric(4,1) | NULL可 | nil |  |
| recorded_at | timestamp(6) without time zone | NOT NULL | nil |  |
| created_at | timestamp(6) without time zone | NOT NULL | nil |  |
| updated_at | timestamp(6) without time zone | NOT NULL | nil |  |

## medical_checkups

| 列名 | 型 | NULL | デフォルト | PK/FK/UNIQUE |
|---|---|---|---|---|
| id | bigint | NOT NULL | nil | PK |
| user_id | bigint | NOT NULL | nil | FK |
| checkup_date | date | NOT NULL | nil |  |
| institution_name | character varying(255) | NOT NULL | nil |  |
| notes | text | NULL可 | nil |  |
| created_at | timestamp(6) without time zone | NOT NULL | nil |  |
| updated_at | timestamp(6) without time zone | NOT NULL | nil |  |

## checkup_results

| 列名 | 型 | NULL | デフォルト | PK/FK/UNIQUE |
|---|---|---|---|---|
| id | bigint | NOT NULL | nil | PK |
| medical_checkup_id | bigint | NOT NULL | nil | FK |
| item_name | character varying(255) | NOT NULL | nil |  |
| value | numeric(8,2) | NOT NULL | nil |  |
| unit | character varying(255) | NULL可 | nil |  |
| judgement | character varying(255) | NULL可 | nil |  |
| created_at | timestamp(6) without time zone | NOT NULL | nil |  |
| updated_at | timestamp(6) without time zone | NOT NULL | nil |  |

## appointments

| 列名 | 型 | NULL | デフォルト | PK/FK/UNIQUE |
|---|---|---|---|---|
| id | bigint | NOT NULL | nil | PK |
| user_id | bigint | NOT NULL | nil | FK |
| title | character varying(255) | NOT NULL | nil |  |
| scheduled_at | timestamp(6) without time zone | NOT NULL | nil |  |
| institution_name | character varying(255) | NOT NULL | nil |  |
| status | integer | NOT NULL | "0" |  |
| notes | text | NULL可 | nil |  |
| created_at | timestamp(6) without time zone | NOT NULL | nil |  |
| updated_at | timestamp(6) without time zone | NOT NULL | nil |  |

