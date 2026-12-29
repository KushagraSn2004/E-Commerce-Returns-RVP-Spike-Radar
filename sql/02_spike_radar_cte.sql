WITH daily_slice AS (
    SELECT
        product_category,
        CAST(order_date AS DATE) AS order_date,
        COUNT(*) AS total_returns,
        SUM(CASE WHEN COALESCE(abuse_label, 0) > 0 THEN 1 ELSE 0 END) AS abuse_cases,
        SUM(CASE WHEN COALESCE(abuse_label, 0) > 0 THEN COALESCE(refund_amount, 0) ELSE 0 END) AS refund_exposure
    FROM returns_raw
    GROUP BY product_category, CAST(order_date AS DATE)
),
daily_rates AS (
    SELECT
        product_category,
        order_date,
        total_returns,
        abuse_cases,
        refund_exposure,
        100.0 * abuse_cases / NULLIF(total_returns, 0) AS daily_abuse_pct
    FROM daily_slice
),
rolling_stats AS (
    SELECT
        product_category,
        order_date,
        total_returns,
        abuse_cases,
        refund_exposure,
        daily_abuse_pct,
        AVG(daily_abuse_pct) OVER (
            PARTITION BY product_category
            ORDER BY order_date
            ROWS BETWEEN 13 PRECEDING AND 1 PRECEDING
        ) AS baseline_14d_pct,
        STDDEV_POP(daily_abuse_pct) OVER (
            PARTITION BY product_category
            ORDER BY order_date
            ROWS BETWEEN 13 PRECEDING AND 1 PRECEDING
        ) AS std_14d_pct
    FROM daily_rates
)
SELECT
    product_category,
    order_date,
    total_returns,
    abuse_cases,
    ROUND(daily_abuse_pct, 2) AS daily_abuse_pct,
    ROUND(baseline_14d_pct, 2) AS baseline_14d_pct,
    ROUND(baseline_14d_pct + 2 * std_14d_pct, 2) AS upper_2sigma_threshold,
    ROUND(refund_exposure, 2) AS refund_exposure,
    CASE
        WHEN total_returns >= 15
         AND std_14d_pct > 0
         AND daily_abuse_pct > (baseline_14d_pct + 2 * std_14d_pct)
        THEN 'SPIKE ALERT'
        ELSE 'NORMAL'
    END AS spike_flag
FROM rolling_stats
WHERE baseline_14d_pct IS NOT NULL
ORDER BY order_date DESC, refund_exposure DESC;
