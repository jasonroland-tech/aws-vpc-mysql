-- Practice data, as it looked at the end of the lab. No real people.
USE one_percent;

INSERT INTO coffee_table VALUES (1, 'default route', 'Ethiopia', 'light');
INSERT INTO coffee_table VALUES (2, 'docker run', 'Mexico', 'medium');
INSERT INTO coffee_table VALUES (3, 'helpdesk', 'Honduras', 'medium');
INSERT INTO coffee_table VALUES (4, 'on-call', 'Peru', 'dark');
INSERT INTO coffee_table VALUES (5, 'ifconfig', 'Tanzania', 'med-dark');
INSERT INTO coffee_table VALUES (6, 'traceroute', 'Bali', 'med-dark');

-- WHERE keeps this to one row. Without it, every row would change.
UPDATE coffee_table SET roast = 'blonde' WHERE id = 5;

INSERT INTO customer_name VALUES (1, 'thor', 'odinson', 'asgard', 1500, 'strongest avenger');
INSERT INTO customer_name VALUES (2, 'Clint', 'Barton', 'Earth', 35, 'hawkeye');
INSERT INTO customer_name VALUES (3, 'Tony', 'Stark', 'Earth', 52, 'iron man');
INSERT INTO customer_name VALUES (4, 'Peter', 'Parker', 'Earth', 17, 'spiderman');
INSERT INTO customer_name VALUES (5, 'Groot', 'Groot', 'Planet X', 18, 'tree');

INSERT INTO customer_order VALUES ('001', 1, 3);
INSERT INTO customer_order VALUES ('002', 5, 1);
INSERT INTO customer_order VALUES ('003', 2, 2);
INSERT INTO customer_order VALUES ('004', 4, 4);
