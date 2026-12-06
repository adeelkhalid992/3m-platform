-- Run once after SQL Server is healthy:
-- docker exec -it erp-sqlserver /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C -i /docker-entrypoint-initdb.d/01-create-databases.sql
--
-- Database names: MedTax_Staging, MartFlow_Staging, MedCounter_Staging
-- SQL logins (different from DB name): medtax_app, martflow_app, medcounter_app

IF DB_ID('MartFlow_Staging') IS NULL
    CREATE DATABASE MartFlow_Staging;
GO
IF DB_ID('MedCounter_Staging') IS NULL
    CREATE DATABASE MedCounter_Staging;
GO
IF DB_ID('MedTax_Staging') IS NULL
    CREATE DATABASE MedTax_Staging;
GO

IF NOT EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'martflow_app')
    CREATE LOGIN martflow_app WITH PASSWORD = 'Prod_SuperSecure_Pass_2026!', CHECK_POLICY = OFF;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'medcounter_app')
    CREATE LOGIN medcounter_app WITH PASSWORD = 'Prod_SuperSecure_Pass_2026!', CHECK_POLICY = OFF;
GO
IF NOT EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = 'medtax_app')
    CREATE LOGIN medtax_app WITH PASSWORD = 'Prod_SuperSecure_Pass_2026!', CHECK_POLICY = OFF;
GO

USE MartFlow_Staging;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'martflow_app')
BEGIN
    CREATE USER martflow_app FOR LOGIN martflow_app;
    ALTER ROLE db_owner ADD MEMBER martflow_app;
END
GO

USE MedCounter_Staging;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'medcounter_app')
BEGIN
    CREATE USER medcounter_app FOR LOGIN medcounter_app;
    ALTER ROLE db_owner ADD MEMBER medcounter_app;
END
GO

USE MedTax_Staging;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'medtax_app')
BEGIN
    CREATE USER medtax_app FOR LOGIN medtax_app;
    ALTER ROLE db_owner ADD MEMBER medtax_app;
END
GO