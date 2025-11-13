# Dog Walk App - Pawlog Database Project


## Project Overview

Pawlog is an app designed to enhance the lives of dog owners and their furry companions by providing various features to manage their dog's walking activities, photos, and social interactions. This project involves designing and building a database to support the functionalities of Pawlog and demonstrating its utility through multiple SQL queries.

## Database Design

### Tables

1. **Users**
    - `user_id` (Primary Key)
    - `username`
    - `email`
    - `password`
    - `phone_number`
    - `profile_picture`
    - `total_distance` (default 0)

2. **Dogs**
    - `dog_id` (Primary Key)
    - `user_id` (Foreign Key referencing Users)
    - `name`
    - `breed`
    - `age`
    - `weight`

3. **WalkRecords**
    - `walk_id` (Primary Key)
    - `user_id` (Foreign Key referencing Users)
    - `duration`
    - `distance`
    - `start_time`
    - `end_time`
    - `route`

4. **Photos**
    - `photo_id` (Primary Key)
    - `user_id` (Foreign Key referencing Users)
    - `walk_id` (Foreign Key referencing WalkRecords)
    - `photo_path`
    - `timestamp`
    - `location`

5. **WalkPlans**
    - `plan_id` (Primary Key)
    - `user_id` (Foreign Key referencing Users)
    - `city`
    - `location`
    - `date`
    - `time`

6. **Notifications**
    - `notification_id` (Primary Key)
    - `user_id` (Foreign Key referencing Users)
    - `message`
    - `timestamp`

7. **PlanParticipants**
    - `plan_id` (Foreign Key referencing WalkPlans)
    - `user_id` (Foreign Key referencing Users)

## Deliverables

1. **groupXX_backup.sql**
    - A backup of the database containing the database DDL and any insert statements necessary to fully restore the database.

2. **groupXX_queries.sql**
    - SQL queries that demonstrate the functionality of the database. The queries are reasonably complex and interesting, requiring subqueries and/or joins.

## Conclusion

This project provides a comprehensive database design for the Pawlog app, supporting various features to manage dog walking activities, photos, and social interactions. The included SQL queries demonstrate the database's functionality and complexity, fulfilling the project's requirements.
