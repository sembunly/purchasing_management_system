-- Run as purchasing_user after the updated purchasing schema has been created.
-- This single file restores roles, navigation modules, ADMIN permissions, and demo records.
-- Safe to rerun; seed data is merged by its natural keys.
SET SERVEROUTPUT ON;

MERGE INTO roles target
USING (
    SELECT 'ADMIN' name, 'Full system administration' description FROM dual UNION ALL
    SELECT 'MANAGER', 'Purchasing approvals' FROM dual UNION ALL
    SELECT 'STAFF', 'Purchasing operations' FROM dual
) source
ON (target.name = source.name)
WHEN MATCHED THEN UPDATE SET target.description = source.description, target.is_active = 1
WHEN NOT MATCHED THEN INSERT (name, description, is_active)
VALUES (source.name, source.description, 1);

MERGE INTO payment_methods target
USING (
    SELECT 'CASH' code, 'Cash' name FROM dual UNION ALL
    SELECT 'BANK', 'Bank Transfer' FROM dual UNION ALL
    SELECT 'KHQR', 'KHQR' FROM dual
) source
ON (target.code = source.code)
WHEN MATCHED THEN UPDATE SET target.name = source.name, target.is_active = 1
WHEN NOT MATCHED THEN INSERT (code, name, is_active)
VALUES (source.code, source.name, 1);

MERGE INTO module_types target
USING (
    SELECT 'MAIN' code, 'Main' name, 1 sort_order FROM dual UNION ALL
    SELECT 'PURCHASING', 'Purchasing', 2 FROM dual UNION ALL
    SELECT 'MASTER', 'Master Data', 3 FROM dual UNION ALL
    SELECT 'SETTINGS', 'Settings', 4 FROM dual
) source
ON (target.code = source.code)
WHEN MATCHED THEN UPDATE SET target.name = source.name, target.sort_order = source.sort_order, target.is_active = 1
WHEN NOT MATCHED THEN INSERT (code, name, sort_order, is_active)
VALUES (source.code, source.name, source.sort_order, 1);

MERGE INTO modules target
USING (
    SELECT 'DASHBOARD' code, 'Dashboard' name, 'MAIN' type_code, '/dashboard' route_path, 1 sort_order FROM dual UNION ALL
    SELECT 'REQUESTS', 'Purchase Requests', 'PURCHASING', '/requests', 1 FROM dual UNION ALL
    SELECT 'ORDERS', 'Purchase Orders', 'PURCHASING', '/orders', 2 FROM dual UNION ALL
    SELECT 'RECEIPTS', 'Goods Receipts', 'PURCHASING', '/receipts', 3 FROM dual UNION ALL
    SELECT 'PAYMENTS', 'Payments', 'PURCHASING', '/payments', 4 FROM dual UNION ALL
    SELECT 'PAYMENT_METHODS', 'Payment Methods', 'PURCHASING', '/payment-methods', 5 FROM dual UNION ALL
    SELECT 'PRODUCTS', 'Products', 'MASTER', '/products', 1 FROM dual UNION ALL
    SELECT 'SUPPLIERS', 'Suppliers', 'MASTER', '/suppliers', 2 FROM dual UNION ALL
    SELECT 'CATEGORIES', 'Categories', 'MASTER', '/categories', 3 FROM dual UNION ALL
    SELECT 'DEPARTMENTS', 'Departments', 'MASTER', '/departments', 4 FROM dual UNION ALL
    SELECT 'USERS', 'Users', 'SETTINGS', '/settings/users', 1 FROM dual UNION ALL
    SELECT 'PERMISSIONS', 'Permissions', 'SETTINGS', '/settings/permissions', 2 FROM dual
) source
ON (target.code = source.code)
WHEN MATCHED THEN UPDATE SET
    target.module_type_id = (SELECT id FROM module_types WHERE code = source.type_code),
    target.name = source.name,
    target.route_path = source.route_path,
    target.sort_order = source.sort_order,
    target.is_active = 1
WHEN NOT MATCHED THEN INSERT (module_type_id, code, name, route_path, sort_order, is_active)
VALUES ((SELECT id FROM module_types WHERE code = source.type_code),
        source.code, source.name, source.route_path, source.sort_order, 1);
COMMIT;


-- 01 - Departments
MERGE INTO departments target
USING (
    SELECT 'IT' name, 'Information technology and systems' description FROM dual UNION ALL
    SELECT 'Purchasing', 'Procurement and vendor management' FROM dual UNION ALL
    SELECT 'Finance', 'Accounting, budgeting and payments' FROM dual UNION ALL
    SELECT 'Warehouse', 'Inventory and goods receiving' FROM dual UNION ALL
    SELECT 'Human Resources', 'People operations and administration' FROM dual UNION ALL
    SELECT 'Operations', 'Day-to-day business operations' FROM dual
) source
ON (target.name = source.name)
WHEN MATCHED THEN UPDATE SET target.description = source.description, target.is_active = 1
WHEN NOT MATCHED THEN INSERT (name, description, is_active)
VALUES (source.name, source.description, 1);

COMMIT;


-- Demo account for local development.
-- Login: admin / 1
-- The password below is a BCrypt hash, as required by Spring Security.

-- Restore the roles first so the admin assignment below has a role to reference.
MERGE INTO roles target
USING (
    SELECT 'ADMIN' name, 'Full system administration' description FROM dual UNION ALL
    SELECT 'MANAGER', 'Purchasing approvals' FROM dual UNION ALL
    SELECT 'STAFF', 'Purchasing operations' FROM dual
) source
ON (target.name = source.name)
WHEN MATCHED THEN UPDATE SET target.description = source.description, target.is_active = 1
WHEN NOT MATCHED THEN INSERT (name, description, is_active)
VALUES (source.name, source.description, 1);

MERGE INTO users target
USING (
    SELECT 'admin' AS username,
           '$2y$10$SdkOi3.YWc.HfS0d2dOSx.kKtjFCsKNsVIzfDG3PM6MS0KORDmyv6' AS password_hash,
           'System Administrator' AS full_name,
           'bunlysem@pms.com' AS email,
           1 AS is_active
    FROM dual
) source
ON (target.username = source.username)
WHEN MATCHED THEN UPDATE SET
    target.password_hash = source.password_hash,
    target.full_name = source.full_name,
    target.email = source.email,
    target.is_active = source.is_active
WHEN NOT MATCHED THEN INSERT (username, password_hash, full_name, email, is_active)
VALUES (source.username, source.password_hash, source.full_name, source.email, source.is_active);

MERGE INTO user_roles target
USING (
    SELECT u.id AS user_id, r.id AS role_id, 1 AS is_active
    FROM users u
    JOIN roles r ON r.name = 'ADMIN'
    WHERE u.username = 'admin'
) source
ON (target.user_id = source.user_id AND target.role_id = source.role_id)
WHEN MATCHED THEN UPDATE SET target.is_active = source.is_active
WHEN NOT MATCHED THEN INSERT (user_id, role_id, is_active)
VALUES (source.user_id, source.role_id, source.is_active);

-- Product categories. Existing names are left unchanged, so this is safe to rerun.
MERGE INTO categories target
USING (
    SELECT 'Electronics' name, 'Electronic devices and equipment' description FROM dual UNION ALL
    SELECT 'Office Supplies', 'Office stationery and supplies' FROM dual UNION ALL
    SELECT 'Furniture', 'Office furniture and accessories' FROM dual UNION ALL
    SELECT 'Computer Equipment', 'Computers, laptops and accessories' FROM dual UNION ALL
    SELECT 'Networking', 'Routers, switches and network equipment' FROM dual UNION ALL
    SELECT 'Cleaning Supplies', 'Cleaning materials and equipment' FROM dual UNION ALL
    SELECT 'Medical Supplies', 'Medical equipment and consumables' FROM dual UNION ALL
    SELECT 'Printing Supplies', 'Printers, ink and toner' FROM dual
) source
ON (target.name = source.name)
WHEN NOT MATCHED THEN INSERT (name, description, is_active)
VALUES (source.name, source.description, 1);

COMMIT;




-- Give the seeded administrator full access to every module, including Settings > Permissions.
MERGE INTO module_details target
USING (
    SELECT r.id role_id, m.id module_id, a.action_code
    FROM roles r CROSS JOIN modules m
    CROSS JOIN (SELECT 'VIEW' action_code FROM dual UNION ALL SELECT 'CREATE' FROM dual
                UNION ALL SELECT 'EDIT' FROM dual UNION ALL SELECT 'DELETE' FROM dual
                UNION ALL SELECT 'APPROVE' FROM dual) a
    WHERE r.name = 'ADMIN'
) source
ON (target.role_id = source.role_id AND target.module_id = source.module_id
    AND target.action_code = source.action_code)
WHEN MATCHED THEN UPDATE SET target.is_allowed = 1, target.is_active = 1
WHEN NOT MATCHED THEN INSERT (role_id, module_id, action_code, is_allowed, is_active)
VALUES (source.role_id, source.module_id, source.action_code, 1, 1);
COMMIT;


-- 02 - Demo users and role assignments.
-- All demo accounts use password "1" (same BCrypt hash as the seeded admin account).
-- Safe to rerun: existing rows are updated in place.

MERGE INTO users target
USING (
    SELECT 'n.manager' username, 'Nuon Manager' full_name, 'manager@pms.com' email,
           (SELECT id FROM departments WHERE name = 'Purchasing') department_id FROM dual UNION ALL
    SELECT 's.chen', 'Sophea Chen', 'schen@pms.com',
           (SELECT id FROM departments WHERE name = 'IT') FROM dual UNION ALL
    SELECT 'a.rodriguez', 'Anna Rodriguez', 'arodriguez@pms.com',
           (SELECT id FROM departments WHERE name = 'Finance') FROM dual UNION ALL
    SELECT 'm.kim', 'Meng Kim', 'mkim@pms.com',
           (SELECT id FROM departments WHERE name = 'Warehouse') FROM dual UNION ALL
    SELECT 'l.nguyen', 'Linh Nguyen', 'lnguyen@pms.com',
           (SELECT id FROM departments WHERE name = 'Human Resources') FROM dual UNION ALL
    SELECT 'o.operation', 'Dara Oper', 'doperation@pms.com',
           (SELECT id FROM departments WHERE name = 'Operations') FROM dual
) source
ON (target.username = source.username)
WHEN MATCHED THEN UPDATE SET
    target.full_name = source.full_name,
    target.email = source.email,
    target.department_id = source.department_id,
    target.is_active = 1
WHEN NOT MATCHED THEN INSERT (department_id, username, password_hash, full_name, email, is_active)
VALUES (source.department_id, source.username,
        '$2y$10$SdkOi3.YWc.HfS0d2dOSx.kKtjFCsKNsVIzfDG3PM6MS0KORDmyv6',
        source.full_name, source.email, 1);

-- Keep the seeded admin account linked to the Purchasing department.
UPDATE users
SET department_id = (SELECT id FROM departments WHERE name = 'Purchasing')
WHERE username = 'admin' AND department_id IS NULL;

MERGE INTO user_roles target
USING (
    SELECT u.id user_id, r.id role_id
    FROM users u JOIN roles r ON r.name = 'MANAGER'
    WHERE u.username = 'n.manager'
    UNION ALL
    SELECT u.id, r.id FROM users u JOIN roles r ON r.name = 'STAFF'
    WHERE u.username IN ('s.chen', 'a.rodriguez', 'm.kim', 'l.nguyen', 'o.operation')
) source
ON (target.user_id = source.user_id AND target.role_id = source.role_id)
WHEN MATCHED THEN UPDATE SET target.is_active = 1
WHEN NOT MATCHED THEN INSERT (user_id, role_id, is_active)
VALUES (source.user_id, source.role_id, 1);

COMMIT;


-- 03 - Suppliers. Matched on name, safe to rerun.
MERGE INTO suppliers target
USING (
    SELECT 'Pacific Office Trading' name, 'Sokha Chan' contact_name, '+855 12 345 678' phone, 'sales@pacoffice.example.com' email, 'No. 45, Russian Blvd, Phnom Penh' address FROM dual UNION ALL
    SELECT 'Khmer Tech Solutions', 'Vichea Phan', '+855 98 765 432', 'info@khmertech.example.com', 'Toul Kork, Phnom Penh' FROM dual UNION ALL
    SELECT 'Mekong Industrial Supply', 'Ratanak Lim', '+855 77 111 222', 'orders@mekongindustrial.example.com', 'National Road 4, Kandal' FROM dual UNION ALL
    SELECT 'Siem Reap Office Mart', 'Chenda Sok', '+855 63 555 010', 'cs@sromart.example.com', 'Pokambor Ave, Siem Reap' FROM dual UNION ALL
    SELECT 'Battambang Medical & Safety', 'Vanna Chea', '+855 53 888 777', 'sales@bbmed.example.com', 'Street 2.5, Battambang' FROM dual UNION ALL
    SELECT 'Global Print Co.', 'Dara Ung', '+855 23 999 888', 'hello@globalprint.example.com', 'Canadia Industrial Park, Phnom Penh' FROM dual
) source
ON (target.name = source.name)
WHEN MATCHED THEN UPDATE SET
    target.contact_name = source.contact_name,
    target.phone = source.phone,
    target.email = source.email,
    target.address = source.address,
    target.is_active = 1
WHEN NOT MATCHED THEN INSERT (name, contact_name, phone, email, address, is_active)
VALUES (source.name, source.contact_name, source.phone, source.email, source.address, 1);

COMMIT;


-- 04 - Products. Matched on SKU, safe to rerun.
-- Categories must already exist (seeded by ORACLE/purchasing_schema.sql / demo_data.sql).
MERGE INTO products target
USING (
    SELECT 'ELC-001' sku, 'Laptop Pro 14"' name, 'Computer Equipment' category, 'PCS' unit, '14-inch business laptop, 16GB RAM, 512GB SSD' description FROM dual UNION ALL
    SELECT 'ELC-002', 'Wireless Mouse', 'Computer Equipment', 'PCS', 'Ergonomic wireless mouse with USB receiver' FROM dual UNION ALL
    SELECT 'ELC-003', 'USB-C Docking Station', 'Computer Equipment', 'PCS', 'Dual monitor USB-C dock with PD 90W' FROM dual UNION ALL
    SELECT 'NET-001', '24-Port Gigabit Switch', 'Networking', 'PCS', 'Managed L2 switch with PoE+' FROM dual UNION ALL
    SELECT 'NET-002', 'Wi-Fi 6 Access Point', 'Networking', 'PCS', 'Ceiling mount access point, AX3000' FROM dual UNION ALL
    SELECT 'OFS-001', 'A4 Copy Paper (5 reams)', 'Office Supplies', 'BOX', '80gsm A4 paper, 500 sheets per ream' FROM dual UNION ALL
    SELECT 'OFS-002', 'Ballpoint Pen (box of 50)', 'Office Supplies', 'BOX', '0.7mm black ballpoint pens' FROM dual UNION ALL
    SELECT 'PRN-001', 'Laser Toner Cartridge', 'Printing Supplies', 'PCS', 'High-yield black toner, 10,000 pages' FROM dual UNION ALL
    SELECT 'PRN-002', 'Colour Ink Cartridge Set', 'Printing Supplies', 'SET', 'CMYK ink set for inkjet printers' FROM dual UNION ALL
    SELECT 'FRN-001', 'Ergonomic Office Chair', 'Furniture', 'PCS', 'Adjustable lumbar support, mesh back' FROM dual UNION ALL
    SELECT 'FRN-002', 'Standing Desk 160cm', 'Furniture', 'PCS', 'Electric height-adjustable desk' FROM dual UNION ALL
    SELECT 'CLN-001', 'Hand Sanitizer 5L', 'Cleaning Supplies', 'JAR', 'Alcohol-based hand sanitizer refill' FROM dual UNION ALL
    SELECT 'MED-001', 'First Aid Kit', 'Medical Supplies', 'KIT', 'Standard office first aid kit, 120 pieces' FROM dual UNION ALL
    SELECT 'MED-002', 'Digital Thermometer', 'Medical Supplies', 'PCS', 'Non-contact infrared thermometer' FROM dual
) source
ON (target.sku = source.sku)
WHEN MATCHED THEN UPDATE SET
    target.name = source.name,
    target.category_id = (SELECT id FROM categories WHERE name = source.category),
    target.unit = source.unit,
    target.description = source.description,
    target.is_active = 1
WHEN NOT MATCHED THEN INSERT (category_id, sku, name, unit, description, is_active)
VALUES ((SELECT id FROM categories WHERE name = source.category),
        source.sku, source.name, source.unit, source.description, 1);

COMMIT;


-- 05 - Purchase requests and their lines.
-- Covers every request status: DRAFT, PENDING, APPROVED, REJECTED, CANCELLED.
-- Idempotent: matched on request_no / (request, product).

MERGE INTO purchase_requests target
USING (
    SELECT 'PR-2026-0001' request_no, 'IT' department, 's.chen' requested_by, CAST(NULL AS VARCHAR2(80)) approved_by,
           TIMESTAMP '2026-08-03 09:15:00' request_date, CAST(NULL AS TIMESTAMP) approved_at,
           'APPROVED' status, 'New laptops for engineering team' notes FROM dual UNION ALL
    SELECT 'PR-2026-0002', 'Human Resources', 'l.nguyen', NULL,
           TIMESTAMP '2026-09-12 10:40:00', NULL,
           'PENDING', 'Onboarding supplies for Q4 hires' FROM dual UNION ALL
    SELECT 'PR-2026-0003', 'Finance', 'a.rodriguez', 'n.manager',
           TIMESTAMP '2026-09-25 14:05:00', TIMESTAMP '2026-09-26 09:30:00',
           'APPROVED', 'Replacement ink and toner for finance printers' FROM dual UNION ALL
    SELECT 'PR-2026-0004', 'Warehouse', 'm.kim', 'n.manager',
           TIMESTAMP '2026-10-02 11:20:00', TIMESTAMP '2026-10-03 08:45:00',
           'APPROVED', 'Warehouse safety and cleaning restock' FROM dual UNION ALL
    SELECT 'PR-2026-0005', 'IT', 's.chen', 'n.manager',
           TIMESTAMP '2026-10-15 16:30:00', TIMESTAMP '2026-10-16 10:10:00',
           'REJECTED', 'Gaming peripherals - not business need' FROM dual UNION ALL
    SELECT 'PR-2026-0006', 'Operations', 'o.operation', NULL,
           TIMESTAMP '2026-11-05 08:50:00', NULL,
           'DRAFT', 'Office furniture refresh, budget pending' FROM dual UNION ALL
    SELECT 'PR-2026-0007', 'Purchasing', 'n.manager', NULL,
           TIMESTAMP '2026-11-20 13:25:00', NULL,
           'CANCELLED', 'Duplicate of PR-2026-0003' FROM dual UNION ALL
    SELECT 'PR-2026-0008', 'IT', 's.chen', 'n.manager',
           TIMESTAMP '2026-11-28 15:10:00', TIMESTAMP '2026-11-29 09:00:00',
           'APPROVED', 'Network upgrade for second floor' FROM dual
) source
ON (target.request_no = source.request_no)
WHEN MATCHED THEN UPDATE SET
    target.department_id = (SELECT id FROM departments WHERE name = source.department),
    target.requested_by = (SELECT id FROM users WHERE username = source.requested_by),
    target.approved_by = (SELECT id FROM users WHERE username = source.approved_by),
    target.request_date = source.request_date,
    target.approved_at = source.approved_at,
    target.status = source.status,
    target.notes = source.notes,
    target.is_active = 1
WHEN NOT MATCHED THEN INSERT (request_no, department_id, requested_by, approved_by, request_date, approved_at, status, notes, is_active)
VALUES (source.request_no,
        (SELECT id FROM departments WHERE name = source.department),
        (SELECT id FROM users WHERE username = source.requested_by),
        (SELECT id FROM users WHERE username = source.approved_by),
        source.request_date, source.approved_at, source.status, source.notes, 1);

MERGE INTO purchase_request_details target
USING (
    SELECT 'PR-2026-0001' request_no, 'ELC-001' sku, 3 quantity, 1450.00 estimated_unit_price, '16GB/512GB config' notes FROM dual UNION ALL
    SELECT 'PR-2026-0001', 'ELC-002', 5, 25.00, 'Spare mice per laptop' FROM dual UNION ALL
    SELECT 'PR-2026-0001', 'ELC-003', 2, 210.00, 'For hot-desking area' FROM dual UNION ALL
    SELECT 'PR-2026-0002', 'OFS-001', 20, 32.50, 'A4 paper for onboarding packs' FROM dual UNION ALL
    SELECT 'PR-2026-0002', 'OFS-002', 10, 8.50, NULL FROM dual UNION ALL
    SELECT 'PR-2026-0003', 'PRN-001', 12, 58.00, NULL FROM dual UNION ALL
    SELECT 'PR-2026-0003', 'PRN-002', 6, 42.00, NULL FROM dual UNION ALL
    SELECT 'PR-2026-0004', 'CLN-001', 10, 28.00, 'Monthly restock' FROM dual UNION ALL
    SELECT 'PR-2026-0004', 'MED-001', 2, 85.00, 'Replace expired kits' FROM dual UNION ALL
    SELECT 'PR-2026-0005', 'ELC-002', 8, 25.00, 'Rejected: non-essential' FROM dual UNION ALL
    SELECT 'PR-2026-0006', 'FRN-001', 6, 320.00, NULL FROM dual UNION ALL
    SELECT 'PR-2026-0006', 'FRN-002', 4, 890.00, NULL FROM dual UNION ALL
    SELECT 'PR-2026-0007', 'PRN-001', 4, 58.00, 'Cancelled: duplicate' FROM dual UNION ALL
    SELECT 'PR-2026-0008', 'NET-001', 2, 1250.00, 'Core closet upgrade' FROM dual UNION ALL
    SELECT 'PR-2026-0008', 'NET-002', 6, 320.00, 'Replace aging APs' FROM dual
) source
ON (target.purchase_request_id = (SELECT id FROM purchase_requests WHERE request_no = source.request_no)
    AND target.product_id = (SELECT id FROM products WHERE sku = source.sku))
WHEN MATCHED THEN UPDATE SET
    target.quantity = source.quantity,
    target.estimated_unit_price = source.estimated_unit_price,
    target.notes = source.notes,
    target.is_active = 1
WHEN NOT MATCHED THEN INSERT (purchase_request_id, product_id, quantity, estimated_unit_price, notes, is_active)
VALUES ((SELECT id FROM purchase_requests WHERE request_no = source.request_no),
        (SELECT id FROM products WHERE sku = source.sku),
        source.quantity, source.estimated_unit_price, source.notes, 1);

COMMIT;


-- 06 - Purchase orders and their lines (one PO per approved request).
-- Status coverage: ORDERED, RECEIVED, PARTIAL, CANCELLED.
-- Idempotent: matched on order_no / (order, product).

MERGE INTO purchase_orders target
USING (
    SELECT 'PO-2026-0001' order_no, 'PR-2026-0001' request_no, 'Khmer Tech Solutions' supplier, 'n.manager' ordered_by,
           TIMESTAMP '2026-08-05 10:00:00' order_date, 'ORDERED' status, 'Awaiting delivery, ETA 2 weeks' notes FROM dual UNION ALL
    SELECT 'PO-2026-0002', 'PR-2026-0003', 'Global Print Co.', 'n.manager',
           TIMESTAMP '2026-09-28 09:30:00', 'RECEIVED', 'Delivered in full' FROM dual UNION ALL
    SELECT 'PO-2026-0003', 'PR-2026-0004', 'Battambang Medical & Safety', 'admin',
           TIMESTAMP '2026-10-04 14:15:00', 'PARTIAL', 'Sanitizer delivered, first aid kits pending' FROM dual UNION ALL
    SELECT 'PO-2026-0004', 'PR-2026-0008', 'Mekong Industrial Supply', 'n.manager',
           TIMESTAMP '2026-11-30 11:00:00', 'CANCELLED', 'Supplier could not meet lead time' FROM dual
) source
ON (target.order_no = source.order_no)
WHEN MATCHED THEN UPDATE SET
    target.purchase_request_id = (SELECT id FROM purchase_requests WHERE request_no = source.request_no),
    target.supplier_id = (SELECT id FROM suppliers WHERE name = source.supplier),
    target.ordered_by = (SELECT id FROM users WHERE username = source.ordered_by),
    target.order_date = source.order_date,
    target.status = source.status,
    target.notes = source.notes,
    target.is_active = 1
WHEN NOT MATCHED THEN INSERT (order_no, purchase_request_id, supplier_id, ordered_by, order_date, status, notes, is_active)
VALUES (source.order_no,
        (SELECT id FROM purchase_requests WHERE request_no = source.request_no),
        (SELECT id FROM suppliers WHERE name = source.supplier),
        (SELECT id FROM users WHERE username = source.ordered_by),
        source.order_date, source.status, source.notes, 1);

MERGE INTO purchase_order_details target
USING (
    SELECT 'PO-2026-0001' order_no, 'ELC-001' sku, 3 quantity, 1450.00 unit_price FROM dual UNION ALL
    SELECT 'PO-2026-0001', 'ELC-002', 5, 25.00 FROM dual UNION ALL
    SELECT 'PO-2026-0001', 'ELC-003', 2, 210.00 FROM dual UNION ALL
    SELECT 'PO-2026-0002', 'PRN-001', 12, 58.00 FROM dual UNION ALL
    SELECT 'PO-2026-0002', 'PRN-002', 6, 42.00 FROM dual UNION ALL
    SELECT 'PO-2026-0003', 'CLN-001', 10, 28.00 FROM dual UNION ALL
    SELECT 'PO-2026-0003', 'MED-001', 2, 85.00 FROM dual UNION ALL
    SELECT 'PO-2026-0004', 'NET-001', 2, 1250.00 FROM dual UNION ALL
    SELECT 'PO-2026-0004', 'NET-002', 6, 320.00 FROM dual
) source
ON (target.purchase_order_id = (SELECT id FROM purchase_orders WHERE order_no = source.order_no)
    AND target.product_id = (SELECT id FROM products WHERE sku = source.sku))
WHEN MATCHED THEN UPDATE SET
    target.quantity = source.quantity,
    target.unit_price = source.unit_price,
    target.is_active = 1
WHEN NOT MATCHED THEN INSERT (purchase_order_id, product_id, quantity, unit_price, is_active)
VALUES ((SELECT id FROM purchase_orders WHERE order_no = source.order_no),
        (SELECT id FROM products WHERE sku = source.sku),
        source.quantity, source.unit_price, 1);

COMMIT;


-- 07 - Goods receipts and their lines.
-- GR-2026-0001: full receipt against PO-2026-0002.
-- GR-2026-0002: partial receipt against PO-2026-0003 (sanitizer in full, 1 of 2 first aid kits).
-- Idempotent: matched on receipt_no / (receipt, order line).

MERGE INTO goods_receipts target
USING (
    SELECT 'GR-2026-0001' receipt_no, 'PO-2026-0002' order_no, 'm.kim' received_by,
           TIMESTAMP '2026-10-02 15:30:00' received_at, 'Complete delivery, all lines received' notes FROM dual UNION ALL
    SELECT 'GR-2026-0002', 'PO-2026-0003', 'm.kim',
           TIMESTAMP '2026-10-12 09:20:00', 'Partial delivery, first aid kits backordered' FROM dual
) source
ON (target.receipt_no = source.receipt_no)
WHEN MATCHED THEN UPDATE SET
    target.purchase_order_id = (SELECT id FROM purchase_orders WHERE order_no = source.order_no),
    target.received_by = (SELECT id FROM users WHERE username = source.received_by),
    target.received_at = source.received_at,
    target.notes = source.notes,
    target.is_active = 1
WHEN NOT MATCHED THEN INSERT (receipt_no, purchase_order_id, received_by, received_at, notes, is_active)
VALUES (source.receipt_no,
        (SELECT id FROM purchase_orders WHERE order_no = source.order_no),
        (SELECT id FROM users WHERE username = source.received_by),
        source.received_at, source.notes, 1);

MERGE INTO goods_receipt_details target
USING (
    SELECT 'GR-2026-0001' receipt_no, 'PO-2026-0002' order_no, 'PRN-001' sku, 12 quantity_received FROM dual UNION ALL
    SELECT 'GR-2026-0001', 'PO-2026-0002', 'PRN-002', 6 FROM dual UNION ALL
    SELECT 'GR-2026-0002', 'PO-2026-0003', 'CLN-001', 10 FROM dual UNION ALL
    SELECT 'GR-2026-0002', 'PO-2026-0003', 'MED-001', 1 FROM dual
) source
ON (target.goods_receipt_id = (SELECT id FROM goods_receipts WHERE receipt_no = source.receipt_no)
    AND target.purchase_order_detail_id = (
        SELECT pod.id
        FROM purchase_order_details pod
        JOIN purchase_orders po ON po.id = pod.purchase_order_id
        JOIN products p ON p.id = pod.product_id
        WHERE po.order_no = source.order_no AND p.sku = source.sku))
WHEN MATCHED THEN UPDATE SET
    target.quantity_received = source.quantity_received,
    target.is_active = 1
WHEN NOT MATCHED THEN INSERT (goods_receipt_id, purchase_order_id, purchase_order_detail_id, quantity_received, is_active)
VALUES (
    (SELECT id FROM goods_receipts WHERE receipt_no = source.receipt_no),
    (SELECT id FROM purchase_orders WHERE order_no = source.order_no),
    (SELECT pod.id
     FROM purchase_order_details pod
     JOIN purchase_orders po ON po.id = pod.purchase_order_id
     JOIN products p ON p.id = pod.product_id
     WHERE po.order_no = source.order_no AND p.sku = source.sku),
    source.quantity_received, 1);

COMMIT;


-- 08 - Payments against purchase orders.
-- PAY-2026-0001: full settlement of PO-2026-0002 (12*58.00 + 6*42.00 = 948.00).
-- PAY-2026-0002: partial payment for PO-2026-0003 goods received (10*28.00 + 1*85.00 = 365.00).
-- PAY-2026-0003: advance payment against PO-2026-0001.
-- Idempotent: matched on payment_no.

MERGE INTO payments target
USING (
    SELECT 'PAY-2026-0001' payment_no, 'PO-2026-0002' order_no, 'BANK' method_code, 'a.rodriguez' paid_by,
           948.00 amount, TIMESTAMP '2026-10-05 10:00:00' payment_date, 'TRX-2026-0001' reference_no,
           'Full payment after goods receipt' notes FROM dual UNION ALL
    SELECT 'PAY-2026-0002', 'PO-2026-0003', 'KHQR', 'a.rodriguez',
           365.00, TIMESTAMP '2026-10-13 10:00:00', 'KHQR-2026-0002',
           'Partial payment for delivered items' FROM dual UNION ALL
    SELECT 'PAY-2026-0003', 'PO-2026-0001', 'CASH', 'admin',
           1000.00, TIMESTAMP '2026-08-06 09:00:00', 'ADV-2026-0003',
           'Advance payment on order' FROM dual
) source
ON (target.payment_no = source.payment_no)
WHEN MATCHED THEN UPDATE SET
    target.purchase_order_id = (SELECT id FROM purchase_orders WHERE order_no = source.order_no),
    target.payment_method_id = (SELECT id FROM payment_methods WHERE code = source.method_code),
    target.paid_by = (SELECT id FROM users WHERE username = source.paid_by),
    target.amount = source.amount,
    target.payment_date = source.payment_date,
    target.reference_no = source.reference_no,
    target.notes = source.notes,
    target.is_active = 1
WHEN NOT MATCHED THEN INSERT (payment_no, purchase_order_id, payment_method_id, paid_by, amount, payment_date, reference_no, notes, is_active)
VALUES (source.payment_no,
        (SELECT id FROM purchase_orders WHERE order_no = source.order_no),
        (SELECT id FROM payment_methods WHERE code = source.method_code),
        (SELECT id FROM users WHERE username = source.paid_by),
        source.amount, source.payment_date, source.reference_no, source.notes, 1);

COMMIT;
