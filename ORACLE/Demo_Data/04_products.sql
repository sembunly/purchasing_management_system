-- 04 - Products. Matched on SKU, safe to rerun.
-- Categories must already exist (seeded by ORACLE/1_purchasing_schema.sql / 4_demo_data.sql).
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
