-- Remove all rows from the purchasing management tables.
-- Run while connected as the owner of these tables (for example, purchasing_user).
-- TRUNCATE is DDL in Oracle and commits implicitly.

-- Temporarily disable foreign keys so parent tables can also be truncated.
ALTER TABLE users DISABLE CONSTRAINT fk_users_department;
ALTER TABLE modules DISABLE CONSTRAINT fk_modules_type;
ALTER TABLE module_details DISABLE CONSTRAINT fk_module_details_role;
ALTER TABLE module_details DISABLE CONSTRAINT fk_module_details_module;
ALTER TABLE user_roles DISABLE CONSTRAINT fk_user_roles_user;
ALTER TABLE user_roles DISABLE CONSTRAINT fk_user_roles_role;
ALTER TABLE products DISABLE CONSTRAINT fk_products_category;
ALTER TABLE purchase_requests DISABLE CONSTRAINT fk_pr_department;
ALTER TABLE purchase_requests DISABLE CONSTRAINT fk_pr_requested_by;
ALTER TABLE purchase_requests DISABLE CONSTRAINT fk_pr_approved_by;
ALTER TABLE purchase_request_details DISABLE CONSTRAINT fk_prd_request;
ALTER TABLE purchase_request_details DISABLE CONSTRAINT fk_prd_product;
ALTER TABLE purchase_orders DISABLE CONSTRAINT fk_po_request;
ALTER TABLE purchase_orders DISABLE CONSTRAINT fk_po_supplier;
ALTER TABLE purchase_orders DISABLE CONSTRAINT fk_po_ordered_by;
ALTER TABLE purchase_order_details DISABLE CONSTRAINT fk_pod_order;
ALTER TABLE purchase_order_details DISABLE CONSTRAINT fk_pod_product;
ALTER TABLE goods_receipts DISABLE CONSTRAINT fk_gr_order;
ALTER TABLE goods_receipts DISABLE CONSTRAINT fk_gr_received_by;
ALTER TABLE goods_receipt_details DISABLE CONSTRAINT fk_grd_receipt_order;
ALTER TABLE goods_receipt_details DISABLE CONSTRAINT fk_grd_po_line_order;
ALTER TABLE payments DISABLE CONSTRAINT fk_payments_order;
ALTER TABLE payments DISABLE CONSTRAINT fk_payments_method;
ALTER TABLE payments DISABLE CONSTRAINT fk_payments_paid_by;

-- Truncate child tables first, then the remaining tables.
TRUNCATE TABLE goods_receipt_details;
TRUNCATE TABLE payments;
TRUNCATE TABLE goods_receipts;
TRUNCATE TABLE purchase_order_details;
TRUNCATE TABLE purchase_orders;
TRUNCATE TABLE purchase_request_details;
TRUNCATE TABLE purchase_requests;
TRUNCATE TABLE user_roles;
TRUNCATE TABLE module_details;
TRUNCATE TABLE modules;
TRUNCATE TABLE module_types;
TRUNCATE TABLE products;
TRUNCATE TABLE users;
TRUNCATE TABLE suppliers;
TRUNCATE TABLE categories;
TRUNCATE TABLE departments;
TRUNCATE TABLE roles;
TRUNCATE TABLE payment_methods;

-- Restore foreign key enforcement.
ALTER TABLE users ENABLE CONSTRAINT fk_users_department;
ALTER TABLE modules ENABLE CONSTRAINT fk_modules_type;
ALTER TABLE module_details ENABLE CONSTRAINT fk_module_details_role;
ALTER TABLE module_details ENABLE CONSTRAINT fk_module_details_module;
ALTER TABLE user_roles ENABLE CONSTRAINT fk_user_roles_user;
ALTER TABLE user_roles ENABLE CONSTRAINT fk_user_roles_role;
ALTER TABLE products ENABLE CONSTRAINT fk_products_category;
ALTER TABLE purchase_requests ENABLE CONSTRAINT fk_pr_department;
ALTER TABLE purchase_requests ENABLE CONSTRAINT fk_pr_requested_by;
ALTER TABLE purchase_requests ENABLE CONSTRAINT fk_pr_approved_by;
ALTER TABLE purchase_request_details ENABLE CONSTRAINT fk_prd_request;
ALTER TABLE purchase_request_details ENABLE CONSTRAINT fk_prd_product;
ALTER TABLE purchase_orders ENABLE CONSTRAINT fk_po_request;
ALTER TABLE purchase_orders ENABLE CONSTRAINT fk_po_supplier;
ALTER TABLE purchase_orders ENABLE CONSTRAINT fk_po_ordered_by;
ALTER TABLE purchase_order_details ENABLE CONSTRAINT fk_pod_order;
ALTER TABLE purchase_order_details ENABLE CONSTRAINT fk_pod_product;
ALTER TABLE goods_receipts ENABLE CONSTRAINT fk_gr_order;
ALTER TABLE goods_receipts ENABLE CONSTRAINT fk_gr_received_by;
ALTER TABLE goods_receipt_details ENABLE CONSTRAINT fk_grd_receipt_order;
ALTER TABLE goods_receipt_details ENABLE CONSTRAINT fk_grd_po_line_order;
ALTER TABLE payments ENABLE CONSTRAINT fk_payments_order;
ALTER TABLE payments ENABLE CONSTRAINT fk_payments_method;
ALTER TABLE payments ENABLE CONSTRAINT fk_payments_paid_by;

