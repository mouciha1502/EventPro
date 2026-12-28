-- ============================================================================
-- Project      : EventPro - Event Management Platform
-- Organization : Skyline Events Collective
-- Sprint       : Sprint 1 - Database
-- Script       : 05_verification_report.sql
-- Purpose      : Generates a comprehensive verification report covering
--                database metadata, table row counts, Ticket count breakdown,
--                primary/foreign/unique/check/default constraints,
--                referential integrity checks, and Sprint 1 pass/fail status.
-- Target DBMS  : Microsoft SQL Server
-- ============================================================================

USE EventProDB;
GO

SET NOCOUNT ON;

-- ----------------------------------------------------------------------------
-- 1. Database Information
-- ----------------------------------------------------------------------------
SELECT
    DB_NAME()                                       AS DatabaseName,
    CONVERT(NVARCHAR(30), SYSDATETIME(), 120)       AS ReportGeneratedAt,
    (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped = 0) AS TotalUserTables,
    (SELECT COUNT(*) FROM sys.foreign_keys)         AS TotalForeignKeys;

-- ----------------------------------------------------------------------------
-- 2. Table Row Counts vs. Minimum Requirements
-- ----------------------------------------------------------------------------
DECLARE @TableStats TABLE (
    TableName    SYSNAME NOT NULL,
    TotalRows    INT     NOT NULL,
    MinimumRows  INT     NOT NULL
);

IF OBJECT_ID(N'dbo.Venue', N'U') IS NOT NULL
    INSERT INTO @TableStats SELECT N'Venue', COUNT(*), 10 FROM dbo.Venue;

IF OBJECT_ID(N'dbo.Event', N'U') IS NOT NULL
    INSERT INTO @TableStats SELECT N'Event', COUNT(*), 10 FROM dbo.Event;

IF OBJECT_ID(N'dbo.Attendee', N'U') IS NOT NULL
    INSERT INTO @TableStats SELECT N'Attendee', COUNT(*), 10 FROM dbo.Attendee;

IF OBJECT_ID(N'dbo.Ticket', N'U') IS NOT NULL
    INSERT INTO @TableStats SELECT N'Ticket', COUNT(*), 200 FROM dbo.Ticket;

IF OBJECT_ID(N'dbo.Vendor', N'U') IS NOT NULL
    INSERT INTO @TableStats SELECT N'Vendor', COUNT(*), 10 FROM dbo.Vendor;

IF OBJECT_ID(N'dbo.VendorBooking', N'U') IS NOT NULL
    INSERT INTO @TableStats SELECT N'VendorBooking', COUNT(*), 10 FROM dbo.VendorBooking;

SELECT
    TableName,
    TotalRows,
    MinimumRows,
    CASE WHEN TotalRows >= MinimumRows THEN 'PASS' ELSE 'FAIL' END AS MinimumRowCheck
FROM @TableStats
ORDER BY TableName;

-- ----------------------------------------------------------------------------
-- 3. Ticket Table Detailed Summary
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*)                                                AS TotalTicketRecords,
    SUM(CASE WHEN Price = 0 THEN 1 ELSE 0 END)              AS ZeroPriceTickets,
    MIN(Price)                                              AS MinTicketPrice,
    MAX(Price)                                              AS MaxTicketPrice,
    CAST(SUM(Price) AS DECIMAL(12,2))                       AS TotalTicketRevenue,
    CASE WHEN COUNT(*) >= 200 THEN 'PASS' ELSE 'FAIL' END   AS TicketMinimum200Check
FROM dbo.Ticket;

SELECT
    TicketType,
    COUNT(*)                                AS TicketCount,
    MIN(Price)                              AS MinPrice,
    MAX(Price)                              AS MaxPrice
FROM dbo.Ticket
GROUP BY TicketType
ORDER BY TicketCount DESC, TicketType;

-- ----------------------------------------------------------------------------
-- 4. Primary Key Definitions
-- ----------------------------------------------------------------------------
SELECT
    OBJECT_NAME(kc.parent_object_id) AS TableName,
    kc.name                          AS PrimaryKeyName,
    c.name                           AS ColumnName,
    ic.key_ordinal                   AS KeyOrder
FROM sys.key_constraints kc
INNER JOIN sys.index_columns ic
    ON ic.object_id = kc.parent_object_id
   AND ic.index_id  = kc.unique_index_id
INNER JOIN sys.columns c
    ON c.object_id = ic.object_id
   AND c.column_id = ic.column_id
WHERE kc.type = 'PK'
ORDER BY TableName, ic.key_ordinal;

-- ----------------------------------------------------------------------------
-- 5. Foreign Key Definitions
-- ----------------------------------------------------------------------------
SELECT
    fk.name                               AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id)      AS ChildTable,
    pc.name                               AS ChildColumn,
    OBJECT_NAME(fk.referenced_object_id)  AS ParentTable,
    rc.name                               AS ParentColumn,
    CASE WHEN fk.is_disabled = 0 THEN 'Enabled' ELSE 'Disabled' END AS Status
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fkc
    ON fkc.constraint_object_id = fk.object_id
INNER JOIN sys.columns pc
    ON pc.object_id = fkc.parent_object_id
   AND pc.column_id = fkc.parent_column_id
INNER JOIN sys.columns rc
    ON rc.object_id = fkc.referenced_object_id
   AND rc.column_id = fkc.referenced_column_id
ORDER BY ChildTable, ForeignKeyName;

-- ----------------------------------------------------------------------------
-- 6. Unique Constraints
-- ----------------------------------------------------------------------------
SELECT
    OBJECT_NAME(kc.parent_object_id) AS TableName,
    kc.name                          AS UniqueConstraintName,
    c.name                           AS ColumnName
FROM sys.key_constraints kc
INNER JOIN sys.index_columns ic
    ON ic.object_id = kc.parent_object_id
   AND ic.index_id  = kc.unique_index_id
INNER JOIN sys.columns c
    ON c.object_id = ic.object_id
   AND c.column_id = ic.column_id
WHERE kc.type = 'UQ'
ORDER BY TableName, UniqueConstraintName;

-- ----------------------------------------------------------------------------
-- 7. Check Constraints
-- ----------------------------------------------------------------------------
SELECT
    OBJECT_NAME(cc.parent_object_id) AS TableName,
    cc.name                          AS CheckConstraintName,
    cc.definition                    AS CheckExpression,
    CASE WHEN cc.is_disabled = 0 THEN 'Enabled' ELSE 'Disabled' END AS Status
FROM sys.check_constraints cc
ORDER BY TableName, CheckConstraintName;

-- ----------------------------------------------------------------------------
-- 8. Default Constraints
-- ----------------------------------------------------------------------------
SELECT
    OBJECT_NAME(dc.parent_object_id) AS TableName,
    c.name                           AS ColumnName,
    dc.name                          AS DefaultConstraintName,
    dc.definition                    AS DefaultExpression
FROM sys.default_constraints dc
INNER JOIN sys.columns c
    ON c.object_id = dc.parent_object_id
   AND c.column_id = dc.parent_column_id
ORDER BY TableName, ColumnName;

-- ----------------------------------------------------------------------------
-- 9. Relationship Integrity Verification (Orphan Record Checks)
-- ----------------------------------------------------------------------------
DECLARE @OrphanChecks TABLE (
    Relationship    NVARCHAR(100) NOT NULL,
    OrphanCount     INT           NOT NULL
);

INSERT INTO @OrphanChecks (Relationship, OrphanCount)
SELECT N'Event.VenueID -> Venue.VenueID', COUNT(*)
FROM dbo.Event e
LEFT JOIN dbo.Venue v ON v.VenueID = e.VenueID
WHERE v.VenueID IS NULL;

INSERT INTO @OrphanChecks (Relationship, OrphanCount)
SELECT N'Ticket.EventID -> Event.EventID', COUNT(*)
FROM dbo.Ticket t
LEFT JOIN dbo.Event e ON e.EventID = t.EventID
WHERE e.EventID IS NULL;

INSERT INTO @OrphanChecks (Relationship, OrphanCount)
SELECT N'Ticket.AttendeeID -> Attendee.AttendeeID', COUNT(*)
FROM dbo.Ticket t
LEFT JOIN dbo.Attendee a ON a.AttendeeID = t.AttendeeID
WHERE a.AttendeeID IS NULL;

INSERT INTO @OrphanChecks (Relationship, OrphanCount)
SELECT N'VendorBooking.EventID -> Event.EventID', COUNT(*)
FROM dbo.VendorBooking vb
LEFT JOIN dbo.Event e ON e.EventID = vb.EventID
WHERE e.EventID IS NULL;

INSERT INTO @OrphanChecks (Relationship, OrphanCount)
SELECT N'VendorBooking.VendorID -> Vendor.VendorID', COUNT(*)
FROM dbo.VendorBooking vb
LEFT JOIN dbo.Vendor v ON v.VendorID = vb.VendorID
WHERE v.VendorID IS NULL;

SELECT
    Relationship,
    OrphanCount,
    CASE WHEN OrphanCount = 0 THEN 'PASS' ELSE 'FAIL' END AS IntegrityStatus
FROM @OrphanChecks
ORDER BY Relationship;

-- ----------------------------------------------------------------------------
-- 10. Overall Sprint 1 Compliance Scorecard
-- ----------------------------------------------------------------------------
DECLARE @TableCount     INT = (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped = 0);
DECLARE @PKCount        INT = (SELECT COUNT(*) FROM sys.key_constraints WHERE type = 'PK');
DECLARE @FKCount        INT = (SELECT COUNT(*) FROM sys.foreign_keys WHERE is_disabled = 0);
DECLARE @UQCount        INT = (SELECT COUNT(*) FROM sys.key_constraints WHERE type = 'UQ');
DECLARE @CKCount        INT = (SELECT COUNT(*) FROM sys.check_constraints WHERE is_disabled = 0);
DECLARE @DFCount        INT = (SELECT COUNT(*) FROM sys.default_constraints);
DECLARE @TicketCount    INT = (SELECT COUNT(*) FROM dbo.Ticket);
DECLARE @TotalOrphans   INT = (SELECT SUM(OrphanCount) FROM @OrphanChecks);
DECLARE @RowFailures    INT = (SELECT COUNT(*) FROM @TableStats WHERE TotalRows < MinimumRows);
DECLARE @AllTablesExist BIT = CASE WHEN (SELECT COUNT(*) FROM @TableStats) = 6 THEN 1 ELSE 0 END;

DECLARE @Scorecard TABLE (
    CheckID      INT           IDENTITY(1,1) NOT NULL,
    Requirement  NVARCHAR(120) NOT NULL,
    Expected     NVARCHAR(50)  NOT NULL,
    Actual       NVARCHAR(50)  NOT NULL,
    Result       NVARCHAR(10)  NOT NULL
);

INSERT INTO @Scorecard (Requirement, Expected, Actual, Result)
VALUES
    (N'Database Name',                       N'EventProDB',    DB_NAME(),
        CASE WHEN DB_NAME() = N'EventProDB' THEN N'PASS' ELSE N'FAIL' END),
    (N'Total Main Tables',                   N'6',             CAST(@TableCount AS NVARCHAR(10)),
        CASE WHEN @TableCount = 6 AND @AllTablesExist = 1 THEN N'PASS' ELSE N'FAIL' END),
    (N'Minimum Row Count (all 6 tables)',    N'All met',       CASE WHEN @RowFailures = 0 AND @AllTablesExist = 1 THEN N'All met' ELSE CAST(@RowFailures AS NVARCHAR(10)) + N' below min' END,
        CASE WHEN @RowFailures = 0 AND @AllTablesExist = 1 THEN N'PASS' ELSE N'FAIL' END),
    (N'Ticket Table Minimum Rows',           N'>= 200',        CAST(@TicketCount AS NVARCHAR(10)),
        CASE WHEN @TicketCount >= 200 THEN N'PASS' ELSE N'FAIL' END),
    (N'Primary Key Constraints',             N'6',             CAST(@PKCount AS NVARCHAR(10)),
        CASE WHEN @PKCount = 6 THEN N'PASS' ELSE N'FAIL' END),
    (N'Foreign Key Relationships (enabled)', N'5',             CAST(@FKCount AS NVARCHAR(10)),
        CASE WHEN @FKCount = 5 THEN N'PASS' ELSE N'FAIL' END),
    (N'Unique Constraints (Attendee Email)', N'>= 1',          CAST(@UQCount AS NVARCHAR(10)),
        CASE WHEN @UQCount >= 1 THEN N'PASS' ELSE N'FAIL' END),
    (N'Check Constraints (enabled)',         N'>= 2',          CAST(@CKCount AS NVARCHAR(10)),
        CASE WHEN @CKCount >= 2 THEN N'PASS' ELSE N'FAIL' END),
    (N'Default Constraints (Event)',         N'>= 2',          CAST(@DFCount AS NVARCHAR(10)),
        CASE WHEN @DFCount >= 2 THEN N'PASS' ELSE N'FAIL' END),
    (N'Orphaned Foreign Key Records',        N'0',             CAST(@TotalOrphans AS NVARCHAR(10)),
        CASE WHEN @TotalOrphans = 0 THEN N'PASS' ELSE N'FAIL' END);

SELECT CheckID, Requirement, Expected, Actual, Result
FROM @Scorecard
ORDER BY CheckID;

SELECT
    CASE
        WHEN EXISTS (SELECT 1 FROM @Scorecard WHERE Result = N'FAIL')
            THEN 'FAIL - Review failing items above.'
        ELSE 'PASS - All Sprint 1 database requirements achieved!'
    END AS Sprint1OverallStatus;
GO
