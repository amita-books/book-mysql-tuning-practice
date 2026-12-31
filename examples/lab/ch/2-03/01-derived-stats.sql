-- 2-03 고객별 주문 수를 파생 테이블로 센 뒤 다시 집계 (1-05와 같은 쿼리)
SELECT MIN(n), AVG(n), MAX(n)
  FROM (SELECT o_custkey, COUNT(*) AS n
          FROM orders
         WHERE o_custkey IS NOT NULL
         GROUP BY o_custkey) AS per_customer;
