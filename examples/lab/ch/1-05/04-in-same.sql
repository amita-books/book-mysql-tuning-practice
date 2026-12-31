-- 1-05 같은 질문을 IN 으로
SELECT COUNT(*)
  FROM customer c
 WHERE c.c_mktsegment = 'AUTOMOBILE'
   AND c.c_custkey IN (SELECT o.o_custkey
                         FROM orders o
                        WHERE o.o_orderdate >= '1998-01-01');
