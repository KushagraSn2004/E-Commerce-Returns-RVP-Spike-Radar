WITH customer_returns AS (
    SELECT
        customer_id,
        abuse_type,
        COALESCE(days_to_return, 0) AS days_to_return,
        COALESCE(refund_amount, 0) AS refund_amount,
        COUNT(*) OVER (PARTITION BY customer_id) AS customer_total_returns,
        CASE
            WHEN COALESCE(days_to_return, 0) <= 7 THEN '0-7d'
            WHEN COALESCE(days_to_return, 0) <= 21 THEN '8-21d'
            WHEN COALESCE(days_to_return, 0) <= 40 THEN '22-40d'
            ELSE '40d+'
        END AS lag_bucket
    FROM returns_raw
    WHERE COALESCE(abuse_label, 0) > 0
)
SELECT
    abuse_type,
    lag_bucket,
    CASE WHEN customer_total_returns >= 3 THEN 'Repeat (3+)' ELSE 'Low/Mid (<3)' END AS cohort_type,
    COUNT(*) AS abuse_cases,
    ROUND(SUM(refund_amount), 2) AS refund_lost,
    ROUND(AVG(days_to_return), 1) AS avg_days
FROM customer_returns
GROUP BY
    abuse_type,
    lag_bucket,
    CASE WHEN customer_total_returns >= 3 THEN 'Repeat (3+)' ELSE 'Low/Mid (<3)' END
ORDER BY refund_lost DESC;
