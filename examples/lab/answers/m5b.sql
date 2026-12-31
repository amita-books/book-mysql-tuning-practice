-- m5b 답안 — idx_orders_status_date에 다 들어 있는 열만 읽습니다
SELECT o_orderkey, o_orderdate
  FROM orders
 WHERE o_orderstatus = 'P'
 ORDER BY o_orderdate, o_orderkey;
