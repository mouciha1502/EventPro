-- ============================================================================
-- Project      : EventPro - Event Management Platform
-- Organization : Skyline Events Collective
-- Sprint       : Sprint 1 - Database
-- Script       : 03_insert_sample_data.sql
-- Purpose      : Seeds realistic sample data into all six tables using a
--                deterministic, idempotent strategy (no manual IDENTITY_INSERT
--                and safe to rerun without creating duplicate records).
--
-- Seeded row counts (minimums required in parentheses):
--   Venue         :  10 rows (min 10)
--   Event         :  12 rows (min 10)
--   Attendee      :  25 rows (min 10)
--   Ticket        : 220 rows (min 200)
--   Vendor        :  12 rows (min 10)
--   VendorBooking :  18 rows (min 10)
--
-- Target DBMS  : Microsoft SQL Server
-- ============================================================================

USE EventProDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- ------------------------------------------------------------------------
    -- 1. Seed Venue (10 rows)
    -- ------------------------------------------------------------------------
    DECLARE @SeedVenues TABLE (
        VenueName  NVARCHAR(100) NOT NULL,
        City       NVARCHAR(50)  NOT NULL,
        Capacity   INT           NOT NULL
    );

    INSERT INTO @SeedVenues (VenueName, City, Capacity)
    VALUES
        (N'Starlight Amphitheater',     N'Austin',        5000),
        (N'Harborfront Convention Hub', N'Seattle',       3200),
        (N'Metropolitan Grand Hall',    N'Chicago',       2500),
        (N'Redwood Pavilion',           N'San Francisco', 1800),
        (N'Beacon Soundstage',          N'Boston',        1200),
        (N'Silverado Arena',            N'Denver',        6500),
        (N'Oceanview Cultural Center',  N'Miami',         2200),
        (N'Peachtree Festival Grounds', N'Atlanta',       8000),
        (N'Cumberland Music Hall',      N'Nashville',     1600),
        (N'Horizon Arts Complex',       N'New York',      4000);

    INSERT INTO dbo.Venue (VenueName, City, Capacity)
    SELECT s.VenueName, s.City, s.Capacity
    FROM @SeedVenues s
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.Venue v
        WHERE v.VenueName = s.VenueName
          AND v.City      = s.City
    );

    DECLARE @VenuesInserted INT = @@ROWCOUNT;
    PRINT 'Venue rows inserted: ' + CAST(@VenuesInserted AS NVARCHAR(10));

    -- ------------------------------------------------------------------------
    -- 2. Seed Event (12 rows; natural lookup to VenueID)
    -- ------------------------------------------------------------------------
    DECLARE @SeedEvents TABLE (
        SeqNo      INT           NOT NULL PRIMARY KEY,
        EventName  NVARCHAR(150) NOT NULL,
        VenueName  NVARCHAR(100) NOT NULL,
        City       NVARCHAR(50)  NOT NULL,
        EventDate  DATETIME2     NOT NULL,
        Status     NVARCHAR(20)  NOT NULL
    );

    INSERT INTO @SeedEvents (SeqNo, EventName, VenueName, City, EventDate, Status)
    VALUES
        ( 1, N'Summer Sonic Wave Concert',         N'Starlight Amphitheater',     N'Austin',        '2026-08-15T19:00:00', N'Completed'),
        ( 2, N'Cloud & AI Developers Summit',      N'Harborfront Convention Hub', N'Seattle',       '2026-09-10T09:00:00', N'Completed'),
        ( 3, N'Autumn Indie Folk Night',           N'Cumberland Music Hall',      N'Nashville',     '2026-10-03T18:30:00', N'Completed'),
        ( 4, N'Great Lakes Food & Jazz Festival',  N'Metropolitan Grand Hall',    N'Chicago',       '2026-10-24T12:00:00', N'Completed'),
        ( 5, N'Bay Area Design Conference',        N'Redwood Pavilion',           N'San Francisco', '2026-11-12T09:30:00', N'Completed'),
        ( 6, N'Winter Acoustic Gala',              N'Beacon Soundstage',          N'Boston',        '2027-01-16T19:30:00', N'Scheduled'),
        ( 7, N'Rocky Mountain Electronic Fest',    N'Silverado Arena',            N'Denver',        '2027-02-06T17:00:00', N'Cancelled'),
        ( 8, N'Coastal Wellness & Music Retreat',  N'Oceanview Cultural Center',  N'Miami',         '2027-02-20T10:00:00', N'Scheduled'),
        ( 9, N'Spring Community Arts Carnival',    N'Peachtree Festival Grounds', N'Atlanta',       '2027-03-14T11:00:00', N'Scheduled'),
        (10, N'Global Startup Showcase 2027',      N'Horizon Arts Complex',       N'New York',      '2027-04-08T09:00:00', N'Scheduled'),
        (11, N'Lone Star Country Revival',         N'Starlight Amphitheater',     N'Austin',        '2027-05-01T18:00:00', N'Scheduled'),
        (12, N'Pacific Gaming & Creator Expo',     N'Harborfront Convention Hub', N'Seattle',       '2027-05-22T10:00:00', N'Scheduled');

    INSERT INTO dbo.Event (EventName, VenueID, EventDate, TicketsSold, Status)
    SELECT s.EventName, v.VenueID, s.EventDate, 0, s.Status
    FROM @SeedEvents s
    INNER JOIN dbo.Venue v
        ON v.VenueName = s.VenueName
       AND v.City      = s.City
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.Event e
        WHERE e.EventName = s.EventName
          AND e.VenueID   = v.VenueID
          AND e.EventDate = s.EventDate
    );

    DECLARE @EventsInserted INT = @@ROWCOUNT;
    PRINT 'Event rows inserted: ' + CAST(@EventsInserted AS NVARCHAR(10));

    -- ------------------------------------------------------------------------
    -- 3. Seed Attendee (25 rows; Email is UNIQUE)
    -- ------------------------------------------------------------------------
    DECLARE @SeedAttendees TABLE (
        SeqNo      INT           NOT NULL PRIMARY KEY,
        FirstName  NVARCHAR(50)  NOT NULL,
        LastName   NVARCHAR(50)  NOT NULL,
        Email      NVARCHAR(100) NOT NULL
    );

    INSERT INTO @SeedAttendees (SeqNo, FirstName, LastName, Email)
    VALUES
        ( 1, N'Aarav',     N'Patel',      N'aarav.patel@example.com'),
        ( 2, N'Maya',      N'Lin',        N'maya.lin@example.com'),
        ( 3, N'Lucas',     N'Bennett',    N'lucas.bennett@example.com'),
        ( 4, N'Priya',     N'Nair',       N'priya.nair@example.com'),
        ( 5, N'Daniel',    N'Brooks',     N'daniel.brooks@example.com'),
        ( 6, N'Sofia',     N'Morales',    N'sofia.morales@example.com'),
        ( 7, N'Ethan',     N'Carter',     N'ethan.carter@example.com'),
        ( 8, N'Ananya',    N'Sharma',     N'ananya.sharma@example.com'),
        ( 9, N'Noah',      N'Rivera',     N'noah.rivera@example.com'),
        (10, N'Hannah',    N'Kim',        N'hannah.kim@example.com'),
        (11, N'Liam',      N'OConnor',    N'liam.oconnor@example.com'),
        (12, N'Zoe',       N'Foster',     N'zoe.foster@example.com'),
        (13, N'Rohan',     N'Mehta',      N'rohan.mehta@example.com'),
        (14, N'Claire',    N'Hughes',     N'claire.hughes@example.com'),
        (15, N'Mateo',     N'Silva',      N'mateo.silva@example.com'),
        (16, N'Olivia',    N'Reed',       N'olivia.reed@example.com'),
        (17, N'Vikram',    N'Reddy',      N'vikram.reddy@example.com'),
        (18, N'Grace',     N'Park',       N'grace.park@example.com'),
        (19, N'Samuel',    N'Grant',      N'samuel.grant@example.com'),
        (20, N'Nisha',     N'Verma',      N'nisha.verma@example.com'),
        (21, N'Benjamin',  N'Hayes',      N'benjamin.hayes@example.com'),
        (22, N'Amara',     N'Okafor',     N'amara.okafor@example.com'),
        (23, N'Caleb',     N'Turner',     N'caleb.turner@example.com'),
        (24, N'Elena',     N'Popov',      N'elena.popov@example.com'),
        (25, N'Marcus',    N'Coleman',    N'marcus.coleman@example.com');

    INSERT INTO dbo.Attendee (FirstName, LastName, Email)
    SELECT s.FirstName, s.LastName, s.Email
    FROM @SeedAttendees s
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.Attendee a
        WHERE a.Email = s.Email
    );

    DECLARE @AttendeesInserted INT = @@ROWCOUNT;
    PRINT 'Attendee rows inserted: ' + CAST(@AttendeesInserted AS NVARCHAR(10));

    -- ------------------------------------------------------------------------
    -- 4. Seed Vendor (12 rows)
    -- ------------------------------------------------------------------------
    DECLARE @SeedVendors TABLE (
        VendorName   NVARCHAR(100) NOT NULL,
        ServiceType  NVARCHAR(50)  NOT NULL
    );

    INSERT INTO @SeedVendors (VendorName, ServiceType)
    VALUES
        (N'PulseLine Audio & Lighting',    N'Audio & Lighting'),
        (N'Harvest Table Catering',        N'Catering'),
        (N'Aegis Event Security',          N'Security'),
        (N'Apex Stage & Rigging',          N'Stage Design'),
        (N'Aperture Live Media',           N'Photography & Video'),
        (N'GreenLoop Waste Solutions',     N'Sanitation & Recycling'),
        (N'Metro Shuttle Logistics',       N'Transportation'),
        (N'ClearWave Fiber Networks',      N'Event Wi-Fi & AV'),
        (N'Skyline Tent & Rentals',        N'Equipment Rental'),
        (N'VitalAid On-Site Medical',      N'Medical Services'),
        (N'Artisan Brew & Coffee Co.',     N'Beverage Service'),
        (N'Beacon Signage Studio',         N'Branding & Signage');

    INSERT INTO dbo.Vendor (VendorName, ServiceType)
    SELECT s.VendorName, s.ServiceType
    FROM @SeedVendors s
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.Vendor v
        WHERE v.VendorName  = s.VendorName
          AND v.ServiceType = s.ServiceType
    );

    DECLARE @VendorsInserted INT = @@ROWCOUNT;
    PRINT 'Vendor rows inserted: ' + CAST(@VendorsInserted AS NVARCHAR(10));

    -- ------------------------------------------------------------------------
    -- 5. Seed VendorBooking (18 rows; natural lookups to EventID & VendorID)
    -- ------------------------------------------------------------------------
    DECLARE @SeedBookings TABLE (
        EventName    NVARCHAR(150) NOT NULL,
        VendorName   NVARCHAR(100) NOT NULL,
        BookingDate  DATE          NOT NULL,
        Cost         DECIMAL(10,2) NOT NULL
    );

    INSERT INTO @SeedBookings (EventName, VendorName, BookingDate, Cost)
    VALUES
        (N'Summer Sonic Wave Concert',        N'PulseLine Audio & Lighting',  '2026-08-15', 14500.00),
        (N'Summer Sonic Wave Concert',        N'Aegis Event Security',        '2026-08-15',  8200.00),
        (N'Summer Sonic Wave Concert',        N'Apex Stage & Rigging',        '2026-08-14', 11000.00),
        (N'Cloud & AI Developers Summit',     N'Harvest Table Catering',      '2026-09-10', 18500.00),
        (N'Cloud & AI Developers Summit',     N'ClearWave Fiber Networks',    '2026-09-09',  6400.00),
        (N'Autumn Indie Folk Night',          N'PulseLine Audio & Lighting',  '2026-10-03',  5800.00),
        (N'Great Lakes Food & Jazz Festival', N'Skyline Tent & Rentals',      '2026-10-23',  7900.00),
        (N'Great Lakes Food & Jazz Festival', N'GreenLoop Waste Solutions',   '2026-10-24',  3100.00),
        (N'Bay Area Design Conference',       N'Artisan Brew & Coffee Co.',   '2026-11-12',  4250.00),
        (N'Bay Area Design Conference',       N'Aperture Live Media',         '2026-11-12',  5500.00),
        (N'Winter Acoustic Gala',             N'Harvest Table Catering',      '2027-01-16',  9600.00),
        (N'Rocky Mountain Electronic Fest',   N'VitalAid On-Site Medical',    '2027-02-06',  4800.00),
        (N'Coastal Wellness & Music Retreat', N'Beacon Signage Studio',       '2027-02-19',  3700.00),
        (N'Spring Community Arts Carnival',   N'Metro Shuttle Logistics',     '2027-03-14',  6200.00),
        (N'Spring Community Arts Carnival',   N'Aegis Event Security',        '2027-03-14',  5400.00),
        (N'Global Startup Showcase 2027',     N'ClearWave Fiber Networks',    '2027-04-07',  7200.00),
        (N'Lone Star Country Revival',        N'Apex Stage & Rigging',        '2027-04-30', 12400.00),
        (N'Pacific Gaming & Creator Expo',    N'Aperture Live Media',         '2027-05-22',  8100.00);

    INSERT INTO dbo.VendorBooking (EventID, VendorID, BookingDate, Cost)
    SELECT e.EventID, v.VendorID, s.BookingDate, s.Cost
    FROM @SeedBookings s
    INNER JOIN dbo.Event e
        ON e.EventName = s.EventName
    INNER JOIN dbo.Vendor v
        ON v.VendorName = s.VendorName
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.VendorBooking vb
        WHERE vb.EventID     = e.EventID
          AND vb.VendorID    = v.VendorID
          AND vb.BookingDate = s.BookingDate
    );

    DECLARE @BookingsInserted INT = @@ROWCOUNT;
    PRINT 'VendorBooking rows inserted: ' + CAST(@BookingsInserted AS NVARCHAR(10));

    -- ------------------------------------------------------------------------
    -- 6. Seed Ticket (220 rows; deterministic generation across all 12 events
    --    and all 25 attendees with unique PurchaseDate per ticket for safe
    --    reruns without duplicates)
    -- ------------------------------------------------------------------------
    ;WITH Ones AS (
        SELECT n FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) v(n)
    ),
    Numbers AS (
        SELECT TOP (220)
            ROW_NUMBER() OVER (ORDER BY h.n, t.n, o.n) AS TicketSeq
        FROM Ones h
        CROSS JOIN Ones t
        CROSS JOIN Ones o
        ORDER BY h.n, t.n, o.n
    ),
    TicketSeed AS (
        SELECT
            n.TicketSeq,
            se.EventName,
            se.EventDate,
            sa.Email AS AttendeeEmail,
            CASE
                WHEN n.TicketSeq % 20 = 0 THEN N'Complimentary'
                WHEN n.TicketSeq % 5  = 0 THEN N'VIP'
                WHEN n.TicketSeq % 4  = 0 THEN N'Early Bird'
                WHEN n.TicketSeq % 3  = 0 THEN N'Student'
                ELSE N'General Admission'
            END AS TicketType,
            CAST(
                CASE
                    WHEN n.TicketSeq % 20 = 0 THEN 0.00
                    WHEN n.TicketSeq % 5  = 0 THEN 249.00 + (((n.TicketSeq - 1) % 12) * 15.00)
                    WHEN n.TicketSeq % 4  = 0 THEN 55.00  + (((n.TicketSeq - 1) % 12) * 4.00)
                    WHEN n.TicketSeq % 3  = 0 THEN 35.00  + (((n.TicketSeq - 1) % 12) * 2.50)
                    ELSE 79.00 + (((n.TicketSeq - 1) % 12) * 5.00)
                END
            AS DECIMAL(10,2)) AS Price,
            DATEADD(
                MINUTE,
                -(n.TicketSeq * 7),
                DATEADD(DAY, -((n.TicketSeq % 45) + 1), se.EventDate)
            ) AS PurchaseDate
        FROM Numbers n
        INNER JOIN @SeedEvents se
            ON se.SeqNo = ((n.TicketSeq - 1) % 12) + 1
        INNER JOIN @SeedAttendees sa
            ON sa.SeqNo = ((n.TicketSeq * 3 - 1) % 25) + 1
    )
    INSERT INTO dbo.Ticket (EventID, AttendeeID, TicketType, Price, PurchaseDate)
    SELECT e.EventID, a.AttendeeID, ts.TicketType, ts.Price, ts.PurchaseDate
    FROM TicketSeed ts
    INNER JOIN dbo.Event e
        ON e.EventName = ts.EventName
       AND e.EventDate = ts.EventDate
    INNER JOIN dbo.Attendee a
        ON a.Email = ts.AttendeeEmail
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.Ticket t
        WHERE t.EventID      = e.EventID
          AND t.AttendeeID   = a.AttendeeID
          AND t.TicketType   = ts.TicketType
          AND t.Price        = ts.Price
          AND t.PurchaseDate = ts.PurchaseDate
    );

    DECLARE @TicketsInserted INT = @@ROWCOUNT;
    PRINT 'Ticket rows inserted: ' + CAST(@TicketsInserted AS NVARCHAR(10));

    -- ------------------------------------------------------------------------
    -- 7. Synchronize Event.TicketsSold for the seeded events to match Ticket
    -- ------------------------------------------------------------------------
    UPDATE e
    SET e.TicketsSold = tc.TicketCount
    FROM dbo.Event e
    INNER JOIN @SeedEvents se
        ON se.EventName = e.EventName
       AND se.EventDate = e.EventDate
    INNER JOIN (
        SELECT EventID, COUNT(*) AS TicketCount
        FROM dbo.Ticket
        GROUP BY EventID
    ) tc
        ON tc.EventID = e.EventID
    WHERE e.TicketsSold <> tc.TicketCount;

    DECLARE @EventsUpdated INT = @@ROWCOUNT;
    PRINT 'Event TicketsSold counts synchronized: ' + CAST(@EventsUpdated AS NVARCHAR(10));

    COMMIT TRANSACTION;
    PRINT 'Sample data seeding completed successfully.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT 'ERROR during sample data seeding: ' + ERROR_MESSAGE();
    THROW;
END CATCH;
GO
