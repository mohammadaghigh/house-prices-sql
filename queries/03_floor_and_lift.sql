-- When does a missing lift start to matter?
SELECT CASE WHEN floor = 0 THEN '1. ground floor'
            WHEN floor <= 2 THEN '2. floors 1 and 2'
            WHEN floor <= 4 THEN '3. floors 3 and 4'
            ELSE                 '4. floor 5 and up' END       AS floor_group,
       SUM(lift = 0)                                           AS flats_without_lift,
       ROUND(AVG(CASE WHEN lift = 1 THEN price_m2 END))        AS with_lift,
       ROUND(AVG(CASE WHEN lift = 0 THEN price_m2 END))        AS without_lift,
       ROUND(100.0 * AVG(CASE WHEN lift = 0 THEN price_m2 END)
             / AVG(CASE WHEN lift = 1 THEN price_m2 END) - 100, 1) AS difference_pct
FROM flats
GROUP BY floor_group
ORDER BY floor_group;
