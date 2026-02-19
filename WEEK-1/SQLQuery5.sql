--10. Select all actors that have lastname “Cage”
SELECT  *
FROM dbo.actor
WHERE last_name ='Cage'

--11. Select all the customers that have firstname “Kelly” or firstname “Edith”. Order the result by lastname.
SELECT  *
FROM dbo.customer
WHERE first_name='Kelly' OR first_name='Edith'
Order BY last_name

--12. Show all movies that possibly are documentaries. Such movies have a description that
--contains the word ‘Documentary’. Show film_id, title and description and sort by title.
SELECT film_id,title, description
FROM dbo.film
WHERE description LIKE '%Documentary%'
ORDER BY title

--13. Show all customers with which the firstname starts with an “A” and where the name
--has a minimum of 4 characters.
SELECT *
FROM dbo.customer
WHERE first_name LIKE 'A%' AND LEN(first_name)>=4

--14. Show all rentals that aren’t returned yet. Show customer id, rental date, and inventory id.
--Sort by customer id.
SELECT customer_id,rental_date,inventory_id ,rental_date
FROM dbo.rental
WHERE return_date IS NUll
ORDER BY customer_id

--15. Create a query that shows all films that are rated as “PG-13” and released after “2000”. Sort
--by rental duration descending and show title, rental duration, release year, and rating.
SELECT title, rental_duration,release_year,rating
FROM dbo.film
WHERE rating='PG-13' AND release_year>2000
ORDER BY rental_duration DESC