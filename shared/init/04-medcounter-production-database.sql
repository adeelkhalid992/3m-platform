-- MedCounter production database (run once on production VPS SQL).
-- docker exec -i erp-sqlserver /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C \
--   -i /docker-entrypoint-initdb.d/04-medcounter-production-database.sql

IF DB_ID('MedCounter') IS NULL
    CREATE DATABASE MedCounter;
GO