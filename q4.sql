
DROP DATABASE IF EXISTS StreamingService;
CREATE DATABASE StreamingService;
USE StreamingService;


CREATE TABLE Shows (
    ShowID INT PRIMARY KEY,
    Title VARCHAR(100),
    Genre VARCHAR(50),
    ReleaseYear INT
);

CREATE TABLE Subscribers (
    SubscriberID INT AUTO_INCREMENT PRIMARY KEY,
    SubscriberName VARCHAR(100) NOT NULL,
    SubscriptionDate DATE
);

CREATE TABLE WatchHistory (
    HistoryID INT PRIMARY KEY,
    ShowID INT,
    SubscriberID INT,
    WatchTime INT,
    FOREIGN KEY (ShowID) REFERENCES Shows(ShowID),
    FOREIGN KEY (SubscriberID) REFERENCES Subscribers(SubscriberID)
);


INSERT INTO Shows VALUES
(1, 'Stranger Things', 'Sci-Fi', 2016),
(2, 'The Crown', 'Drama', 2016),
(3, 'The Witcher', 'Fantasy', 2019);

INSERT INTO Subscribers (SubscriberName, SubscriptionDate) VALUES
('Emily Clark', '2023-01-10'),
('Chris Adams', '2023-02-15'),
('Jordan Smith', '2023-03-05');

INSERT INTO WatchHistory VALUES
(1, 1, 1, 100),
(2, 1, 2, 10),
(3, 2, 1, 20),
(4, 2, 2, 40),
(5, 2, 3, 10),
(6, 3, 2, 10),
(7, 3, 1, 10);


DELIMITER //
DROP PROCEDURE IF EXISTS SendWatchTimeReport//
CREATE PROCEDURE SendWatchTimeReport()
BEGIN
    -- Create report table
    DROP TEMPORARY TABLE IF EXISTS watch_report;
    CREATE TEMPORARY TABLE watch_report (
        subscriber_id INT,
        subscriber_name VARCHAR(100),
        total_minutes INT,
        shows_count INT
    );
    

    INSERT INTO watch_report
    SELECT 
        s.SubscriberID,
        s.SubscriberName,
        SUM(wh.WatchTime) AS total_minutes,
        COUNT(DISTINCT wh.ShowID) AS shows_count
    FROM Subscribers s
    JOIN WatchHistory wh ON s.SubscriberID = wh.SubscriberID
    GROUP BY s.SubscriberID, s.SubscriberName;
    

    SELECT 
        subscriber_name AS 'Subscriber',
        total_minutes AS 'Total Watch Time (mins)',
        shows_count AS 'Shows Watched'
    FROM watch_report
    ORDER BY total_minutes DESC;
    

    SELECT 
        COUNT(*) AS 'Active Subscribers',
        SUM(total_minutes) AS 'Total Watch Time',
        ROUND(AVG(total_minutes), 2) AS 'Average Minutes'
    FROM watch_report;
END //
DELIMITER ;

CALL SendWatchTimeReport();