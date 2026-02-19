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

drop view if exists V_DVD;
go

CREATE VIEW V_DVD
as 
select f.film_id,f.title, i.inventory_id,  s.*
from film f
inner join inventory i on f.film_id = i.film_id
inner join store s on i.store_id = s.store_id
where f.film_id is not null;
go


select *
from V_DVD;
go 
/*
Create one or more triggers, which counts per store how many DVD have been borrowed.
This trigger should create or update a summary table, which contains the store ID and the number of
borrowed DVDs. If a DVD is borrowed, the number should be increased by one. If a DVD is returned,
it should be decreased by one.
*/

drop table if exists summary_borrowed;
go

go
create table summary_borrowed (
store_id int primary key,
number_of_borrowed_dvds int null )
go


drop trigger if exists trg_borrow_return_count;
go
create or alter trigger trg_borrow_return_count
on dbo.rental
for insert,update
as 
begin
  set nocount on

  if exists(select * from inserted)
  begin
     if exists (
	 select 1 from inserted
	 inner join inventory on inserted.inventory_id = inventory.inventory_id
	 inner join summary_borrowed on summary_borrowed.store_id = inventory.store_id
	 )
	 begin
	    update summary_borrowed
		  set summary_borrowed.number_of_borrowed_dvds = summary_borrowed.number_of_borrowed_dvds + 1
		  from summary_borrowed
		  inner join inserted on inserted.inventory_id = inserted.inventory_id
		  inner join inventory on inserted.inventory_id = inventory.inventory_id
		  where summary_borrowed.store_id = inventory.inventory_id
		  end 
		  else
		  begin
		  insert into summary_borrowed (store_id,number_of_borrowed_dvds)
		  select inventory.store_id,1
		  from inserted
		  inner join inventory on inserted.inventory_id = inventory.inventory_id
		  end
       end

	   else if exists (select * from deleted)
	   begin
	      if UPDATE(return_date)
		  begin
		  update summary_borrowed
		  set summary_borrowed.number_of_borrowed_dvds = summary_borrowed.number_of_borrowed_dvds - 1
		  from summary_borrowed
		  inner join inserted on inserted.inventory_id = inserted.inventory_id
		  inner join deleted on deleted.inventory_id = inserted.inventory_id
		  inner join inventory on inserted.inventory_id = inventory.inventory_id
		  where summary_borrowed.store_id = inventory.store_id
		  and deleted.return_date is null
		  and inserted.return_date is not null
		  end
		end
	end
	go