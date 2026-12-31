-- m4d 고치기 전 — 상담원이 붙여 넣은 주문번호 세 개의 주문
SELECT o_orderkey, o_orderno, o_orderdate, o_totalprice
  FROM orders
 WHERE o_orderno IN (100, 200000, 2999975)
 ORDER BY o_orderkey;
