------------------------------------- YOY and MOM Analysis --------------------------------------------------------

-- i. YOY sales, customers and orders growth

WITH yearly_sales_customers_orders AS(
   SELECT EXTRACT(YEAR FROM order_date)::INT AS year, 
   SUM(order_value) FILTER(WHERE order_value > 0) AS total_sales, 
   COUNT(DISTINCT(user_id))::INT AS total_customers, 
   COUNT(order_id)::INT AS total_orders
	     FROM orders
		    GROUP BY year
			ORDER BY year
),
py_sales_customers_orders AS(
   SELECT year, total_sales, LAG(total_sales) OVER (ORDER BY year) AS py_sales,
   total_customers, LAG(total_customers) OVER (ORDER BY year) AS py_customers,
   total_orders, LAG(total_orders) OVER (ORDER BY year) AS py_orders
      FROM yearly_sales_customers_orders   
),
yoy_growth AS(
   SELECT year, total_sales, total_customers, total_orders, 
   ROUND((total_sales - py_sales)::NUMERIC/NULLIF(py_sales, 0) * 100, 2) AS yoy_sales_growth_pct,
   ROUND((total_customers - py_customers)::NUMERIC/NULLIF(py_customers, 0) * 100, 2) AS yoy_customer_growth_pct,
   ROUND((total_orders - py_orders)::NUMERIC/NULLIF(py_orders, 0) * 100, 2) AS yoy_orders_growth_pct
      FROM py_sales_customers_orders
)

SELECT * FROM yoy_growth;


/*INSIGHT: */



-- ii. MOM sales, customers and orders growth

WITH monthly_sales_customers_orders AS(
   SELECT EXTRACT(YEAR FROM order_date)::INT AS year, EXTRACT(MONTH FROM order_date)::INT AS month,
   SUM(order_value) FILTER(WHERE order_value > 0) AS total_sales, 
   COUNT(DISTINCT(user_id))::INT AS total_customers, 
   COUNT(order_id)::INT AS total_orders
	     FROM orders
		    GROUP BY year, month
			ORDER BY year, month
),
pm_sales_customers_orders AS(
   SELECT year, month, total_sales, LAG(total_sales) OVER (ORDER BY year, month) AS pm_sales,
   total_customers, LAG(total_customers) OVER (ORDER BY year, month) AS pm_customers,
   total_orders, LAG(total_orders) OVER (ORDER BY year, month) AS pm_orders
      FROM monthly_sales_customers_orders   
),
mom_growth AS(
   SELECT year, month, total_sales, total_customers, total_orders, 
   ROUND((total_sales - pm_sales)::NUMERIC/NULLIF(pm_sales, 0) * 100, 2) AS mom_sales_growth_pct,
   ROUND((total_customers - pm_customers)::NUMERIC/NULLIF(pm_customers, 0) * 100, 2) AS mom_customer_growth_pct,
   ROUND((total_orders - pm_orders)::NUMERIC/NULLIF(pm_orders, 0) * 100, 2) AS mom_orders_growth_pct
      FROM pm_sales_customers_orders
)

SELECT * FROM mom_growth
   --WHERE year = 2024;



/*INSIGHT: */



-- iii. YOY orders per customer, average order value and revenue per customer growth

WITH yearly_metric AS(
SELECT year, total_sales, customers, sales_orders,
       ROUND((sales_orders::NUMERIC/ customers), 2) AS orders_per_customer,
       ROUND((total_sales::NUMERIC/ sales_orders), 2) AS avg_order_value, 	   
       ROUND((total_sales::NUMERIC/ customers), 2) AS revenue_per_customer
	   FROM(
          SELECT
             EXTRACT(YEAR FROM order_date)::INT AS year,
             SUM(order_value) FILTER (WHERE order_value > 0) AS total_sales,
             COUNT(DISTINCT user_id) FILTER (WHERE order_value > 0) AS customers,
             COUNT(order_id) FILTER (WHERE order_value > 0) AS sales_orders
          FROM orders
          GROUP BY 1
          ORDER BY 1
	   )
),
growth_metric AS(
   SELECT year, orders_per_customer, avg_order_value, revenue_per_customer,
   
     ROUND((orders_per_customer - LAG(orders_per_customer) OVER(ORDER BY year))::NUMERIC / 
	 NULLIF(LAG(orders_per_customer) OVER(ORDER BY year), 0) * 100, 2) AS yoy_opc_growth_pct,

	 ROUND((avg_order_value - LAG(avg_order_value) OVER(ORDER BY year))::NUMERIC / 
	 NULLIF(LAG(avg_order_value) OVER(ORDER BY year), 0) * 100, 2) AS yoy_aov_growth_pct,
     
	 ROUND((revenue_per_customer - LAG(revenue_per_customer) OVER(ORDER BY year))::NUMERIC / 
	 NULLIF(LAG(revenue_per_customer) OVER(ORDER BY year), 0) * 100, 2) AS yoy_rpc_pct
	 
	    FROM yearly_metric
)

SELECT * FROM growth_metric;

/*INSIGHT: */



-- iv. MOM orders per customer, average order value and revenue per customer growth

WITH monthly_metric AS(
   SELECT
      EXTRACT(YEAR FROM order_date)::INT AS year,
      EXTRACT(MONTH FROM order_date)::INT AS month,
      SUM(order_value) FILTER(WHERE order_value > 0) AS total_sales,
      COUNT(DISTINCT user_id) FILTER(WHERE order_value > 0)::INT AS customers,
      COUNT(order_id) FILTER(WHERE order_value > 0)::INT AS sales_orders
         FROM orders
            GROUP BY year, month
            ORDER BY year, month
),
monthly_kpi AS(
   SELECT year, month,
      ROUND((sales_orders::NUMERIC / NULLIF(customers, 0)), 2) AS orders_per_customer,
      ROUND((total_sales::NUMERIC / NULLIF(sales_orders, 0)), 2) AS avg_order_value,
      ROUND((total_sales::NUMERIC / NULLIF(customers, 0)), 2) AS revenue_per_customer
   FROM monthly_metric
),
pm_kpi AS(
   SELECT year, month,
      orders_per_customer,
      LAG(orders_per_customer) OVER(ORDER BY year, month) AS pm_orders_per_customer,
      avg_order_value,
      LAG(avg_order_value) OVER(ORDER BY year, month) AS pm_avg_order_value,
      revenue_per_customer,
      LAG(revenue_per_customer) OVER(ORDER BY year, month) AS pm_revenue_per_customer
         FROM monthly_kpi
),
mom_growth AS(
   SELECT year, month, orders_per_customer, avg_order_value, revenue_per_customer,
	  
      ROUND((orders_per_customer - pm_orders_per_customer)::NUMERIC /
      NULLIF(pm_orders_per_customer, 0) * 100, 2) AS mom_opc_growth_pct,

      ROUND((avg_order_value - pm_avg_order_value)::NUMERIC / 
	  NULLIF(pm_avg_order_value, 0) * 100, 2) AS mom_aov_growth_pct,

      ROUND((revenue_per_customer - pm_revenue_per_customer)::NUMERIC /
      NULLIF(pm_revenue_per_customer, 0) * 100, 2) AS mom_rpc_growth_pct

      FROM pm_kpi
)

SELECT * FROM mom_growth
   --WHERE year = 2024;



/*INSIGHT: */



-------------------------------------Product Funnel Analysis------------------------------------------------------

/*The BRD states that:
         Signup-to-Purchase Conversion: Percentage of signed-up users who place their first valid order 
		 within 7 days of signup.
		 
   Note: The given dataset has the last record till 30th September 2026, So new users who signed up on or after
          24th September 2026 did not had the chance to complete their 7 days events window after their signup
		  event because 24th September 2026 + 7 days = 1 October 2026 and the maximum date in the recorded
		  dataset is 30th September 2026. 
		  
		  
		  Thus for this particular funnel(Signup-to-Purchase) analysis the filter is applied to exclude
		  events of those users who did signup on or after 24th September 2026.                               */


CREATE OR REPLACE FUNCTION funnel_analysis(
    p_device_type VARCHAR(50) DEFAULT NULL,
    p_acquisition_channel VARCHAR(50) DEFAULT NULL)
	
RETURNS TABLE (
    step INT,
    stage TEXT,
    users BIGINT,
    stage_conversion_pct NUMERIC,
    drop_off_pct NUMERIC,
    cumulative_pct NUMERIC)
	
LANGUAGE plpgsql

AS $$
BEGIN   

    RETURN QUERY

       WITH signup AS (
           SELECT e.user_id,
           MIN(e.event_timestamp) AS signup_timestamp
              FROM events e
			     JOIN users u
				    ON u.user_id = e.user_id
                    WHERE e.event_name = 'Signup'
				       AND (p_device_type IS NULL OR u.device_type = p_device_type)
                       AND (p_acquisition_channel IS NULL OR u.acquisition_channel = p_acquisition_channel) 
                       GROUP BY e.user_id
                          HAVING MIN(event_timestamp) < TIMESTAMP '2026-09-24'
       ),
       viewed AS (
           SELECT s.user_id, s.signup_timestamp,
           MIN(e.event_timestamp) AS view_timestamp
              FROM signup s
                 JOIN events e ON e.user_id = s.user_id
                           AND e.event_name = 'Product view'
                           AND e.event_timestamp >= s.signup_timestamp
                           AND e.event_timestamp < s.signup_timestamp + INTERVAL '7 days'
                              GROUP BY s.user_id, s.signup_timestamp
       ),
       carted AS (
           SELECT v.user_id, v.signup_timestamp,
           MIN(e.event_timestamp) AS cart_timestamp
              FROM viewed v
                 JOIN events e ON e.user_id = v.user_id
                           AND e.event_name = 'Add to cart'
                           AND e.event_timestamp >= v.view_timestamp
                           AND e.event_timestamp <  v.signup_timestamp + INTERVAL '7 days'
                              GROUP BY v.user_id, v.signup_timestamp
       ),
       checkout AS (
           SELECT c.user_id, c.signup_timestamp,
           MIN(e.event_timestamp) AS checkout_timestamp
              FROM carted c
                 JOIN events e ON e.user_id = c.user_id
                        AND e.event_name = 'Checkout start'
                        AND e.event_timestamp >= c.cart_timestamp
                        AND e.event_timestamp <  c.signup_timestamp + INTERVAL '7 days'
                           GROUP BY c.user_id, c.signup_timestamp
       ),
       purchased AS (
           SELECT chk.user_id,
           MIN(e.event_timestamp) AS purchase_timestamp
              FROM checkout chk
                 JOIN events e ON e.user_id = chk.user_id
                           AND e.event_name = 'Purchase'
                           AND e.event_timestamp >= chk.checkout_timestamp
                           AND e.event_timestamp <  chk.signup_timestamp + INTERVAL '7 days'
                              GROUP BY chk.user_id
       ),
       funnel AS (
           SELECT 1 AS step, 'Signup' AS stage, COUNT(*) AS users FROM signup
           UNION ALL SELECT 2, 'Product view',   COUNT(*) FROM viewed
           UNION ALL SELECT 3, 'Add to cart',    COUNT(*) FROM carted
           UNION ALL SELECT 4, 'Checkout start', COUNT(*) FROM checkout
           UNION ALL SELECT 5, 'Purchase',       COUNT(*) FROM purchased
       )
	   
       SELECT f.step, f.stage, f.users,
              ROUND(100.0 * f.users / LAG(f.users) OVER (ORDER BY f.step), 2) AS stage_conversion_pct,
              ROUND(100 - 100.0 * f.users / LAG(f.users) OVER (ORDER BY f.step), 2) AS drop_off_pct,
              ROUND(100.0 * f.users / FIRST_VALUE(f.users) OVER (ORDER BY f.step), 2) AS cumulative_pct
                 FROM funnel AS f
                    ORDER BY f.step;
       
END;
$$;

SELECT * FROM funnel_analysis();

SELECT * FROM funnel_analysis('Mobile');
SELECT * FROM funnel_analysis('Desktop');
SELECT * FROM funnel_analysis('Tablet');
SELECT * FROM funnel_analysis('Unknown');

SELECT * FROM funnel_analysis(NULL, 'Referral');
SELECT * FROM funnel_analysis(NULL, 'Direct');
SELECT * FROM funnel_analysis(NULL, 'Paid Search');
SELECT * FROM funnel_analysis(NULL, 'Social Media');
SELECT * FROM funnel_analysis(NULL, 'Email');
SELECT * FROM funnel_analysis(NULL, 'Affiliate');
SELECT * FROM funnel_analysis(NULL, 'Organic Search');
SELECT * FROM funnel_analysis(NULL, 'Unknown');


/*INSIGHT:

The funnel analysis shows a consistent user-drop-off pattern across all acquisition channels, device types, 
and the overall funnel. The largest drop-off consistently occurs at the Add to Cart stage, with the 
drop-off rate generally ranging between 40% and 60% across the different segments.

The Checkout Start stage represents the second-largest drop-off for most acquisition channels and device types, 
with only a few exceptions. The remaining funnel stages show relatively consistent behavior across 
the different segments.

Overall, there is no unusual variation in funnel behavior for any particular acquisition channel or device type. 
The similarity in drop-off patterns suggests that the primary conversion challenge is broadly consistent 
across the user base rather than being concentrated within a specific acquisition channel or device segment.

Key point: The Add to Cart → Checkout Start transition appears to be the most critical point of user loss 
           and should be the primary area of focus for further conversion optimization.
*/




-------------------------------------Customer Cohort Analysis------------------------------------------------------


WITH customer_cohort AS (

    SELECT
        user_id,
        DATE_TRUNC('month', signup_date)::DATE AS cohort_month
    FROM users

),

cohort_sizes AS (

    SELECT
        cohort_month,
        COUNT(DISTINCT user_id) AS cohort_size
    FROM customer_cohort
    GROUP BY cohort_month

),

monthly_activity AS (

    SELECT
        cc.cohort_month,

        DATE_TRUNC('month', e.event_timestamp)::DATE
            AS activity_month,

        COUNT(DISTINCT e.user_id) AS active_users

    FROM customer_cohort cc

    JOIN events e
        ON cc.user_id = e.user_id

    WHERE e.event_name IN (
        'Product view',
        'Add to cart',
        'Checkout start',
        'Purchase'
    )

    AND DATE_TRUNC('month', e.event_timestamp)
        > cc.cohort_month

    GROUP BY
        cc.cohort_month,
        activity_month

),

cohort_activity AS (

    SELECT
        cohort_month,
        cohort_month AS activity_month,
        0 AS month_number,
        cohort_size AS active_users

    FROM cohort_sizes

    UNION ALL

    SELECT
        ma.cohort_month,
        ma.activity_month,

        (
            EXTRACT(YEAR FROM AGE(
                ma.activity_month,
                ma.cohort_month
            )) * 12
            +
            EXTRACT(MONTH FROM AGE(
                ma.activity_month,
                ma.cohort_month
            ))
        )::INT AS month_number,

        ma.active_users

    FROM monthly_activity ma

),

final_data AS (

    SELECT
        cohort_month,
        activity_month,
        month_number,
        active_users,

        FIRST_VALUE(active_users) OVER (
            PARTITION BY cohort_month
            ORDER BY month_number
        ) AS cohort_size

    FROM cohort_activity

)

SELECT

    TO_CHAR(cohort_month, 'Mon YYYY')
        AS cohort_month_name,

    TO_CHAR(activity_month, 'Mon YYYY')
        AS activity_month,

    month_number,

    active_users,


    ROUND(
        100.0 * active_users / cohort_size,
        2
    ) AS retention_rate,

	ROUND(
    100.0 *
    (
        LAG(active_users) OVER (
            PARTITION BY cohort_month
            ORDER BY activity_month
        ) - active_users
    )
    /
    LAG(active_users) OVER (
        PARTITION BY cohort_month
        ORDER BY activity_month
    ),
    2
) AS churn_rate

FROM final_data

ORDER BY
    cohort_month_name,
    month_number;


/*INSIGHT: */



--------------------------Customer behaviour analysis basaed on Acquisition Channels------------------------------


WITH sales AS (                      -- one row per user: their orders and revenue
    SELECT user_id, COUNT(*) AS orders, SUM(order_value) AS revenue
    FROM orders
    WHERE order_value > 0
    GROUP BY user_id
),
per_user AS (                        -- every acquired user, buyers or not
    SELECT u.user_id, u.acquisition_channel,
           COALESCE(s.orders, 0)  AS orders,
           COALESCE(s.revenue, 0) AS revenue
    FROM users u
    LEFT JOIN sales s ON s.user_id = u.user_id
)
SELECT acquisition_channel,
       COUNT(*)                                                       AS users_acquired,
       COUNT(*) FILTER (WHERE orders > 0)                             AS buyers,
       ROUND(100.0 * COUNT(*) FILTER (WHERE orders > 0) / COUNT(*), 1) AS buyer_conversion_pct,
       ROUND(SUM(revenue), 0)                                         AS revenue,
       ROUND(SUM(revenue) / COUNT(*), 2)                              AS revenue_per_acquired_user,
       ROUND(SUM(revenue) / NULLIF(SUM(orders), 0), 2)                AS aov,
       ROUND(1.0 * SUM(orders) / NULLIF(COUNT(*) FILTER (WHERE orders > 0), 0), 2) AS orders_per_buyer,
       ROUND(100.0 * COUNT(*) FILTER (WHERE orders > 1)
             / NULLIF(COUNT(*) FILTER (WHERE orders > 0), 0), 1)      AS repeat_purchase_rate_pct,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM per_user), 1)             AS user_share_pct,
       ROUND(100.0 * SUM(revenue) / (SELECT SUM(revenue) FROM per_user), 1)     AS revenue_share_pct
FROM per_user
GROUP BY acquisition_channel
ORDER BY revenue_per_acquired_user DESC;


/*INSIGHT: */



-------------------------------------------RFM Analaysis----------------------------------------------------------


CREATE OR REPLACE VIEW customer_rfm AS

WITH valid_sales AS (

    SELECT
        o.order_id,
        o.user_id,
        o.order_date,
        o.order_value

    FROM orders o

    JOIN users u
        ON o.user_id = u.user_id

    WHERE o.order_date >= u.signup_date
      AND o.order_date <= DATE '2026-09-30'
      AND o.order_value > 0

),

customer_rfm AS (

    SELECT
        user_id,

        MAX(order_date)::DATE AS last_order_date,

        COUNT(DISTINCT order_id) AS frequency,

        SUM(order_value) AS monetary

    FROM valid_sales

    GROUP BY user_id

),

rfm_metrics AS (

    SELECT
        user_id,

        DATE '2026-09-30' - last_order_date AS recency,

        frequency,
        monetary

    FROM customer_rfm

),

rfm_scores AS (

    SELECT
        user_id,
        recency,
        frequency,
        monetary,

        /* Recency Score */
        CASE
            WHEN recency BETWEEN 0 AND 30 THEN 5
            WHEN recency BETWEEN 31 AND 60 THEN 4
            WHEN recency BETWEEN 61 AND 89 THEN 3
            WHEN recency BETWEEN 90 AND 180 THEN 2
            WHEN recency > 180 THEN 1
        END AS r_score,

        /* Frequency Score */
        CASE
            WHEN frequency = 1 THEN 1
            WHEN frequency BETWEEN 2 AND 3 THEN 2
            WHEN frequency BETWEEN 4 AND 6 THEN 3
            WHEN frequency BETWEEN 7 AND 11 THEN 4
            WHEN frequency >= 12 THEN 5
        END AS f_score,

        /* Monetary Score
           Top 20% = 5, bottom 20% = 1
        */
        NTILE(5) OVER (
            ORDER BY monetary ASC, user_id
        ) AS m_score

    FROM rfm_metrics

),

rfm_segmented AS (

    SELECT
        user_id,
        recency,
        frequency,
        monetary,
        r_score,
        f_score,
        m_score,

        CONCAT(
            r_score,
            f_score,
            m_score
        ) AS rfm_score,

        r_score + f_score + m_score AS rfm_total_score,

        CASE

            /* 1. Lost */
            WHEN r_score IN (1, 2)
                THEN 'Lost'

            /* 2. New */
            WHEN f_score = 1
             AND r_score = 3
                THEN 'New'

            /* 3. Champions */
            WHEN r_score IN (4, 5)
             AND f_score IN (4, 5)
             AND m_score IN (4, 5)
                THEN 'Champions'

            /* 4. Loyal */
            WHEN r_score IN (4, 5)
             AND f_score IN (3, 4, 5)
             AND m_score IN (3, 4, 5)
                THEN 'Loyal'

            /* 5. At Risk */
            WHEN r_score = 3
             AND (
                    f_score IN (3, 4, 5)
                    OR m_score IN (4, 5)
                 )
                THEN 'At Risk'

            /* 6. Needs Attention */
            ELSE 'Needs Attention'

        END AS customer_segment

    FROM rfm_scores

)

SELECT
    user_id,
    recency,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    rfm_score,
    rfm_total_score,
    customer_segment

FROM rfm_segmented;


SELECT *
   FROM customer_rfm
      ORDER BY r_score DESC, f_score DESC, m_score DESC;


SELECT customer_segment, 
          COUNT(*) AS number_of_users,
		  ROUND((COUNT(*) * 100)/(SELECT COUNT(*) FROM customer_rfm), 2) AS customer_share_pct,
		  SUM(monetary) AS revenue,
		  ROUND((SUM(monetary) * 100)/(SELECT SUM(monetary) FROM customer_rfm), 2) AS revenue_contribution_pct
		  FROM customer_rfm
			GROUP BY 1
			   ORDER BY number_of_users DESC;