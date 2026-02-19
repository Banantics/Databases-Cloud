/* 
	13. Show all customers who have rented a movie in the horror category.
*/

select DISTINCT first_name, last_name, category.name
from customer
inner join rental on customer.customer_id=rental.customer_id
inner join inventory on rental.inventory_id=inventory.inventory_id
inner join film on inventory.film_id=film.film_id
inner join film_category on  film.film_id=film_category.film_id
inner join category on film_category.category_id=category.category_id
where category.name =  'Horror';

--SUBQUERIES

select DISTINCT c.first_name, c.last_name 
from customer c
where c.customer_id in (
	select r.customer_id from rental r
	where r.inventory_id in (
		select i.inventory_id from inventory i
		where i.film_id in (
			select f.film_id from film f
			where f.film_id in (
				select fc.film_id from film_category fc
				where fc.category_id in (
					select ca.category_id from category ca
						where ca.name ='Horror'
					
				)
			)
		)
	)
)

 /* 
	14. Show all customers that have more than one unreturned movie. Display per customer the
	first name, last name, and the amount of unreturned movies. Order the result by first name,
	last name.
*/ 
SELECT c.first_name, c.last_name, count(r.return_date) as return_count 
from customer c
left outer join rental r on r.customer_id=c.customer_id 
where r.return_date is null
group by c.first_name, c.last_name
having count(r.rental_date)>1
order by c.first_name,c.last_name


--SUBQUERIES


SELECT distinct c.first_name, c.last_name
from customer c
where c.customer_id in (
	select r.customer_id
	from rental r
	where r.return_date is null
	group by r.customer_id
	having count(r.rental_date)>1
)
group by c.first_name, c.last_name
order by c.first_name,c.last_name