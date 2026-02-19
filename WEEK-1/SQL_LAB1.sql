--Lab 1
--Onno Oerbekke
--557194


--21. Show the total value of payments per customer. Show the customer_id and the
--corresponding total value of payments. Use turnover as column name. Sort by the total
--value of payments
SELECT customer_id,SUM(amount) AS turnover
FROM dbo.payment
GROUP BY customer_id
ORDER BY SUM(amount);

--25. Show how much money was earned in total per hour of the day. Use period and turnover
--as column names, order by turnover (descending).

SELECT DATEPART(hour,payment_date) AS period ,SUM(amount) AS turnover
FROM dbo.payment
GROUP BY DATEPART(hour,payment_date)
ORDER BY turnover DESC;

--At what time are most films rented?
--The most films were rented at period 13 or 1pm



--29. Show per customer_id how many movies he/she rented per month/year. Order the result
--by year, month ascending, and then descending by number of rentals
SELECT customer_id,datepart(month,rental_date)as month ,datepart(year,rental_date)as year,COUNT(rental_id) as total
FROM dbo.rental
GROUP BY customer_id, datepart(month,rental_date),datepart(year,rental_date)
ORDER BY year(rental_date), month(rental_date),COUNT(rental_id) desc;