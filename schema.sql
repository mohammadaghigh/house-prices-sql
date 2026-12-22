-- One row per flat for sale
CREATE TABLE listings (
    listing_id       INTEGER PRIMARY KEY,
    district         TEXT NOT NULL,
    area_m2          INTEGER NOT NULL,
    rooms            INTEGER NOT NULL,
    building_year    INTEGER NOT NULL,
    floor            INTEGER NOT NULL,     -- 0 is the ground floor
    building_floors  INTEGER NOT NULL,
    lift             INTEGER NOT NULL,     -- 1 = yes
    condition        TEXT NOT NULL,        -- needs work, good, renovated
    sea_distance_m   INTEGER NOT NULL,
    asking_price_eur INTEGER NOT NULL
);

-- What the data generator knows about each flat. Used only to check the rule in question 6.
CREATE TABLE truth (
    listing_id     INTEGER PRIMARY KEY REFERENCES listings (listing_id),
    fair_value_eur INTEGER NOT NULL,
    label          TEXT NOT NULL           -- normal, overpriced, underpriced
);

-- Price per square metre and building period are needed in almost every question
CREATE VIEW flats AS
SELECT *,
       1.0 * asking_price_eur / area_m2 AS price_m2,
       CASE WHEN building_year < 2000 THEN '1. before 2000'
            WHEN building_year < 2019 THEN '2. 2000 to 2018'
            ELSE                           '3. 2019 or later' END AS building_period
FROM listings;
