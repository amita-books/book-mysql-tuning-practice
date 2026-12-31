-- 1-06 orders 테이블의 인덱스와 그 열
SELECT index_name, seq_in_index, column_name, non_unique
  FROM information_schema.statistics
 WHERE table_schema = 'tpch' AND table_name = 'orders'
 ORDER BY index_name, seq_in_index;
