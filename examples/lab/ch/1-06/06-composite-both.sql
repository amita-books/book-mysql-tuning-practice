-- 1-06 복합 인덱스의 두 열을 모두 쓰기: 고객 7번의 1997년 이후 주문
SELECT o_orderkey, o_orderdate
  FROM orders
 WHERE o_custkey = 7 AND o_orderdate >= '1997-01-01'
 ORDER BY o_orderdate;
