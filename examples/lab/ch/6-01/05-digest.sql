-- 6-01 같은 모양의 SQL을 묶은 통계 (performance_schema 다이제스트)
SELECT LEFT(DIGEST_TEXT, 34)                     AS sql_start,
       COUNT_STAR                                AS calls,
       ROUND(AVG_TIMER_WAIT / 1e9, 1)            AS avg_ms,
       ROUND(SUM_ROWS_EXAMINED / COUNT_STAR)     AS examined,
       ROUND(SUM_ROWS_SENT / COUNT_STAR)         AS sent
  FROM performance_schema.events_statements_summary_by_digest
 WHERE SCHEMA_NAME = 'tpch'
   AND DIGEST_TEXT LIKE 'SELECT COUNT ( * ) > ? AS `has_row`%'
 ORDER BY SUM_TIMER_WAIT DESC
 LIMIT 3;
