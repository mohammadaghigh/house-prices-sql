-- What does a square metre cost in each district?
-- The median is used because a few extreme prices can pull an average up. SQLite has no MEDIAN,
-- so the flats are numbered from cheap to expensive and the middle one or two are averaged.
WITH ordered AS (
    SELECT district, price_m2,
           ROW_NUMBER() OVER (PARTITION BY district ORDER BY price_m2) AS n,
           COUNT(*)     OVER (PARTITION BY district)                   AS flats
    FROM flats
)
SELECT district, flats, ROUND(AVG(price_m2)) AS median_eur_per_m2
FROM ordered
WHERE n IN ((flats + 1) / 2, (flats + 2) / 2)
GROUP BY district, flats
ORDER BY median_eur_per_m2 DESC;
