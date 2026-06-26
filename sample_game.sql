-- ============================================================
-- サンプルゲーム: ⚫️ vs ⚪️ 完全対局（全60手）
-- 結果: ⚪️ 45 - ⚫️ 19
--
-- 遊び方:
--   psql -h localhost -U reversi-user -d reversi-db -p 5432
--   \i sample_game.sql
--
-- ※ 手番がない場合は「パス」として手番を切り替えます
-- ============================================================

-- ゲーム開始
SELECT reset();

-- ============================================================
-- 第1手〜第9手
-- ============================================================

-- 1手目: ⚫️ (3,4)
SELECT * FROM place(3, 4);

-- 2手目: ⚪️ (3,3)
SELECT * FROM place(3, 3);

-- 3手目: ⚫️ (3,2)
SELECT * FROM place(3, 2);

-- 4手目: ⚪️ (2,2)
SELECT * FROM place(2, 2);

-- 5手目: ⚫️ (1,2)
SELECT * FROM place(1, 2);

-- 6手目: ⚪️ (1,1)
SELECT * FROM place(1, 1);

-- 7手目: ⚫️ (4,3)
SELECT * FROM place(4, 3);

-- 8手目: ⚪️ (1,3)
SELECT * FROM place(1, 3);

-- 9手目: ⚫️ (2,3)
SELECT * FROM place(2, 3);

-- ============================================================
-- 第10手〜第18手
-- ============================================================

-- 10手目: ⚪️ (2,4)
SELECT * FROM place(2, 4);

-- 11手目: ⚫️ (1,4)
SELECT * FROM place(1, 4);

-- 12手目: ⚪️ (1,5)
SELECT * FROM place(1, 5);

-- 13手目: ⚫️ (2,1)
SELECT * FROM place(2, 1);

-- 14手目: ⚪️ (3,1)
SELECT * FROM place(3, 1);

-- 15手目: ⚫️ (5,6)
SELECT * FROM place(5, 6);

-- 16手目: ⚪️ (2,5)
SELECT * FROM place(2, 5);

-- 17手目: ⚫️ (1,6)
SELECT * FROM place(1, 6);

-- 18手目: ⚪️ (1,7)
SELECT * FROM place(1, 7);

-- ============================================================
-- ⚫️ のパス（3連続）
-- ============================================================

-- [パス] ⚫️ は合法手なし → 手番を ⚪️ に切り替え
UPDATE t_variable SET value = '⚪️' WHERE name = 'turn';

-- 19手目: ⚪️ (2,6)
SELECT * FROM place(2, 6);

-- [パス] ⚫️ は合法手なし → 手番を ⚪️ に切り替え
UPDATE t_variable SET value = '⚪️' WHERE name = 'turn';

-- 20手目: ⚪️ (3,5)
SELECT * FROM place(3, 5);

-- [パス] ⚫️ は合法手なし → 手番を ⚪️ に切り替え
UPDATE t_variable SET value = '⚪️' WHERE name = 'turn';

-- 21手目: ⚪️ (5,2)
SELECT * FROM place(5, 2);

-- ============================================================
-- 第22手〜第46手
-- ============================================================

-- 22手目: ⚫️ (4,2)
SELECT * FROM place(4, 2);

-- 23手目: ⚪️ (5,1)
SELECT * FROM place(5, 1);

-- 24手目: ⚫️ (4,1)
SELECT * FROM place(4, 1);

-- 25手目: ⚪️ (5,3)
SELECT * FROM place(5, 3);

-- 26手目: ⚫️ (6,1)
SELECT * FROM place(6, 1);

-- 27手目: ⚪️ (4,6)
SELECT * FROM place(4, 6);

-- 28手目: ⚫️ (3,6)
SELECT * FROM place(3, 6);

-- 29手目: ⚪️ (3,7)
SELECT * FROM place(3, 7);

-- 30手目: ⚫️ (2,7)
SELECT * FROM place(2, 7);

-- 31手目: ⚪️ (2,8)
SELECT * FROM place(2, 8);

-- 32手目: ⚫️ (1,8)
SELECT * FROM place(1, 8);

-- 33手目: ⚪️ (3,8)
SELECT * FROM place(3, 8);

-- 34手目: ⚫️ (4,8)
SELECT * FROM place(4, 8);

-- 35手目: ⚪️ (4,7)
SELECT * FROM place(4, 7);

-- 36手目: ⚫️ (6,3)
SELECT * FROM place(6, 3);

-- 37手目: ⚪️ (5,7)
SELECT * FROM place(5, 7);

-- 38手目: ⚫️ (5,8)
SELECT * FROM place(5, 8);

-- 39手目: ⚪️ (6,2)
SELECT * FROM place(6, 2);

-- 40手目: ⚫️ (7,3)
SELECT * FROM place(7, 3);

-- 41手目: ⚪️ (6,4)
SELECT * FROM place(6, 4);

-- 42手目: ⚫️ (6,5)
SELECT * FROM place(6, 5);

-- 43手目: ⚪️ (6,6)
SELECT * FROM place(6, 6);

-- 44手目: ⚫️ (6,7)
SELECT * FROM place(6, 7);

-- 45手目: ⚪️ (6,8)
SELECT * FROM place(6, 8);

-- 46手目: ⚫️ (7,8)
SELECT * FROM place(7, 8);

-- ============================================================
-- ⚫️ のパス（1回）
-- ============================================================

-- 47手目: ⚪️ (7,1)
SELECT * FROM place(7, 1);

-- [パス] ⚫️ は合法手なし → 手番を ⚪️ に切り替え
UPDATE t_variable SET value = '⚪️' WHERE name = 'turn';

-- 48手目: ⚪️ (7,2)
SELECT * FROM place(7, 2);

-- ============================================================
-- 第49手〜第60手（終盤）
-- ============================================================

-- 49手目: ⚫️ (8,1)
SELECT * FROM place(8, 1);

-- 50手目: ⚪️ (7,4)
SELECT * FROM place(7, 4);

-- 51手目: ⚫️ (7,5)
SELECT * FROM place(7, 5);

-- 52手目: ⚪️ (7,6)
SELECT * FROM place(7, 6);

-- 53手目: ⚫️ (7,7)
SELECT * FROM place(7, 7);

-- 54手目: ⚪️ (8,7)
SELECT * FROM place(8, 7);

-- 55手目: ⚫️ (8,2)
SELECT * FROM place(8, 2);

-- 56手目: ⚪️ (8,3)
SELECT * FROM place(8, 3);

-- 57手目: ⚫️ (8,4)
SELECT * FROM place(8, 4);

-- 58手目: ⚪️ (8,5)
SELECT * FROM place(8, 5);

-- 59手目: ⚫️ (8,6)
SELECT * FROM place(8, 6);

-- 60手目: ⚪️ (8,8)
SELECT * FROM place(8, 8);

-- ============================================================
-- ゲーム終了 — 最終盤面と結果
-- ============================================================

SELECT * FROM v_board ORDER BY row_num;

SELECT
    value AS 石,
    COUNT(*) AS 個数
FROM t_board
GROUP BY value
ORDER BY value NULLS LAST;
