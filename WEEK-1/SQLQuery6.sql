--16. Show the total number of customers. Use total_customers as column name.
SELECT COUNT(customer_id) AS total_customers
FROM dbo.customer

--17. Show the total turnover of customer with id 148. Use turnover as column name.
SELECT SUM(amount) AS  turnover
FROM dbo.payment
WHERE customer_id=148 

--18. Show the average duration of all films. Use average_duration as column name. Use
--round(X) in order to round to whole minutes.
SELECT AVG(length) AS average_duration
FROM dbo.film

--19.  Show the longest duration of all films. Use duration as column name.
--Can you use the title in your select statement? Why (not)?

SELECT MAX(length) 
FROM dbo.film

