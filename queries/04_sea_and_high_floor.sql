-- Is a high floor worth more near the sea?
-- Harbour only, and only buildings with a lift, so district and stairs stay the same.
SELECT CASE WHEN sea_distance_m < 600 THEN '1. under 600 m' ELSE '2. 600 m or more' END AS distance_to_sea,
       COUNT(*)                                              AS flats,
       ROUND(AVG(CASE WHEN floor BETWEEN 1 AND 4 THEN price_m2 END)) AS floors_1_to_4,
       ROUND(AVG(CASE WHEN floor >= 5 THEN price_m2 END))    AS floor_5_and_up,
       ROUND(100.0 * AVG(CASE WHEN floor >= 5 THEN price_m2 END)
             / AVG(CASE WHEN floor BETWEEN 1 AND 4 THEN price_m2 END) - 100, 1) AS high_floor_pct
FROM flats
WHERE district = 'Harbour' AND lift = 1
GROUP BY distance_to_sea
ORDER BY distance_to_sea;
