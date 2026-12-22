# Results

Written by `run.py`. All data is synthetic.

## What does a square metre cost in each district?

[queries/01_price_by_district.sql](queries/01_price_by_district.sql)

| district | flats | median_eur_per_m2 |
| --- | --- | --- |
| Harbour | 804 | 893 |
| University | 1261 | 661 |
| Old Town | 965 | 638 |
| Riverside | 1366 | 626 |
| Hillside | 1015 | 526 |
| Industrial | 589 | 446 |

## How much cheaper are buildings from before the 2000 earthquake rules?

[queries/02_building_period.sql](queries/02_building_period.sql)

| district | before_2000 | from_2000_to_2018 | since_2019 | before_2000_vs_middle_pct |
| --- | --- | --- | --- | --- |
| Harbour | 772 | 980 | 1118 | -21.2 |
| University | 560 | 711 | 813 | -21.2 |
| Riverside | 542 | 682 | 784 | -20.5 |
| Old Town | 606 | 757 |  | -20.1 |
| Hillside | 454 | 566 | 655 | -19.8 |
| Industrial | 388 | 480 | 548 | -19.1 |

## When does a missing lift start to matter?

[queries/03_floor_and_lift.sql](queries/03_floor_and_lift.sql)

| floor_group | flats_without_lift | with_lift | without_lift | difference_pct |
| --- | --- | --- | --- | --- |
| 1. ground floor | 101 | 605 | 601 | -0.8 |
| 2. floors 1 and 2 | 229 | 647 | 667 | 3.1 |
| 3. floors 3 and 4 | 786 | 660 | 610 | -7.5 |
| 4. floor 5 and up | 273 | 660 | 551 | -16.4 |

## Is a high floor worth more near the sea?

[queries/04_sea_and_high_floor.sql](queries/04_sea_and_high_floor.sql)

| distance_to_sea | flats | floors_1_to_4 | floor_5_and_up | high_floor_pct |
| --- | --- | --- | --- | --- |
| 1. under 600 m | 540 | 897 | 989 | 10.2 |
| 2. 600 m or more | 68 | 838 | 835 | -0.4 |

## Which ten listings are furthest above similar flats?

[queries/05_unusual_prices.sql](queries/05_unusual_prices.sql)

| listing_id | district | building_year | condition | area_m2 | asking_price_eur | price_of_similar_flats | above_similar_pct |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 3710 | Harbour | 2017 | good | 53 | 95800 | 50200 | 90.9 |
| 730 | Riverside | 1983 | good | 42 | 42500 | 22600 | 88 |
| 1627 | Riverside | 1989 | needs work | 104 | 91100 | 48700 | 87.1 |
| 2877 | Riverside | 2023 | needs work | 53 | 65800 | 35300 | 86.2 |
| 3819 | Riverside | 1991 | needs work | 58 | 50200 | 27200 | 84.8 |
| 2436 | University | 2010 | good | 42 | 54500 | 29800 | 83.1 |
| 5366 | Harbour | 1996 | good | 110 | 153500 | 83900 | 83 |
| 670 | Harbour | 1989 | good | 100 | 137000 | 76300 | 79.7 |
| 1853 | Old Town | 2011 | good | 113 | 150200 | 84200 | 78.3 |
| 4221 | University | 1999 | needs work | 94 | 80600 | 45300 | 78.1 |

## How often is "25% away from similar flats" really a wrong price?

[queries/06_is_the_rule_right.sql](queries/06_is_the_rule_right.sql)

| result | listings | really_overpriced | really_underpriced | wrong_price_pct |
| --- | --- | --- | --- | --- |
| 1. more than 25% above | 426 | 256 | 0 | 60.1 |
| 2. more than 25% below | 215 | 0 | 125 | 58.1 |
| 3. in between | 5359 | 53 | 41 | 1.8 |
