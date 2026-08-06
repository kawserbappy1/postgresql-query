--  create a database named football

create database football

-- drop previous table

DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS mathches;


--  create user table 
CREATE TABLE users(
  user_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  role VARCHAR(100) NOT NULL DEFAULT 'Football Fan',
  phone_number TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
)

-- insert some demo data to the user table 
INSERT INTO users(full_name,email,role,phone_number)
VALUES
( 'Tanvir Rahman', 'tanvir@mail.com', 'Football Fan', '+8801711111111'),
( 'Asif Haque', 'asif@mail.com', 'Football Fan', '+8801722222222'),
( 'Sajjad Rahman', 'sajjad@mail.com', 'Ticket Manager', '+8801733333333'),
('Jannat Ara', 'jannat@mail.com', 'Football Fan', NULL);

-- create matches table and insert some demo VALUES

CREATE TABLE matches(
  match_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  fixture VARCHAR(100) NOT NULL,
  tournament_cate VARCHAR(50) NOT NULL,
  base_ticket_pri DECIMAL(10,2) NOT NULL,
  match_status VARCHAR(30) NOT NULL
)

INSERT INTO Matches (fixture, tournament_cate, base_ticket_pri, match_status) VALUES
('Real Madrid vs Barcelona', 'Champions League', 150.00, 'Available'),
( 'Man City vs Liverpool', 'Premier League', 120.00, 'Selling Fast'),
( 'Bayern Munich vs PSG', 'Champions League', 130.00, 'Available'),
( 'AC Milan vs Inter Milan', 'Serie A', 90.00, 'Sold Out'),
( 'Juventus vs Roma', 'Serie A', 80.00, 'Available');


--  create bookings table and insert some demo data

CREATE TABLE bookings(
  booking_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id INT NOT NULL,
  match_id INT NOT NULL,
  seat_number VARCHAR(20),
  payment_status VARCHAR(30),
  total_cost DECIMAL(10,2) NOT NULL,

  CONSTRAINT fk_user
      FOREIGN KEY(user_id)
      REFERENCES users(user_id),
  CONSTRAINT fk_match
      FOREIGN KEY(match_id)
      REFERENCES matches(match_id)
)

INSERT INTO bookings
(user_id,match_id,seat_number,payment_status,total_cost)
VALUES
(1,1,'A-12','Confirmed',150),
(1,2,'B-04','Confirmed',120),
(2,1,'A-13','Confirmed',150),
(2,1,NULL,NULL,150),
(3,2,'C-20','Pending',120);

-- Query 1: Retrieve all upcoming football matches belonging to the 'Champions League' where the match status is 'Available'.

SELECT match_id, fixture, base_ticket_pri FROM matches WHERE tournament_cate ='Champions League' AND match_status ='Available' 

-- Query 2: Search for all users whose full names start with 'Tanvir' or contain the phrase 'Haque' (case-insensitive).

SELECT user_id, full_name,email FROM users WHERE full_name ILIKE 'Tanvir%' OR full_name ILIKE '%Haque%'

-- Query 3: Retrieve all booking records where the payment status is missing (NULL), replacing the empty result with 'Action Required'.
-- Concepts used: IS NULL, COALESCE
SELECT booking_id,user_id,match_id, COALESCE(payment_status, 'Action Required') as systematic_status  FROM bookings WHERE payment_status IS NULL;


-- Query 4: Retrieve match booking details along with the User's full name and the scheduled Match fixture teams.
SELECT
    b.booking_id,
    u.full_name,
    m.fixture,
    b.total_cost
FROM bookings b
INNER JOIN users u
ON b.user_id = u.user_id
INNER JOIN matches m
ON b.match_id = m.match_id;

-- Query 5: Display a comprehensive list of all users and their booking IDs, ensuring that fans who have never bought a ticket are still listed.

SELECT 
u.user_id,
u.full_name,
b.booking_id
FROM users u
LEFT JOIN bookings b ON u.user_id = b.user_id;


-- Query 6: Find all ticket bookings where the total cost is strictly higher than the average cost of all ticket bookings.
SELECT
    booking_id,
    match_id,
    total_cost
FROM bookings
WHERE total_cost >
(
    SELECT AVG(total_cost)
    FROM bookings
);
-- Query 7: Retrieve the top 2 most expensive matches sorted by base ticket price, skipping the absolute highest premium match.
SELECT
    match_id,
    fixture,
    base_ticket_pri
FROM matches
ORDER BY base_ticket_pri DESC
LIMIT 2 OFFSET 1;