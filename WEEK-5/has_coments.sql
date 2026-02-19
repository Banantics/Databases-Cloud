

--EX 1
USE master;
GO
/*
2. Delete the database you just created (DVDfilms).
*/
IF EXISTS (SELECT name FROM sys.databases WHERE name = 'DVDfilms')
BEGIN 
    DROP DATABASE DVDfilms;
END
GO
/*
3. Create (again) the DVDfilms Database to hold data for this exercise.
*/
CREATE DATABASE DVDfilms;
GO

USE DVDfilms;
GO

/*
4. Show the list of databases on an instance of SQL server.
*/

select *
from sys.databases;



---Exercise 2

/*
Implement the CATEGORY table from the Entity-Relationship-Diagram.
*/
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'category')
BEGIN
    CREATE TABLE category (
        category_id INT NOT NULL PRIMARY KEY,
        name VARCHAR(50) NOT NULL
    );
END
GO 

/*
6. Alter the schema from the CATEGORY table in the new DVDfilms database by trying to add a
Primary Key constraint to the category_id attribute. 

What do you observe?
Msg 1779, Level 16, State 0, Line 50
Table 'category' already has a primary key defined on it.
Msg 1750, Level 16, State 0, Line 50
Could not create constraint or index. See previous errors.
*/
ALTER TABLE category
ADD CONSTRAINT PK_primary
PRIMARY KEY CLUSTERED (category_id);

/*
7. Insert data into CATEGORY.
*/

INSERT INTO category (category_id, name)
VALUES
(1, 'Action'), (2, 'Animation'), (3, 'Children'), (4, 'Classics'), (5, 'Comedy'),
(6, 'Documentary'), (7, 'Drama'), (8, 'Family'), (9, 'Foreign'), (10, 'Games'),
(11, 'Horror'), (12, 'Music'), (13, 'New'), (14, 'Sci-Fi'), (15, 'Sports'), (16, 'Travel');
GO

--10. a. Drop the table, first checking if it already exists.
DROP TABLE IF EXISTS FILM;
GO
/*
8. a. Create the FILM table in the new DVDfilms database from the existing one in the DVDrental
database, based on the SELECT query result set.

1000 recorders where found 
*/
SELECT * INTO FILM FROM dvdrental.dbo.film;
GO
/*
11. Alter the schema from the FILM table in the new DVDfilms database by adding a PK constraint.
*/

ALTER TABLE FILM
ADD CONSTRAINT FILM_pk PRIMARY KEY CLUSTERED (film_id);

ALTER TABLE FILM
ADD CONSTRAINT DF_Film_RentalDuration DEFAULT (3) FOR rental_duration;
GO

ALTER TABLE FILM
ADD CONSTRAINT DF_Film_RentalRate DEFAULT (4.99) FOR rental_rate;
GO

ALTER TABLE FILM
ADD CONSTRAINT DF_Film_ReplacementCost DEFAULT (19.99) FOR replacement_cost;
GO

ALTER TABLE FILM
ADD CONSTRAINT DF_Film_Rating DEFAULT ('G') FOR rating;
GO
/*
Check if the FILM table has the PK that you created.
*/

SELECT name, type, unique_index_id, is_system_named
FROM sys.key_constraints
WHERE type = 'PK';


IF OBJECT_ID('DVDfilms.dbo.FILM_CATEGORY', 'U') IS NOT NULL
BEGIN
    DROP TABLE DVDfilms.dbo.film_category;
    PRINT 'Dropped existing FILM_CATEGORY table';
END
GO

CREATE TABLE film_category (
    film_id INT NOT NULL,
    category_id INT NOT NULL,
    PRIMARY KEY CLUSTERED (film_id ASC, category_id ASC)
);
GO

ALTER TABLE film_category
ADD CONSTRAINT FK_cata FOREIGN KEY (category_id)
REFERENCES category(category_id);
GO

ALTER TABLE film_category
ADD CONSTRAINT FK_cat_film FOREIGN KEY (film_id)
REFERENCES film(film_id);
GO

INSERT INTO film_category (film_id, category_id)
SELECT film_id, category_id
FROM dvdrental.dbo.film_category;
GO

BACKUP DATABASE DVDfilms
TO DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL15.MSSQLSERVER\MSSQL\Backup\DVDfilms.bak'
WITH FORMAT, INIT, SKIP, NOREWIND, NOUNLOAD, STATS = 10;
