-- e3 고치기 전 — 업종마다 1998년에 주문하지 않은 고객 수
SELECT c_mktsegment, COUNT(*) AS customers_n
  FROM customer
 WHERE c_custkey NOT IN (SELECT o_custkey FROM orders
                          WHERE o_orderdate >= '1998-01-01')
 GROUP BY c_mktsegment
 ORDER BY c_mktsegment;
