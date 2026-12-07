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
