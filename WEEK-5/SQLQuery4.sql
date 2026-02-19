/*
Views
Create a view on the available film titles, in which you give 
the film id, the film title, the film,
inventory id and the address information of the corresponding
store (i.e. address, zipcode, city,
country)
Hint: via the rental table you can see which DVDs haven't 
returned yet. You could make use of a
subquery.
*/
use dvdrental;
go

if exists 

CREATE VIEW V_DVD
as
select f.film_id,f.title, i.inventory_id, s.*
from film f
inner join inventory i on f.film_id = i.film_id
inner join store s on i.store_id = s.store_id
where i.inventory_id is not null;
