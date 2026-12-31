-- 1-05 자동차 업종 고객 중 1998년에 주문한 고객은 몇 명인가
SELECT COUNT(*)
  FROM customer c
 WHERE c.c_mktsegment = 'AUTOMOBILE'
   AND EXISTS (SELECT 1
                 FROM orders o
                WHERE o.o_custkey = c.c_custkey
                  AND o.o_orderdate >= '1998-01-01');
