# PostgreSQL リバーシ

PostgreSQL だけで動くリバーシ（オセロ）ゲームです。  
盤面はテーブルで管理し、石を置く操作・リセット操作はすべて SQL 関数として実装しています。

## 概要

| 項目             | 内容                               |
| ---------------- | ---------------------------------- |
| 対応 DB          | PostgreSQL 17                      |
| 盤面サイズ       | 8×8                                |
| プレイ方法       | psql から SQL を実行               |
| 主要オブジェクト | テーブル × 2、ビュー × 1、関数 × 2 |

## 初期盤面

```
列 →  1   2   3   4   5   6   7   8
行
1     ．  ．  ．  ．  ．  ．  ．  ．
2     ．  ．  ．  ．  ．  ．  ．  ．
3     ．  ．  ．  ．  ．  ．  ．  ．
4     ．  ．  ．  ⚪️  ⚫️  ．  ．  ．
5     ．  ．  ．  ⚫️  ⚪️  ．  ．  ．
6     ．  ．  ．  ．  ．  ．  ．  ．
7     ．  ．  ．  ．  ．  ．  ．  ．
8     ．  ．  ．  ．  ．  ．  ．  ．
```

⚫️（黒）が先攻です。

## セットアップ

### 前提条件

- PostgreSQL がインストール済みであること
  (バージョン17で検証済)

### データベース作成

```bash
psql -U postgres -c "CREATE USER \"reversi-user\" WITH PASSWORD 'reversi';"
psql -U postgres -c "CREATE DATABASE \"reversi-db\" OWNER \"reversi-user\";"
```

### スキーマ適用

```bash
psql -h localhost -U reversi-user -d reversi-db -p 5432 -f reversi.sql
```

### 接続

```bash
psql -h localhost -U reversi-user -d reversi-db -p 5432
```

## 遊び方

### ゲーム開始（リセット）

```sql
SELECT reset();
```

### 盤面を見る

```sql
SELECT * FROM v_board ORDER BY row_num;
```

### 石を置く

```sql
SELECT * FROM place(行, 列);
```

例: 行4・列3 に石を置く

```sql
SELECT * FROM place(4, 3);
```

### その他のコマンド

| やりたいこと   | SQL                                                                             |
| -------------- | ------------------------------------------------------------------------------- |
| 今の手番を確認 | `SELECT value FROM t_variable WHERE name = 'turn';`                             |
| 石の数を数える | `SELECT value, COUNT(*) FROM t_board GROUP BY value ORDER BY value NULLS LAST;` |

詳細は [HOW_TO_PLAY.md](HOW_TO_PLAY.md) を参照してください。

## DB オブジェクト構成

### テーブル

| テーブル名   | 用途                             |
| ------------ | -------------------------------- |
| `t_board`    | 盤面（常に 64 レコード）         |
| `t_variable` | ゲーム状態変数（現在の手番など） |

### ビュー

| ビュー名  | 用途                     |
| --------- | ------------------------ |
| `v_board` | 盤面をグリッド形式で表示 |

### 関数

| 関数名            | 用途                                         |
| ----------------- | -------------------------------------------- |
| `place(row, col)` | 指定マスに石を置く（ひっくり返し処理を含む） |
| `reset()`         | ゲームを初期状態に戻す                       |

## ライセンス

MIT
