-- Allow the STAFF role to create a purchase order.
-- This single permission covers both /orders/new and /orders/new?requestId=<id>.
-- The MERGE is safe to run more than once.
MERGE INTO module_details target USING (
    SELECT
        r.id AS role_id,
        m.id AS module_id
    FROM
        roles r
        JOIN modules m ON m.code = 'ORDERS'
    WHERE
        r.name = 'STAFF'
) source ON (
    target.role_id = source.role_id
    AND target.module_id = source.module_id
    AND target.action_code = 'CREATE'
) WHEN MATCHED THEN
UPDATE
SET
    target.is_allowed = 1,
    target.is_active = 1 WHEN NOT MATCHED THEN INSERT (
        role_id,
        module_id,
        action_code,
        is_allowed,
        is_active
    )
VALUES
    (source.role_id, source.module_id, 'CREATE', 1, 1);

COMMIT;
