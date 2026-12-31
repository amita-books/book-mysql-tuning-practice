-- 1-08 문제 8: 이 쿼리의 실행 계획을 예측해 보세요
SELECT o_orderkey, o_orderdate
  FROM orders
 WHERE o_custkey = 100
   AND o_orderdate >= '1997-01-01';
