DROP DATABASE IF EXISTS PawlogDB;

-- Create the database
CREATE DATABASE IF NOT EXISTS PawlogDB;

-- Use the created database
USE PawlogDB;

-- Create Users table
DROP TABLE IF EXISTS Users;

CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    password VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) NOT NULL,
    profile_picture VARCHAR(255),
	city VARCHAR(50) NOT NULL,
    total_distance DECIMAL(10,2) DEFAULT 0
);

-- Create Dogs table
DROP TABLE IF EXISTS Dogs;
CREATE TABLE Dogs (
    dog_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    name VARCHAR(50) NOT NULL,
    breed VARCHAR(50) NOT NULL,
    age INT NOT NULL,
    weight DECIMAL(5,2) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

-- Create WalkRecords table
DROP TABLE IF EXISTS WalkRecords;
CREATE TABLE WalkRecords (
    walk_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    duration TIME NOT NULL,
    distance DECIMAL(5,2) NOT NULL,
    start_time DATETIME NOT NULL,
    end_time DATETIME NOT NULL,
    route TEXT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- Create Photos table
DROP TABLE IF EXISTS Photos;
CREATE TABLE Photos (
    photo_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    walk_id INT,
    photo_path VARCHAR(255) NOT NULL,
    timestamp DATETIME NOT NULL,
    location VARCHAR(255) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (walk_id) REFERENCES WalkRecords(walk_id) ON DELETE SET NULL
);

-- Create WalkPlans table
DROP TABLE IF EXISTS WalkPlans;
CREATE TABLE WalkPlans (
    plan_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    city VARCHAR(50) NOT NULL,
    location VARCHAR(100) NOT NULL,
    date DATE NOT NULL,
    time TIME NOT NULL,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- Create Notifications table
DROP TABLE IF EXISTS Notifications;
CREATE TABLE Notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    message TEXT NOT NULL,
    timestamp DATETIME NOT NULL,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- Create PlanParticipants table
DROP TABLE IF EXISTS PlanParticipants;
CREATE TABLE PlanParticipants (
    plan_id INT NOT NULL,
    user_id INT NOT NULL,
    FOREIGN KEY (plan_id) REFERENCES WalkPlans(plan_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- Stored Procedure to add a new walk record and update the user's total distance walked
DROP FUNCTION IF EXISTS AddWalkRecord;
DELIMITER //

CREATE PROCEDURE AddWalkRecord (
    IN p_user_id INT,
    IN p_duration TIME,
    IN p_distance DECIMAL(5,2),
    IN p_start_time DATETIME,
    IN p_end_time DATETIME,
    IN p_route TEXT
)
BEGIN
    -- Insert a new walk record
    INSERT INTO WalkRecords (user_id, duration, distance, start_time, end_time, route)
    VALUES (p_user_id, p_duration, p_distance, p_start_time, p_end_time, p_route);

    -- Update the user's total distance walked
    UPDATE Users
    SET total_distance = total_distance + p_distance
    WHERE user_id = p_user_id;
END //

DELIMITER ;

-- Function to calculate the total distance walked by a user
DROP FUNCTION IF EXISTS GetTotalDistanceWalked;

DELIMITER //

CREATE FUNCTION GetTotalDistanceWalked(p_user_id INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE total_distance DECIMAL(10,2);
    
    SELECT SUM(distance) INTO total_distance
    FROM WalkRecords
    WHERE user_id = p_user_id;
    
    RETURN total_distance;
END //

DELIMITER ;

-- Trigger to automatically update the user's total distance walked when a new walk record is added
DROP TRIGGER IF EXISTS UpdateTotalDistance

DELIMITER //

CREATE TRIGGER UpdateTotalDistance
AFTER INSERT ON WalkRecords
FOR EACH ROW
BEGIN
    UPDATE Users
    SET total_distance = total_distance + NEW.distance
    WHERE user_id = NEW.user_id;
END //

DELIMITER ;

-- Trigger to send notification when a user joins a walk plan

DROP TRIGGER IF EXISTS NotifyUserOnJoin;

DELIMITER //

CREATE TRIGGER NotifyUserOnJoin
AFTER INSERT ON PlanParticipants
FOR EACH ROW
BEGIN
    DECLARE plan_creator INT;
    DECLARE join_message TEXT;
    
    -- Get the user who created the plan
    SELECT user_id INTO plan_creator FROM WalkPlans WHERE plan_id = NEW.plan_id;

    -- Check if the plan_creator exists in Users table
    IF (SELECT COUNT(*) FROM Users WHERE user_id = plan_creator) > 0 THEN
        -- Create the join notification message
        SET join_message = CONCAT('User ', NEW.user_id, ' has joined your walk plan ', NEW.plan_id);
        
        -- Insert the notification
        INSERT INTO Notifications (user_id, message, timestamp) VALUES (plan_creator, join_message, NOW());
    END IF;
END //

DELIMITER ;

-- Trigger to send notification when a user quits a walk plan

DROP TRIGGER IF EXISTS NotifyUserOnQuit;
DELIMITER //
CREATE TRIGGER NotifyUserOnQuit
AFTER DELETE ON PlanParticipants
FOR EACH ROW
BEGIN
    DECLARE plan_creator INT;
    DECLARE quit_message TEXT;
    
    -- Get the user who created the plan
    SELECT user_id INTO plan_creator FROM WalkPlans WHERE plan_id = OLD.plan_id;

    -- Check if the plan_creator exists in Users table
    IF (SELECT COUNT(*) FROM Users WHERE user_id = plan_creator) > 0 THEN
        -- Create the quit notification message
        SET quit_message = CONCAT('User ', OLD.user_id, ' has quit your walk plan ', OLD.plan_id);
        
        -- Insert the notification
        INSERT INTO Notifications (user_id, message, timestamp) VALUES (plan_creator, quit_message, NOW());
    END IF;
END //

DELIMITER ;


-- Insert sample data into Users table
INSERT INTO Users (username, email, password, phone_number, profile_picture, city) VALUES
('Alex', 'alex@example.com', 'password123', '1234567890', 'path/to/alex.jpg', 'New York'),
('Sara', 'sara@example.com', 'password456', '0987654321', 'path/to/sara.jpg', 'San Francisco'),
('John', 'john@example.com', 'password789', '5555555555', 'path/to/john.jpg', 'New York'),
('Jane', 'jane@example.com', 'password321', '6666666666', 'path/to/jane.jpg', 'Los Angeles');

-- Insert sample data into Dogs table
INSERT INTO Dogs (user_id, name, breed, age, weight) VALUES
(1, 'Rex', 'Labrador', 5, 30.5),
(1, 'Buddy', 'Beagle', 3, 20.0),
(2, 'Bella', 'Poodle', 4, 15.5),
(3, 'Charlie', 'Golden Retriever', 2, 25.0),
(4, 'Lucy', 'Bulldog', 6, 23.0);

-- Insert sample data into WalkRecords table
INSERT INTO WalkRecords (user_id, duration, distance, start_time, end_time, route) VALUES
(1, '00:30:00', 2.5, '2024-05-01 08:00:00', '2024-05-01 08:30:00', 'Park route'),
(1, '01:00:00', 5.0, '2024-06-02 09:00:00', '2024-06-02 10:00:00', 'City route'),
(2, '00:45:00', 3.0, '2024-06-01 07:30:00', '2024-06-01 08:15:00', 'Beach route'),
(3, '01:15:00', 4.5, '2024-06-03 10:00:00', '2024-06-03 11:15:00', 'Trail route'),
(4, '00:20:00', 1.0, '2024-06-01 06:00:00', '2024-06-01 06:20:00', 'Neighborhood route');

-- Insert sample data into Photos table
INSERT INTO Photos (user_id, walk_id, photo_path, timestamp, location) VALUES
(1, 1, 'path/to/photo1.jpg', '2024-06-01 08:15:00', 'Park'),
(1, 2, 'path/to/photo2.jpg', '2024-06-02 09:30:00', 'City'),
(2, 3, 'path/to/photo3.jpg', '2024-06-01 07:45:00', 'Beach'),
(3, 4, 'path/to/photo4.jpg', '2024-06-03 10:30:00', 'Trail'),
(4, NULL, 'path/to/photo5.jpg', '2024-06-01 06:10:00', 'Home');

-- Insert sample data into WalkPlans table
INSERT INTO WalkPlans (user_id, city, location, date, time) VALUES
(1, 'New York', 'Central Park', '2024-06-10', '10:00:00'),
(2, 'San Francisco', 'Golden Gate Park', '2024-06-11', '09:00:00'),
(3, 'New York', 'Prospect Park', '2024-06-12', '08:00:00'),
(4, 'Los Angeles', 'Griffith Park', '2024-06-13', '07:00:00');

-- Insert sample data into Notifications table
INSERT INTO Notifications (user_id, message, timestamp) VALUES
(1, 'You have an upcoming walk at 10:00 AM!', '2024-06-09 08:00:00'),
(2, 'Golden Gate Park walk tomorrow at 9:00 AM.', '2024-06-10 07:00:00'),
(3, 'Prospect Park walk tomorrow at 8:00 AM.', '2024-06-11 07:00:00'),
(4, 'Griffith Park walk tomorrow at 7:00 AM.', '2024-06-12 07:00:00');

-- Insert sample data into PlanParticipants table
INSERT INTO PlanParticipants (plan_id, user_id) VALUES
(1, 1),
(1, 3),
(2, 2),
(3, 3),
(4, 4);
