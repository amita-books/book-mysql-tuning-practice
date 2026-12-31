-- m3b 고치기 전 — 주문 1234567에 든 부품의 예전 시스템 재고
SELECT l.l_linenumber, p.p_code, s.ls_warehouse, s.ls_qty
  FROM lineitem l
  JOIN part p         ON p.p_partkey  = l.l_partkey
  JOIN legacy_stock s ON s.ls_p_code  = p.p_code
 WHERE l.l_orderkey = 1234567
 ORDER BY l.l_linenumber;
