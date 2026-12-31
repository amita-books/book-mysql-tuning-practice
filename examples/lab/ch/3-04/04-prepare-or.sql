-- 3-04 값을 ?로 넘기는 경우: "값이 없으면 조건 무시"를 OR로 쓴 모양
SET @q = CONCAT(
  'SELECT o_orderkey FROM orders',
  ' WHERE (? IS NULL OR o_custkey = ?)',
  '   AND (? IS NULL OR o_orderstatus = ?)',
  '   AND o_orderdate >= ''1996-01-01''',
  ' ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 50');
PREPARE s FROM @q;
SET @c = 17081, @s = NULL;
EXECUTE s USING @c, @c, @s, @s;
-- 방금 EXECUTE가 읽은 행
SELECT ROWS_EXAMINED, ROWS_SENT
  FROM performance_schema.events_statements_history
 WHERE THREAD_ID = PS_CURRENT_THREAD_ID()
   AND SQL_TEXT LIKE 'EXECUTE%';
