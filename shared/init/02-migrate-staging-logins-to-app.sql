-- If you previously renamed logins to *_staging, restore app login names (DB names unchanged).
-- docker exec -i erp-sqlserver /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C \
--   -i /docker-entrypoint-initdb.d/02-migrate-staging-logins-to-app.sql

IF EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'martflow_staging')
   AND NOT EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'martflow_app')
    ALTER LOGIN martflow_staging WITH NAME = martflow_app;
GO
IF EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'medcounter_staging')
   AND NOT EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'medcounter_app')
    ALTER LOGIN medcounter_staging WITH NAME = medcounter_app;
GO
IF EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'medtax_staging')
   AND NOT EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'medtax_app')
    ALTER LOGIN medtax_staging WITH NAME = medtax_app;
GO

USE MartFlow_Staging;
IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'martflow_staging' AND type = 'S')
   AND NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'martflow_app')
    ALTER USER martflow_staging WITH NAME = martflow_app;
GO

USE MedCounter_Staging;
IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'medcounter_staging' AND type = 'S')
   AND NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'medcounter_app')
    ALTER USER medcounter_staging WITH NAME = medcounter_app;
GO

USE MedTax_Staging;
IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'medtax_staging' AND type = 'S')
   AND NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'medtax_app')
    ALTER USER medtax_staging WITH NAME = medtax_app;
GO