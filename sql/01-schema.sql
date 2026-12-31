-- The database and three tables built in the lab.
CREATE DATABASE one_percent;
USE one_percent;

CREATE TABLE coffee_table (id INT, name VARCHAR(255), region VARCHAR(255), roast VARCHAR(255));

CREATE TABLE customer_name (id INT, first_name VARCHAR(255), last_name VARCHAR(255), origin VARCHAR(255), age INT, alias VARCHAR(255));

-- coffee and customer hold the ids from the two tables above.
CREATE TABLE customer_order (orders VARCHAR(10), coffee INT, customer INT);
