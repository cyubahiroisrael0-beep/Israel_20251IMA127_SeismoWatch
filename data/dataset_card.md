<!-- Name: CYUBAHIRO Israel | Student ID: 20251IMA127 | Group: B | Project: SeismoWatch Kivu -->
# Dataset card: USGS earthquake catalogue, Kivu region

| | |
|---|---|
| Source | U.S. Geological Survey, Earthquake Catalog (ComCat), FDSN Event Web Service, https://earthquake.usgs.gov/fdsnws/event/1/ |
| Licence | USGS-authored data, U.S. public domain; no personal data |
| Format | CSV, 22 columns, header row |
| Query | circle around latitude -2.0, longitude 29.2, radius 800 km, magnitude 2.5 and above, from 1990-01-01 to 2026-12-07, oldest first |
| Date collected | 2026-12-07 |
| Size | 835 events (1990-04-05 to 2026-11-22) |
| One record | one earthquake event |
| Raw file | data/raw/query.csv (never edited) |

## Quality report (counts, nothing fixed yet)

| Check | Count |
|---|---|
| Duplicate ids / fully duplicate rows | 0 / 0 |
| Missing nst / gap / dmin / rms | 321 / 189 / 482 / 5 |
| Missing horizontalError / depthError / magError / magNst | 500 / 439 / 485 / 103 |
| Rows with depth exactly 10 km (USGS default depth) | 715 (85.6%) |
| Magnitude type spellings | 9 (mb 722, mwc 50, mww 21, ml 15, mwb 11, mw 8, mblg 4, mb_lg 2, ms 2) |
| Magnitude range | 3.2 to 6.8 |
| time stored as text (ISO with T and Z) | 835 |
| place without a clear "town, country" ending | 6 |
| Countries in place text | DR Congo 244, Rwanda 55, Uganda 123, Burundi 29, Tanzania 350, Kenya 5, Zambia 23, other 6 |
| event type other than earthquake / status other than reviewed | 0 / 0 |

Cleaning happens in Phase IV.
