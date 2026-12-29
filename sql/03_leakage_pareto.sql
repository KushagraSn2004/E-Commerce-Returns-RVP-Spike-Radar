WITH reason_exposure AS (
    SELECT
        product_category,
        return_reason,
        abuse_type,
        COUNT(*) AS abuse_cases,
        SUM(COALESCE(refund_amount, 0)) AS refund_lost
    FROM returns_raw
    WHERE COALESCE(abuse_label, 0) > 0
    GROUP BY product_category, return_reason, abuse_type
),
ranked AS (
    SELECT
        product_category,
        return_reason,
        abuse_type,
        abuse_cases,
        refund_lost,
        SUM(refund_lost) OVER () AS total_exposure,
        SUM(refund_lost) OVER (ORDER BY refund_lost DESC) AS cumulative_exposure
    FROM reason_exposure
)
SELECT
    product_category,
    return_reason,
    abuse_type,
    abuse_cases,
    ROUND(refund_lost, 2) AS refund_lost,
    ROUND(100.0 * refund_lost / NULLIF(total_exposure, 0), 2) AS share_pct,
    ROUND(100.0 * cumulative_exposure / NULLIF(total_exposure, 0), 2) AS cumulative_share_pct
FROM ranked
ORDER BY refund_lost DESC
LIMIT 15;
