# Is this asking price normal? Flat prices in SQL

Somebody who wants to buy a flat sees a price and has no idea if it is fair. I took 6,000 listings and used SQL to find out what a square metre normally costs, what changes the price, and which listings are far away from similar ones.

| Question | Short answer | SQL used |
| --- | --- | --- |
| [What does a square metre cost in each district?](queries/01_price_by_district.sql) | From €446 in Industrial to €893 in Harbour | median with window functions |
| [How much cheaper are buildings from before the 2000 earthquake rules?](queries/02_building_period.sql) | 19% to 21% in the same district | averages side by side |
| [When does a missing lift start to matter?](queries/03_floor_and_lift.sql) | From the third floor; 16% cheaper from the fifth | floor groups |
| [Is a high floor worth more near the sea?](queries/04_sea_and_high_floor.sql) | Yes, 10% in Harbour under 600 m from the sea. Further away, no | two conditions together |
| [Which listings are furthest above similar flats?](queries/05_unusual_prices.sql) | The first one asks 91% more | each flat against its group |
| [How often is that rule right?](queries/06_is_the_rule_right.sql) | About 6 times out of 10 | comparison with the true label |

The full results are in [RESULTS.md](RESULTS.md).

## The last question matters most

"Similar" means same district, same building period and same condition. A listing more than 25% away from the median of its group gets a flag. Because the data is synthetic, I know which prices are really wrong and can check the flags: of 426 listings flagged as too expensive, 256 were. For the other 170 the asking price was fine. The rule does not know about the floor, the lift or the distance to the sea, so it can flag a flat that is expensive for a good reason.

So the rule is good for making a short list, and somebody still has to look at each flat. My [Python model](https://github.com/mohammadaghigh/house-price-ranges) uses more of the features.

## Run it

You only need Python. This creates the database, runs every query and writes RESULTS.md again:

```
python run.py
```

The queries are written for SQLite, so nobody has to install a server. SQLite has no median function, so the queries calculate it with `ROW_NUMBER`; PostgreSQL and SQL Server have `PERCENTILE_CONT`.

## About the data

The city and the flats are invented. `make_data.py` generates them. The same listings are in my [Power BI report](https://github.com/mohammadaghigh/house-prices-power-bi).
