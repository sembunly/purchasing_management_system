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
    SELECT gr.id goods_receipt_id, po.id purchase_order_id, pod.id purchase_order_detail_id,
           s.quantity_received
    FROM (
        SELECT 'GR-2026-0001' receipt_no, 'PO-2026-0002' order_no, 'PRN-001' sku, 12 quantity_received FROM dual UNION ALL
        SELECT 'GR-2026-0001', 'PO-2026-0002', 'PRN-002', 6 FROM dual UNION ALL
        SELECT 'GR-2026-0002', 'PO-2026-0003', 'CLN-001', 10 FROM dual UNION ALL
        SELECT 'GR-2026-0002', 'PO-2026-0003', 'MED-001', 1 FROM dual
    ) s
    JOIN goods_receipts gr ON gr.receipt_no = s.receipt_no
    JOIN purchase_orders po ON po.order_no = s.order_no
    JOIN purchase_order_details pod ON pod.purchase_order_id = po.id
    JOIN products p ON p.id = pod.product_id AND p.sku = s.sku
) source
ON (target.goods_receipt_id = source.goods_receipt_id
    AND target.purchase_order_detail_id = source.purchase_order_detail_id)
WHEN MATCHED THEN UPDATE SET
    target.quantity_received = source.quantity_received,
    target.is_active = 1
WHEN NOT MATCHED THEN INSERT (goods_receipt_id, purchase_order_id, purchase_order_detail_id, quantity_received, is_active)
VALUES (source.goods_receipt_id, source.purchase_order_id, source.purchase_order_detail_id,
        source.quantity_received, 1);

COMMIT;
