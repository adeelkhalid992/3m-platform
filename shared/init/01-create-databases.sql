-- Run once after SQL Server is healthy:
-- docker exec -it erp-sqlserver /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C -i /docker-entrypoint-initdb.d/01-create-databases.sql
--
-- SQL logins match staging convention: {product}_staging (e.g. martflow_staging).
-- If you already have *_app logins, run 02-migrate-app-logins-to-staging.sql once.

IF DB_ID('MartFlow_Staging') IS NULL
    CREATE DATABASE MartFlow_Staging;
GO
IF DB_ID('MedCounter_Staging') IS NULL
    CREATE DATABASE MedCounter_Staging;
GO
IF DB_ID('MedTax_Staging') IS NULL
    CREATE DATABASE MedTax_Staging;
GO

IF NOT EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'martflow_staging')
    CREATE LOGIN martflow_staging WITH PASSWORD = 'Prod_SuperSecure_Pass_2026!', CHECK_POLICY = OFF;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'medcounter_staging')
    CREATE LOGIN medcounter_staging WITH PASSWORD = 'Prod_SuperSecure_Pass_2026!', CHECK_POLICY = OFF;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'medtax_staging')
    CREATE LOGIN medtax_staging WITH PASSWORD = 'Prod_SuperSecure_Pass_2026!', CHECK_POLICY = OFF;
GO

USE MartFlow_Staging;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'martflow_staging')
BEGIN
    CREATE USER martflow_staging FOR LOGIN martflow_staging;
    ALTER ROLE db_owner ADD MEMBER martflow_staging;
END
GO

USE MedCounter_Staging;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'medcounter_staging')
BEGIN
    CREATE USER medcounter_staging FOR LOGIN medcounter_staging;
    ALTER ROLE db_owner ADD MEMBER medcounter_staging;
END
GO

USE MedTax_Staging;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'medtax_staging')
BEGIN
    CREATE USER medtax_staging FOR LOGIN medtax_staging;
    ALTER ROLE db_owner ADD MEMBER medtax_staging;
END
GO