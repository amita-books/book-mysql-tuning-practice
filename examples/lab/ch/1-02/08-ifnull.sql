-- 1-02 비어 있으면 다른 값으로 바꿔 보여 주기
SELECT o_orderkey, o_custkey, IFNULL(o_custkey, 0) AS cust_or_0
  FROM orders
 WHERE o_orderkey >= 35 AND o_orderkey <= 38
 ORDER BY o_orderkey;
