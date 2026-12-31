-- 6-01 보이지 않는 인덱스를 내 세션에서 켜고 재기
SET SESSION optimizer_switch = 'use_invisible_indexes=on';
SELECT COUNT(*)
  FROM orders
 WHERE o_clerk = 'Clerk#000000123'
   AND o_orderdate >= '1997-01-01';
-- 방금 SELECT가 읽은 행과 걸린 시간
SELECT ROWS_EXAMINED, ROUND(TIMER_WAIT / 1e9, 2) AS ms
  FROM performance_schema.events_statements_history
 WHERE THREAD_ID = PS_CURRENT_THREAD_ID()
   AND SQL_TEXT LIKE 'SELECT COUNT(*)%'
 ORDER BY EVENT_ID DESC
 LIMIT 1;
