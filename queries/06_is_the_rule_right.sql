-- How often is "25% away from similar flats" really a wrong price?
-- With real listings this cannot be checked. Here the data generator wrote down which prices it changed.
WITH ordered AS (
    SELECT *,
           ROW_NUMBER() OVER similar_flats AS n,
           COUNT(*) OVER (PARTITION BY district, building_period, condition) AS flats
    FROM flats
    WINDOW similar_flats AS (PARTITION BY district, building_period, condition ORDER BY price_m2)
),
typical AS (
    SELECT district, building_period, condition, AVG(price_m2) AS typical_m2
    FROM ordered
    WHERE n IN ((flats + 1) / 2, (flats + 2) / 2)
    GROUP BY district, building_period, condition
),
compared AS (
    SELECT f.*, t.typical_m2, f.price_m2 / t.typical_m2 - 1 AS gap
    FROM flats f
    JOIN typical t USING (district, building_period, condition)
)
SELECT CASE WHEN gap > 0.25 THEN '1. more than 25% above' WHEN gap < -0.25 THEN '2. more than 25% below' ELSE '3. in between' END AS result,
       COUNT(*)                        AS listings,
       SUM(label = 'overpriced')       AS really_overpriced,
       SUM(label = 'underpriced')      AS really_underpriced,
       ROUND(100.0 * SUM(label <> 'normal') / COUNT(*), 1) AS wrong_price_pct
FROM compared
JOIN truth USING (listing_id)
GROUP BY result
ORDER BY result;
