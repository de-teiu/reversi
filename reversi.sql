-- ============================================================
-- 1. テーブル: t_board
-- ============================================================
DROP TABLE IF EXISTS t_board CASCADE;

CREATE TABLE t_board (
    row      INTEGER NOT NULL,
    "column" INTEGER NOT NULL,
    value    TEXT    DEFAULT NULL,

    CONSTRAINT pk_t_board        PRIMARY KEY (row, "column"),
    CONSTRAINT chk_t_board_row   CHECK (row    BETWEEN 1 AND 8),
    CONSTRAINT chk_t_board_col   CHECK ("column" BETWEEN 1 AND 8),
    CONSTRAINT chk_t_board_value CHECK (value IS NULL OR value IN ('⚫️', '⚪️'))
);

COMMENT ON TABLE  t_board            IS '盤面';
COMMENT ON COLUMN t_board.row        IS '行番号（1=上端、8=下端）';
COMMENT ON COLUMN t_board."column"   IS '列番号（1=左端、8=右端）';
COMMENT ON COLUMN t_board.value      IS '石（NULL=空、⚫️=黒、⚪️=白）';

CREATE INDEX idx_t_board_row    ON t_board (row);
CREATE INDEX idx_t_board_column ON t_board ("column");
CREATE INDEX idx_t_board_value  ON t_board (value) WHERE value IS NOT NULL;

-- DELETE 禁止トリガー
CREATE OR REPLACE FUNCTION trg_t_board_no_delete()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION 't_board のレコードは削除できません';
END;
$$;

CREATE TRIGGER tg_t_board_before_delete
    BEFORE DELETE ON t_board
    FOR EACH ROW
    EXECUTE FUNCTION trg_t_board_no_delete();

-- 初期データ: 64マス + 初期配置
INSERT INTO t_board (row, "column", value)
SELECT
    r.row_num,
    c.col_num,
    CASE
        WHEN r.row_num = 4 AND c.col_num = 4 THEN '⚪️'
        WHEN r.row_num = 4 AND c.col_num = 5 THEN '⚫️'
        WHEN r.row_num = 5 AND c.col_num = 4 THEN '⚫️'
        WHEN r.row_num = 5 AND c.col_num = 5 THEN '⚪️'
        ELSE NULL
    END
FROM generate_series(1, 8) AS r(row_num),
     generate_series(1, 8) AS c(col_num);

-- ============================================================
-- 2. テーブル: t_variable
-- ============================================================
DROP TABLE IF EXISTS t_variable CASCADE;

CREATE TABLE t_variable (
    name    TEXT NOT NULL,
    value   TEXT NOT NULL,

    CONSTRAINT pk_t_variable      PRIMARY KEY (name),
    CONSTRAINT chk_t_variable_turn
        CHECK (name <> 'turn' OR value IN ('⚫️', '⚪️'))
);

COMMENT ON TABLE  t_variable        IS '変数';
COMMENT ON COLUMN t_variable.name   IS '変数名';
COMMENT ON COLUMN t_variable.value  IS '変数値';

-- 初期データ: 先攻は黒（⚫️）
INSERT INTO t_variable (name, value) VALUES ('turn', '⚫️');

-- ============================================================
-- 3. ビュー: v_board
-- ============================================================
CREATE OR REPLACE VIEW v_board AS
SELECT
    row                                                           AS row_num,
    MAX(CASE WHEN "column" = 1 THEN COALESCE(value, '　') END)  AS col1,
    MAX(CASE WHEN "column" = 2 THEN COALESCE(value, '　') END)  AS col2,
    MAX(CASE WHEN "column" = 3 THEN COALESCE(value, '　') END)  AS col3,
    MAX(CASE WHEN "column" = 4 THEN COALESCE(value, '　') END)  AS col4,
    MAX(CASE WHEN "column" = 5 THEN COALESCE(value, '　') END)  AS col5,
    MAX(CASE WHEN "column" = 6 THEN COALESCE(value, '　') END)  AS col6,
    MAX(CASE WHEN "column" = 7 THEN COALESCE(value, '　') END)  AS col7,
    MAX(CASE WHEN "column" = 8 THEN COALESCE(value, '　') END)  AS col8
FROM t_board
GROUP BY row
ORDER BY row;

-- ============================================================
-- 4. 関数: reset()
-- ============================================================
CREATE OR REPLACE FUNCTION reset()
RETURNS TEXT
LANGUAGE plpgsql
AS $$
BEGIN
    -- 全マスを空にリセット
    UPDATE t_board SET value = NULL;

    -- 初期4マスに石を配置
    UPDATE t_board SET value = '⚪️' WHERE row = 4 AND "column" = 4;
    UPDATE t_board SET value = '⚫️' WHERE row = 4 AND "column" = 5;
    UPDATE t_board SET value = '⚫️' WHERE row = 5 AND "column" = 4;
    UPDATE t_board SET value = '⚪️' WHERE row = 5 AND "column" = 5;

    -- 手番を黒（先攻）にリセット
    UPDATE t_variable SET value = '⚫️' WHERE name = 'turn';
    IF NOT FOUND THEN
        INSERT INTO t_variable (name, value) VALUES ('turn', '⚫️');
    END IF;

    RETURN 'リセット完了: 初期盤面を設定しました。先攻は ⚫️ です。';

EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'reset() 失敗: % (SQLSTATE: %)', SQLERRM, SQLSTATE;
END;
$$;

-- ============================================================
-- 5. 関数: place(p_row, p_col)
-- ============================================================
DROP FUNCTION IF EXISTS place(INTEGER, INTEGER);

CREATE OR REPLACE FUNCTION place(p_row INTEGER, p_col INTEGER)
RETURNS SETOF v_board
LANGUAGE plpgsql
AS $$
DECLARE
    v_current_turn  TEXT;
    v_opponent      TEXT;
    v_cell_value    TEXT;

    -- 8方向ベクトル
    v_dr            INTEGER[] := ARRAY[-1,-1,-1, 0, 0, 1, 1, 1];
    v_dc            INTEGER[] := ARRAY[-1, 0, 1,-1, 1,-1, 0, 1];

    v_r             INTEGER;
    v_c             INTEGER;
    v_scan_val      TEXT;

    -- ひっくり返す候補（各方向）
    v_cand_rows     INTEGER[];
    v_cand_cols     INTEGER[];
    v_dir_count     INTEGER;

    -- ひっくり返す対象（全方向合計）
    v_flip_rows     INTEGER[] := ARRAY[]::INTEGER[];
    v_flip_cols     INTEGER[] := ARRAY[]::INTEGER[];
    v_flip_count    INTEGER := 0;

    i               INTEGER;
    j               INTEGER;
BEGIN
    -- STEP 1: 入力値の範囲チェック
    IF p_row < 1 OR p_row > 8 OR p_col < 1 OR p_col > 8 THEN
        RAISE EXCEPTION '入力エラー: 行・列は 1〜8 の範囲で指定してください（row=%, col=%）', p_row, p_col;
    END IF;

    -- STEP 2: 現在の手番を取得
    SELECT value INTO v_current_turn FROM t_variable WHERE name = 'turn';

    IF v_current_turn IS NULL THEN
        RAISE EXCEPTION 'エラー: ゲームが初期化されていません。reset()を実行してください。';
    END IF;

    IF v_current_turn = '⚫️' THEN
        v_opponent := '⚪️';
    ELSE
        v_opponent := '⚫️';
    END IF;

    -- STEP 3: 対象マスが空かチェック
    SELECT value INTO v_cell_value
    FROM t_board WHERE row = p_row AND "column" = p_col;

    IF v_cell_value IS NOT NULL THEN
        RAISE EXCEPTION '着手不可: (%, %) には既に石が置かれています（%）', p_row, p_col, v_cell_value;
    END IF;

    -- STEP 4: 8方向を探索してひっくり返せる石リストを収集
    FOR i IN 1..8 LOOP
        v_cand_rows := ARRAY[]::INTEGER[];
        v_cand_cols := ARRAY[]::INTEGER[];
        v_dir_count := 0;

        v_r := p_row + v_dr[i];
        v_c := p_col + v_dc[i];

        WHILE v_r BETWEEN 1 AND 8 AND v_c BETWEEN 1 AND 8 LOOP
            SELECT value INTO v_scan_val
            FROM t_board WHERE row = v_r AND "column" = v_c;

            IF v_scan_val = v_opponent THEN
                -- 相手石 → 候補に追加して進む
                v_dir_count := v_dir_count + 1;
                v_cand_rows := v_cand_rows || v_r;
                v_cand_cols := v_cand_cols || v_c;
                v_r := v_r + v_dr[i];
                v_c := v_c + v_dc[i];

            ELSIF v_scan_val = v_current_turn AND v_dir_count > 0 THEN
                -- 自石で挟めた → 全方向リストに追加
                FOR j IN 1..v_dir_count LOOP
                    v_flip_rows  := v_flip_rows  || v_cand_rows[j];
                    v_flip_cols  := v_flip_cols  || v_cand_cols[j];
                    v_flip_count := v_flip_count + 1;
                END LOOP;
                EXIT;
            ELSE
                -- 空マス・盤外・候補なし状態で自石 → 挟めない
                EXIT;
            END IF;
        END LOOP;
    END LOOP;

    -- STEP 5: ひっくり返せる石が0枚なら着手不可
    IF v_flip_count = 0 THEN
        RAISE EXCEPTION '着手不可: (%, %) に % を置いても石をひっくり返せません', p_row, p_col, v_current_turn;
    END IF;

    -- STEP 6: 着手
    UPDATE t_board SET value = v_current_turn
    WHERE row = p_row AND "column" = p_col;

    -- STEP 7: ひっくり返す
    FOR j IN 1..v_flip_count LOOP
        UPDATE t_board SET value = v_current_turn
        WHERE row = v_flip_rows[j] AND "column" = v_flip_cols[j];
    END LOOP;

    -- STEP 8: 手番交代
    UPDATE t_variable SET value = v_opponent WHERE name = 'turn';

    -- STEP 9: 着手後の盤面を返す
    RETURN QUERY SELECT * FROM v_board ORDER BY row_num;
END;
$$;
