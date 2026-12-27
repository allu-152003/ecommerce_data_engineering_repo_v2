-- BigQuery BigLake Delta external table creation script
-- Project: YOUR_PROJECT_ID
-- Dataset: ecommerce_external | Region: asia-south1
-- BigLake connection: YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection
-- GCS Silver root: gs://YOUR_GCS_BUCKET/silver/
-- Creates 40 external tables and runs a LIMIT 10 validation query for each.

-- ============================================================
-- OMS_DB
-- ============================================================

-- 01. marketplaces
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.marketplaces`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/oms_db/marketplaces'
  ]
);

-- Validate marketplaces
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.marketplaces`
LIMIT 10;

-- 02. sellers
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.sellers`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/oms_db/sellers'
  ]
);

-- Validate sellers
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.sellers`
LIMIT 10;

-- 03. customers
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.customers`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/oms_db/customers'
  ]
);

-- Validate customers
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.customers`
LIMIT 10;

-- 04. customer_addresses
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.customer_addresses`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/oms_db/customer_addresses'
  ]
);

-- Validate customer_addresses
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.customer_addresses`
LIMIT 10;

-- 05. categories
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.categories`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/oms_db/categories'
  ]
);

-- Validate categories
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.categories`
LIMIT 10;

-- 06. products
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.products`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/oms_db/products'
  ]
);

-- Validate products
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.products`
LIMIT 10;

-- 07. seller_listings
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.seller_listings`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/oms_db/seller_listings'
  ]
);

-- Validate seller_listings
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.seller_listings`
LIMIT 10;

-- 08. orders
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.orders`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/oms_db/orders'
  ]
);

-- Validate orders
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.orders`
LIMIT 10;

-- 09. order_items
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.order_items`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/oms_db/order_items'
  ]
);

-- Validate order_items
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.order_items`
LIMIT 10;

-- 10. order_status_history
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.order_status_history`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/oms_db/order_status_history'
  ]
);

-- Validate order_status_history
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.order_status_history`
LIMIT 10;

-- 11. replacement_return_requests
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.replacement_return_requests`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/oms_db/replacement_return_requests'
  ]
);

-- Validate replacement_return_requests
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.replacement_return_requests`
LIMIT 10;

-- ============================================================
-- PAYMENT_DB
-- ============================================================

-- 12. payment_methods
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.payment_methods`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/payment_db/payment_methods'
  ]
);

-- Validate payment_methods
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.payment_methods`
LIMIT 10;

-- 13. payment_transactions
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.payment_transactions`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/payment_db/payment_transactions'
  ]
);

-- Validate payment_transactions
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.payment_transactions`
LIMIT 10;

-- 14. payment_attempts
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.payment_attempts`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/payment_db/payment_attempts'
  ]
);

-- Validate payment_attempts
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.payment_attempts`
LIMIT 10;

-- 15. cod_collection_records
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.cod_collection_records`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/payment_db/cod_collection_records'
  ]
);

-- Validate cod_collection_records
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.cod_collection_records`
LIMIT 10;

-- 16. fund_accounts
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.fund_accounts`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/payment_db/fund_accounts'
  ]
);

-- Validate fund_accounts
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.fund_accounts`
LIMIT 10;

-- 17. fund_account_transactions
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.fund_account_transactions`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/payment_db/fund_account_transactions'
  ]
);

-- Validate fund_account_transactions
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.fund_account_transactions`
LIMIT 10;

-- 18. rcn_records
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.rcn_records`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/payment_db/rcn_records'
  ]
);

-- Validate rcn_records
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.rcn_records`
LIMIT 10;

-- 19. bank_statement_headers
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.bank_statement_headers`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/payment_db/bank_statement_headers'
  ]
);

-- Validate bank_statement_headers
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.bank_statement_headers`
LIMIT 10;

-- 20. bank_statement_lines
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.bank_statement_lines`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/payment_db/bank_statement_lines'
  ]
);

-- Validate bank_statement_lines
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.bank_statement_lines`
LIMIT 10;

-- 21. refunds
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.refunds`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/payment_db/refunds'
  ]
);

-- Validate refunds
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.refunds`
LIMIT 10;

-- 22. commission_rules
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.commission_rules`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/payment_db/commission_rules'
  ]
);

-- Validate commission_rules
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.commission_rules`
LIMIT 10;

-- 23. seller_settlement_batches
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.seller_settlement_batches`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/payment_db/seller_settlement_batches'
  ]
);

-- Validate seller_settlement_batches
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.seller_settlement_batches`
LIMIT 10;

-- 24. seller_settlement_lines
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.seller_settlement_lines`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/payment_db/seller_settlement_lines'
  ]
);

-- Validate seller_settlement_lines
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.seller_settlement_lines`
LIMIT 10;

-- 25. seller_payout_transactions
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.seller_payout_transactions`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/payment_db/seller_payout_transactions'
  ]
);

-- Validate seller_payout_transactions
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.seller_payout_transactions`
LIMIT 10;

-- ============================================================
-- WAREHOUSE_DB
-- ============================================================

-- 26. warehouses
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.warehouses`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/warehouse_db/warehouses'
  ]
);

-- Validate warehouses
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.warehouses`
LIMIT 10;

-- 27. inventory
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.inventory`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/warehouse_db/inventory'
  ]
);

-- Validate inventory
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.inventory`
LIMIT 10;

-- 28. inventory_movements
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.inventory_movements`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/warehouse_db/inventory_movements'
  ]
);

-- Validate inventory_movements
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.inventory_movements`
LIMIT 10;

-- 29. warehouse_orders
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.warehouse_orders`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/warehouse_db/warehouse_orders'
  ]
);

-- Validate warehouse_orders
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.warehouse_orders`
LIMIT 10;

-- 30. picking_packing
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.picking_packing`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/warehouse_db/picking_packing'
  ]
);

-- Validate picking_packing
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.picking_packing`
LIMIT 10;

-- 31. shipments
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.shipments`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/warehouse_db/shipments'
  ]
);

-- Validate shipments
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.shipments`
LIMIT 10;

-- 32. shipment_tracking_events
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.shipment_tracking_events`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/warehouse_db/shipment_tracking_events'
  ]
);

-- Validate shipment_tracking_events
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.shipment_tracking_events`
LIMIT 10;

-- ============================================================
-- LOGISTICS_DB
-- ============================================================

-- 33. logistics_partners
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.logistics_partners`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/logistics_db/logistics_partners'
  ]
);

-- Validate logistics_partners
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.logistics_partners`
LIMIT 10;

-- 34. partner_service_areas
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.partner_service_areas`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/logistics_db/partner_service_areas'
  ]
);

-- Validate partner_service_areas
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.partner_service_areas`
LIMIT 10;

-- 35. logistics_shipments
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.logistics_shipments`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/logistics_db/logistics_shipments'
  ]
);

-- Validate logistics_shipments
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.logistics_shipments`
LIMIT 10;

-- 36. delivery_attempts
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.delivery_attempts`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/logistics_db/delivery_attempts'
  ]
);

-- Validate delivery_attempts
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.delivery_attempts`
LIMIT 10;

-- 37. cod_collections
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.cod_collections`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/logistics_db/cod_collections'
  ]
);

-- Validate cod_collections
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.cod_collections`
LIMIT 10;

-- 38. cod_remittances
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.cod_remittances`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/logistics_db/cod_remittances'
  ]
);

-- Validate cod_remittances
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.cod_remittances`
LIMIT 10;

-- 39. reverse_logistics
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.reverse_logistics`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/logistics_db/reverse_logistics'
  ]
);

-- Validate reverse_logistics
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.reverse_logistics`
LIMIT 10;

-- 40. logistics_invoices
CREATE EXTERNAL TABLE
  `YOUR_PROJECT_ID.ecommerce_external.logistics_invoices`
WITH CONNECTION
  `YOUR_PROJECT_ID.asia-south1.ecommerce_gcs_connection`
OPTIONS (
  format = 'DELTA_LAKE',
  uris = [
    'gs://YOUR_GCS_BUCKET/silver/logistics_db/logistics_invoices'
  ]
);

-- Validate logistics_invoices
SELECT *
FROM `YOUR_PROJECT_ID.ecommerce_external.logistics_invoices`
LIMIT 10;

-- Confirm the external table count
SELECT COUNT(*) AS total_external_tables
FROM `YOUR_PROJECT_ID.ecommerce_external.INFORMATION_SCHEMA.TABLES`
WHERE table_type = 'EXTERNAL';

-- List all external tables
SELECT table_name, table_type
FROM `YOUR_PROJECT_ID.ecommerce_external.INFORMATION_SCHEMA.TABLES`
WHERE table_type = 'EXTERNAL'
ORDER BY table_name;
