-- e5 고치기 전 — Brand#13 부품의 포장별 예전 시스템 재고, 합계 상위 5개
SELECT p.p_container, COUNT(*) AS parts_n, SUM(s.ls_qty) AS qty
  FROM part p
  JOIN legacy_stock s ON s.ls_p_code = p.p_code
 WHERE p.p_brand = 'Brand#13'
 GROUP BY p.p_container
 ORDER BY qty DESC, p.p_container
 LIMIT 5;
