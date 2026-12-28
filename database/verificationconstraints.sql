USE EventProDB;
GO
SET NOCOUNT ON;
SET XACT_ABORT OFF;
DECLARE @Pass INT = 0, @Fail INT = 0, @Total INT = 0;
DECLARE @VenueID INT, @EventID INT, @AttendeeID INT, @VendorID INT, @BadID INT, @Err INT;
DECLARE @Sold INT, @Status NVARCHAR(20);
PRINT 'EVENTPRO - CONSTRAINT VERIFICATION';
PRINT 'Database: ' + DB_NAME();
BEGIN TRANSACTION;
SET @Total += 1;
BEGIN TRY
    INSERT INTO Venue (VenueName, City, Capacity)
    VALUES ('__TestVenue__', 'Coimbatore', 500);
    SET @VenueID = SCOPE_IDENTITY();
    SET @Pass += 1;
    PRINT 'PASS: PK-1 Venue ID generated';
END TRY
BEGIN CATCH
    SET @Fail += 1;
    PRINT 'FAIL: PK-1 ' + ERROR_MESSAGE();
END CATCH;
SET @Total += 1;
BEGIN TRY
    SET IDENTITY_INSERT Venue ON;
    INSERT INTO Venue (VenueID, VenueName, City, Capacity)
    VALUES (@VenueID, '__Duplicate__', 'Chennai', 600);
    SET IDENTITY_INSERT Venue OFF;
    SET @Fail += 1;
    PRINT 'FAIL: PK-2 Duplicate ID accepted';
END TRY
BEGIN CATCH
    SET @Err = ERROR_NUMBER();
    SET IDENTITY_INSERT Venue OFF;
    IF @Err = 2627 BEGIN SET @Pass += 1; PRINT 'PASS: PK-2 Duplicate ID rejected'; END
    ELSE BEGIN SET @Fail += 1; PRINT 'FAIL: PK-2 Unexpected error'; END
END CATCH;

SET @Total += 1;
BEGIN TRY
    INSERT INTO Attendee VALUES ('Arun','Kumar','__unique_test__@eventpro.test');
    SET @Pass += 1;
    PRINT 'PASS: UQ-1 Unique email accepted';
END TRY
BEGIN CATCH
    SET @Fail += 1;
    PRINT 'FAIL: UQ-1 ' + ERROR_MESSAGE();
END CATCH;
SET @Total += 1;
BEGIN TRY
    INSERT INTO Attendee VALUES ('Priya','Devi','__unique_test__@eventpro.test');
    SET @Fail += 1;
    PRINT 'FAIL: UQ-2 Duplicate email accepted';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (2601,2627) BEGIN SET @Pass += 1; PRINT 'PASS: UQ-2 Duplicate email rejected'; END
    ELSE BEGIN SET @Fail += 1; PRINT 'FAIL: UQ-2 Unexpected error'; END
END CATCH;

SET @Total += 1;
BEGIN TRY
    INSERT INTO Venue VALUES ('__ValidCapacity__','Madurai',100);
    SET @Pass += 1;
    PRINT 'PASS: CK-1 Valid capacity accepted';
END TRY
BEGIN CATCH
    SET @Fail += 1;
    PRINT 'FAIL: CK-1 ' + ERROR_MESSAGE();
END CATCH;
SET @Total += 1;
BEGIN TRY
    INSERT INTO Venue VALUES ('__NegativeCapacity__','Chennai',-10);
    SET @Fail += 1;
    PRINT 'FAIL: CK-2 Negative capacity accepted';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547 BEGIN SET @Pass += 1; PRINT 'PASS: CK-2 Negative capacity rejected'; END
    ELSE BEGIN SET @Fail += 1; PRINT 'FAIL: CK-2 Unexpected error'; END
END CATCH;
SET @Total += 1;
BEGIN TRY
    INSERT INTO Venue VALUES ('__ZeroCapacity__','Kochi',0);
    SET @Fail += 1;
    PRINT 'FAIL: CK-3 Zero capacity accepted';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547 BEGIN SET @Pass += 1; PRINT 'PASS: CK-3 Zero capacity rejected'; END
    ELSE BEGIN SET @Fail += 1; PRINT 'FAIL: CK-3 Unexpected error'; END
END CATCH;
INSERT INTO Event (EventName, VenueID, EventDate)
VALUES ('__TestEvent__',@VenueID,'2027-06-01');
SET @EventID = SCOPE_IDENTITY();
INSERT INTO Attendee VALUES ('Test','User','__price_test__@eventpro.test');
SET @AttendeeID = SCOPE_IDENTITY();
SET @Total += 1;
BEGIN TRY
    INSERT INTO Ticket VALUES (@EventID,@AttendeeID,'VIP',500,'2027-05-01');
    SET @Pass += 1;
    PRINT 'PASS: CK-4 Valid ticket price accepted';
END TRY
BEGIN CATCH
    SET @Fail += 1;
    PRINT 'FAIL: CK-4 ' + ERROR_MESSAGE();
END CATCH;
SET @Total += 1;
BEGIN TRY
    INSERT INTO Ticket VALUES (@EventID,@AttendeeID,'Free',0,'2027-05-02');
    SET @Pass += 1;
    PRINT 'PASS: CK-5 Zero ticket price accepted';
END TRY
BEGIN CATCH
    SET @Fail += 1;
    PRINT 'FAIL: CK-5 ' + ERROR_MESSAGE();
END CATCH;

SET @Total += 1;
BEGIN TRY
    INSERT INTO Ticket VALUES (@EventID,@AttendeeID,'General',-100,'2027-05-03');
    SET @Fail += 1;
    PRINT 'FAIL: CK-6 Negative ticket price accepted';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547 BEGIN SET @Pass += 1; PRINT 'PASS: CK-6 Negative ticket price rejected'; END
    ELSE BEGIN SET @Fail += 1; PRINT 'FAIL: CK-6 Unexpected error'; END
END CATCH;
SET @Total += 1;
INSERT INTO Venue VALUES ('__DefaultVenue__','Tiruchengode',300);
SET @VenueID = SCOPE_IDENTITY();
INSERT INTO Event (EventName,VenueID,EventDate)
VALUES ('__DefaultEvent__',@VenueID,'2027-07-01');
SET @EventID = SCOPE_IDENTITY();
SELECT @Sold = TicketsSold, @Status = Status
FROM Event WHERE EventID = @EventID;
IF @Sold = 0 AND @Status = 'Scheduled'
BEGIN
    SET @Pass += 1;
    PRINT 'PASS: DF-1 Default values applied';
END
ELSE
BEGIN
    SET @Fail += 1;
    PRINT 'FAIL: DF-1 Default values incorrect';
END
INSERT INTO Venue VALUES ('__FKVenue__','Kochi',400);
SET @VenueID = SCOPE_IDENTITY();
INSERT INTO Attendee VALUES ('FK','Tester','__fk_test__@eventpro.test');
SET @AttendeeID = SCOPE_IDENTITY();
INSERT INTO Vendor VALUES ('__FKVendor__','Audio');
SET @VendorID = SCOPE_IDENTITY();
SET @Total += 1;
BEGIN TRY
    INSERT INTO Event VALUES ('__FKEvent__',@VenueID,'2027-08-01',DEFAULT,DEFAULT);
    SET @EventID = SCOPE_IDENTITY();
    SET @Pass += 1;
    PRINT 'PASS: FK-1a Valid VenueID accepted';
END TRY
BEGIN CATCH
    SET @Fail += 1;
    PRINT 'FAIL: FK-1a ' + ERROR_MESSAGE();
END CATCH;
SET @BadID = (SELECT ISNULL(MAX(VenueID),0)+9999 FROM Venue);
SET @Total += 1;
BEGIN TRY
    INSERT INTO Event (EventName,VenueID,EventDate)
    VALUES ('__BadVenue__',@BadID,'2027-08-01');
    SET @Fail += 1;
    PRINT 'FAIL: FK-1b Invalid VenueID accepted';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547 BEGIN SET @Pass += 1; PRINT 'PASS: FK-1b Invalid VenueID rejected'; END
    ELSE BEGIN SET @Fail += 1; PRINT 'FAIL: FK-1b Unexpected error'; END
END CATCH;
SET @Total += 1;
BEGIN TRY
    INSERT INTO Ticket VALUES (@EventID,@AttendeeID,'General',75,'2027-07-15');
    SET @Pass += 1;
    PRINT 'PASS: FK-2a Valid EventID accepted';
END TRY
BEGIN CATCH
    SET @Fail += 1;
    PRINT 'FAIL: FK-2a ' + ERROR_MESSAGE();
END CATCH;
SET @BadID = (SELECT ISNULL(MAX(EventID),0)+9999 FROM Event);
SET @Total += 1;
BEGIN TRY
    INSERT INTO Ticket VALUES (@BadID,@AttendeeID,'General',75,'2027-07-15');
    SET @Fail += 1;
    PRINT 'FAIL: FK-2b Invalid EventID accepted';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547 BEGIN SET @Pass += 1; PRINT 'PASS: FK-2b Invalid EventID rejected'; END
    ELSE BEGIN SET @Fail += 1; PRINT 'FAIL: FK-2b Unexpected error'; END
END CATCH;
SET @Total += 1;
BEGIN TRY
    INSERT INTO Ticket VALUES (@EventID,@AttendeeID,'VIP',200,'2027-07-16');
    SET @Pass += 1;
    PRINT 'PASS: FK-3a Valid AttendeeID accepted';
END TRY
BEGIN CATCH
    SET @Fail += 1;
    PRINT 'FAIL: FK-3a ' + ERROR_MESSAGE();
END CATCH;
SET @BadID = (SELECT ISNULL(MAX(AttendeeID),0)+9999 FROM Attendee);
SET @Total += 1;
BEGIN TRY
    INSERT INTO Ticket VALUES (@EventID,@BadID,'VIP',200,'2027-07-16');
    SET @Fail += 1;
    PRINT 'FAIL: FK-3b Invalid AttendeeID accepted';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547 BEGIN SET @Pass += 1; PRINT 'PASS: FK-3b Invalid AttendeeID rejected'; END
    ELSE BEGIN SET @Fail += 1; PRINT 'FAIL: FK-3b Unexpected error'; END
END CATCH;

SET @Total += 1;
BEGIN TRY
    INSERT INTO VendorBooking VALUES (@EventID,@VendorID,'2027-08-01',2500);
    SET @Pass += 1;
    PRINT 'PASS: FK-4a Valid EventID accepted in VendorBooking';
END TRY
BEGIN CATCH
    SET @Fail += 1;
    PRINT 'FAIL: FK-4a ' + ERROR_MESSAGE();
END CATCH;

SET @BadID = (SELECT ISNULL(MAX(EventID),0)+9999 FROM Event);
SET @Total += 1;
BEGIN TRY
    INSERT INTO VendorBooking VALUES (@BadID,@VendorID,'2027-08-01',2500);
    SET @Fail += 1;
    PRINT 'FAIL: FK-4b Invalid EventID accepted';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547 BEGIN SET @Pass += 1; PRINT 'PASS: FK-4b Invalid EventID rejected'; END
    ELSE BEGIN SET @Fail += 1; PRINT 'FAIL: FK-4b Unexpected error'; END
END CATCH;

SET @Total += 1;
BEGIN TRY
    INSERT INTO VendorBooking VALUES (@EventID,@VendorID,'2027-08-02',1800);
    SET @Pass += 1;
    PRINT 'PASS: FK-5a Valid VendorID accepted';
END TRY
BEGIN CATCH
    SET @Fail += 1;
    PRINT 'FAIL: FK-5a ' + ERROR_MESSAGE();
END CATCH;

SET @BadID = (SELECT ISNULL(MAX(VendorID),0)+9999 FROM Vendor);
SET @Total += 1;
BEGIN TRY
    INSERT INTO VendorBooking VALUES (@EventID,@BadID,'2027-08-02',1800);
    SET @Fail += 1;
    PRINT 'FAIL: FK-5b Invalid VendorID accepted';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547 BEGIN SET @Pass += 1; PRINT 'PASS: FK-5b Invalid VendorID rejected'; END
    ELSE BEGIN SET @Fail += 1; PRINT 'FAIL: FK-5b Unexpected error'; END
END CATCH;
ROLLBACK TRANSACTION;
PRINT '====================================';
PRINT 'TOTAL TESTS: ' + CAST(@Total AS NVARCHAR(10));
PRINT 'PASSED: ' + CAST(@Pass AS NVARCHAR(10));
PRINT 'FAILED: ' + CAST(@Fail AS NVARCHAR(10));
PRINT CASE WHEN @Fail = 0 THEN 'ALL TESTS PASSED' ELSE 'SOME TESTS FAILED' END;
PRINT 'All test data rolled back.';
PRINT '====================================';
GO
