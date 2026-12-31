-- m4a 고치기 전 — 건축(BUILDING) 업종 고객 중 1997년 이후 주문이 없는 고객 수
SELECT COUNT(*) AS customers_n
  FROM customer
 WHERE c_mktsegment = 'BUILDING'
   AND c_custkey NOT IN (SELECT o_custkey FROM orders
                          WHERE o_orderdate >= '1997-01-01');
