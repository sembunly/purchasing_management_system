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
