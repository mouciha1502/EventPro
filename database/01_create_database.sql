
USE master;
GO

IF DB_ID(N'EventProDB') IS NULL
BEGIN
    CREATE DATABASE EventProDB;
    PRINT 'Database [EventProDB] created successfully.';
END
ELSE
BEGIN
    PRINT 'Database [EventProDB] already exists. Skipping creation.';
END
GO

USE EventProDB;
GO

PRINT 'Switched execution context to database [' + DB_NAME() + '].';
GO
