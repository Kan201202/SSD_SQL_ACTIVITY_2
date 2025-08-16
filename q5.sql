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
DROP PROCEDURE IF EXISTS PrintAllSubscribersWatchHistory//
CREATE PROCEDURE PrintAllSubscribersWatchHistory()
BEGIN
    
    DROP TEMPORARY TABLE IF EXISTS all_watch_history;
    CREATE TEMPORARY TABLE all_watch_history (
        subscriber_name VARCHAR(100),
        show_title VARCHAR(100),
        genre VARCHAR(50),
        watch_time INT,
        display_order INT
    );
    

    INSERT INTO all_watch_history
    SELECT 
        s.SubscriberName,
        sh.Title,
        sh.Genre,
        wh.WatchTime,
        s.SubscriberID AS display_order
    FROM Subscribers s
    JOIN WatchHistory wh ON s.SubscriberID = wh.SubscriberID
    JOIN Shows sh ON wh.ShowID = sh.ShowID
    ORDER BY s.SubscriberID, wh.HistoryID;
    

    SELECT 
        subscriber_name AS 'Subscriber',
        show_title AS 'Show Title', 
        genre AS 'Genre',
        watch_time AS 'Minutes Watched'
    FROM all_watch_history
    ORDER BY display_order, show_title;
    
    SELECT 
        COUNT(DISTINCT subscriber_name) AS 'Total Subscribers',
        COUNT(*) AS 'Total Viewing Records',
        SUM(watch_time) AS 'Total Minutes Watched'
    FROM all_watch_history;
END //
DELIMITER ;


CALL PrintAllSubscribersWatchHistory();