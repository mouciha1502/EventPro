-- ============================================================================
-- Project      : EventPro - Event Management Platform
-- Organization : Skyline Events Collective
-- Sprint       : Sprint 1 - Database
-- Script       : 04_verify_constraints.sql
-- Purpose      : Verifies PRIMARY KEY, UNIQUE, CHECK, DEFAULT, and FOREIGN KEY
--                constraints using TRY/CATCH blocks and rolled-back
--                transactions so that NO test records remain in the database.
-- Target DBMS  : Microsoft SQL Server
-- ============================================================================

USE EventProDB;
GO

SET NOCOUNT ON;
-- Keep XACT_ABORT OFF so expected constraint errors can be caught without
-- marking the outer test batch uncommittable before rolling back.
SET XACT_ABORT OFF;

PRINT '====================================================================';
PRINT 'EVENTPRO SPRINT 1 - CONSTRAINT VERIFICATION TEST SUITE';
PRINT 'Database : ' + DB_NAME();
PRINT 'Executed : ' + CONVERT(NVARCHAR(30), SYSDATETIME(), 120);
PRINT '====================================================================';
PRINT '';

DECLARE @PassCount   INT = 0;
DECLARE @FailCount   INT = 0;
DECLARE @TotalTests  INT = 0;

-- Helper variables reused across tests
DECLARE @TestVenueID      INT;
DECLARE @TestEventID      INT;
DECLARE @TestAttendeeID   INT;
DECLARE @TestVendorID     INT;
DECLARE @InvalidID        INT;
DECLARE @ActualSold       INT;
DECLARE @ActualStatus     NVARCHAR(20);
DECLARE @ErrNum           INT;
DECLARE @ErrMsg           NVARCHAR(4000);

-- ============================================================================
-- SECTION 1: PRIMARY KEY TESTS (dbo.Venue)
-- ============================================================================
PRINT '--- 1. PRIMARY KEY TESTS ---';

-- Test 1.1: Insert a valid Venue record (should SUCCEED)
SET @TotalTests += 1;
BEGIN TRANSACTION;
BEGIN TRY
    INSERT INTO dbo.Venue (VenueName, City, Capacity)
    VALUES (N'__Test_PK_Venue__', N'TestCity', 500);

    SET @TestVenueID = CAST(SCOPE_IDENTITY() AS INT);

    IF @TestVenueID IS NOT NULL
    BEGIN
        SET @PassCount += 1;
        PRINT '[PASS] PK-1: Valid Venue insert succeeded (generated VenueID = ' + CAST(@TestVenueID AS NVARCHAR(10)) + ').';
    END
    ELSE
    BEGIN
        SET @FailCount += 1;
        PRINT '[FAIL] PK-1: Valid Venue insert did not generate a VenueID.';
    END

    -- Test 1.2: Attempt duplicate Primary Key insert (should FAIL with error 2627)
    SET @TotalTests += 1;
    BEGIN TRY
        SET IDENTITY_INSERT dbo.Venue ON;

        INSERT INTO dbo.Venue (VenueID, VenueName, City, Capacity)
        VALUES (@TestVenueID, N'__Test_PK_Duplicate__', N'TestCity', 600);

        SET IDENTITY_INSERT dbo.Venue OFF;
        SET @FailCount += 1;
        PRINT '[FAIL] PK-2: Duplicate VenueID was unexpectedly accepted!';
    END TRY
    BEGIN CATCH
        SET @ErrNum = ERROR_NUMBER();
        SET @ErrMsg = ERROR_MESSAGE();
        SET IDENTITY_INSERT dbo.Venue OFF;

        IF @ErrNum = 2627
        BEGIN
            SET @PassCount += 1;
            PRINT '[PASS] PK-2: Duplicate VenueID rejected as expected (Error 2627).';
        END
        ELSE
        BEGIN
            SET @FailCount += 1;
            PRINT '[FAIL] PK-2: Unexpected error ' + CAST(@ErrNum AS NVARCHAR(10)) + ': ' + @ErrMsg;
        END
    END CATCH;
END TRY
BEGIN CATCH
    SET @FailCount += 1;
    PRINT '[FAIL] PK-1: Valid Venue insert failed unexpectedly: ' + ERROR_MESSAGE();
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

PRINT '';

-- ============================================================================
-- SECTION 2: UNIQUE CONSTRAINT TESTS (dbo.Attendee.Email)
-- ============================================================================
PRINT '--- 2. UNIQUE CONSTRAINT TESTS ---';

BEGIN TRANSACTION;
-- Test 2.1: Insert attendee with unique email (should SUCCEED)
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.Attendee (FirstName, LastName, Email)
    VALUES (N'Test', N'One', N'__unique_test__@eventpro.test');

    SET @PassCount += 1;
    PRINT '[PASS] UQ-1: Attendee with unique email inserted successfully.';

    -- Test 2.2: Insert second attendee with duplicate email (should FAIL with 2627/2601)
    SET @TotalTests += 1;
    BEGIN TRY
        INSERT INTO dbo.Attendee (FirstName, LastName, Email)
        VALUES (N'Test', N'Two', N'__unique_test__@eventpro.test');

        SET @FailCount += 1;
        PRINT '[FAIL] UQ-2: Duplicate attendee email was unexpectedly accepted!';
    END TRY
    BEGIN CATCH
        SET @ErrNum = ERROR_NUMBER();
        IF @ErrNum IN (2627, 2601)
        BEGIN
            SET @PassCount += 1;
            PRINT '[PASS] UQ-2: Duplicate attendee email rejected as expected (Error ' + CAST(@ErrNum AS NVARCHAR(10)) + ').';
        END
        ELSE
        BEGIN
            SET @FailCount += 1;
            PRINT '[FAIL] UQ-2: Unexpected error ' + CAST(@ErrNum AS NVARCHAR(10)) + ': ' + ERROR_MESSAGE();
        END
    END CATCH;
END TRY
BEGIN CATCH
    SET @FailCount += 1;
    PRINT '[FAIL] UQ-1: Valid attendee insert failed unexpectedly: ' + ERROR_MESSAGE();
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

PRINT '';

-- ============================================================================
-- SECTION 3: CHECK CONSTRAINT TESTS (Venue.Capacity, Ticket.Price)
-- ============================================================================
PRINT '--- 3. CHECK CONSTRAINT TESTS ---';

BEGIN TRANSACTION;
-- Test 3.1: Venue Capacity = 100 (should SUCCEED)
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.Venue (VenueName, City, Capacity)
    VALUES (N'__Test_Cap_100__', N'TestCity', 100);

    SET @TestVenueID = CAST(SCOPE_IDENTITY() AS INT);
    SET @PassCount += 1;
    PRINT '[PASS] CK-1: Venue with Capacity = 100 accepted.';
END TRY
BEGIN CATCH
    SET @FailCount += 1;
    PRINT '[FAIL] CK-1: Venue with Capacity = 100 failed unexpectedly: ' + ERROR_MESSAGE();
END CATCH;

-- Test 3.2: Venue Capacity = -10 (should FAIL with error 547)
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.Venue (VenueName, City, Capacity)
    VALUES (N'__Test_Cap_Neg__', N'TestCity', -10);

    SET @FailCount += 1;
    PRINT '[FAIL] CK-2: Venue with Capacity = -10 was unexpectedly accepted!';
END TRY
BEGIN CATCH
    SET @ErrNum = ERROR_NUMBER();
    IF @ErrNum = 547
    BEGIN
        SET @PassCount += 1;
        PRINT '[PASS] CK-2: Venue with Capacity = -10 rejected as expected (Error 547).';
    END
    ELSE
    BEGIN
        SET @FailCount += 1;
        PRINT '[FAIL] CK-2: Unexpected error ' + CAST(@ErrNum AS NVARCHAR(10)) + ': ' + ERROR_MESSAGE();
    END
END CATCH;

-- Test 3.3: Venue Capacity = 0 (should FAIL with error 547)
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.Venue (VenueName, City, Capacity)
    VALUES (N'__Test_Cap_Zero__', N'TestCity', 0);

    SET @FailCount += 1;
    PRINT '[FAIL] CK-3: Venue with Capacity = 0 was unexpectedly accepted!';
END TRY
BEGIN CATCH
    SET @ErrNum = ERROR_NUMBER();
    IF @ErrNum = 547
    BEGIN
        SET @PassCount += 1;
        PRINT '[PASS] CK-3: Venue with Capacity = 0 rejected as expected (Error 547).';
    END
    ELSE
    BEGIN
        SET @FailCount += 1;
        PRINT '[FAIL] CK-3: Unexpected error ' + CAST(@ErrNum AS NVARCHAR(10)) + ': ' + ERROR_MESSAGE();
    END
END CATCH;

-- Create isolated parent rows for Ticket price check tests
INSERT INTO dbo.Event (EventName, VenueID, EventDate)
VALUES (N'__Test_Event_Price__', @TestVenueID, '2027-06-01T18:00:00');
SET @TestEventID = CAST(SCOPE_IDENTITY() AS INT);

INSERT INTO dbo.Attendee (FirstName, LastName, Email)
VALUES (N'Price', N'Tester', N'__price_test__@eventpro.test');
SET @TestAttendeeID = CAST(SCOPE_IDENTITY() AS INT);

-- Test 3.4: Ticket Price = 500 (should SUCCEED)
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.Ticket (EventID, AttendeeID, TicketType, Price, PurchaseDate)
    VALUES (@TestEventID, @TestAttendeeID, N'VIP', 500.00, '2027-05-01T12:00:00');

    SET @PassCount += 1;
    PRINT '[PASS] CK-4: Ticket with Price = 500.00 accepted.';
END TRY
BEGIN CATCH
    SET @FailCount += 1;
    PRINT '[FAIL] CK-4: Ticket with Price = 500.00 failed unexpectedly: ' + ERROR_MESSAGE();
END CATCH;

-- Test 3.5: Ticket Price = 0 (should SUCCEED)
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.Ticket (EventID, AttendeeID, TicketType, Price, PurchaseDate)
    VALUES (@TestEventID, @TestAttendeeID, N'Complimentary', 0.00, '2027-05-02T12:00:00');

    SET @PassCount += 1;
    PRINT '[PASS] CK-5: Ticket with Price = 0.00 accepted.';
END TRY
BEGIN CATCH
    SET @FailCount += 1;
    PRINT '[FAIL] CK-5: Ticket with Price = 0.00 failed unexpectedly: ' + ERROR_MESSAGE();
END CATCH;

-- Test 3.6: Ticket Price = -100 (should FAIL with error 547)
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.Ticket (EventID, AttendeeID, TicketType, Price, PurchaseDate)
    VALUES (@TestEventID, @TestAttendeeID, N'General Admission', -100.00, '2027-05-03T12:00:00');

    SET @FailCount += 1;
    PRINT '[FAIL] CK-6: Ticket with Price = -100.00 was unexpectedly accepted!';
END TRY
BEGIN CATCH
    SET @ErrNum = ERROR_NUMBER();
    IF @ErrNum = 547
    BEGIN
        SET @PassCount += 1;
        PRINT '[PASS] CK-6: Ticket with Price = -100.00 rejected as expected (Error 547).';
    END
    ELSE
    BEGIN
        SET @FailCount += 1;
        PRINT '[FAIL] CK-6: Unexpected error ' + CAST(@ErrNum AS NVARCHAR(10)) + ': ' + ERROR_MESSAGE();
    END
END CATCH;

IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

PRINT '';

-- ============================================================================
-- SECTION 4: DEFAULT CONSTRAINT TESTS (dbo.Event)
-- ============================================================================
PRINT '--- 4. DEFAULT CONSTRAINT TESTS ---';

BEGIN TRANSACTION;
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.Venue (VenueName, City, Capacity)
    VALUES (N'__Test_Default_Venue__', N'TestCity', 300);
    SET @TestVenueID = CAST(SCOPE_IDENTITY() AS INT);

    -- Insert Event WITHOUT specifying TicketsSold or Status
    INSERT INTO dbo.Event (EventName, VenueID, EventDate)
    VALUES (N'__Test_Default_Event__', @TestVenueID, '2027-07-01T19:00:00');
    SET @TestEventID = CAST(SCOPE_IDENTITY() AS INT);

    SELECT @ActualSold = TicketsSold, @ActualStatus = Status
    FROM dbo.Event
    WHERE EventID = @TestEventID;

    IF @ActualSold = 0 AND @ActualStatus = N'Scheduled'
    BEGIN
        SET @PassCount += 1;
        PRINT '[PASS] DF-1: Event defaults applied (TicketsSold = 0, Status = Scheduled).';
    END
    ELSE
    BEGIN
        SET @FailCount += 1;
        PRINT '[FAIL] DF-1: Unexpected Event defaults (TicketsSold = '
              + ISNULL(CAST(@ActualSold AS NVARCHAR(10)), N'NULL')
              + ', Status = ' + ISNULL(@ActualStatus, N'NULL') + ').';
    END
END TRY
BEGIN CATCH
    SET @FailCount += 1;
    PRINT '[FAIL] DF-1: Default constraint test failed unexpectedly: ' + ERROR_MESSAGE();
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

PRINT '';

-- ============================================================================
-- SECTION 5: FOREIGN KEY TESTS (all 5 relationships - valid & invalid)
-- ============================================================================
PRINT '--- 5. FOREIGN KEY TESTS ---';

BEGIN TRANSACTION;

-- Seed isolated valid parent rows inside the rolled-back transaction
INSERT INTO dbo.Venue (VenueName, City, Capacity)
VALUES (N'__Test_FK_Venue__', N'TestCity', 400);
SET @TestVenueID = CAST(SCOPE_IDENTITY() AS INT);

INSERT INTO dbo.Attendee (FirstName, LastName, Email)
VALUES (N'FK', N'Tester', N'__fk_test__@eventpro.test');
SET @TestAttendeeID = CAST(SCOPE_IDENTITY() AS INT);

INSERT INTO dbo.Vendor (VendorName, ServiceType)
VALUES (N'__Test_FK_Vendor__', N'Audio');
SET @TestVendorID = CAST(SCOPE_IDENTITY() AS INT);

-- 5.1 Event -> Venue (valid)
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.Event (EventName, VenueID, EventDate)
    VALUES (N'__Test_FK_Event__', @TestVenueID, '2027-08-01T18:00:00');
    SET @TestEventID = CAST(SCOPE_IDENTITY() AS INT);
    SET @PassCount += 1;
    PRINT '[PASS] FK-1a: Event with valid VenueID accepted.';
END TRY
BEGIN CATCH
    SET @FailCount += 1;
    PRINT '[FAIL] FK-1a: Event with valid VenueID failed unexpectedly: ' + ERROR_MESSAGE();
END CATCH;

-- 5.2 Event -> Venue (invalid)
SET @InvalidID = ISNULL((SELECT MAX(VenueID) FROM dbo.Venue), 0) + 9999;
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.Event (EventName, VenueID, EventDate)
    VALUES (N'__Test_FK_BadVenue__', @InvalidID, '2027-08-01T18:00:00');
    SET @FailCount += 1;
    PRINT '[FAIL] FK-1b: Event with invalid VenueID was unexpectedly accepted!';
END TRY
BEGIN CATCH
    SET @ErrNum = ERROR_NUMBER();
    IF @ErrNum = 547
    BEGIN
        SET @PassCount += 1;
        PRINT '[PASS] FK-1b: Event with invalid VenueID rejected as expected (Error 547).';
    END
    ELSE
    BEGIN
        SET @FailCount += 1;
        PRINT '[FAIL] FK-1b: Unexpected error ' + CAST(@ErrNum AS NVARCHAR(10)) + ': ' + ERROR_MESSAGE();
    END
END CATCH;

-- 5.3 Ticket -> Event (valid EventID)
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.Ticket (EventID, AttendeeID, TicketType, Price, PurchaseDate)
    VALUES (@TestEventID, @TestAttendeeID, N'General Admission', 75.00, '2027-07-15T10:00:00');
    SET @PassCount += 1;
    PRINT '[PASS] FK-2a: Ticket with valid EventID accepted.';
END TRY
BEGIN CATCH
    SET @FailCount += 1;
    PRINT '[FAIL] FK-2a: Ticket with valid EventID failed unexpectedly: ' + ERROR_MESSAGE();
END CATCH;

-- 5.4 Ticket -> Event (invalid EventID)
SET @InvalidID = ISNULL((SELECT MAX(EventID) FROM dbo.Event), 0) + 9999;
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.Ticket (EventID, AttendeeID, TicketType, Price, PurchaseDate)
    VALUES (@InvalidID, @TestAttendeeID, N'General Admission', 75.00, '2027-07-15T10:00:00');
    SET @FailCount += 1;
    PRINT '[FAIL] FK-2b: Ticket with invalid EventID was unexpectedly accepted!';
END TRY
BEGIN CATCH
    SET @ErrNum = ERROR_NUMBER();
    IF @ErrNum = 547
    BEGIN
        SET @PassCount += 1;
        PRINT '[PASS] FK-2b: Ticket with invalid EventID rejected as expected (Error 547).';
    END
    ELSE
    BEGIN
        SET @FailCount += 1;
        PRINT '[FAIL] FK-2b: Unexpected error ' + CAST(@ErrNum AS NVARCHAR(10)) + ': ' + ERROR_MESSAGE();
    END
END CATCH;

-- 5.5 Ticket -> Attendee (valid AttendeeID)
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.Ticket (EventID, AttendeeID, TicketType, Price, PurchaseDate)
    VALUES (@TestEventID, @TestAttendeeID, N'VIP', 200.00, '2027-07-16T10:00:00');
    SET @PassCount += 1;
    PRINT '[PASS] FK-3a: Ticket with valid AttendeeID accepted.';
END TRY
BEGIN CATCH
    SET @FailCount += 1;
    PRINT '[FAIL] FK-3a: Ticket with valid AttendeeID failed unexpectedly: ' + ERROR_MESSAGE();
END CATCH;

-- 5.6 Ticket -> Attendee (invalid AttendeeID)
SET @InvalidID = ISNULL((SELECT MAX(AttendeeID) FROM dbo.Attendee), 0) + 9999;
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.Ticket (EventID, AttendeeID, TicketType, Price, PurchaseDate)
    VALUES (@TestEventID, @InvalidID, N'VIP', 200.00, '2027-07-16T10:00:00');
    SET @FailCount += 1;
    PRINT '[FAIL] FK-3b: Ticket with invalid AttendeeID was unexpectedly accepted!';
END TRY
BEGIN CATCH
    SET @ErrNum = ERROR_NUMBER();
    IF @ErrNum = 547
    BEGIN
        SET @PassCount += 1;
        PRINT '[PASS] FK-3b: Ticket with invalid AttendeeID rejected as expected (Error 547).';
    END
    ELSE
    BEGIN
        SET @FailCount += 1;
        PRINT '[FAIL] FK-3b: Unexpected error ' + CAST(@ErrNum AS NVARCHAR(10)) + ': ' + ERROR_MESSAGE();
    END
END CATCH;

-- 5.7 VendorBooking -> Event (valid EventID)
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.VendorBooking (EventID, VendorID, BookingDate, Cost)
    VALUES (@TestEventID, @TestVendorID, '2027-08-01', 2500.00);
    SET @PassCount += 1;
    PRINT '[PASS] FK-4a: VendorBooking with valid EventID accepted.';
END TRY
BEGIN CATCH
    SET @FailCount += 1;
    PRINT '[FAIL] FK-4a: VendorBooking with valid EventID failed unexpectedly: ' + ERROR_MESSAGE();
END CATCH;

-- 5.8 VendorBooking -> Event (invalid EventID)
SET @InvalidID = ISNULL((SELECT MAX(EventID) FROM dbo.Event), 0) + 9999;
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.VendorBooking (EventID, VendorID, BookingDate, Cost)
    VALUES (@InvalidID, @TestVendorID, '2027-08-01', 2500.00);
    SET @FailCount += 1;
    PRINT '[FAIL] FK-4b: VendorBooking with invalid EventID was unexpectedly accepted!';
END TRY
BEGIN CATCH
    SET @ErrNum = ERROR_NUMBER();
    IF @ErrNum = 547
    BEGIN
        SET @PassCount += 1;
        PRINT '[PASS] FK-4b: VendorBooking with invalid EventID rejected as expected (Error 547).';
    END
    ELSE
    BEGIN
        SET @FailCount += 1;
        PRINT '[FAIL] FK-4b: Unexpected error ' + CAST(@ErrNum AS NVARCHAR(10)) + ': ' + ERROR_MESSAGE();
    END
END CATCH;

-- 5.9 VendorBooking -> Vendor (valid VendorID)
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.VendorBooking (EventID, VendorID, BookingDate, Cost)
    VALUES (@TestEventID, @TestVendorID, '2027-08-02', 1800.00);
    SET @PassCount += 1;
    PRINT '[PASS] FK-5a: VendorBooking with valid VendorID accepted.';
END TRY
BEGIN CATCH
    SET @FailCount += 1;
    PRINT '[FAIL] FK-5a: VendorBooking with valid VendorID failed unexpectedly: ' + ERROR_MESSAGE();
END CATCH;

-- 5.10 VendorBooking -> Vendor (invalid VendorID)
SET @InvalidID = ISNULL((SELECT MAX(VendorID) FROM dbo.Vendor), 0) + 9999;
SET @TotalTests += 1;
BEGIN TRY
    INSERT INTO dbo.VendorBooking (EventID, VendorID, BookingDate, Cost)
    VALUES (@TestEventID, @InvalidID, '2027-08-02', 1800.00);
    SET @FailCount += 1;
    PRINT '[FAIL] FK-5b: VendorBooking with invalid VendorID was unexpectedly accepted!';
END TRY
BEGIN CATCH
    SET @ErrNum = ERROR_NUMBER();
    IF @ErrNum = 547
    BEGIN
        SET @PassCount += 1;
        PRINT '[PASS] FK-5b: VendorBooking with invalid VendorID rejected as expected (Error 547).';
    END
    ELSE
    BEGIN
        SET @FailCount += 1;
        PRINT '[FAIL] FK-5b: Unexpected error ' + CAST(@ErrNum AS NVARCHAR(10)) + ': ' + ERROR_MESSAGE();
    END
END CATCH;

IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

-- ============================================================================
-- SUMMARY
-- ============================================================================
PRINT '';
PRINT '====================================================================';
PRINT 'TEST SUMMARY';
PRINT '  Total Tests : ' + CAST(@TotalTests AS NVARCHAR(10));
PRINT '  Passed      : ' + CAST(@PassCount AS NVARCHAR(10));
PRINT '  Failed      : ' + CAST(@FailCount AS NVARCHAR(10));
PRINT '  Status      : ' + CASE WHEN @FailCount = 0 THEN 'ALL CONSTRAINT TESTS PASSED' ELSE 'SOME TESTS FAILED' END;
PRINT '  Cleanup     : All test transactions rolled back (no test data kept).';
PRINT '====================================================================';
GO
