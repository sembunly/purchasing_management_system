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
