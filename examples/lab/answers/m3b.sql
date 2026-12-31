-- m3b 답안 — 문자셋 변환을 part 쪽 값에 겁니다
SELECT l.l_linenumber, p.p_code, s.ls_warehouse, s.ls_qty
  FROM lineitem l
  JOIN part p         ON p.p_partkey  = l.l_partkey
  JOIN legacy_stock s ON s.ls_p_code  = CONVERT(p.p_code USING utf8mb3)
 WHERE l.l_orderkey = 1234567
 ORDER BY l.l_linenumber;
