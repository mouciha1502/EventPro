USE EventProDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO Venue (VenueName, City, Capacity)
    SELECT v.VenueName, v.City, v.Capacity
    FROM (VALUES
        ('Kovai Convention Hall', 'Coimbatore', 1000),
        ('Chennai Trade Centre', 'Chennai', 2000),
        ('Madurai Royal Hall', 'Madurai', 800),
        ('Grand Kochi Arena', 'Kochi', 1500),
        ('Bengaluru Palace Grounds', 'Bengaluru', 3000),
        ('Marina Bay Convention Centre', 'Singapore', 2500)
    ) v(VenueName, City, Capacity)
    WHERE NOT EXISTS (
        SELECT 1 FROM Venue x WHERE x.VenueName = v.VenueName
    );

    INSERT INTO Attendee (FirstName, LastName, Email)
    SELECT a.FirstName, a.LastName, a.Email
    FROM (VALUES
        ('Moucihasri', 'TN', 'moucihasri@gmail.com'),
        ('Arun', 'Kumar', 'arun@gmail.com'),
        ('Priya', 'Devi', 'priya@gmail.com'),
        ('Karthik', 'Raja', 'karthik@gmail.com'),
        ('Meera', 'Krishnan', 'meera@gmail.com'),
        ('Rahul', 'Sharma', 'rahul@gmail.com')
    ) a(FirstName, LastName, Email)
    WHERE NOT EXISTS (
        SELECT 1 FROM Attendee x WHERE x.Email = a.Email
    );

    INSERT INTO Vendor (VendorName, ServiceType)
    SELECT v.VendorName, v.ServiceType
    FROM (VALUES
        ('Kovai Sound Solutions', 'Sound'),
        ('Chennai Food Services', 'Catering'),
        ('Kerala Event Security', 'Security'),
        ('South Stage Designers', 'Decoration'),
        ('Global Media Works', 'Photography'),
        ('City Travel Logistics', 'Transportation')
    ) v(VendorName, ServiceType)
    WHERE NOT EXISTS (
        SELECT 1 FROM Vendor x WHERE x.VendorName = v.VendorName
    );

    INSERT INTO Event
        (EventName, VenueID, EventDate, TicketsSold, Status)
    SELECT
        e.EventName,
        v.VenueID,
        e.EventDate,
        0,
        'Scheduled'
    FROM (VALUES
        ('AI Tech Summit', 'Kovai Convention Hall', '2027-01-15'),
        ('Music Festival', 'Chennai Trade Centre', '2027-02-10'),
        ('Cultural Fest', 'Madurai Royal Hall', '2027-03-05'),
        ('Business Expo', 'Grand Kochi Arena', '2027-04-12'),
        ('Startup Conference', 'Bengaluru Palace Grounds', '2027-05-20'),
        ('Global Innovation Meet', 'Marina Bay Convention Centre', '2027-06-18')
    ) e(EventName, VenueName, EventDate)
    INNER JOIN Venue v ON v.VenueName = e.VenueName
    WHERE NOT EXISTS (
        SELECT 1
        FROM Event x
        WHERE x.EventName = e.EventName
          AND x.VenueID = v.VenueID
    );

    INSERT INTO VendorBooking (EventID, VendorID, BookingDate, Cost)
    SELECT
        e.EventID,
        v.VendorID,
        b.BookingDate,
        b.Cost
    FROM (VALUES
        ('AI Tech Summit', 'Kovai Sound Solutions', '2027-01-01', 15000),
        ('Music Festival', 'Chennai Food Services', '2027-02-01', 20000),
        ('Cultural Fest', 'Kerala Event Security', '2027-02-20', 12000),
        ('Business Expo', 'South Stage Designers', '2027-04-01', 18000),
        ('Startup Conference', 'Global Media Works', '2027-05-01', 10000),
        ('Global Innovation Meet', 'City Travel Logistics', '2027-06-01', 25000)
    ) b(EventName, VendorName, BookingDate, Cost)
    INNER JOIN Event e ON e.EventName = b.EventName
    INNER JOIN Vendor v ON v.VendorName = b.VendorName
    WHERE NOT EXISTS (
        SELECT 1
        FROM VendorBooking x
        WHERE x.EventID = e.EventID
          AND x.VendorID = v.VendorID
    );

    ;WITH Numbers AS (
        SELECT TOP (220)
            ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS TicketNo
        FROM (VALUES
            (1),(2),(3),(4),(5),(6),(7),(8),(9),(10)
        ) a(n)
        CROSS JOIN (VALUES
            (1),(2),(3),(4),(5),(6),(7),(8),(9),(10)
        ) b(n)
        CROSS JOIN (VALUES
            (1),(2),(3)
        ) c(n)
    ),
    EventList AS (
        SELECT
            EventID,
            EventDate,
            ROW_NUMBER() OVER (ORDER BY EventID) AS RowNo
        FROM Event
        WHERE EventName IN (
            'AI Tech Summit',
            'Music Festival',
            'Cultural Fest',
            'Business Expo',
            'Startup Conference',
            'Global Innovation Meet'
        )
    ),
    AttendeeList AS (
        SELECT
            AttendeeID,
            ROW_NUMBER() OVER (ORDER BY AttendeeID) AS RowNo
        FROM Attendee
        WHERE Email IN (
            'moucihasri@gmail.com',
            'arun@gmail.com',
            'priya@gmail.com',
            'karthik@gmail.com',
            'meera@gmail.com',
            'rahul@gmail.com'
        )
    ),
    TicketData AS (
        SELECT
            e.EventID,
            a.AttendeeID,
            CASE
                WHEN n.TicketNo % 3 = 0 THEN 'VIP'
                WHEN n.TicketNo % 3 = 1 THEN 'Regular'
                ELSE 'Premium'
            END AS TicketType,
            CAST(100 + ((n.TicketNo % 10) * 25) AS DECIMAL(10,2)) AS Price,
            DATEADD(MINUTE, -n.TicketNo, e.EventDate) AS PurchaseDate
        FROM Numbers n
        INNER JOIN EventList e
            ON e.RowNo = ((n.TicketNo - 1) % 6) + 1
        INNER JOIN AttendeeList a
            ON a.RowNo = ((n.TicketNo - 1) % 6) + 1
    )
    INSERT INTO Ticket
        (EventID, AttendeeID, TicketType, Price, PurchaseDate)
    SELECT
        t.EventID,
        t.AttendeeID,
        t.TicketType,
        t.Price,
        t.PurchaseDate
    FROM TicketData t
    WHERE NOT EXISTS (
        SELECT 1
        FROM Ticket x
        WHERE x.EventID = t.EventID
          AND x.AttendeeID = t.AttendeeID
          AND x.PurchaseDate = t.PurchaseDate
    );

    UPDATE e
    SET e.TicketsSold = (
        SELECT COUNT(*)
        FROM Ticket t
        WHERE t.EventID = e.EventID
    )
    FROM Event e;

    COMMIT TRANSACTION;

    PRINT 'Sample data inserted successfully.';
    PRINT '220 tickets generated.';

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT ERROR_MESSAGE();
    THROW;
END CATCH;
GO

   
