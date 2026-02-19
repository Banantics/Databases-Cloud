USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'DVDfilms')
BEGIN 
    DROP DATABASE DVDfilms;
END
GO

CREATE DATABASE DVDfilms;
GO

USE DVDfilms;
GO

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'category')
BEGIN
    CREATE TABLE category (
        category_id INT NOT NULL PRIMARY KEY,
        name VARCHAR(50) NOT NULL
    );
END
GO 

INSERT INTO category (category_id, name)
VALUES
(1, 'Action'), (2, 'Animation'), (3, 'Children'), (4, 'Classics'), (5, 'Comedy'),
(6, 'Documentary'), (7, 'Drama'), (8, 'Family'), (9, 'Foreign'), (10, 'Games'),
(11, 'Horror'), (12, 'Music'), (13, 'New'), (14, 'Sci-Fi'), (15, 'Sports'), (16, 'Travel');
GO

DROP TABLE IF EXISTS FILM;
GO

SELECT * INTO FILM FROM dvdrental.dbo.film;
GO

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
