-- 3-02 재고 행이 없는 부품 수 (2-02의 쿼리를 고친 것)
SELECT COUNT(*)
  FROM part p
  LEFT JOIN legacy_stock s ON s.ls_p_code = CONVERT(p.p_code USING utf8mb3)
 WHERE s.ls_id IS NULL;
