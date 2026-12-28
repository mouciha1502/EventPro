-- ============================================================================
-- Project      : EventPro - Event Management Platform
-- Organization : Skyline Events Collective
-- Sprint       : Sprint 1 - Database
-- Script       : 02_create_tables.sql
-- Purpose      : Creates all six EventPro tables in dependency order with
--                primary keys, foreign keys, UNIQUE, CHECK, and DEFAULT
--                constraints. Safe to rerun (idempotent).
-- Target DBMS  : Microsoft SQL Server
-- ============================================================================

USE EventProDB;
GO

-- ----------------------------------------------------------------------------
-- 1. Venue (no foreign key dependencies)
-- ----------------------------------------------------------------------------
IF OBJECT_ID(N'dbo.Venue', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Venue (
        VenueID    INT           IDENTITY(1,1) NOT NULL,
        VenueName  NVARCHAR(100) NOT NULL,
        City       NVARCHAR(50)  NOT NULL,
        Capacity   INT           NOT NULL,

        CONSTRAINT PK_Venue PRIMARY KEY (VenueID),
        CONSTRAINT CK_Venue_Capacity CHECK (Capacity > 0)
    );
    PRINT 'Table [dbo].[Venue] created successfully.';
END
ELSE
BEGIN
    PRINT 'Table [dbo].[Venue] already exists. Skipping creation.';
END
GO

-- ----------------------------------------------------------------------------
-- 2. Event (depends on Venue)
-- ----------------------------------------------------------------------------
IF OBJECT_ID(N'dbo.Event', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Event (
        EventID      INT           IDENTITY(1,1) NOT NULL,
        EventName    NVARCHAR(150) NOT NULL,
        VenueID      INT           NOT NULL,
        EventDate    DATETIME2     NOT NULL,
        TicketsSold  INT           NOT NULL CONSTRAINT DF_Event_TicketsSold DEFAULT (0),
        Status       NVARCHAR(20)  NOT NULL CONSTRAINT DF_Event_Status DEFAULT (N'Scheduled'),

        CONSTRAINT PK_Event PRIMARY KEY (EventID),
        CONSTRAINT FK_Event_Venue FOREIGN KEY (VenueID)
            REFERENCES dbo.Venue (VenueID)
    );
    PRINT 'Table [dbo].[Event] created successfully.';
END
ELSE
BEGIN
    PRINT 'Table [dbo].[Event] already exists. Skipping creation.';
END
GO

-- ----------------------------------------------------------------------------
-- 3. Attendee (no foreign key dependencies)
-- ----------------------------------------------------------------------------
IF OBJECT_ID(N'dbo.Attendee', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Attendee (
        AttendeeID  INT           IDENTITY(1,1) NOT NULL,
        FirstName   NVARCHAR(50)  NOT NULL,
        LastName    NVARCHAR(50)  NOT NULL,
        Email       NVARCHAR(100) NOT NULL,

        CONSTRAINT PK_Attendee PRIMARY KEY (AttendeeID),
        CONSTRAINT UQ_Attendee_Email UNIQUE (Email)
    );
    PRINT 'Table [dbo].[Attendee] created successfully.';
END
ELSE
BEGIN
    PRINT 'Table [dbo].[Attendee] already exists. Skipping creation.';
END
GO

-- ----------------------------------------------------------------------------
-- 4. Ticket (depends on Event and Attendee)
-- ----------------------------------------------------------------------------
IF OBJECT_ID(N'dbo.Ticket', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Ticket (
        TicketID      INT            IDENTITY(1,1) NOT NULL,
        EventID       INT            NOT NULL,
        AttendeeID    INT            NOT NULL,
        TicketType    NVARCHAR(30)   NOT NULL,
        Price         DECIMAL(10,2)  NOT NULL,
        PurchaseDate  DATETIME2      NOT NULL,

        CONSTRAINT PK_Ticket PRIMARY KEY (TicketID),
        CONSTRAINT FK_Ticket_Event FOREIGN KEY (EventID)
            REFERENCES dbo.Event (EventID),
        CONSTRAINT FK_Ticket_Attendee FOREIGN KEY (AttendeeID)
            REFERENCES dbo.Attendee (AttendeeID),
        CONSTRAINT CK_Ticket_Price CHECK (Price >= 0)
    );
    PRINT 'Table [dbo].[Ticket] created successfully.';
END
ELSE
BEGIN
    PRINT 'Table [dbo].[Ticket] already exists. Skipping creation.';
END
GO

-- ----------------------------------------------------------------------------
-- 5. Vendor (no foreign key dependencies)
-- ----------------------------------------------------------------------------
IF OBJECT_ID(N'dbo.Vendor', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Vendor (
        VendorID     INT           IDENTITY(1,1) NOT NULL,
        VendorName   NVARCHAR(100) NOT NULL,
        ServiceType  NVARCHAR(50)  NOT NULL,

        CONSTRAINT PK_Vendor PRIMARY KEY (VendorID)
    );
    PRINT 'Table [dbo].[Vendor] created successfully.';
END
ELSE
BEGIN
    PRINT 'Table [dbo].[Vendor] already exists. Skipping creation.';
END
GO

-- ----------------------------------------------------------------------------
-- 6. VendorBooking (depends on Event and Vendor)
-- ----------------------------------------------------------------------------
IF OBJECT_ID(N'dbo.VendorBooking', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.VendorBooking (
        BookingID    INT            IDENTITY(1,1) NOT NULL,
        EventID      INT            NOT NULL,
        VendorID     INT            NOT NULL,
        BookingDate  DATE           NOT NULL,
        Cost         DECIMAL(10,2)  NOT NULL,

        CONSTRAINT PK_VendorBooking PRIMARY KEY (BookingID),
        CONSTRAINT FK_VendorBooking_Event FOREIGN KEY (EventID)
            REFERENCES dbo.Event (EventID),
        CONSTRAINT FK_VendorBooking_Vendor FOREIGN KEY (VendorID)
            REFERENCES dbo.Vendor (VendorID)
    );
    PRINT 'Table [dbo].[VendorBooking] created successfully.';
END
ELSE
BEGIN
    PRINT 'Table [dbo].[VendorBooking] already exists. Skipping creation.';
END
GO

PRINT 'Schema creation script completed.';
GO
