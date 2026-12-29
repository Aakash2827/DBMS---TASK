-- Project: Library Management System
-- DBMS: MySQL 8.0+
-- Description: Manages books, library members, book loans and returns.

CREATE DATABASE IF NOT EXISTS LibraryManagementDB;
USE LibraryManagementDB;

-- 1. Authors
CREATE TABLE Authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    author_name VARCHAR(100) NOT NULL,
    country VARCHAR(50)
);

-- 2. Books
CREATE TABLE Books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    author_id INT NOT NULL,
    category VARCHAR(50),
    published_year YEAR,
    total_copies INT NOT NULL DEFAULT 1,
    available_copies INT NOT NULL DEFAULT 1,
    FOREIGN KEY (author_id) REFERENCES Authors(author_id),
    CHECK (total_copies >= 0),
    CHECK (available_copies >= 0),
    CHECK (available_copies <= total_copies)
);

-- 3. Members
CREATE TABLE Members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    member_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15),
    join_date DATE NOT NULL
);

-- 4. Loans
CREATE TABLE Loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE NULL,
    loan_status VARCHAR(20) NOT NULL DEFAULT 'Issued',
    FOREIGN KEY (book_id) REFERENCES Books(book_id),
    FOREIGN KEY (member_id) REFERENCES Members(member_id),
    CHECK (due_date >= issue_date)
);

-- Sample authors
INSERT INTO Authors (author_name, country) VALUES
('R. K. Narayan', 'India'),
('J. K. Rowling', 'United Kingdom'),
('A. P. J. Abdul Kalam', 'India'),
('George Orwell', 'United Kingdom');

-- Sample books
INSERT INTO Books (title, author_id, category, published_year, total_copies, available_copies) VALUES
('Malgudi Days', 1, 'Fiction', 1943, 5, 4),
('Harry Potter and the Philosopher''s Stone', 2, 'Fantasy', 1997, 4, 3),
('Wings of Fire', 3, 'Biography', 1999, 6, 6),
('Animal Farm', 4, 'Political Fiction', 1945, 3, 2);

-- Sample members
INSERT INTO Members (member_name, email, phone, join_date) VALUES
('Arun Kumar', 'arun@example.com', '9876543210', '2026-06-01'),
('Priya Ravi', 'priya@example.com', '9876543211', '2026-06-05'),
('Kavin Raj', 'kavin@example.com', '9876543212', '2026-06-10');

-- Sample loan records
INSERT INTO Loans (book_id, member_id, issue_date, due_date, return_date, loan_status) VALUES
(1, 1, '2026-12-01', '2026-12-15', NULL, 'Issued'),
(2, 2, '2026-12-03', '2026-12-17', '2026-12-12', 'Returned'),
(4, 3, '2026-12-05', '2026-12-19', NULL, 'Issued');

-- 1. Display all books
SELECT * FROM Books;

-- 2. Display all library members
SELECT * FROM Members;

-- 3. Find books in the Fiction category
SELECT title, category
FROM Books
WHERE category = 'Fiction';

-- 4. Find books with at least three available copies
SELECT title, available_copies
FROM Books
WHERE available_copies >= 3;

-- 5. Display books with their author names
SELECT b.book_id, b.title, a.author_name
FROM Books b
JOIN Authors a ON b.author_id = a.author_id;

-- 6. Display loan details with member and book names
SELECT l.loan_id, m.member_name, b.title, l.issue_date, l.due_date, l.loan_status
FROM Loans l
JOIN Members m ON l.member_id = m.member_id
JOIN Books b ON l.book_id = b.book_id;

-- 7. Count books in each category
SELECT category, COUNT(*) AS number_of_titles
FROM Books
GROUP BY category;

-- 8. Update a member's phone number
UPDATE Members
SET phone = '9000011111'
WHERE member_id = 1;

-- 9. Mark a loan as returned
UPDATE Loans
SET return_date = '2026-12-20',
    loan_status = 'Returned'
WHERE loan_id = 1;

-- 10. Delete a member who has no loan records
-- Member 3 has a loan record, so this example safely targets no matching member.
-- Add a member without loans first if you want to test DELETE:
-- INSERT INTO Members (member_name, email, phone, join_date)
-- VALUES ('Test Member', 'test@example.com', '9000099999', '2026-12-01');
-- DELETE FROM Members
-- WHERE email = 'test@example.com'
-- AND member_id NOT IN (SELECT member_id FROM Loans);

-- 11. Show currently issued books
SELECT m.member_name, b.title, l.issue_date, l.due_date
FROM Loans l
JOIN Members m ON l.member_id = m.member_id
JOIN Books b ON l.book_id = b.book_id
WHERE l.loan_status = 'Issued';

-- 12. Find the total number of books available in the library
SELECT SUM(available_copies) AS total_available_copies
FROM Books;
