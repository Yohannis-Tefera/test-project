-- Capstone Project — DVD Rental Database
-- Section 1: DDL and DML (Scenario-Based)

-- Scenario 1: A new customer walks into the store to rent a movie. You need to capture all the necessary information.
-- 1. Write the DDL to create a new temporary table called new_customer with appropriate fields (first_name, last_name, email, address_id, active, etc.).

CREATE TEMPORARY TABLE new_customer (
	store_id SMALLINT NOT NULL, 
	first_name VARCHAR(50) NOT NULL,
	last_name VARCHAR (50) NOT NULL,
	email VARCHAR(50), 
	address_id INT NOT NULL,
	activebool BOOLEAN,
	create_date DATE NOT NULL,
	last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL, 
	active INT 
	
		);
		
 DROP TABLE new_customer
-- ALTER TABLE new_customer
-- ALTER COLUMN customer_id DROP NOT NULL


-- ALTER TABLE new_customer COLUMN customer_id INT PRIMARY KEY
-- 	SELECT * 
-- 	FROM new_customer 
	
	
--2. Insert a record for the new customer into the new_customer table.

INSERT INTO new_customer
    (
	store_id, 
	first_name, 
	last_name, 
	email, 
	address_id,
	activebool ,
	create_date, 
	last_update,
	active
	)
VALUES
    (1, 
	'Yohannis', 
	'Tefera', 
	'yohannistefera27@gmail.com',
	25, 
	TRUE,
	'8-23-2026',
	'8-23-2026',
	1		
	);

-- Validation
-- SELECT *
-- FROM new_customer



--3. Insert the customer into the main customer table based on the record in new_customer.

INSERT INTO customer
    (store_id, first_name, last_name, email, address_id,Activebool,create_date,last_update,active)
SELECT
    store_id,
    first_name,
    last_name,
    email,
    address_id,
	activebool,
	create_date,
	last_update,
	active
FROM new_customer;

--validation
-- SELECT *
-- FROM customer
-- WHERE first_name = 'Yohannis'

-- SELECT *
-- FROM customer
-- WHERE customer_id = 609;

-- 4. Simulate a new rental:
-- Insert a new record into the rental table for this customer, including rental date, inventory_id (assume it's available), and staff_id.

INSERT INTO rental
    (customer_id,
     rental_date,
     inventory_id,
     staff_id)
VALUES
    (617,
     '2026-08-17',
     4400,
     1);

SELECT *
FROM rental
WHERE customer_id = 617;
/*
To Find the actual customer_ID
SELECT customer_id, first_name, last_name, email
FROM customer
WHERE email = 'michael.johnson@gmail.com';
*/

-- 5. Insert a corresponding payment record into the payment table for this rental, recording the amount and payment date.

INSERT INTO payment
    (customer_id,
     staff_id,
     rental_id,
     amount,
	 payment_date)
VALUES
    (617,
	 1,
     16056,
     10.11,
	 '2026-08-22'
	 );
	 
/* For verification
SELECT *
FROM payment
WHERE rental_id = 16056;
*/

-- Scenario 2: A new film is released and needs to be added to the system.
-- 6. Create a temporary table new_film with fields such as title, description, release_year, language_id, rental_duration, rental_rate, length, replacement_cost, and rating.

CREATE TEMPORARY TABLE new_film
						(film_id INT PRIMARY KEY,
						title VARCHAR(255),
						description TEXT,
						release_year INT,
						language_id INT, 
						rental_duration INT, 
						rental_rate NUMERIC(4,2), 
						length INT, 
						replacement_cost NUMERIC(5,2), 
						rating mpaa_rating
						);

/* 
USER_DEFINED - mpaa_rating is a custom PostgreSQL ENUM type created specifically for the rating column.

SELECT 
    column_name,
    data_type
FROM information_schema.columns
WHERE table_name = 'film'
ORDER BY ordinal_position;
*/

7. Insert a record for the new film into new_film table.

INSERT INTO new_film
    (film_id,
     title,
     description,
     release_year,
     language_id,
     rental_duration,
     rental_rate,
     length,
     replacement_cost,
     rating)
VALUES
    (1001,
     'Yewendoch Guday',
     'A comedic and dramatic Ethiopian film exploring modern relationship dynamics, social expectations, and the complexities of romance and marriage among men and women in Addis Ababa',
     2007,
     1,
     3,
     2.99,
     120,
     14.99,
     'PG-13');
	
8. Insert the new film into the main film table using the data from new_film.

INSERT INTO film
    (film_id,
     title,
     description,
     release_year,
     language_id,
     rental_duration,
     rental_rate,
     length,
     replacement_cost,
     rating)
SELECT
    film_id,
    title,
    description,
    release_year,
    language_id,
    rental_duration,
    rental_rate,
    length,
    replacement_cost,
    rating
FROM new_film;


--TO verify

SELECT *
FROM film
WHERE film_id = 1001;


-- 9. Add inventory: insert 3 available copies of this new film into the inventory table, assigning them to different store locations.

INSERT INTO inventory
    (film_id, store_id)
VALUES
    (1001, 1),
    (1001, 1),
    (1001, 2);
	
-- To verify

SELECT *
	FROM inventory
WHERE film_id = 1001;

-- Section 2: DQL — Data Query Language (SELECT, WHERE, Aggregates, GROUP BY, HAVING, ORDER BY, JOINS, Subqueries)

--General Analysis
--10. List the top 10 longest movies along with their length and title.

SELECT title, length
	FROM film
ORDER BY length DESC  
LIMIT 10;

-- 11. Find all customers who have rented more than 10 movies.

SELECT 
    customer_id,
    COUNT(rental_id) AS total_rentals
FROM rental
GROUP BY customer_id
HAVING COUNT(rental_id) > 10
ORDER BY total_rentals DESC;

-- OR

SELECT 
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(r.rental_id) AS total_rentals
FROM customer c
JOIN rental r 
    ON c.customer_id = r.customer_id
GROUP BY 
    c.customer_id,
    c.first_name,
    c.last_name
HAVING COUNT(r.rental_id) > 10
ORDER BY total_rentals DESC;

-- 12. Get the average rental rate for each movie rating (G, PG, R, etc.).
SELECT rating,
	ROUND(AVG(rental_rate),2) AS average_rental_rate
	FROM film
 	GROUP BY rating
	 ; 

-- 13. Find the top 5 cities with the most customers. 

SELECT ci.city,
		COUNT(c.customer_id) AS customer_count
FROM customer c
JOIN address a ON c.address_id = a.address_id
JOIN city ci ON ci.city_id = a.city_id
GROUP BY ci.city 
ORDER BY customer_count DESC
LIMIT 5;
    
-- 14. Show the total revenue (payment amount) collected by each staff member.
SELECT s.staff_id,
		s.first_name,
		S.last_name,
		SUM(p.amount) AS total_revenue
FROM staff s 
JOIN payment p ON s.staff_id = p.staff_id
GROUP BY s.staff_id,
		s.first_name,
		S.last_name
		;
		
-- 15. Retrieve the 10 most rented films along with how many times each was rented.

SELECT f.film_id,
		f.title,
		COUNT(r.rental_id)AS rental_count
FROM film f
JOIN inventory i ON f.film_id = i.film_id
JOIN rental r ON r.inventory_id = i.inventory_id
GROUP BY f.film_id,
		f.title
ORDER BY rental_count DESC
LIMIT 10;
		
-- 16. Find the customer who has spent the most in total payments.
SELECT c.customer_id,
       c.first_name,
	   c.last_name,
	   SUM(p.amount) AS total_payment
FROM customer c
JOIN payment p ON p.customer_id = c.customer_id
GROUP BY c.customer_id,
       c.first_name,
	   c.last_name
ORDER BY total_payment DESC
LIMIT 1;

-- 17. List all movies that have never been rented.
SELECT f.film_id,
		f.title
FROM film f
LEFT JOIN inventory i ON f.film_id = i.film_id
LEFT JOIN rental r ON r.inventory_id = i.inventory_id
WHERE r.rental_id IS NULL

;
		
-- DQL Case Study Questions
-- Case Study 1: Customer Behavior Analysis
 -- A marketing team wants to identify loyal customers to send special discount offers.

     -- • Write a query to find customers who rented more than 20 movies and spent more than $100 in total..


-- SELECT
--     c.customer_id,
--     c.first_name,
--     c.last_name,
--     COUNT(p.payment_id) AS total_rentals,
--     SUM(p.amount) AS total_spent
-- FROM customer c
-- JOIN payment p
--     ON c.customer_id = p.customer_id
-- GROUP BY
--     c.customer_id,
--     c.first_name,
--     c.last_name
-- HAVING
--     COUNT(p.payment_id) > 20
--     AND SUM(p.amount) > 100
	

-- 	--- Atena----
-- SELECT
-- 	c.first_name || ' ' || c.last_name AS full_name,
-- 	c.email,
-- 	COUNT(DISTINCT r.rental_id) AS total_rentals,
-- 	SUM(p.amount) AS total_amount_paid
-- FROM customer c
-- JOIN rental r ON c.customer_id = r.customer_id
-- JOIN payment p ON r.rental_id = p.rental_id
-- GROUP BY c.customer_id, c.first_name, c.last_name, c.email
-- HAVING COUNT(DISTINCT r.rental_id) > 20
-- 	AND SUM(p.amount) > 100
-- ORDER BY total_amount_paid DESC
-- Limit 10;
-- */

-- --- Estub----

SELECT
	CONCAT(c.first_name, ' ', c.last_name) AS full_name,
		c.email,
	COUNT(DISTINCT r.rental_id) AS total_rentals,
		SUM(p.amount) AS total_amount_paid
FROM customer c
JOIN rental r
	ON c.customer_id = r.customer_id
JOIN payment p
	ON r.rental_id = p.rental_id
GROUP BY
	c.customer_id,
	c.first_name,
	c.last_name,
	c.email
HAVING
	COUNT(DISTINCT r.rental_id) > 20
	AND SUM(p.amount) > 100
ORDER BY total_amount_paid DESC;

-- 	 -- • Return their full name, email, total rentals, and total amount paid.
	 
-- SELECT
--     CONCAT(c.first_name, ' ', c.last_name) AS full_name,
--     c.email,
--     COUNT(p.payment_id) AS total_rentals,
--     SUM(p.amount) AS total_amount_paid
-- FROM customer c
-- JOIN payment p
--     ON c.customer_id = p.customer_id
-- GROUP BY
--     c.customer_id,
--     c.first_name,
--     c.last_name,
--     c.email
-- HAVING
--     COUNT(p.payment_id) > 20
--     AND SUM(p.amount) > 100;
	
   -- • Sort the results by the total amount spent, highest first.
	 
-- SELECT
--     CONCAT(c.first_name, ' ', c.last_name) AS full_name,
--     c.email,
--     COUNT(p.payment_id) AS total_rentals,
--     SUM(p.amount) AS total_amount_paid
-- FROM customer c
-- JOIN payment p
--     ON c.customer_id = p.customer_id
-- GROUP BY
--     c.customer_id,
--     c.first_name,
--     c.last_name,
--     c.email
-- HAVING
--     COUNT(p.payment_id) > 20
--     AND SUM(p.amount) > 100
-- ORDER BY total_amount_paid DESC;

-- Case Study 2: Film Performance Review
   -- The store manager wants to know which movies are underperforming and might be removed from inventory.

      -- • Find all films that have been rented fewer than 5 times.

-- SELECT
--     f.film_id,
--     f.title,
--     COUNT(r.rental_id) AS total_rentals
-- FROM film f
-- LEFT JOIN inventory i
--     ON f.film_id = i.film_id
-- LEFT JOIN rental r
--     ON i.inventory_id = r.inventory_id
-- GROUP BY
--     f.film_id,
--     f.title
-- HAVING
--     COUNT(r.rental_id) < 5
-- ORDER BY
--     total_rentals ASC;
	
--       -- • Return the film title, rental count, and average rental rate for each.
	  
-- SELECT
--     f.title,
--     COUNT(r.rental_id) AS rental_count,
--     ROUND(AVG(f.rental_rate),2) AS average_rental_rate
-- FROM film f
-- LEFT JOIN inventory i
--     ON f.film_id = i.film_id
-- LEFT JOIN rental r
--     ON i.inventory_id = r.inventory_id
-- GROUP BY
--     f.film_id,
--     f.title
-- HAVING
--     COUNT(r.rental_id) < 5
-- ORDER BY
--     rental_count ASC;
	
	
      -- • Sort the result by rental count, lowest first, and limit to 20 films.

SELECT
    f.title,
    COUNT(r.rental_id) AS rental_count,
    ROUND(AVG(f.rental_rate),2) AS average_rental_rate
FROM film f
LEFT JOIN inventory i
    ON f.film_id = i.film_id
LEFT JOIN rental r
    ON i.inventory_id = r.inventory_id
GROUP BY
    f.film_id,
    f.title
HAVING
    COUNT(r.rental_id) < 5
ORDER BY
    rental_count ASC
LIMIT 20;


-- ------ view -----
-- CREATE VIEW [Brazil Customers] AS
-- SELECT CustomerName, ContactName
-- FROM Customers
-- WHERE Country = 'Brazil';


----------------------------------------
-- CREATE VIEW new_customer_detail AS
-- SELECT 
-- 	customer_id,
-- 	store_id,
-- 	first_name,
-- 	last_name,
-- 	email,
-- 	address_id,
-- 	activebool,
-- 	create_date,
-- 	last_update,
-- 	active
-- FROM customer
-- WHERE email = 'yohannistefera27@gmail.com';

-- SELECT *
-- FROM new_customer_detail;

-- CREATE VIEW new_customers AS
-- SELECT *
-- FROM customer
-- WHERE 1 = 0;
-- SELECT *
-- FROM new_customers

