-- create database
#create database ridesrus;
#use ridesrus;

-- customers table
create table customers (
    customer_id int auto_increment primary key,
    first_name varchar(50) not null,
    last_name varchar(50) not null,
    email varchar(100) unique not null,
    phone_number varchar(15) unique not null,
    payment_method enum('credit card', 'paypal', 'cash', 'other') not null,
    signup_date timestamp default current_timestamp
);

-- drivers table
create table drivers (
    driver_id int auto_increment primary key,
    first_name varchar(50) not null,
    last_name varchar(50) not null,
    email varchar(100) unique not null,
    phone_number varchar(15) unique not null,
    license_number varchar(20) unique not null,
    registration_date timestamp default current_timestamp
);

-- vehicles table 
create table vehicles (
    vehicle_id int auto_increment primary key,
    make varchar(50) not null,
    model varchar(50) not null,
    year int not null,
    license_plate varchar(20) unique not null,
    driver_id int null, -- allow null because of ON DELETE SET NULL
    status enum('active', 'maintenance', 'retired') default 'active',
    foreign key (driver_id) references drivers(driver_id) on delete set null
);

-- rides table
create table rides (
    ride_id int auto_increment primary key,
    customer_id int not null,
    driver_id int not null,
    vehicle_id int not null,
    pickup_location varchar(255) not null,
    dropoff_location varchar(255) not null,
    pickup_time datetime not null,
    dropoff_time datetime null, 
    distance decimal(5,2) not null, 
    fare_amount decimal(8,2) not null, 
    payment_status enum('paid', 'pending', 'canceled') default 'pending',
    foreign key (customer_id) references customers(customer_id) on delete cascade,
    foreign key (driver_id) references drivers(driver_id) on delete cascade,
    foreign key (vehicle_id) references vehicles(vehicle_id) on delete cascade
);

-- earnings table
create table earnings (
    earning_id int auto_increment primary key,
    ride_id int unique not null,
    driver_id int not null,
    vehicle_id int not null,
    total_fare decimal(8,2) not null,
    driver_cut decimal(8,2) not null, 
    company_cut decimal(8,2) not null, 
    foreign key (ride_id) references rides(ride_id) on delete cascade,
    foreign key (driver_id) references drivers(driver_id) on delete cascade,
    foreign key (vehicle_id) references vehicles(vehicle_id) on delete cascade
);

#use ridesrus;
#part c page 4 of 9 in midterm part 2
-- modify vehicles table: remove driver_id and manage driver-vehicle assignments through history
alter table vehicles 
drop column driver_id;
#use ridesrus;

-- 1. find the foreign key constraint name
-- (If 'vehicles_ibfk_1' is not correct, run this to find the actual name)
select constraint_name 
from information_schema.key_column_usage 
where table_name = 'vehicles' and column_name = 'driver_id';

-- 2. drop the foreign key constraint
alter table vehicles drop foreign key vehicles_ibfk_1;

-- 3. now drop the driver_id column
alter table vehicles drop column driver_id;


-- create driver_vehicle_history table (tracks which driver used which vehicle over time)
create table driver_vehicle_history (
    history_id int auto_increment primary key,
    driver_id int not null,
    vehicle_id int not null,
    start_date datetime not null default current_timestamp,
    end_date datetime null, -- Null if still assigned
    foreign key (driver_id) references drivers(driver_id) on delete cascade,
    foreign key (vehicle_id) references vehicles(vehicle_id) on delete cascade
);

-- modify rides table: remove customer_id since it's now many-to-many
alter table rides 
drop foreign key rides_ibfk_1, -- remove existing foreign key to customers
drop column customer_id;

-- create ride_passengers table (handles many-to-many between rides and customers)
create table ride_passengers (
    ride_passenger_id int auto_increment primary key,
    ride_id int not null,
    customer_id int not null,
    foreign key (ride_id) references rides(ride_id) on delete cascade,
    foreign key (customer_id) references customers(customer_id) on delete cascade
);

-- ratings table (tracks ratings for both drivers and customers)
create table ratings (
    rating_id int auto_increment primary key,
    ride_id int not null,
    given_by enum('customer', 'driver') not null, 
    customer_id int null, 
    driver_id int null, 
    rating int check (rating between 1 and 5) not null,
    review_text text null,
    rating_date timestamp default current_timestamp,
    foreign key (ride_id) references rides(ride_id) on delete cascade,
    foreign key (customer_id) references customers(customer_id) on delete cascade,
    foreign key (driver_id) references drivers(driver_id) on delete cascade
);
#extended answer to part c my hand got tired
#My RidesRUs database has three joint tables: `driver_vehicle_history` (keeps track of which driver used 
#which vehicle), `ride_passengers` (handles the many-to-many relationship between customers and rides), 
#and `ratings` (lets both drivers and customers rate each other). Foreign keys keep everything connected—
#`rides` links to `drivers` and `vehicles`, `earnings` links to `rides`, `drivers`, and `vehicles`, 
#`driver_vehicle_history` links `drivers` and `vehicles`, `ride_passengers` links `rides` and 
#`customers`, and `ratings` links `rides` with optional `customer_id` and `driver_id`. 
#This setup keeps things clean, structured, and makes sure the data stays consistent.


#question 7
-- Customer table (1:M with Rental)
CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    last_name VARCHAR(255) NOT NULL,
    first_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL
);

-- Studio table (1:M with DVD)
CREATE TABLE Studio (
    studio_name VARCHAR(255) PRIMARY KEY,
    studio_contact VARCHAR(255) NOT NULL
);

--  DVD table (1:M with Rental, M:1 with Studio)
CREATE TABLE DVD (
    dvd_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    genre VARCHAR(255) NOT NULL,
    rental_price DECIMAL(10,2) NOT NULL,
    purchase_price DECIMAL(10,2) NOT NULL,
    studio_name VARCHAR(255),  -- Foreign Key to Studio
    FOREIGN KEY (studio_name) REFERENCES Studio(studio_name) ON DELETE SET NULL
);

-- Rental table (M:1 with Customer and M:1 with DVD)
CREATE TABLE Rental (
    rental_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    dvd_id INT NOT NULL,
    start_date VARCHAR(255) NOT NULL,
    end_date VARCHAR(255) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id) ON DELETE CASCADE,
    FOREIGN KEY (dvd_id) REFERENCES DVD(dvd_id) ON DELETE CASCADE
);
describe Rental;
DROP TABLE IF EXISTS rental;
ALTER TABLE payment DROP FOREIGN KEY fk_payment_rental;
SELECT CONSTRAINT_NAME, TABLE_NAME, COLUMN_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME 
FROM information_schema.KEY_COLUMN_USAGE 
WHERE TABLE_NAME = 'rental';

ALTER TABLE rental DROP FOREIGN KEY rental_ibfk_1;



CREATE TABLE rental (
    rental_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    dvd_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id) ON DELETE CASCADE,
    FOREIGN KEY (dvd_id) REFERENCES DVD(dvd_id) ON DELETE CASCADE
);


#7b
INSERT INTO Customer (customer_id, first_name, last_name, email)
VALUES 
('1', 'Jane', 'Smith', 'jane.smith@example.com'),
('2', 'Michael', 'Johnson', 'michael.johnson@example.com');

INSERT INTO Rental (customer_id, dvd_id, start_date, end_date)
VALUES 
(2, 1, '02/01/2024', '2024-02-05'),
(1, 1, '12/15/2024', '2024-12-18');

SELECT * FROM Rental;

ALTER TABLE Rental DROP FOREIGN KEY Rental_ibfk_2;
ALTER TABLE Rental ADD FOREIGN KEY (dvd_id) REFERENCES DVD(dvd_id) ON DELETE CASCADE;
ALTER TABLE Rental DROP FOREIGN KEY Rental_ibfk_2;
ALTER TABLE Rental ADD FOREIGN KEY (dvd_id) REFERENCES DVD(dvd_id) ON DELETE CASCADE;

SELECT * FROM DVD WHERE dvd_id = 1;
SELECT TABLE_NAME, COLUMN_NAME, CONSTRAINT_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME 
FROM information_schema.KEY_COLUMN_USAGE 
WHERE TABLE_NAME = 'Rental';
ALTER TABLE Rental DROP FOREIGN KEY Rental_ibfk_2;
ALTER TABLE Rental ADD FOREIGN KEY (dvd_id) REFERENCES DVD(dvd_id) ON DELETE CASCADE;




#7c
ALTER TABLE DVD 
MODIFY COLUMN genre ENUM('Comedy', 'Drama', 'Horror') NOT NULL;

ALTER TABLE Rental 
ADD COLUMN corrected_start_date DATE;

UPDATE Customer 
SET email = 'jsmith@yahoo.com' 
WHERE first_name = 'Jane' AND last_name = 'Smith';
