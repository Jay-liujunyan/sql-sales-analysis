-- ========================================
-- 商品销售数据 - 业务分析查询
-- 包含 12 个实战查询场景
-- ========================================

USE sales_analysis;

-- =============================================================
-- 【查询 1】各品类月销售额统计
-- 场景：运营需要看每月的品类销售趋势
-- =============================================================
SELECT
    c.category_name,
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,
    COUNT(DISTINCT o.order_id) AS order_count,
    SUM(oi.subtotal) AS total_revenue,
    SUM(oi.quantity) AS total_units
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
WHERE o.order_status = '已完成'
GROUP BY c.category_name, DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY month DESC, total_revenue DESC
LIMIT 30;

-- =============================================================
-- 【查询 2】用户复购率分析
-- 场景：评估用户粘性，计算各月新客在后续月份的复购率
-- =============================================================
WITH customer_first_order AS (
    SELECT customer_id, MIN(order_date) AS first_order_date
    FROM orders
    GROUP BY customer_id
),
customer_orders AS (
    SELECT o.customer_id,
           DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
           COUNT(DISTINCT o.order_id) AS orders_in_month
    FROM orders o
    WHERE o.order_status = '已完成'
    GROUP BY o.customer_id, DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT
    DATE_FORMAT(cf.first_order_date, '%Y-%m') AS cohort_month,
    COUNT(DISTINCT cf.customer_id) AS new_customers,
    SUM(CASE WHEN co.order_month > DATE_FORMAT(cf.first_order_date, '%Y-%m')
             THEN 1 ELSE 0 END) AS returned_customers,
    ROUND(
        SUM(CASE WHEN co.order_month > DATE_FORMAT(cf.first_order_date, '%Y-%m')
            THEN 1 ELSE 0 END) / COUNT(DISTINCT cf.customer_id) * 100, 1
    ) AS repurchase_rate_pct
FROM customer_first_order cf
LEFT JOIN customer_orders co ON cf.customer_id = co.customer_id
GROUP BY DATE_FORMAT(cf.first_order_date, '%Y-%m')
ORDER BY cohort_month;

-- =============================================================
-- 【查询 3】Top 20 畅销商品
-- 场景：选品和库存优化
-- =============================================================
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    SUM(oi.quantity) AS total_sold,
    COUNT(DISTINCT oi.order_id) AS order_count,
    SUM(oi.subtotal) AS total_revenue,
    ROUND(AVG(oi.unit_price), 2) AS avg_price
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = '已完成'
GROUP BY p.product_id, p.product_name, c.category_name
ORDER BY total_sold DESC
LIMIT 20;

-- =============================================================
-- 【查询 4】各城市销售额排行
-- 场景：区域运营策略制定
-- =============================================================
SELECT
    cu.city,
    COUNT(DISTINCT o.order_id) AS order_count,
    COUNT(DISTINCT cu.customer_id) AS buyer_count,
    SUM(o.total_amount) AS total_revenue,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value,
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT cu.customer_id), 2) AS revenue_per_customer
FROM orders o
JOIN customers cu ON o.customer_id = cu.customer_id
WHERE o.order_status = '已完成'
GROUP BY cu.city
ORDER BY total_revenue DESC;

-- =============================================================
-- 【查询 5】会员等级价值分析
-- 场景：评估不同会员等级的消费能力
-- =============================================================
SELECT
    cu.membership,
    COUNT(DISTINCT cu.customer_id) AS customer_count,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_revenue,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value,
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT cu.customer_id), 2) AS revenue_per_customer,
    ROUND(COUNT(DISTINCT o.order_id) / COUNT(DISTINCT cu.customer_id), 2) AS avg_orders_per_customer
FROM customers cu
LEFT JOIN orders o ON cu.customer_id = o.customer_id AND o.order_status = '已完成'
GROUP BY cu.membership
ORDER BY total_revenue DESC;

-- =============================================================
-- 【查询 6】库存周转率分析（低周转商品预警）
-- 场景：识别滞销品，优化采购
-- =============================================================
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.stock_qty,
    COALESCE(SUM(oi.quantity), 0) AS total_sold_6m,
    p.stock_qty / NULLIF(COALESCE(SUM(oi.quantity), 0), 0) AS stock_to_sales_ratio,
    CASE
        WHEN p.stock_qty > 100 AND COALESCE(SUM(oi.quantity), 0) < 5 THEN '严重滞销'
        WHEN p.stock_qty > 50  AND COALESCE(SUM(oi.quantity), 0) < 10 THEN '建议关注'
        WHEN COALESCE(SUM(oi.quantity), 0) = 0 THEN '零销售'
        ELSE '正常'
    END AS inventory_alert
FROM products p
LEFT JOIN categories c ON p.category_id = c.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.order_id
    AND o.order_date >= DATE_SUB(CURDATE(), INTERVAL 180 DAY)
    AND o.order_status = '已完成'
GROUP BY p.product_id, p.product_name, c.category_name, p.stock_qty
HAVING inventory_alert IN ('严重滞销', '建议关注', '零销售')
ORDER BY stock_to_sales_ratio DESC;

-- =============================================================
-- 【查询 7】月度销售趋势与环比
-- 场景：业务增长监控
-- =============================================================
WITH monthly_stats AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS month,
        COUNT(DISTINCT order_id) AS order_count,
        COUNT(DISTINCT customer_id) AS active_customers,
        SUM(total_amount) AS revenue
    FROM orders
    WHERE order_status = '已完成'
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT
    month,
    order_count,
    active_customers,
    ROUND(revenue, 2) AS revenue,
    ROUND(revenue / NULLIF(LAG(revenue) OVER (ORDER BY month), 0) * 100 - 100, 1) AS revenue_growth_pct,
    ROUND(order_count / NULLIF(LAG(order_count) OVER (ORDER BY month), 0) * 100 - 100, 1) AS order_growth_pct
FROM monthly_stats
ORDER BY month;

-- =============================================================
-- 【查询 8】用户价值分层（RFM 简化版）
-- 场景：识别高价值客户
-- =============================================================
WITH customer_rfm AS (
    SELECT
        customer_id,
        DATEDIFF(CURDATE(), MAX(order_date)) AS recency,
        COUNT(DISTINCT order_id) AS frequency,
        SUM(total_amount) AS monetary
    FROM orders
    WHERE order_status = '已完成'
    GROUP BY customer_id
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency) AS r_score,
        NTILE(5) OVER (ORDER BY frequency) AS f_score,
        NTILE(5) OVER (ORDER BY monetary) AS m_score
    FROM customer_rfm
)
SELECT
    customer_id,
    recency, frequency, ROUND(monetary, 2) AS monetary,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN '核心高价值'
        WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN '重要发展'
        WHEN r_score <= 2 AND f_score >= 3 AND m_score >= 3 THEN '重要挽留'
        WHEN r_score >= 4 AND f_score <= 2 THEN '新客'
        ELSE '一般'
    END AS customer_segment
FROM rfm_scores
ORDER BY monetary DESC
LIMIT 20;

-- =============================================================
-- 【查询 9】支付方式偏好分析
-- 场景：优化支付渠道策略
-- =============================================================
SELECT
    payment_method,
    COUNT(*) AS transaction_count,
    ROUND(SUM(total_amount), 2) AS total_amount,
    ROUND(AVG(total_amount), 2) AS avg_amount,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS pct
FROM orders
WHERE order_status = '已完成'
GROUP BY payment_method
ORDER BY transaction_count DESC;

-- =============================================================
-- 【查询 10】商品关联购买分析（购物篮分析简化版）
-- 场景：交叉销售推荐
-- =============================================================
SELECT
    p1.product_name AS product_a,
    p2.product_name AS product_b,
    COUNT(DISTINCT oi1.order_id) AS co_purchase_count
FROM order_items oi1
JOIN order_items oi2 ON oi1.order_id = oi2.order_id AND oi1.product_id < oi2.product_id
JOIN products p1 ON oi1.product_id = p1.product_id
JOIN products p2 ON oi2.product_id = p2.product_id
JOIN orders o ON oi1.order_id = o.order_id AND o.order_status = '已完成'
GROUP BY p1.product_name, p2.product_name
HAVING co_purchase_count >= 3
ORDER BY co_purchase_count DESC
LIMIT 15;

-- =============================================================
-- 【查询 11】不同年龄段消费偏好
-- 场景：精准营销
-- =============================================================
SELECT
    CASE
        WHEN cu.age < 25 THEN '18-24岁'
        WHEN cu.age BETWEEN 25 AND 34 THEN '25-34岁'
        WHEN cu.age BETWEEN 35 AND 44 THEN '35-44岁'
        ELSE '45岁以上'
    END AS age_group,
    c.category_name,
    COUNT(DISTINCT o.order_id) AS order_count,
    SUM(oi.subtotal) AS revenue,
    ROUND(SUM(oi.subtotal) * 100.0 / SUM(SUM(oi.subtotal)) OVER (PARTITION BY
        CASE
            WHEN cu.age < 25 THEN '18-24岁'
            WHEN cu.age BETWEEN 25 AND 34 THEN '25-34岁'
            WHEN cu.age BETWEEN 35 AND 44 THEN '35-44岁'
            ELSE '45岁以上'
        END), 1) AS category_pct
FROM customers cu
JOIN orders o ON cu.customer_id = o.customer_id AND o.order_status = '已完成'
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
GROUP BY age_group, c.category_name
ORDER BY age_group, revenue DESC;

-- =============================================================
-- 【查询 12】总体业务大盘指标
-- 场景：数据看板核心指标
-- =============================================================
SELECT
    COUNT(DISTINCT o.customer_id) AS total_customers,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(o.total_amount), 2) AS total_revenue,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value,
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT o.customer_id), 2) AS revenue_per_customer,
    ROUND(COUNT(DISTINCT o.order_id) * 1.0 / COUNT(DISTINCT o.customer_id), 2) AS orders_per_customer,
    ROUND(SUM(oi.quantity), 0) AS total_units_sold
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = '已完成';
