-- ============================================================================
-- Project      : EventPro - Event Management Platform
-- Organization : Skyline Events Collective
-- Sprint       : Sprint 1 - Database
-- Script       : 01_create_database.sql
-- Purpose      : Creates the EventProDB database if it does not already exist
--                and switches the execution context to EventProDB.
-- Target DBMS  : Microsoft SQL Server
-- ============================================================================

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
