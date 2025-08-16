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
CREATE PROCEDURE AddSubscriberIfNotExists(IN subName VARCHAR(100))
BEGIN
    
    IF subName IS NULL OR TRIM(subName) = '' THEN
        SELECT 'ERROR: Name cannot be empty' AS Result;
    ELSE
        
        IF EXISTS (SELECT 1 FROM Subscribers WHERE SubscriberName = subName) THEN
            SELECT CONCAT('ERROR: "', subName, '" already exists') AS Result;
        ELSE
            
            INSERT INTO Subscribers (SubscriberName, SubscriptionDate)
            VALUES (TRIM(subName), CURDATE());
            
            
            SELECT CONCAT('SUCCESS: Added "', TRIM(subName), '"') AS Result;
        END IF;
    END IF;
END //
DELIMITER ;

CALL AddSubscriberIfNotExists('Alex Johnson');
CALL AddSubscriberIfNotExists('');
