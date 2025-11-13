use PawlogDB;


-- Query 1: Retrieve all walk records for a user along with photos taken during those walks.
-- This query uses a LEFT JOIN to include all walk records even if no photos are associated with them.
SELECT wr.walk_id, wr.duration, wr.distance, wr.start_time, wr.end_time, p.photo_id, p.photo_path
FROM WalkRecords wr
LEFT JOIN Photos p ON wr.walk_id = p.walk_id
WHERE wr.user_id = 1;



-- Query 2: Retrieve all walk plans in a specific city along with participants.
-- This query uses multiple JOINs to fetch walk plans and their participants' user id.
SELECT wp.plan_id, wp.city, wp.location, wp.date, wp.time, u.username
FROM WalkPlans wp
JOIN PlanParticipants pp ON wp.plan_id = pp.plan_id
JOIN Users u ON pp.user_id = u.user_id
WHERE wp.city = 'New York';



-- Query 3: Calculate the total distance walked by a user in a specific year and month.
-- This query calculates the sum of distances walked by a user filtered by a specific month.
SELECT user_id, SUM(distance) AS total_distance
FROM WalkRecords
WHERE user_id = 1
  AND DATE_FORMAT(start_time, '%Y-%m') = '2024-06';



-- Query 4: Retrieve walk records with the highest average distance per month.
-- This query uses a subquery to calculate the average distance per month and then retrieves the records with the highest average.
SELECT user_id, month, MAX(avg_distance) AS highest_avg_monthly_distance
FROM (
    SELECT user_id, DATE_FORMAT(start_time, '%Y-%m') AS month, AVG(distance) AS avg_distance
    FROM WalkRecords
    GROUP BY user_id, month
) AS monthly_averages
GROUP BY user_id, month;



-- Query 5: Retrieve the total number of dogs owned by users in each city.
-- This query joins Users and Dogs tables and groups the results by city to count the total number of dogs.
SELECT u.city, COUNT(d.dog_id) AS total_dogs
FROM Users u
JOIN Dogs d ON u.user_id = d.user_id
GROUP BY u.city;



-- Query 6: Retrieve all notifications for a user.
-- This query fetches all notifications for a user from the Notifications table.
SELECT notification_id, message, timestamp
FROM Notifications
WHERE user_id = 1;



-- Query 7: Test if a notication is received when a user joins other user's walk plan

-- Step 1: Add a participant to a walk plan
INSERT INTO PlanParticipants (plan_id, user_id) VALUES (2, 1);

-- Step 2: Retrieve all notifications for the user who created the walk plan (user_id = 2)
SELECT notification_id, message, timestamp
FROM Notifications
WHERE user_id = 2;



-- Query 8: Test if a notication is received when a user quits other user's walk plan

-- Step 1: Remove a participant from a walk plan
DELETE FROM PlanParticipants WHERE plan_id = 2 AND user_id = 1;

-- Step 2: Retrieve all notifications for the user who created the walk plan (user_id = 2)
SELECT notification_id, message, timestamp
FROM Notifications
WHERE user_id = 2;

