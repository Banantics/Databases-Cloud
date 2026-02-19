--20. Show the number of films per year of release. Show the year of release and the number of
--films. Use number_of_films as column name.
SELECT release_year, COUNT(film_id) AS  number_of_films
FROM dbo.film
GROUP BY release_year
ORDER BY release_year 

--21. Show the total value of payments per customer. Show the customer_id and the
--corresponding total value of payments. Use turnover as column name. Sort by the total
--value of payments
SELECT customer_id,SUM(amount) AS turnover
FROM dbo.payment
GROUP BY customer_id
ORDER BY SUM(amount)

--22. Show the number of films per category where the category id is less than 10. Sort the result
--by the number of films.
SELECT category_id, COUNT(film_id)
FROM dbo.film_category
WHERE category_id < 10
GROUP BY category_id
ORDER BY COUNT(film_id) 

--23. Show all rental transactions after ’1 January 2006’
SELECT *
FROM dbo.rental
WHERE rental_date > '2006-01-01 00:00:00.000' OR return_date > '2006-01-01 00:00:00.000';

--24. Show the rental_id and duration of the rental-period, of the movies rented out between ’5
--July 2005 22:00’ and ‘5 July 2005 23:00’. Use ‘duration’ as column name, order by duration
--(descending).
SELECT rental_id, 
       DATEDIFF(DAYOFYEAR, rental_date, return_date) AS duration
FROM dbo.rental
WHERE rental_date BETWEEN '2005-07-05 22:00:00.000' AND '2005-07-05 23:00:00.000'
ORDER BY duration DESC;

--25. Show how much money was earned in total per hour of the day. Use period and turnover
--as column names, order by turnover (descending).
--At what time are most films rented?
SELECT DATEPART(hour,payment_date) AS period ,SUM(amount) AS turnover
FROM dbo.payment
GROUP BY DATEPART(hour,payment_date)
ORDER BY turnover DESC

--26. Show the total value of payments per date. Use period and turnover as column names, order by period (ascending):
--This is a good dataset for historic graph showing the turnover per day. But what do you
--have to change to retrieve only the best selling day ? And what is that result?
SELECT CAST(payment_date AS DATE) AS period ,SUM(amount) AS turnover
FROM dbo.payment
GROUP BY CAST(payment_date AS DATE)
ORDER BY period

--27. Show the total value of payments per month of the year 2007. Use period and turnover as
--column names, order by turnover (descending):
--What is the best selling month?
SELECT DATEPART(MONTH,payment_date) AS period ,SUM(amount) AS turnover
FROM dbo.payment
WHERE YEAR(payment_date)=2007
GROUP BY DATEPART(MONTH,payment_date)
ORDER BY turnover DESC

--28. Show the average rental duration (the difference between the rental date and the
--return_date).
SELECT AVG(DATEDIFF(day,rental_date,return_date))
FROM dbo.rental

--29. Show per customer_id how many movies he/she rented per month/year. Order the result
--by year, month ascending, and then descending by number of rentals
SELECT customer_id,datepart(month,rental_date)as month ,datepart(year,rental_date)as year,COUNT(rental_id) as total
FROM dbo.rental
GROUP BY customer_id, datepart(month,rental_date),datepart(year,rental_date)
ORDER BY year(rental_date), month(rental_date),COUNT(rental_id) desc;