# Running the Oracle Scripts

Step-by-step guide for setting up and upgrading the `purchasing_user` schema.
All scripts live in `ORACLE/` and are meant to be run from the repo root.

## What each script does

| Script | Purpose | Run it when | Safe to re-run? |
|---|---|---|---|
| `1_purchasing_schema.sql` | Full schema: 18 tables, indexes, seed data (roles, payment methods, module/permission matrix, demo admin) | Fresh, empty schema | **No** â€” plain `INSERT`s (roles, modules, categories) fail on a second run |
| `3_permission_migration.sql` | Adds `module_types`, `modules`, `module_details` + seeds the permission matrix (ADMIN gets full rights) | Existing database created before the permission feature | Yes â€” fully idempotent (guarded by `IF NOT EXISTS` / `NOT EXISTS` / `MERGE`) |
| `2_blob_migration.sql` | Adds BLOB columns (`products.image_*`, `purchase_orders.*report*`) | Existing database created before image/PDF storage | Yes |
| `4_demo_data.sql` | Idempotent demo admin (`admin` / `1`) via `MERGE` | Optional, any time | Yes |
| `Demo_Data/00_run_all.sql` (+ `01`â€“`08`) | Demo dataset (departments, users, suppliers, products, requests, orders, receipts, payments) | Optional demo load, after schema | Mostly yes (uses `MERGE`), but treat as one-shot |

Connection strings used below:

- **Docker** (default `compose.yaml`): host port **1522**, service `FREEPDB1`
- **Local Oracle install**: host port **1521**, service `FREEPDB1`
- App user: `purchasing_user` / `0000` (local development only â€” never production)

---

## Option A â€” Fresh database with Docker

1. Start the database:

   ```powershell
   docker compose up -d oracle-db
   ```

2. Create the application user (as `SYS` inside the container). One-time only:

   ```powershell
   docker exec -it purchasing_oracle_db sqlplus / as sysdba
   ```

   ```sql
   ALTER SESSION SET CONTAINER = FREEPDB1;
   CREATE USER purchasing_user IDENTIFIED BY "0000";
   GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE, CREATE TRIGGER TO purchasing_user;
   ALTER USER purchasing_user QUOTA UNLIMITED ON USERS;
   EXIT
   ```

3. Load the schema. The file starts with a `CREATE USER` prologue meant only for sysdba setup, so feed it to `purchasing_user` **from the `CREATE TABLE` line onwards**:

   ```powershell
   Get-Content ORACLE\1_purchasing_schema.sql | Select-Object -Skip 16 |
     docker exec -i purchasing_oracle_db sqlplus purchasing_user/0000@//localhost:1521/FREEPDB1
   ```

   (In `cmd.exe`: `more +16 ORACLE\1_purchasing_schema.sql | docker exec -i purchasing_oracle_db sqlplus purchasing_user/0000@//localhost:1521/FREEPDB1`)

   Expected tail of output: `Commit complete.` â€” the exact line counts are: 16 prologue lines, tables start at line 17 (`CREATE TABLE IF NOT EXISTS departments`). If the file changes, adjust `-Skip 16` so the first line fed to SQL*Plus is `CREATE TABLE IF NOT EXISTS departments ...`.

4. (Optional) Load demo data:

   ```powershell
   Get-Content ORACLE\4_demo_data.sql | docker exec -i purchasing_oracle_db sqlplus purchasing_user/0000@//localhost:1521/FREEPDB1
   ```

   Optional full demo dataset (requests/orders/receipts/payments):

   ```powershell
   Get-Content ORACLE\Demo_Data\00_run_all.sql | docker exec -i purchasing_oracle_db sqlplus purchasing_user/0000@//localhost:1521/FREEPDB1
   ```

   Note: `00_run_all.sql` uses relative `@@01_...` paths, so run it with the working directory set to `ORACLE\Demo_Data` and feed the inner scripts too, or run the numbered files in order:

   ```powershell
   Get-ChildItem ORACLE\Demo_Data\0*.sql | Sort-Object Name | ForEach-Object {
       Get-Content $_.FullName | docker exec -i purchasing_oracle_db sqlplus purchasing_user/0000@//localhost:1521/FREEPDB1
   }
   ```

5. Point the app at Docker (default in `application.yaml`) and start it. Sign in at <http://localhost:8080/login> with `admin` / `1`.

## Option B â€” Fresh database on a local Oracle install

1. Create the user as above, but in SQL*Plus on the host, connecting as SYSDBA:

   ```powershell
   sqlplus / as sysdba
   ```

   ```sql
   ALTER SESSION SET CONTAINER = FREEPDB1;
   CREATE USER purchasing_user IDENTIFIED BY "0000";
   GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE, CREATE TRIGGER TO purchasing_user;
   ALTER USER purchasing_user QUOTA UNLIMITED ON USERS;
   EXIT
   ```

2. Load the schema as `purchasing_user` (skip the same 16-line prologue):

   ```powershell
   Get-Content ORACLE\1_purchasing_schema.sql | Select-Object -Skip 16 |
     sqlplus purchasing_user/0000@//localhost:1521/FREEPDB1
   ```

   Or run interactively: `sqlplus purchasing_user/0000@//localhost:1521/FREEPDB1`, then `@ORACLE/1_purchasing_schema.sql` from the line `CREATE TABLE IF NOT EXISTS departments` onwards, then `EXIT`.

3. (Optional) Load demo data with the same pattern (`@ORACLE/4_demo_data.sql`).

4. Run the app against local Oracle:

   ```powershell
   $env:SPRING_DOCKER_COMPOSE_ENABLED = "false"
   $env:SPRING_DATASOURCE_URL = "jdbc:oracle:thin:@//localhost:1521/FREEPDB1"
   $env:SPRING_DATASOURCE_USERNAME = "purchasing_user"
   $env:SPRING_DATASOURCE_PASSWORD = "0000"
   .\mvnw.cmd spring-boot:run
   ```

## Option C â€” Upgrade an existing database (most common)

Your schema already has the business tables, but predates the permission feature (no `module_types` / `modules` / `module_details`) or the BLOB columns. You only need the migrations â€” **do not re-run `1_purchasing_schema.sql`**.

1. Apply the permission migration (adds the 3 tables + seeds the permission matrix; grants ADMIN all permissions on all 12 modules):

   ```powershell
   Get-Content ORACLE\3_permission_migration.sql | sqlplus purchasing_user/0000@//localhost:1521/FREEPDB1
   ```

   Safe to run again; it uses `user_tables`/`user_indexes` guards and `NOT EXISTS` / `MERGE` inserts.

2. (Only if the DB also predates product images / PDF reports) apply the blob migration:

   ```powershell
   Get-Content ORACLE\2_blob_migration.sql | sqlplus purchasing_user/0000@//localhost:1521/FREEPDB1
   ```

3. Restart the app. Existing users keep their roles; only roles listed in `module_details` can use each screen. **MANAGER and STAFF get no permissions automatically** â€” sign in as `admin` and grant permissions at **Settings â†’ Permissions**.

## Verify

```powershell
sqlplus purchasing_user/0000@//localhost:1521/FREEPDB1
```

```sql
SELECT table_name FROM user_tables
WHERE table_name IN ('MODULE_TYPES','MODULES','MODULE_DETAILS') ORDER BY 1;
SELECT (SELECT COUNT(*) FROM module_types) AS types,
       (SELECT COUNT(*) FROM modules)      AS modules,
       (SELECT COUNT(*) FROM module_details) AS grants_
FROM dual;             -- expect 4, 12, 60 after 3_permission_migration.sql
SELECT u.username, r.name
FROM user_roles ur JOIN users u ON u.id = ur.user_id JOIN roles r ON r.id = ur.role_id
WHERE ur.is_active = 1;
EXIT
```

Expected after a fresh schema or `3_permission_migration.sql`: 3 tables, 4 module types, 12 modules, 60 admin permission rows, `admin` linked to `ADMIN`.

## Notes and gotchas

- **Fresh schema vs. existing DB:** `1_purchasing_schema.sql` is for empty schemas only. Its seed `INSERT`s are not idempotent. Migrations (`3_permission_migration.sql`, `2_blob_migration.sql`) are the rerunnable path.
- **The prologue:** `1_purchasing_schema.sql` lines 1â€“16 contain `CREATE USER` / grants and are only meaningful as sysdba. Always skip them when running as `purchasing_user`.
- **Admin password:** fresh schema and `4_demo_data.sql` both merge in the demo `admin` / `1` (BCrypt). Change it before any real deployment.
- **`ddl-auto`:** `application.yaml` currently uses `ddl-auto: update`, so Hibernate can create missing tables itself, but it will **not** insert the seed rows the permission system needs â€” the scripts are still required.
- **ORA-01031 / insufficient privileges:** the user running the script lacks `CREATE TABLE`; re-run the grants from the sysdba session.
- **ORA-01950 (no quota on USERS):** run `ALTER USER purchasing_user QUOTA UNLIMITED ON USERS;` as sysdba.
- **Port confusion:** Docker maps host `1522` â†’ container `1521`; a local Oracle install listens on `1521`. The app defaults to `1522` (Docker); override with `SPRING_DATASOURCE_URL` for local.
