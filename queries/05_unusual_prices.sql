-- Which ten listings are furthest above similar flats?
-- Similar = same district, building period and condition. Each flat is compared with the median of its group.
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
SELECT listing_id, district, building_year, condition, area_m2, asking_price_eur,
       ROUND(typical_m2 * area_m2 / 100) * 100 AS price_of_similar_flats,
       ROUND(100.0 * gap, 1) AS above_similar_pct
FROM compared
ORDER BY gap DESC
LIMIT 10;
