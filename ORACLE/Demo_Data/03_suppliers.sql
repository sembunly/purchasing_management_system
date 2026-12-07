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
