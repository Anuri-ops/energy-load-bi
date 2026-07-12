-- ============================================================
-- Energy Load & Generation BI — SQL layer
-- Forecast accuracy and renewable share analysis
-- ============================================================

-- 1. Forecast accuracy (MAPE) by market
--    Which market is hardest to forecast?
SELECT
    Market,
    AVG( ABS(Load_Actual_MW - Load_Forecast_MW) / Load_Actual_MW ) * 100 AS mape_pct,
    AVG( Load_Actual_MW - Load_Forecast_MW )                             AS mean_bias_mw,
    MAX( ABS(Load_Actual_MW - Load_Forecast_MW) / Load_Actual_MW ) * 100 AS max_abs_pct_error
FROM energy
GROUP BY Market
ORDER BY mape_pct DESC;


-- 2. Where does deviation concentrate? Error profile by hour of day
--    Tests whether the model degrades at demand peaks.
SELECT
    EXTRACT(HOUR FROM Datetime) AS hour_of_day,
    AVG( ABS(Load_Actual_MW - Load_Forecast_MW) / Load_Actual_MW ) * 100 AS avg_abs_pct_error,
    COUNT(*)                                                             AS observations
FROM energy
GROUP BY EXTRACT(HOUR FROM Datetime)
ORDER BY avg_abs_pct_error DESC;


-- 3. Weekday vs weekend demand and forecast accuracy
SELECT
    CASE WHEN EXTRACT(DOW FROM Datetime) IN (0,6) THEN 'Weekend' ELSE 'Weekday' END AS day_type,
    AVG( Load_Actual_MW )                                                AS avg_load_mw,
    AVG( ABS(Load_Actual_MW - Load_Forecast_MW) / Load_Actual_MW ) * 100 AS mape_pct
FROM energy
GROUP BY 1
ORDER BY avg_load_mw DESC;


-- 4. Renewable share of demand, daily by market
SELECT
    Market,
    DATE(Datetime) AS day,
    SUM(Solar_MW + Wind_MW + Hydro_MW) * 1.0 / SUM(Load_Actual_MW) * 100 AS renewable_pct,
    SUM(Load_Actual_MW)                                                  AS total_load_mw
FROM energy
GROUP BY Market, DATE(Datetime)
ORDER BY Market, day;


-- 5. Worst forecast misses — hours where the model was off by more than 5%
--    These are the hours worth investigating for recalibration.
SELECT
    Market,
    Datetime,
    Load_Actual_MW,
    Load_Forecast_MW,
    Load_Actual_MW - Load_Forecast_MW                                  AS error_mw,
    ABS(Load_Actual_MW - Load_Forecast_MW) / Load_Actual_MW * 100      AS abs_pct_error
FROM energy
WHERE ABS(Load_Actual_MW - Load_Forecast_MW) / Load_Actual_MW * 100 > 5
ORDER BY abs_pct_error DESC
LIMIT 50;


-- 6. Generation mix by source, as a share of total generation
SELECT
    Market,
    SUM(Solar_MW) * 1.0 / SUM(Solar_MW + Wind_MW + Hydro_MW + Gas_MW + Other_MW) * 100 AS solar_pct,
    SUM(Wind_MW)  * 1.0 / SUM(Solar_MW + Wind_MW + Hydro_MW + Gas_MW + Other_MW) * 100 AS wind_pct,
    SUM(Hydro_MW) * 1.0 / SUM(Solar_MW + Wind_MW + Hydro_MW + Gas_MW + Other_MW) * 100 AS hydro_pct,
    SUM(Gas_MW)   * 1.0 / SUM(Solar_MW + Wind_MW + Hydro_MW + Gas_MW + Other_MW) * 100 AS gas_pct
FROM energy
GROUP BY Market;
