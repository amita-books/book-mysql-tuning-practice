-- m4c 답안 — 오른쪽 테이블의 조건은 ON에 둡니다
SELECT c.c_custkey, COUNT(o.o_orderkey) AS orders_n
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey
                    AND o.o_orderdate >= '1997-01-01'
                    AND o.o_orderdate <  '1998-01-01'
 WHERE c.c_nationkey = 3
 GROUP BY c.c_custkey
 ORDER BY c.c_custkey;
