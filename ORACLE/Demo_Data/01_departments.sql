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
