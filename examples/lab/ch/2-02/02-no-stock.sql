-- 2-02 재고 행이 없는 부품은 몇 개인가
SELECT COUNT(*)
  FROM part p
  LEFT JOIN legacy_stock s ON s.ls_p_code = p.p_code
 WHERE s.ls_id IS NULL;
