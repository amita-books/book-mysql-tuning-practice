-- 1-05 주문이 있는 고객 한 명은 주문을 몇 건쯤 하나
SELECT MIN(n), AVG(n), MAX(n)
  FROM (SELECT o_custkey, COUNT(*) AS n
          FROM orders
         WHERE o_custkey IS NOT NULL
         GROUP BY o_custkey) AS per_customer;
