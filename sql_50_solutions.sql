-- ============================================================================
-- ============================================================================

-- ============================================================================
-- SECTION 1: BASIC SELECT & FILTERING
-- ============================================================================

-- 1. LeetCode 1757: Recyclable and Low Fat Products
-- Statement: Find the IDs of products that are both low fat ('Y') and recyclable ('Y').
SELECT product_id
FROM Products
WHERE low_fats = 'Y' AND recyclable = 'Y';

-- 2. LeetCode 584: Find Customer Referee
-- Statement: Find names of customers who are NOT referred by the customer with id = 2 (including NULLs).
SELECT name
FROM Customer
WHERE referee_id != 2 OR referee_id IS NULL;

-- 3. LeetCode 595: Big Countries
-- Statement: Find name, population, and area of countries with area >= 3,000,000 or population >= 25,000,000.
SELECT name, population, area
FROM World
WHERE area >= 3000000 OR population >= 25000000;

-- 4. LeetCode 1148: Article Views I
-- Statement: Find all distinct authors who viewed at least one of their own articles, sorted by id ascending.
SELECT DISTINCT author_id AS id
FROM Views
WHERE author_id = viewer_id
ORDER BY id ASC;

-- 5. LeetCode 1683: Invalid Tweets
-- Statement: Find the IDs of tweets whose content length is strictly greater than 15 characters.
SELECT tweet_id
FROM Tweets
WHERE CHAR_LENGTH(content) > 15;


-- ============================================================================
-- SECTION 2: BASIC JOINS
-- ============================================================================

-- 6. LeetCode 1378: Replace Employee ID With The Unique Identifier
-- Statement: Show the unique_id and name of each employee; display NULL if no unique_id exists.
SELECT eu.unique_id, e.name
FROM Employees e
LEFT JOIN EmployeeUNI eu ON e.id = eu.id;

-- 7. LeetCode 1068: Product Sales Analysis I
-- Statement: Report product_name, year, and price for every sale_id in the Sales table.
SELECT p.product_name, s.year, s.price
FROM Sales s
JOIN Product p ON s.product_id = p.product_id;

-- 8. LeetCode 1581: Customer Who Visited but Did Not Make Any Transactions
-- Statement: Find customer IDs who visited without making any transactions and count how many times this happened.
SELECT v.customer_id, COUNT(v.visit_id) AS count_no_trans
FROM Visits v
LEFT JOIN Transactions t ON v.visit_id = t.visit_id
WHERE t.transaction_id IS NULL
GROUP BY v.customer_id;

-- 9. LeetCode 197: Rising Temperature
-- Statement: Find all date IDs with a higher temperature than the previous calendar day.
SELECT w1.id
FROM Weather w1
JOIN Weather w2 ON DATEDIFF(w1.recordDate, w2.recordDate) = 1
WHERE w1.temperature > w2.temperature;

-- 10. LeetCode 1661: Average Time of Process per Machine
-- Statement: Calculate the average time each machine takes to complete a process (rounded to 3 decimal places).
SELECT a1.machine_id,
       ROUND(AVG(a2.timestamp - a1.timestamp), 3) AS processing_time
FROM Activity a1
JOIN Activity a2
  ON a1.machine_id = a2.machine_id
 AND a1.process_id = a2.process_id
 AND a1.activity_type = 'start'
 AND a2.activity_type = 'end'
GROUP BY a1.machine_id;

-- 11. LeetCode 577: Employee Bonus
-- Statement: Report the name and bonus of each employee with a bonus less than 1000 (or no bonus).
SELECT e.name, b.bonus
FROM Employee e
LEFT JOIN Bonus b ON e.empId = b.empId
WHERE b.bonus < 1000 OR b.bonus IS NULL;

-- 12. LeetCode 570: Managers with at Least 5 Direct Reports
-- Statement: Find the names of managers who have at least five direct reports.
SELECT m.name
FROM Employee e
JOIN Employee m ON e.managerId = m.id
GROUP BY m.id, m.name
HAVING COUNT(e.id) >= 5;


-- ============================================================================
-- SECTION 3: AGGREGATE FUNCTIONS
-- ============================================================================

-- 13. LeetCode 620: Not Boring Movies
-- Statement: Report movies with an odd-numbered ID and a description that is not 'boring', ordered by rating descending.
SELECT id, movie, description, rating
FROM Cinema
WHERE id % 2 = 1 AND description != 'boring'
ORDER BY rating DESC;

-- 14. LeetCode 1251: Average Selling Price
-- Statement: Find the average selling price for each product rounded to 2 decimal places (0 if no units sold).
SELECT p.product_id,
       IFNULL(ROUND(SUM(p.price * u.units) / SUM(u.units), 2), 0) AS average_price
FROM Prices p
LEFT JOIN UnitsSold u
  ON p.product_id = u.product_id
 AND u.purchase_date BETWEEN p.start_date AND p.end_date
GROUP BY p.product_id;

-- 15. LeetCode 1075: Project Employees I
-- Statement: Report the average experience years of all employees for each project, rounded to 2 decimal places.
SELECT p.project_id,
       ROUND(AVG(e.experience_years), 2) AS average_years
FROM Project p
JOIN Employee e ON p.employee_id = e.employee_id
GROUP BY p.project_id;

-- 16. LeetCode 1633: Percentage of Users Attended a Contest
-- Statement: Find the percentage of total users registered in each contest, ordered by percentage desc, contest_id asc.
SELECT contest_id,
       ROUND(COUNT(user_id) * 100.0 / (SELECT COUNT(*) FROM Users), 2) AS percentage
FROM Register
GROUP BY contest_id
ORDER BY percentage DESC, contest_id ASC;

-- 17. LeetCode 1211: Queries Quality and Percentage
-- Statement: Calculate each query_name's average quality (rating / position) and percentage of poor queries (rating < 3).
SELECT query_name,
       ROUND(AVG(rating / position), 2) AS quality,
       ROUND(AVG(CASE WHEN rating < 3 THEN 1 ELSE 0 END) * 100, 2) AS poor_query_percentage
FROM Queries
WHERE query_name IS NOT NULL
GROUP BY query_name;

-- 18. LeetCode 1193: Monthly Transactions I
-- Statement: For each month and country, find total and approved transaction counts and total amounts.
SELECT DATE_FORMAT(trans_date, '%Y-%m') AS month,
       country,
       COUNT(id) AS trans_count,
       SUM(CASE WHEN state = 'approved' THEN 1 ELSE 0 END) AS approved_count,
       SUM(amount) AS trans_total_amount,
       SUM(CASE WHEN state = 'approved' THEN amount ELSE 0 END) AS approved_total_amount
FROM Transactions
GROUP BY DATE_FORMAT(trans_date, '%Y-%m'), country;


-- ============================================================================
-- SECTION 4: SORTING & GROUPING
-- ============================================================================

-- 19. LeetCode 2356: Number of Unique Subjects Taught by Each Teacher
-- Statement: Calculate the number of unique subjects each teacher teaches in the university.
SELECT teacher_id, COUNT(DISTINCT subject_id) AS cnt
FROM Teacher
GROUP BY teacher_id;

-- 20. LeetCode 1141: User Activity for the Past 30 Days I
-- Statement: Find the daily active user count for the 30-day period ending 2019-07-27 inclusively.
SELECT activity_date AS day, COUNT(DISTINCT user_id) AS active_users
FROM Activity
WHERE activity_date BETWEEN DATE_SUB('2019-07-27', INTERVAL 29 DAY) AND '2019-07-27'
GROUP BY activity_date;

-- 21. LeetCode 596: Classes More Than 5 Students
-- Statement: Find all classes that have at least five students.
SELECT class
FROM Courses
GROUP BY class
HAVING COUNT(student) >= 5;

-- 22. LeetCode 1729: Find Followers Count
-- Statement: For each user, return the number of followers ordered by user_id ascending.
SELECT user_id, COUNT(follower_id) AS followers_count
FROM Followers
GROUP BY user_id
ORDER BY user_id ASC;

-- 23. LeetCode 619: Biggest Single Number
-- Statement: Find the largest number that appears only once in the table (return NULL if none exist).
SELECT MAX(num) AS num
FROM (
    SELECT num
    FROM MyNumbers
    GROUP BY num
    HAVING COUNT(num) = 1
) AS single_nums;

-- 24. LeetCode 1045: Customers Who Bought All Products
-- Statement: Report customer IDs who bought every product listed in the Product table.
SELECT customer_id
FROM Customer
GROUP BY customer_id
HAVING COUNT(DISTINCT product_key) = (SELECT COUNT(*) FROM Product);


-- ============================================================================
-- SECTION 5: ADVANCED JOINS, CASE LOGIC & SUBQUERIES
-- ============================================================================

-- 25. LeetCode 1731: The Number of Employees Which Report to Each Employee
-- Statement: Report each manager's ID, name, number of direct reports, and rounded average age of reports.
SELECT m.employee_id,
       m.name,
       COUNT(e.employee_id) AS reports_count,
       ROUND(AVG(e.age)) AS average_age
FROM Employees e
JOIN Employees m ON e.reports_to = m.employee_id
GROUP BY m.employee_id, m.name
ORDER BY m.employee_id ASC;

-- 26. LeetCode 610: Triangle Judgement
-- Statement: Report whether every three line segments (x, y, z) can form a valid triangle.
SELECT x, y, z,
       CASE
           WHEN x + y > z AND y + z > x AND x + z > y THEN 'Yes'
           ELSE 'No'
       END AS triangle
FROM Triangle;

-- 27. LeetCode 1978: Employees Whose Manager Left the Company
-- Statement: Find IDs of employees earning < 30000 whose manager no longer exists in the Employees table.
SELECT employee_id
FROM Employees
WHERE salary < 30000
  AND manager_id IS NOT NULL
  AND manager_id NOT IN (SELECT employee_id FROM Employees)
ORDER BY employee_id ASC;


-- ============================================================================
-- SECTION 6: STRING FUNCTIONS & CLASSIC QUERIES
-- ============================================================================

-- 28. LeetCode 1667: Fix Names in a Table
-- Statement: Format each user's name so only the first character is uppercase and the rest are lowercase.
SELECT user_id,
       CONCAT(UPPER(LEFT(name, 1)), LOWER(SUBSTRING(name, 2))) AS name
FROM Users
ORDER BY user_id ASC;

-- 29. LeetCode 1527: Patients With a Condition
-- Statement: Find patients who have Type I Diabetes (condition code starting with 'DIAB1').
SELECT patient_id, patient_name, conditions
FROM Patients
WHERE conditions LIKE 'DIAB1%' OR conditions LIKE '% DIAB1%';

-- 30. LeetCode 176: Second Highest Salary
-- Statement: Find the second highest distinct salary from the Employee table (return NULL if it doesn't exist).
SELECT MAX(salary) AS SecondHighestSalary
FROM Employee
WHERE salary < (SELECT MAX(salary) FROM Employee);
