# Energy Load & Generation BI

A three-page Power BI dashboard analysing short-term electricity demand, day-ahead
forecast accuracy, and generation mix across three European markets (Portugal, Spain,
Germany).

Built to explore the questions a short-term electricity analyst actually faces: how
accurate is the day-ahead load forecast, where does it drift, and how much of demand
is being met by renewables.

---

## Business questions

- How accurate is the day-ahead load forecast, and is there systematic bias?
- Does forecast deviation concentrate at particular hours or days?
- What share of demand is met by renewable generation, and how does the mix shift?

## Findings

- **Day-ahead MAPE: 2.44%** across all markets — within tolerance.
- **Mean bias: −31.9 MW**, indicating a mild systematic over-forecast.
- **Error is fairly uniform across the day** rather than concentrating at demand peaks,
  though individual hours reach 10–11.5% absolute error.
- Market-level MAPE is consistent (Germany 2.40%, Portugal 2.46%, Spain 2.47%).
- **Renewable share averages ~43%** of demand, with visible day-to-day variability.
- Demand shows a clear weekday/weekend pattern, with Saturday and Sunday load
  measurably below the weekday baseline.

---

## Pages

**1. Demand Overview** — KPI cards (average load, peak load, MAPE, renewable share),
actual vs day-ahead forecast over time, and average load by weekday.

**2. Forecast Deviation** — MAPE, mean bias, and a tolerance flag; average absolute
percentage error by hour of day; market-level accuracy comparison with conditional
formatting.

**3. Generation Mix** — stacked area of generation by source over time, generation
share donut, and renewable share trend.

---

## Built with

- **Power BI** — DAX measures including time-intelligence, a dedicated date table,
  deviation and bias measures, and a SWITCH-based tolerance flag.
- **SQL** — forecast-error aggregation, hourly error profiling, and renewable share
  analysis (see `queries.sql`).

### Key DAX measures

```
MAPE (%)       = AVERAGE ( Energy_Load_Generation_Data[Abs_Pct_Error] )
Mean Bias (MW) = AVERAGE ( Energy_Load_Generation_Data[Forecast_Error_MW] )

Deviation Flag =
SWITCH ( TRUE(),
    [MAPE (%)] >= 5, "High deviation",
    [MAPE (%)] >= 3, "Watch",
    "Within tolerance"
)

Renewable Share (%) =
DIVIDE ( [Total Renewable (MWh)], [Total Load (MWh)] ) * 100
```

---

## Data

Demonstration dataset: 6,480 hourly records across three markets (1 April – 29 June
2025), containing actual load, day-ahead forecast load, forecast error, and generation
by source (solar, wind, hydro, gas, other).

**Note:** this is a synthetic dataset built to model realistic load curves, forecast
error behaviour, and generation mix. It is not real grid data. The analytical approach
and all measures transfer directly to real data from the ENTSO-E Transparency Platform.

---

## Files

- `Energy_Load_BI.pbix` — the Power BI report
- `queries.sql` — SQL layer for forecast-error and renewable-share analysis
- `screenshots/` — dashboard pages

## Screenshots

![Demand Overview](screenshots/demand-overview.png)
![Forecast Deviation](screenshots/forecast-deviation.png)
![Generation Mix](screenshots/generation-mix.png)
