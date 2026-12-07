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
