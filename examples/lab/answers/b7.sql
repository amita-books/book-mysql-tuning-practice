-- b7 — 1부 확인 문제 7
-- 요구: 주문이 20건 이상인 고객은 몇 명인가요?
SELECT COUNT(*) AS customers_n
  FROM (SELECT o_custkey
          FROM orders
         WHERE o_custkey IS NOT NULL
         GROUP BY o_custkey
        HAVING COUNT(*) >= 20) AS many;
