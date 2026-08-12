-- chapters/08/fts5-sign-proof.sql - Chapter 8. Two rows, and it runs as written:
--   sqlite3 :memory: < fts5-sign-proof.sql
-- Row 1 is the stronger match. It has the MORE NEGATIVE score. It comes back FIRST,
-- without DESC. FTS5 multiplies BM25 by -1 before returning it, which is not in most
-- implementations of the algorithm, so `ORDER BY bm25(ft) DESC` silently ranks your
-- bake-off worst-first with no error anywhere.
.mode column
.headers on
CREATE VIRTUAL TABLE ft USING fts5(body);
INSERT INTO ft(body) VALUES ('vault rot vault rot vault rot');  -- strongest match
INSERT INTO ft(body) VALUES ('vault rot');                      -- weaker match
SELECT rowid, bm25(ft), rank FROM ft WHERE ft MATCH 'vault rot' ORDER BY bm25(ft);

-- Arm 2 proper is the same table over your pages, one row each:
--   CREATE VIRTUAL TABLE ft USING fts5(path, body);
--   SELECT path FROM ft WHERE ft MATCH 'deploy' ORDER BY rank LIMIT 5;
-- `rank` holds the same value bm25() returns with no trailing arguments and is faster,
-- so use it whenever you are not passing column weights. Weights are trailing reals,
-- leftmost column first, missing ones default to 1.0: ORDER BY bm25(ft, 10.0, 5.0).
-- Weighting a hook column above the body is usually the biggest quality win here.
