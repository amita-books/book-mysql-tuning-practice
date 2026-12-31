-- 3-02 변환을 legacy_stock 쪽에 직접 건 경우 (MySQL이 몰래 하던 일)
SELECT p.p_code, p.p_name, s.ls_warehouse, s.ls_qty
  FROM part p
  JOIN legacy_stock s ON CONVERT(s.ls_p_code USING utf8mb4) = p.p_code
 WHERE p.p_brand = 'Brand#13'
 ORDER BY p.p_code;
