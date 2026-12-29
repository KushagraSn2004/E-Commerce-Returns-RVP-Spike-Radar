WITH audited_returns AS (
    SELECT
        return_id,
        customer_id,
        product_category,
        return_reason,
        abuse_type,
        CAST(order_date AS DATE) AS order_date,
        COALESCE(refund_amount, 0) AS refund_amount,
        COALESCE(days_to_return, 0) AS days_to_return,
        CASE
            WHEN COALESCE(abuse_label, 0) > 0 THEN 1
            ELSE 0
        END AS is_abuse
    FROM returns_raw
)
SELECT
    abuse_type,
    COUNT(*) AS total_returns,
    SUM(is_abuse) AS abuse_cases,
    ROUND(100.0 * SUM(is_abuse) / NULLIF(COUNT(*), 0), 2) AS abuse_rate_pct,
    ROUND(SUM(CASE WHEN is_abuse = 1 THEN refund_amount ELSE 0 END), 2) AS refund_exposure,
    ROUND(AVG(CASE WHEN is_abuse = 1 THEN days_to_return END), 1) AS avg_abuse_days_to_return
FROM audited_returns
GROUP BY abuse_type
ORDER BY refund_exposure DESC;
