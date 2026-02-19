--4. Extend the previous query by sorting the query on name.
SELECT category_id,name
FROM dbo.category
ORDER BY name

--5. Show all the customers sorted by lastname. Show firstname, lastname, city and email of eachcustomer.
SELECT last_name, first_name,city ,email 
FROM dbo.customer
ORDER BY last_name

--6. Show all the customers sorted by lastname descending and sorted by firstname ascending.
SELECT customer_id,last_name, first_name
FROM dbo.customer
ORDER BY last_name DESC, first_name

--7. Show the top 20 most recent movies (based on release year). Show the release year,
--film id,title, and description.
SELECT TOP 20 release_year film_id,title,description
FROM dbo.film
