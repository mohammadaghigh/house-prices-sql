-- How much cheaper are buildings from before the 2000 earthquake rules?
-- Compared inside each district, so an old city centre does not distort the answer.
SELECT district,
       ROUND(AVG(price_m2) FILTER (WHERE building_year < 2000))              AS before_2000,
       ROUND(AVG(price_m2) FILTER (WHERE building_year BETWEEN 2000 AND 2018)) AS from_2000_to_2018,
       ROUND(AVG(price_m2) FILTER (WHERE building_year >= 2019))             AS since_2019,
       ROUND(100.0 * AVG(price_m2) FILTER (WHERE building_year < 2000)
             / AVG(price_m2) FILTER (WHERE building_year BETWEEN 2000 AND 2018) - 100, 1) AS before_2000_vs_middle_pct
FROM flats
GROUP BY district
ORDER BY before_2000_vs_middle_pct;
