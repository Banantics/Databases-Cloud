--8. Show all unique cities of customers, sorted by country name descending. Show both
--the cityname and the country name
SELECT DISTINCT city, country
FROM dbo.customer
ORDER BY country DESC

--9. Show all unique customers that have rented some films. Sort by customer id descending.
SELECT DISTINCT rental_id, customer_id
FROM dbo.rental
ORDER BY customer_id DESC
