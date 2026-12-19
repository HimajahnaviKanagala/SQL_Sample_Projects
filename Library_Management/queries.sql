CREATE DATABASE Library_Management;

use Library_Management;

CREATE TABLE members (
    member_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    city VARCHAR(100),
    join_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'suspended'))
);

CREATE TABLE authors (
    author_id INT PRIMARY KEY,
    author_name VARCHAR(100) NOT NULL,
    country VARCHAR(100)
  );

CREATE TABLE books (
    book_id INT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author_id INT NOT NULL,
    genre VARCHAR(100) NOT NULL,
    published_year INT CHECK (published_year BETWEEN 1400 AND 2100),
    copies_total INT NOT NULL DEFAULT 1 CHECK (copies_total >=0),
    FOREIGN KEY(author_id) REFERENCES authors(author_id)
   );

create TABLE loans (
    loan_id INT PRIMARY KEY,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    loan_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    CHECK (due_date >= loan_date),
    CHECK (return_date is NULL OR return_date >= loan_date),
    FOREIGN KEY (book_id) REFERENCES books(book_id),
    FOREIGN KEY (member_id) REFERENCES members(member_id)
   );

 CREATE TABLE fines (
   fine_id INT PRIMARY KEY,
   loan_id INT NOT NULL UNIQUE,
   amount REAL NOT NULL CHECK(amount > 0),
   paid INT NOT NULL DEFAULT 0 CHECK(paid IN (0,1)),
   FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
   );

INSERT INTO members (member_id, full_name, email, city, join_date, status) VALUES
(1,'Ravi Kumar','ravi@mail.com','Hyderabad','2025-01-10','active'),
(2,'Priya Reddy','priya@mail.com','Vijayawada','2025-02-14','active'),
(3,'Arun Sharma','arun@mail.com','Guntur','2025-03-05','active'),
(4,'Sneha Rao','sneha@mail.com','Hyderabad','2025-03-20','active'),
(5,'Kiran Babu','kiran@mail.com','Vijayawada','2025-04-11','suspended'),
(6,'Meena Devi','meena@mail.com','Guntur','2025-05-02','active'),
(7,'Rahul Verma','rahul@mail.com','Hyderabad','2025-06-18','active'),
(8,'Anu Lakshmi','anu@mail.com','Vijayawada','2025-07-09','active'),
(9,'Suresh Naidu','suresh@mail.com','Guntur','2025-08-23','active'),
(10,'Divya Sai','divya@mail.com','Hyderabad','2025-09-30','active');

SELECT * FROM members;

INSERT INTO authors (author_id, author_name, country) VALUES
(1,'R.K. Narayan','India'),
(2,'Chetan Bhagat','India'),
(3,'George Orwell','UK'),
(4,'J.K. Rowling','UK'),
(5,'Paulo Coelho','Brazil'),
(6,'Yuval Noah Harari','Israel'),
(7,'Arundhati Roy','India'),
(8,'Agatha Christie','UK'),
(9,'A.P.J. Abdul Kalam','India');

SELECT * FROM authors;

INSERT INTO books (book_id, title, author_id, genre, published_year, copies_total) VALUES
(1,'Malgudi Days',1,'Fiction',1943,3),
(2,'The Guide',1,'Fiction',1958,2),
(3,'Five Point Someone',2,'Fiction',2004,4),
(4,'2 States',2,'Romance',2009,3),
(5,'1984',3,'Dystopian',1949,3),
(6,'Animal Farm',3,'Dystopian',1945,2),
(7,'Harry Potter and the Philosophers Stone',4,'Fantasy',1997,5),
(8,'The Alchemist',5,'Fiction',1988,3),
(9,'Sapiens',6,'Non-fiction',2011,3),
(10,'The God of Small Things',7,'Fiction',1997,2),
(11,'Murder on the Orient Express',8,'Mystery',1934,2),
(12,'And Then There Were None',8,'Mystery',1939,2),
(13,'Wings of Fire',9,'Non-fiction',1999,2);

SELECT * from books;

INSERT INTO loans (loan_id, book_id, member_id, loan_date, due_date, return_date) VALUES
(1,1,1,'2026-09-01','2026-09-15','2026-09-12'),
(2,3,1,'2026-09-20','2026-10-04','2026-10-10'),
(3,5,2,'2026-09-05','2026-09-19','2026-09-18'),
(4,7,3,'2026-09-10','2026-09-24','2026-10-05'),
(5,7,4,'2026-09-15','2026-09-29','2026-09-28'),
(6,9,4,'2026-10-01','2026-10-15','2026-10-14'),
(7,8,5,'2026-08-20','2026-09-03',NULL),
(8,11,6,'2026-10-02','2026-10-16','2026-10-30'),
(9,5,7,'2026-10-05','2026-10-19','2026-10-18'),
(10,2,7,'2026-10-10','2026-10-24','2026-10-23'),
(11,7,8,'2026-10-12','2026-10-26','2026-10-25'),
(12,3,9,'2026-10-15','2026-10-29',NULL),
(13,4,1,'2026-10-20','2026-11-03','2026-11-02'),
(14,9,2,'2026-11-01','2026-11-15',NULL),
(15,12,6,'2026-11-03','2026-11-17',NULL),
(16,7,1,'2026-11-05','2026-11-19',NULL),
(17,6,3,'2026-11-08','2026-11-22',NULL),
(18,10,8,'2026-11-10','2026-11-24',NULL);

select * from loans;

INSERT INTO fines (fine_id, loan_id, amount, paid) VALUES
(1,2,30,1),
(2,4,55,0),
(3,8,70,0);

select * from fines;

-- Q1. List all books with their author name and genre.
select b.title, a.author_name, b.genre
from books b JOIN authors a 
ON b.author_id = a.author_id;

-- Q2. List members from Hyderabad.
select * from members WHERE city = 'Hyderabad';

-- Q3. Which books were published before 1950?
select * from books WHERE published_year < 1950 ORDER BY published_year;

-- Q4. Number of loans per member (name + count), highest first.
select m.full_name, COUNT(l.loan_id) as num_loans
from members m JOIN loans l 
on m.member_id = l.member_id
GROUP BY m.member_id, m.full_name
ORDER BY num_loans desc;

-- Q5. Most-borrowed books (title + times borrowed), top 5.
SELECT b.title, COUNT(*) as times_borrowed
from books b JOIN loans l 
on b.book_id = l.book_id
group by b.book_id, b.title
order by times_borrowed desc LIMIT 5;

-- Q6. Most-borrowed authors (author name + total loans).
select a.author_name, COUNT(*) as total_loans
from loans l JOIN books b
on l.book_id = b.book_id
join authors a
on b.author_id = a.author_id
GROUP BY a.author_id, a.author_name
ORDER BY total_loans desc;

-- Q7. Total fines per member, split into paid and unpaid.
SELECT m.full_name,
SUM(CASE WHEN f.paid = 1 THEN f.amount ELSE 0 END) as paid,
SUM(CASE WHEN f.paid = 0 THEN f.amount ELSE 0 END) as unpaid
from members m JOIN loans l 
on m.member_id  = l.member_id
join fines f 
on l.loan_id = f.loan_id
group by m.member_id, m.full_name;

-- Q8. Members who have never borrowed a book.
SELECT m.member_id, m.full_name
FROM members m LEFT JOIN loans l ON m.member_id = l.member_id
WHERE l.loan_id IS NULL;

-- Q9. Books that have never been borrowed.
select b.book_id, b.title 
FROM books b LEFT JOIN loans l on b.book_id = l.book_id
where l.loan_id IS NULL;

-- Q10. Books currently on loan (return_date IS NULL) with member name and due date.
SELECT m.full_name, l.due_date, b.title as books_on_loan
from members m JOIN loans l on m.member_id  = l.member_id
JOIN books b on l.book_id = b.book_id
where l.return_date IS NULL
order by l.due_date;

-- Q11. Currently overdue loans (not returned and due_date < '2026-11-17') with days overdue.
SELECT m.full_name, b.title, l.due_date,
DATEDIFF('2026-11-17', l.due_date) as days_overdue
from members m JOIN loans l on m.member_id = l.member_id
join books b on l.book_id = b.book_id
where l.return_date IS NULL AND l.due_date < '2026-11-17'
order by days_overdue DESC;

-- Q12. Loans returned late, with number of days late.
SELECT m.full_name, b.title, l.return_date, l.due_date,
DATEDIFF(l.return_date, l.due_date) as days_late
from members m JOIN loans l on m.member_id = l.member_id
join books b on b.book_id = l.book_id
where l.return_date > l.due_date
order by days_late desc;

-- Q13. For each book: copies_total, copies currently on loan, copies available.
SELECT b.title, b.copies_total,
COUNT(l.loan_id) as copies_on_loan,
(b.copies_total - COUNT(l.loan_id)) as copies_available
from books b LEFT JOIN loans l on b.book_id = l.book_id AND l.return_date IS NULL
GROUP BY b.book_id, b.title, b.copies_total;

-- Q14. UPDATE: extend the due date of loan 16 by 7 days.
UPDATE loans 
set due_date = DATE_ADD(due_date, INTERVAL 7 DAY)
where loan_id  = 16;

select * from loans where loan_id = 16;

-- Q15. UPDATE: mark fine 2 as paid.
UPDATE fines 
SET paid = 1
where fine_id = 2;

SELECT * FROM fines WHERE fine_id = 2;

-- Q16. DELETE: try to delete member 1 (what happens with PRAGMA foreign_keys = ON? why?)
DELETE FROM members WHERE member_id = 1;

-- Q17. DELETE: delete member 10 (who has no loans). Why does this one work?
DELETE FROM members WHERE member_id = 10;

SELECT * FROM members;