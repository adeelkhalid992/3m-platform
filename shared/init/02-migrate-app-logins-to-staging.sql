-- One-time migration for VPS already provisioned with *_app SQL logins.
-- Run as sa after pulling updated init docs:
-- docker exec -i erp-sqlserver /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C -i /docker-entrypoint-initdb.d/02-migrate-app-logins-to-staging.sql
--
-- Then update each product .env: User Id=martflow_staging | medcounter_staging | medtax_staging
-- (password unchanged unless you rotate).

IF EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'martflow_app')
   AND NOT EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'martflow_staging')
    ALTER LOGIN martflow_app WITH NAME = martflow_staging;
GO
IF EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'medcounter_app')
   AND NOT EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'medcounter_staging')
    ALTER LOGIN medcounter_app WITH NAME = medcounter_staging;
GO
IF EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'medtax_app')
   AND NOT EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'medtax_staging')
    ALTER LOGIN medtax_app WITH NAME = medtax_staging;
GO

USE MartFlow_Staging;
IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'martflow_app' AND type = 'S')
   AND NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'martflow_staging')
    ALTER USER martflow_app WITH NAME = martflow_staging;
GO

USE MedCounter_Staging;
IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'medcounter_app' AND type = 'S')
   AND NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'medcounter_staging')
    ALTER USER medcounter_app WITH NAME = medcounter_staging;
GO

USE MedTax_Staging;
IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'medtax_app' AND type = 'S')
   AND NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'medtax_staging')
    ALTER USER medtax_app WITH NAME = medtax_staging;
GO