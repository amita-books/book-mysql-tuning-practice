-- m4a 답안 — NOT EXISTS로 "없음"을 묻습니다
SELECT COUNT(*) AS customers_n
  FROM customer c
 WHERE c.c_mktsegment = 'BUILDING'
   AND NOT EXISTS (SELECT 1 FROM orders o
                    WHERE o.o_custkey = c.c_custkey
                      AND o.o_orderdate >= '1997-01-01');
