# Data provenance

`market_weekly.csv` is a frozen integration-test fixture containing real public
observations retrieved from FRED on 2026-07-17.

- observation range: 2017-01-06 through 2026-07-10;
- rows: 497 observations plus the header;
- frequency: Friday weekly panel;
- SHA-256: `f289000dfeaddced35644567dfb6961ec1815264a2bc7e9def79c10faa792421`.

Series identifiers:

```text
SP500, VIXCLS, DTWEXBGS, CBBTCUSD, DFII10
```

The fixture can be refreshed with `scripts/fetch_data.jl`. FRED observations may
be revised after retrieval, so a refreshed file is not expected to retain the same
checksum. Tests assert structural and methodological invariants rather than fixed
market outcomes.
