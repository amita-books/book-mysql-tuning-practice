-- e5 답안 — 문자셋 변환을 part 쪽 값에 겁니다 (3-02)
SELECT p.p_container, COUNT(*) AS parts_n, SUM(s.ls_qty) AS qty
  FROM part p
  JOIN legacy_stock s ON s.ls_p_code = CONVERT(p.p_code USING utf8mb3)
 WHERE p.p_brand = 'Brand#13'
 GROUP BY p.p_container
 ORDER BY qty DESC, p.p_container
 LIMIT 5;
