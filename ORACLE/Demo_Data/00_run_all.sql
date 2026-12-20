-- Demo data loader for local development / demos.
-- Run AFTER ORACLE/1_purchasing_schema.sql and ORACLE/4_demo_data.sql.
-- Usage (SQL*Plus / SQLcl), connected as purchasing_user, from the repo root:
--   @Demo_Data/00_run_all.sql
-- Or run the numbered scripts in order: 01 ... 08.

SET SERVEROUTPUT ON;

@@01_departments.sql
@@02_users.sql
@@03_suppliers.sql
@@04_products.sql
@@05_purchase_requests.sql
@@06_purchase_orders.sql
@@07_goods_receipts.sql
@@08_payments.sql

EXIT;
