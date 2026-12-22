"""Create the synthetic apartment listings used in this project.

A fictional coastal city in Türkiye. Each flat has a fair value that depends on its
features. The owner then asks a price near that value, except for a small share of
listings that are clearly over- or underpriced. The fair value is saved in a separate
file and is used only to check the model at the end.
"""
from pathlib import Path

import numpy as np
import pandas as pd

SEED = 23
OUT = Path(__file__).parent / "data"

# share of listings, price level, typical distance to the sea in metres
DISTRICTS = {
    "Harbour": (0.14, 1.28, 350),
    "Old Town": (0.16, 1.08, 700),
    "Riverside": (0.22, 1.00, 1500),
    "University": (0.20, 1.05, 2200),
    "Hillside": (0.18, 0.86, 3000),
    "Industrial": (0.10, 0.74, 4200),
}


def make_listings(rng, n=6000):
    names = list(DISTRICTS)
    district = rng.choice(names, size=n, p=[DISTRICTS[d][0] for d in names])
    level = np.array([DISTRICTS[d][1] for d in district])
    sea = np.round(np.array([DISTRICTS[d][2] for d in district]) * rng.lognormal(0, 0.45, n), -1)

    rooms = rng.choice([1, 2, 3, 4], size=n, p=[0.14, 0.36, 0.39, 0.11])
    area = np.round(28 + 27 * rooms + rng.normal(0, 11, n)).clip(32, 220)
    year = np.where(district == "Old Town", rng.integers(1968, 2012, n), rng.integers(1980, 2026, n))
    floors = rng.integers(3, 13, n)
    floor = np.minimum(rng.integers(0, 13, n), floors)
    lift = (rng.random(n) < np.where(floors >= 5, 0.9, 0.2)).astype(int)
    condition = rng.choice(["needs work", "good", "renovated"], size=n, p=[0.22, 0.55, 0.23])

    log_value = np.log(1150) + np.log(level) + 0.93 * np.log(area)
    log_value += -0.055 * np.log1p(sea / 250)
    log_value += -0.0055 * (2025 - year)
    # earthquake rules changed in 2000 and again in 2019, and buyers pay for it
    log_value += np.where(year < 2000, -0.12, 0) + np.where(year >= 2019, 0.07, 0)
    log_value += np.select([condition == "needs work", condition == "renovated"], [-0.13, 0.09], 0)
    log_value += np.where((lift == 0) & (floor >= 3), -0.035 * (floor - 2), 0)
    log_value += np.where(floor == 0, -0.06, 0)
    # sea views count only near the coast
    log_value += np.where((sea < 600) & (floor >= 5), 0.10, 0)
    fair = np.exp(log_value)

    # sellers disagree more about old and unusual flats, so prices there are noisier
    spread = 0.055 + 0.055 * (year < 2000) + 0.05 * (condition == "needs work") + 0.03 * (area > 130)
    asking = fair * np.exp(rng.normal(0, 1, n) * spread)
    label = rng.choice(["normal", "overpriced", "underpriced"], size=n, p=[0.92, 0.05, 0.03])
    asking *= np.select([label == "overpriced", label == "underpriced"],
                        [rng.uniform(1.25, 1.55, n), rng.uniform(0.62, 0.78, n)], 1.0)

    listings = pd.DataFrame(
        {
            "listing_id": np.arange(1, n + 1),
            "district": district,
            "area_m2": area.astype(int),
            "rooms": rooms,
            "building_year": year,
            "floor": floor,
            "building_floors": floors,
            "lift": lift,
            "condition": condition,
            "sea_distance_m": sea.astype(int),
            "asking_price_eur": np.round(asking, -2).astype(int),
        }
    )
    truth = pd.DataFrame({"listing_id": listings["listing_id"], "fair_value_eur": np.round(fair, -2).astype(int), "label": label})
    return listings, truth


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    listings, truth = make_listings(np.random.default_rng(SEED))
    listings.to_csv(OUT / "listings.csv", index=False)
    truth.to_csv(OUT / "truth.csv", index=False)
    print(len(listings), "listings")
