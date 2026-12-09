-- MartFlow subscription / onboarding DB (separate from MartFlow_Staging POS data).
-- Run after 01-create-databases.sql:
--   docker exec -it erp-sqlserver /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C -i /docker-entrypoint-initdb.d/03-licensing-databases.sql

IF DB_ID('MartFlow_LicensingPortal_Staging') IS NULL
    CREATE DATABASE MartFlow_LicensingPortal_Staging;
GO

USE MartFlow_LicensingPortal_Staging;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'martflow_app')
BEGIN
    CREATE USER martflow_app FOR LOGIN martflow_app;
    ALTER ROLE db_owner ADD MEMBER martflow_app;
END
GO