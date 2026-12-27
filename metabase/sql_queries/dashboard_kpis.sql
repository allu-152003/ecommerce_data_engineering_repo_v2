-- Replace YOUR_PROJECT_ID before running.
-- KPI 1: Total orders
SELECT COUNT(*) AS total_orders
FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_orders`;

-- KPI 2: Order value by status
SELECT order_status, COUNT(*) AS order_count, SUM(total_amount) AS order_value
FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_orders`
GROUP BY order_status;

-- KPI 3: Payment status summary
SELECT transaction_status, COUNT(*) AS transaction_count, SUM(transaction_amount) AS transaction_amount
FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_payment_transactions`
GROUP BY transaction_status;

-- KPI 4: Refund amount by status
SELECT refund_status, COUNT(*) AS refund_count, SUM(refund_amount) AS refund_total
FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_refunds`
GROUP BY refund_status;

-- KPI 5: Seller settlement totals
SELECT settlement_status, COUNT(*) AS settlement_count,
       SUM(gross_amount) AS gross_amount, SUM(net_payable) AS net_payable
FROM `YOUR_PROJECT_ID.ecommerce_gold.fact_seller_settlement_batches`
GROUP BY settlement_status;
