 /* /* 
 1. Show the first name and last name of the staff together with the address of the store where
they work. 
*/

select first_name, last_name, store.address
from staff
inner join store on staff.store_id=store.store_id

/* 
Give the first name and the last name of the staff that ever rented a movie to customer id
526. Eliminate duplicate results.
*/

select distinct first_name, last_name, rental.customer_id
from staff
inner join rental on staff.staff_id=rental.staff_id
where customer_id = 526

/*
3. Show the first name and last name of the customers in combination with the first name and
last name of the staff who helped customers
*/

select customer.first_name, customer.last_name, rental.customer_id,staff.first_name,staff.last_name
from customer
inner join rental on customer.customer_id=rental.customer_id
inner join staff on rental.staff_id=staff.store_id

/*
4. Show all film titles and their category names. Order by category name and film name.
*/

select title, category.name
from film
inner join film_category on film.film_id=film_category.film_id
inner join category on film_category.category_id=category.category_id
order by name, title


/*
5. Show the first name and the last name of customers, and the movie titles of movies they
have rented in the past. Sort the result by last name, first name, and movie title.
*/

select first_name,last_name, title
from customer
inner join rental on customer.customer_id=rental.customer_id
inner join inventory on rental.inventory_id=inventory.inventory_id
inner join film on inventory.film_id=film.film_id
order by last_name,first_name, title

/*
6. Show the first name and last name of customers and the total amount of money they spent
on renting movies. Order by this amount descending.
*/

select first_name, last_name, sum(payment.amount) as total
from customer
inner join payment on customer.customer_id=payment.customer_id
group by first_name, last_name
order by total desc

/*
7. Show which film titles are available per store. Show the film name, the address of the store ,
and the number of copies that the store has of the film. Order by film title ascending.
*/

select title, store.address, count(title)
from film
inner join inventory on film.film_id=inventory.film_id
inner join store on inventory.store_id= store.store_id
group by title, address
order by title

/*
8. Show per movie title the number of actors in the movie. Order the result by the number of
actors descending.
*/

select title, count(film_actor.actor_id) as anum
from film
inner join film_actor on film.film_id=film_actor.film_id
group by title
order by anum desc

/*
9. Give the top 10 of the most rented movies.
*/

select top 10 title, count(rental.inventory_id) iicount
from film
inner join inventory on film.film_id=inventory.film_id
inner join rental on inventory.inventory_id=rental.inventory_id
group by title
order by iicount desc
--wanted to use limit but its a MySQL clause, not MSSQL
--limit 10;

/*
10. Select all movies that have never been rented.
*/*/

select *
from film
left join inventory on film.film_id=inventory.film_id
left join rental on inventory.inventory_id=rental.inventory_id
where rental_date is null

select *
from film f
LEFT JOIN inventory i ON f.film_id = i.film_id
where i.inventory_id not in(
	select inventory_id
	from rental
	where rental_date is null
)